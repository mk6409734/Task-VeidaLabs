# Setup Guide - Learn with Jiji Backend

This guide will walk you through setting up the Learn with Jiji backend from scratch.

## Prerequisites

- Node.js 18 or higher
- npm or yarn
- A Supabase account (free tier is fine)
- Git

## Step 1: Clone the Repository

```bash
git clone <your-repo-url>
cd learn-with-jiji
```

## Step 2: Install Dependencies

```bash
npm install
```

This will install:
- Express.js (web framework)
- Supabase JS client
- TypeScript and type definitions
- Zod (validation)
- Helmet & CORS (security)
- ts-node-dev (development)

## Step 3: Create a Supabase Project

1. Go to [supabase.com](https://supabase.com)
2. Click "Start your project"
3. Sign in with GitHub (or email)
4. Click "New Project"
5. Fill in:
   - **Name:** learn-with-jiji
   - **Database Password:** (choose a strong password)
   - **Region:** (closest to you)
6. Click "Create new project"
7. Wait 2-3 minutes for setup to complete

## Step 4: Get Your Supabase Credentials

1. In your Supabase dashboard, click "Settings" (gear icon)
2. Click "API" in the left sidebar
3. Copy these values:
   - **Project URL** (looks like: `https://xxxxx.supabase.co`)
   - **anon public** key (under "Project API keys")
   - **service_role** key (under "Project API keys" - click to reveal)

⚠️ **Important:** Never commit the service_role key to Git!

## Step 5: Configure Environment Variables

1. Copy the example environment file:
```bash
cp .env.example .env
```

2. Edit `.env` and add your Supabase credentials:

```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
SUPABASE_SERVICE_ROLE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
PORT=3000
NODE_ENV=development
```

## Step 6: Set Up the Database

### Option A: Using Supabase SQL Editor (Recommended)

1. In Supabase dashboard, click "SQL Editor" in left sidebar
2. Click "New Query"
3. Open `supabase/migrations/001_initial_schema.sql`
4. Copy ALL the SQL content
5. Paste into the Supabase SQL Editor
6. Click "Run" (or press Cmd/Ctrl + Enter)
7. Wait for "Success. No rows returned"

### Option B: Using Supabase CLI

```bash
# Install Supabase CLI
npm install -g supabase

# Login
supabase login

# Link your project
supabase link --project-ref your-project-id

# Run migrations
supabase db push
```

## Step 7: Verify Database Setup

1. In Supabase dashboard, click "Table Editor"
2. You should see 3 tables:
   - ✅ profiles
   - ✅ queries
   - ✅ resources

3. Click on "resources" table
4. You should see 5 sample resources already inserted

## Step 8: Set Up Storage Bucket

1. In Supabase dashboard, click "Storage"
2. You should see a bucket called "learning-content"
3. If not, create it:
   - Click "New bucket"
   - Name: `learning-content`
   - Public: Unchecked (we'll use signed URLs)
   - Click "Create bucket"

## Step 9: Upload Sample Files (Optional)

1. Click on "learning-content" bucket
2. Click "Upload file"
3. Upload any sample PPT or video file
4. Note the file path (e.g., `sample.pptx`)
5. Update a resource in the database with the storage path:

```sql
UPDATE resources
SET storage_path = 'sample.pptx'
WHERE title = 'Introduction to RAG';
```

## Step 10: Start the Development Server

```bash
npm run dev
```

You should see:
```
🚀 Jiji backend is running on port 3000
📚 Ready to help you learn!
```

## Step 11: Test the API

### Test 1: Health Check

```bash
curl http://localhost:3000/api/health
```

Expected response:
```json
{
  "success": true,
  "message": "Jiji is ready to learn with you!",
  "timestamp": "2026-02-09T..."
}
```

### Test 2: Ask Jiji

```bash
curl -X POST http://localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "What is RAG?"}'
```

Expected response:
```json
{
  "success": true,
  "data": {
    "answer": "RAG (Retrieval Augmented Generation) is...",
    "resources": [...],
    "query_id": "..."
  }
}
```

## Step 12: Enable Authentication (Optional)

### Create a Test User

1. In Supabase dashboard, click "Authentication"
2. Click "Add user" → "Create new user"
3. Enter:
   - Email: test@example.com
   - Password: testpassword123
4. Click "Create user"

### Get an Auth Token

```bash
curl -X POST 'https://your-project.supabase.co/auth/v1/token?grant_type=password' \
  -H "apikey: your-anon-key" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "testpassword123"
  }'
```

Copy the `access_token` from the response.

### Make Authenticated Request

```bash
curl -X POST http://localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN" \
  -d '{"query": "Explain LLMs"}'
```

## Troubleshooting

### Issue: "Missing Supabase environment variables"

**Solution:** Make sure `.env` file exists and has valid credentials.

```bash
# Check if .env exists
ls -la .env

# Verify content
cat .env
```

### Issue: "Database connection failed"

**Solution:** 
1. Verify SUPABASE_URL is correct
2. Check if Supabase project is active (not paused)
3. Ensure migrations ran successfully

### Issue: "Cannot find module 'express'"

**Solution:** Reinstall dependencies:

```bash
rm -rf node_modules package-lock.json
npm install
```

### Issue: Port 3000 already in use

**Solution:** Change the port in `.env`:

```env
PORT=3001
```

### Issue: TypeScript errors

**Solution:** Rebuild the project:

```bash
npm run build
```

### Issue: RLS policies blocking queries

**Solution:** 
1. Check that service_role key is set correctly
2. Verify RLS policies in Supabase dashboard under "Authentication" → "Policies"
3. For debugging, temporarily disable RLS on a table (not recommended for production)

## Next Steps

- Read the [API Documentation](./API.md)
- Check the [README](./README.md) for architecture details
- Review security best practices
- Deploy to production (see README deployment section)

## Need Help?

- Check Supabase documentation: https://supabase.com/docs
- Review Express.js docs: https://expressjs.com
- Open an issue on GitHub

---

**Setup complete! 🎉 You're ready to build with Jiji.**
