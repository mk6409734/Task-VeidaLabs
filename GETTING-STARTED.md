# Getting Started - Learn with Jiji

## Welcome! 👋

This guide will help you get the "Learn with Jiji" backend running in **under 15 minutes**.

---

## What You're Building

A backend API that:
1. Accepts user questions (e.g., "What is RAG?")
2. Returns AI-generated answers
3. Provides relevant learning resources (PPTs, videos)
4. Tracks query analytics

---

## Prerequisites (5 minutes)

### 1. Install Node.js

Check if you have it:
```bash
node --version
# Should be v18 or higher
```

Don't have it? Download from [nodejs.org](https://nodejs.org)

### 2. Create Supabase Account

1. Go to [supabase.com](https://supabase.com)
2. Click "Start your project"
3. Sign in with GitHub
4. Click "New Project"
5. Name it: `learn-with-jiji`
6. Choose a password (save it!)
7. Select closest region
8. Click "Create new project"
9. ⏰ Wait 2-3 minutes...

### 3. Get Your Credentials

While Supabase is setting up:
1. Click "Settings" (gear icon)
2. Click "API" in sidebar
3. Copy these (you'll need them soon):
   - Project URL
   - anon public key
   - service_role key

---

## Setup (10 minutes)

### Step 1: Clone and Install

```bash
# Clone the repository
git clone <your-repo-url>
cd learn-with-jiji

# Install dependencies
npm install
```

### Step 2: Configure Environment

```bash
# Copy the example file
cp .env.example .env

# Open .env in your editor
nano .env
# or
code .env
```

Paste your Supabase credentials:

```env
SUPABASE_URL=https://xxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGc...your-anon-key
SUPABASE_SERVICE_ROLE_KEY=eyJhbGc...your-service-key
PORT=3000
NODE_ENV=development
```

Save and close.

### Step 3: Set Up Database

1. Go to your Supabase dashboard
2. Click "SQL Editor" in the left sidebar
3. Click "+ New Query"
4. Open the file: `supabase/migrations/001_initial_schema.sql`
5. Copy ALL the SQL (Ctrl+A, Ctrl+C)
6. Paste into Supabase SQL Editor
7. Click "Run" button (or Cmd+Enter)
8. Wait for "Success. No rows returned"

✅ Your database is ready!

### Step 4: Verify Database

1. Click "Table Editor" in Supabase
2. You should see:
   - ✅ profiles
   - ✅ queries
   - ✅ resources (with 5 sample rows)

If you see these, you're all set! 🎉

---

## Running the Server (1 minute)

```bash
npm run dev
```

You should see:
```
🚀 Jiji backend is running on port 3000
📚 Ready to help you learn!
```

✅ Server is running!

---

## Testing (2 minutes)

### Test 1: Health Check

Open a new terminal window and run:

```bash
curl http://localhost:3000/api/health
```

Expected output:
```json
{
  "success": true,
  "message": "Jiji is ready to learn with you!",
  "timestamp": "2026-02-09T..."
}
```

✅ API is working!

### Test 2: Ask a Question

```bash
curl -X POST http://localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "What is RAG?"}'
```

Expected output:
```json
{
  "success": true,
  "data": {
    "answer": "RAG (Retrieval Augmented Generation) is...",
    "resources": [
      {
        "id": "...",
        "title": "Introduction to RAG",
        "type": "ppt",
        "url": "...",
        "description": "..."
      }
    ],
    "query_id": "..."
  }
}
```

✅ Everything works!

---

## Understanding the Code (10 minutes)

### Project Structure

```
learn-with-jiji/
├── src/
│   ├── server.ts          ← Express app starts here
│   ├── controllers/
│   │   └── jijiController.ts  ← Main logic lives here
│   ├── config/
│   │   └── supabase.ts    ← Database connection
│   ├── middleware/
│   │   ├── auth.ts        ← JWT validation
│   │   └── errorHandler.ts   ← Error handling
│   ├── routes/
│   │   └── index.ts       ← API routes defined here
│   └── types/
│       └── index.ts       ← TypeScript types
└── supabase/
    └── migrations/
        └── 001_initial_schema.sql  ← Database setup
```

### How a Request Works

```
User sends query
    ↓
1. Express receives POST /api/ask-jiji
    ↓
2. Zod validates input (src/utils/validation.ts)
    ↓
3. Controller processes (src/controllers/jijiController.ts)
    ├── Generate mock AI response
    ├── Search database for resources
    └── Create signed URLs
    ↓
4. Return JSON response
```

### Key Files to Understand

#### 1. `src/server.ts` - Entry Point

```typescript
import express from 'express';

const app = express();

// Middleware
app.use(express.json());

// Routes
app.use('/api', routes);

// Start server
app.listen(3000);
```

#### 2. `src/controllers/jijiController.ts` - Main Logic

```typescript
export const askJiji = async (req, res) => {
  // 1. Validate input
  const { query } = req.body;
  
  // 2. Generate response
  const answer = getMockedResponse(query);
  
  // 3. Search resources
  const resources = await searchResources(query);
  
  // 4. Return result
  res.json({ success: true, data: { answer, resources } });
};
```

#### 3. `supabase/migrations/001_initial_schema.sql` - Database

```sql
-- Create tables
CREATE TABLE resources (...);

-- Set up RLS
ALTER TABLE resources ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Resources are publicly readable"
    ON resources FOR SELECT USING (true);
```

---

## Security Features

### Row Level Security (RLS)

Database-level access control that:
- ✅ Prevents users from accessing others' data
- ✅ Works even if API is compromised
- ✅ Enforced at PostgreSQL level

Example:
```sql
-- Users can only see their own queries
CREATE POLICY "Users can view their own queries"
    ON queries
    FOR SELECT
    USING (auth.uid() = user_id);
```

### Input Validation

Using Zod schemas:
```typescript
const askJijiSchema = z.object({
  query: z.string()
    .min(3)   // Prevents empty queries
    .max(500) // Prevents abuse
    .trim(),  // Removes whitespace
});
```

### No Secrets in Code

All credentials in `.env`:
```env
SUPABASE_SERVICE_ROLE_KEY=secret-key
```

Never committed to Git (protected by `.gitignore`).

---

## Next Steps

### 1. Explore the API

Try different queries:
```bash
# About LLMs
curl -X POST localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "What are Large Language Models?"}'

# About prompting
curl -X POST localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "How to write better prompts?"}'
```

### 2. Check the Database

1. Go to Supabase → Table Editor
2. Click on `queries` table
3. See your queries saved!

### 3. Read the Documentation

- `README.md` - Full documentation
- `API.md` - API reference
- `SECURITY.md` - Security details

### 4. Make Changes

Try modifying the code:
```typescript
// src/controllers/jijiController.ts
const getMockedResponse = (query: string): string => {
  // Add your own responses here!
  if (query.includes('your-topic')) {
    return 'Your custom response!';
  }
  // ...
};
```

Server auto-reloads with changes!

---

## Common Issues

### Issue: "Missing Supabase environment variables"

**Fix:** Make sure `.env` exists and has correct values.

```bash
# Check if .env exists
ls -la .env

# Verify content
cat .env
```

### Issue: "Database connection failed"

**Fix:** 
1. Verify SUPABASE_URL is correct
2. Check Supabase project is active
3. Ensure migration ran successfully

### Issue: Port 3000 already in use

**Fix:** Change port in `.env`:
```env
PORT=3001
```

### Issue: No resources returned

**Fix:** Verify sample data inserted:
```sql
SELECT * FROM resources;
-- Should show 5 rows
```

---

## Deployment (Optional)

### Deploy to Vercel

```bash
npm run build
vercel
```

### Deploy to Railway

1. Create account at railway.app
2. "New Project" → "Deploy from GitHub"
3. Select repository
4. Add environment variables
5. Deploy!

---

## Recording Demo Video

### What to Show (3-5 minutes)

1. **Code Structure** (30s)
   - Show project folders
   - Highlight key files

2. **Database** (30s)
   - Supabase tables
   - RLS policies

3. **API Demo** (90s)
   - POST /ask-jiji requests
   - Show responses
   - Demonstrate error handling

4. **Security** (30s)
   - Explain RLS
   - Show validation

5. **Code Quality** (30s)
   - Clean structure
   - TypeScript types
   - Comments

### Recording Tools

- **Mac:** QuickTime Screen Recording
- **Windows:** Windows Game Bar (Win+G)
- **Cross-platform:** OBS Studio, Loom

### Tips

- ✅ Use 1920x1080 resolution
- ✅ Increase font size
- ✅ Clear, quiet audio
- ✅ Practice once before recording
- ✅ Keep it under 5 minutes

---

## Submission Checklist

Before submitting:

- [ ] All code pushed to GitHub
- [ ] GitHub repo is public
- [ ] `.env` NOT committed
- [ ] README is complete
- [ ] Demo video recorded
- [ ] All endpoints tested
- [ ] Email formatted correctly

---

## Need Help?

### Documentation
- `README.md` - Complete guide
- `SETUP.md` - Detailed setup
- `API.md` - API reference
- `SECURITY.md` - Security info

### Resources
- Supabase Docs: https://supabase.com/docs
- Express Docs: https://expressjs.com
- TypeScript: https://typescriptlang.org

### Support
- Check Supabase community
- Review assignment requirements
- Test with curl/Postman

---

## You're Ready! 🎉

You now have:
- ✅ Working backend API
- ✅ Supabase integration
- ✅ Row Level Security
- ✅ Complete documentation
- ✅ Test scripts

**Great job!** Now go record that demo video and submit your assignment.

---

**Built with ❤️ for VeidaLabs Software Developer Hiring Assignment**

Good luck! 🚀
