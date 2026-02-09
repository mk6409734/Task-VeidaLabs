# Demo Video Script - Learn with Jiji Backend

## Video Duration: 3-5 minutes

---

## 0:00 - Introduction (30 seconds)

**[Screen: VS Code with project folder open]**

"Hi, I'm [Your Name], and this is my submission for the VeidaLabs Software Developer Hiring Assignment. I've built a backend service called 'Learn with Jiji' - an AI-powered learning companion that helps users discover relevant learning resources.

Let me walk you through the implementation, focusing on the key technical requirements: Supabase integration, API design, security, and code quality."

---

## 0:30 - Project Overview (30 seconds)

**[Screen: Show project structure in VS Code]**

"The project is built with Node.js, TypeScript, and Express, using Supabase for database, authentication, and file storage. Here's the structure:

- `src/` contains all the source code
- `controllers/` has the business logic
- `middleware/` handles authentication and error handling
- `config/` manages Supabase connection
- And `supabase/migrations/` has our database schema with RLS policies"

---

## 1:00 - Database Schema & RLS (60 seconds)

**[Screen: Supabase dashboard - Table Editor]**

"Let me show you the Supabase setup. I've created three main tables:

1. **Profiles** - stores user information
2. **Queries** - tracks all user questions for analytics
3. **Resources** - contains learning materials with tags for search

**[Screen: Supabase - Authentication > Policies]**

Now, the important part - Row Level Security. Each table has RLS policies:

- Profiles: Users can only see their own data
- Queries: Users see only their query history
- Resources: Public read access, but only service role can modify

This ensures data isolation at the database level, which can't be bypassed through the API."

---

## 2:00 - API Demonstration (90 seconds)

**[Screen: Terminal with server running]**

"Let's see the API in action. I'll start the development server..."

```bash
npm run dev
```

"The server is running on port 3000."

**[Screen: Split - Terminal (left) and Postman (right)]**

"First, let's check the health endpoint..."

```bash
curl http://localhost:3000/api/health
```

"Good! Now, the main endpoint - POST /ask-jiji. I'll send a query about RAG..."

**[Screen: Postman showing request]**

```json
{
  "query": "Explain RAG"
}
```

**[Screen: Response appears]**

"And here's the response:
- An AI-generated explanation of RAG
- A list of relevant resources (PPT and video)
- Each resource has a title, description, and URL
- Plus a query_id for analytics tracking

The backend searched our resources table for matching tags and returned the most relevant materials."

**[Screen: Show another query]**

"Let me try another query about LLMs..."

[Demonstrate another successful query]

**[Screen: Show validation error]**

"Now, what happens with invalid input?"

```json
{
  "query": "AI"
}
```

"The validation layer catches it - query must be at least 3 characters. This is handled by Zod schemas before the request even reaches the database."

---

## 3:30 - Security Features (45 seconds)

**[Screen: Code - src/middleware/auth.ts]**

"Security is implemented at multiple levels:

1. **Input Validation** - All requests validated with Zod
2. **RLS Policies** - Database-level access control
3. **JWT Authentication** - Optional for this demo, but ready for production
4. **Helmet.js** - Security headers automatically set
5. **CORS** - Configurable allowed origins
6. **No secrets in code** - Everything in environment variables

**[Screen: .env.example file]**

The service role key is kept secure in environment variables and never committed to Git."

---

## 4:15 - Code Quality (30 seconds)

**[Screen: Show code structure]**

"The code follows best practices:
- TypeScript for type safety
- Clean separation of concerns (controllers, middleware, routes)
- Comprehensive error handling
- Descriptive comments and type definitions
- Async/await for clean asynchronous code

Everything is documented in the README with setup instructions."

---

## 4:45 - Supabase Storage (30 seconds)

**[Screen: Supabase Storage dashboard]**

"For file storage, I've set up a 'learning-content' bucket. The API generates signed URLs with 1-hour expiration for secure, temporary access to PPTs and videos. This prevents unauthorized downloads while keeping the implementation simple."

---

## 5:15 - Future Improvements (30 seconds)

**[Screen: README.md - "One Improvement" section]**

"With more time, I'd implement vector semantic search using pgvector. Instead of keyword matching, this would:
- Use embeddings to understand query intent
- Find semantically similar resources
- Handle synonyms and related concepts automatically

The implementation plan is documented in the README."

---

## 5:45 - Closing (15 seconds)

**[Screen: README.md header]**

"That's Learn with Jiji! A production-ready backend with:
✓ Clean API design
✓ Supabase integration (DB, Auth, Storage)
✓ Comprehensive security (RLS + validation)
✓ Well-structured code

All code, documentation, and setup instructions are in the GitHub repository. Thank you!"

---

## Tips for Recording

1. **Screen Setup:**
   - High resolution (1920x1080 minimum)
   - Clear, readable font size
   - Dark theme is easier on eyes

2. **Audio:**
   - Use a good microphone
   - Quiet environment
   - Speak clearly and not too fast

3. **Pacing:**
   - Pause between sections
   - Don't rush the demo
   - Show confidence but be natural

4. **Screen Recording Tools:**
   - OBS Studio (free)
   - Loom (easy to use)
   - QuickTime (Mac)
   - Windows Game Bar

5. **Editing:**
   - Cut out mistakes
   - Add captions if needed
   - Export in MP4 format
   - Keep under 10 minutes total

6. **Before Recording:**
   - Practice the demo 2-3 times
   - Ensure all endpoints work
   - Close unnecessary applications
   - Clear browser cache/history

## What to Show

✅ Project structure
✅ Database tables with data
✅ RLS policies
✅ API request/response
✅ Error handling
✅ Code quality
✅ Security features

❌ Don't show:
❌ Real API keys
❌ Personal information
❌ Long setup processes
❌ Troubleshooting issues
