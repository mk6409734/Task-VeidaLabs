# Security Documentation - Learn with Jiji

## Overview

This document outlines the security measures implemented in the Learn with Jiji backend and best practices for maintaining security in production.

## 🔐 Row Level Security (RLS)

### What is RLS?

Row Level Security is a PostgreSQL feature that restricts which rows users can access in database tables. It's enforced at the database level, making it impossible to bypass through API manipulation.

### RLS Implementation

#### Profiles Table

```sql
-- Policy: Users can view their own profile
CREATE POLICY "Users can view their own profile"
    ON public.profiles
    FOR SELECT
    USING (auth.uid() = id);

-- Policy: Users can update their own profile
CREATE POLICY "Users can update their own profile"
    ON public.profiles
    FOR UPDATE
    USING (auth.uid() = id);
```

**Effect:** Users can only see and modify their own profile data. Even if someone tries to query another user's profile through the API, the database will block it.

#### Queries Table

```sql
-- Policy: Users can view their own queries
CREATE POLICY "Users can view their own queries"
    ON public.queries
    FOR SELECT
    USING (auth.uid() = user_id OR user_id IS NULL);

-- Policy: Users can insert queries
CREATE POLICY "Users can insert queries"
    ON public.queries
    FOR INSERT
    WITH CHECK (auth.uid() = user_id OR user_id IS NULL);
```

**Effect:** 
- Authenticated users see only their query history
- Anonymous queries (user_id IS NULL) are visible to everyone
- Service role can see all queries for analytics

#### Resources Table

```sql
-- Policy: Resources are publicly readable
CREATE POLICY "Resources are publicly readable"
    ON public.resources
    FOR SELECT
    USING (true);

-- Policy: Only service role can modify
CREATE POLICY "Only service role can insert resources"
    ON public.resources
    FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');
```

**Effect:**
- All users can read learning resources
- Only backend service can create/update resources
- Prevents unauthorized content injection

### Testing RLS

To verify RLS is working:

```sql
-- As authenticated user
SELECT * FROM profiles;
-- Returns: Only your profile

-- Try to access another user's profile
SELECT * FROM profiles WHERE id = 'some-other-uuid';
-- Returns: Empty (blocked by RLS)
```

## 🛡️ Authentication & Authorization

### JWT Token Authentication

```typescript
// Extract token from Authorization header
const token = req.headers.authorization?.replace('Bearer ', '');

// Validate with Supabase
const { data: { user }, error } = await supabase.auth.getUser(token);

// Attach user to request
req.user = { id: user.id, email: user.email };
```

### Optional vs Required Authentication

Current implementation uses **optional authentication**:
- Unauthenticated requests are allowed
- Query analytics work for anonymous users
- Useful for public learning access

For production with sensitive data, enable **required authentication**:

```typescript
// src/middleware/auth.ts
export const authenticateUser = async (req, res, next) => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({
      success: false,
      error: 'Authentication required'
    });
  }
  // ... rest of validation
};
```

## 🔒 Environment Variables & Secrets

### Never Commit Secrets

The `.gitignore` file prevents accidental commits:

```
.env
*.env
.env.*
```

### Environment Variable Security

```env
# ❌ Bad: Hardcoded in code
const supabaseUrl = 'https://xyz.supabase.co';

# ✅ Good: Environment variable
const supabaseUrl = process.env.SUPABASE_URL;
```

### Service Role Key Protection

The service role key **bypasses RLS** - treat it like a root password:

- ✅ Store in environment variables only
- ✅ Use only in backend, never in frontend
- ✅ Rotate periodically
- ❌ Never log or expose in error messages
- ❌ Never commit to version control
- ❌ Never send to client

## 🛡️ Input Validation

### Zod Schema Validation

All user inputs are validated using Zod:

```typescript
export const askJijiSchema = z.object({
  query: z.string()
    .min(3, 'Query must be at least 3 characters long')
    .max(500, 'Query must not exceed 500 characters')
    .trim(),
  user_id: z.string().uuid().optional(),
});
```

**Protection against:**
- SQL injection (via parameterized queries)
- XSS attacks (input sanitization)
- Buffer overflow (length limits)
- Invalid data types

### Additional Validation

```typescript
// Trim whitespace
.trim()

// Length limits
.min(3).max(500)

// Type validation
.string(), .uuid(), .email()

// Pattern matching (if needed)
.regex(/^[a-zA-Z0-9 ]+$/)
```

## 🔐 HTTP Security Headers (Helmet.js)

Helmet.js automatically sets secure HTTP headers:

```typescript
app.use(helmet());
```

**Headers set:**
- `X-Content-Type-Options: nosniff` - Prevents MIME sniffing
- `X-Frame-Options: DENY` - Prevents clickjacking
- `X-XSS-Protection: 1; mode=block` - XSS filter
- `Strict-Transport-Security` - Forces HTTPS
- `Content-Security-Policy` - Restricts resource loading

## 🌐 CORS Configuration

Cross-Origin Resource Sharing is configured to allow specific origins:

```typescript
const corsOptions = {
  origin: process.env.ALLOWED_ORIGINS?.split(',') || '*',
  credentials: true,
};
app.use(cors(corsOptions));
```

**Production configuration:**

```env
ALLOWED_ORIGINS=https://yourapp.com,https://www.yourapp.com
```

## 🗄️ SQL Injection Prevention

### Supabase Client Protection

The Supabase client automatically parameterizes queries:

```typescript
// ❌ Vulnerable to SQL injection (raw SQL)
const result = await db.query(
  `SELECT * FROM resources WHERE title = '${userInput}'`
);

// ✅ Safe (parameterized query)
const { data } = await supabase
  .from('resources')
  .select('*')
  .eq('title', userInput);
```

### How It Works

User input is treated as **data**, not **code**:

```sql
-- Attacker tries: '; DROP TABLE resources; --
-- Without protection, SQL becomes:
SELECT * FROM resources WHERE title = ''; DROP TABLE resources; --'

-- With Supabase client, it's treated as literal text:
SELECT * FROM resources WHERE title = $1
-- $1 = "'; DROP TABLE resources; --" (harmless string)
```

## 📁 File Storage Security

### Signed URLs

Resources use signed URLs with expiration:

```typescript
const { data } = await supabase.storage
  .from('learning-content')
  .createSignedUrl(resource.storage_path, 3600); // 1 hour
```

**Benefits:**
- Temporary access (expires after 1 hour)
- Direct to storage (no proxy overhead)
- No need to expose permanent URLs

### Storage Bucket Policies

```sql
-- Public can view (with signed URLs)
CREATE POLICY "Public can view learning content"
    ON storage.objects
    FOR SELECT
    USING (bucket_id = 'learning-content');

-- Only service role can upload
CREATE POLICY "Service role can upload learning content"
    ON storage.objects
    FOR INSERT
    WITH CHECK (bucket_id = 'learning-content' 
                AND auth.jwt()->>'role' = 'service_role');
```

## 🚨 Error Handling

### Safe Error Messages

Never expose sensitive information in errors:

```typescript
// ❌ Bad: Exposes internal details
catch (error) {
  res.json({ error: error.message, stack: error.stack });
}

// ✅ Good: Generic message for users
catch (error) {
  console.error('Internal error:', error);
  res.status(500).json({
    success: false,
    error: 'Failed to process your query'
  });
}
```

### Development vs Production

```typescript
res.status(statusCode).json({
  success: false,
  error: message,
  // Only show stack traces in development
  ...(process.env.NODE_ENV === 'development' && { stack: err.stack }),
});
```

## 🔄 Rate Limiting (Future Enhancement)

Not currently implemented, but recommended for production:

```typescript
import rateLimit from 'express-rate-limit';

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // Limit each IP to 100 requests per window
  message: 'Too many requests, please try again later'
});

app.use('/api/', limiter);
```

## 📊 Security Checklist for Production

### Pre-Deployment

- [ ] All environment variables configured
- [ ] Service role key secured and not exposed
- [ ] CORS restricted to production domains
- [ ] HTTPS/SSL certificate configured
- [ ] Rate limiting enabled
- [ ] Error messages don't expose internals
- [ ] RLS policies tested and verified
- [ ] Input validation on all endpoints
- [ ] Authentication required (if needed)
- [ ] File upload size limits set
- [ ] Logging configured (but not logging secrets)

### Post-Deployment

- [ ] Monitor authentication failures
- [ ] Review access logs regularly
- [ ] Test RLS policies with different user roles
- [ ] Rotate service role key periodically
- [ ] Update dependencies regularly
- [ ] Run security audits (`npm audit`)
- [ ] Monitor for suspicious activity
- [ ] Backup database regularly

## 🔍 Security Testing

### Manual Testing

```bash
# Test RLS by trying to access other users' data
curl -X POST .../ask-jiji \
  -H "Authorization: Bearer USER_A_TOKEN" \
  -d '{"query": "test"}'

# Check response doesn't contain USER_B's data
```

### Automated Testing

```bash
# Check for vulnerabilities
npm audit

# Fix vulnerabilities
npm audit fix

# Security scan (if using Snyk)
npx snyk test
```

## 📚 Additional Resources

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [Supabase Security Docs](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [Node.js Security Checklist](https://nodejs.org/en/docs/guides/security/)

## 🆘 Incident Response

If a security issue is discovered:

1. **Immediately rotate** all API keys and tokens
2. **Disable** affected endpoints
3. **Review logs** for unauthorized access
4. **Patch** the vulnerability
5. **Test** the fix thoroughly
6. **Document** the incident and lessons learned
7. **Notify** affected users if data was compromised

---

**Security is a continuous process, not a one-time setup.**
