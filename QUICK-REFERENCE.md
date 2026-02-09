# Quick Reference - Learn with Jiji

## 🚀 30-Second Setup

```bash
git clone <repo-url> && cd learn-with-jiji
npm install
cp .env.example .env
# Edit .env with Supabase credentials
# Run supabase/migrations/001_initial_schema.sql in Supabase
npm run dev
```

## 📡 API Endpoints

```bash
# Health check
GET http://localhost:3000/api/health

# Ask Jiji
POST http://localhost:3000/api/ask-jiji
Content-Type: application/json
{
  "query": "Explain RAG"
}
```

## 🔑 Environment Variables

```env
SUPABASE_URL=https://xxx.supabase.co
SUPABASE_ANON_KEY=eyJ...
SUPABASE_SERVICE_ROLE_KEY=eyJ...
PORT=3000
NODE_ENV=development
```

## 🗄️ Database Tables

```
profiles (user info)
├── id (UUID, FK to auth.users)
├── email (TEXT)
├── full_name (TEXT)
└── timestamps

queries (query history)
├── id (UUID)
├── user_id (UUID, nullable)
├── query_text (TEXT)
├── response_text (TEXT)
└── created_at

resources (learning materials)
├── id (UUID)
├── title (TEXT)
├── description (TEXT)
├── resource_type (ENUM)
├── file_url (TEXT)
├── storage_path (TEXT)
├── tags (TEXT[])
└── timestamps
```

## 🔐 RLS Policies

```sql
-- Profiles: Users see only their own
-- Queries: Users see only their history
-- Resources: Public read, service role write
```

## 📝 Test Queries

```bash
# RAG
curl -X POST localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "What is RAG?"}'

# LLMs
curl -X POST localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "Explain LLMs"}'

# Prompting
curl -X POST localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "How to write better prompts?"}'
```

## 🛠️ NPM Scripts

```bash
npm run dev      # Development with auto-reload
npm run build    # TypeScript compilation
npm start        # Production mode
./test-api.sh    # Run all tests
```

## 📂 Key Files

```
src/server.ts              - Express app
src/controllers/jijiController.ts  - Main logic
src/config/supabase.ts     - DB connection
src/middleware/auth.ts     - JWT validation
supabase/migrations/001_initial_schema.sql - DB schema
```

## 🔍 Troubleshooting

```bash
# Check environment
cat .env

# Verify database
# Go to Supabase → Table Editor

# Check server logs
npm run dev

# Test manually
curl localhost:3000/api/health
```

## 📧 Submission Format

```
To: hello@veidalabs.com
Subject: VL Software Developer Hiring Assignment

1. Name: [Your Name]
2. Subject: VL Software Developer Hiring Assignment
3. LinkedIn: [URL]
4. GitHub: [URL]
5. Resume: [Attached]
6. Repo: [GitHub URL]
7. Schema: [Attached: 001_initial_schema.sql]
8. Demo: [Video URL]
```

## ✅ Pre-Submission Checklist

- [ ] GitHub repo is public
- [ ] .env NOT committed
- [ ] All code pushed
- [ ] README complete
- [ ] Schema file attached
- [ ] Demo video recorded
- [ ] All links tested
- [ ] Email proofread

## 🎯 Key Features

✓ Express + TypeScript backend
✓ Supabase (DB + Auth + Storage)
✓ Row Level Security (RLS)
✓ Input validation (Zod)
✓ JWT authentication
✓ Signed URLs for files
✓ Comprehensive docs
✓ Test scripts

## 📚 Documentation

- README.md - Main docs
- SETUP.md - Setup guide
- API.md - API reference
- SECURITY.md - Security details
- SUBMISSION-CHECKLIST.md - Checklist
- DEMO-SCRIPT.md - Video guide
- PROJECT-SUMMARY.md - Overview

## 🔗 Useful Links

- Supabase: https://supabase.com/dashboard
- TypeScript: https://typescriptlang.org
- Express: https://expressjs.com
- Zod: https://zod.dev

---

**Need help? Check SETUP.md for detailed instructions.**
