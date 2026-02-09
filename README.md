# Learn with Jiji - Backend API

> AI Learning Companion Backend for VeidaLabs Assignment

A Node.js/TypeScript backend service that powers Jiji's intelligent search and response system using Supabase for database, authentication, and file storage.

## 🎯 Project Overview

This backend enables Jiji to:
- Accept user queries about AI/learning topics
- Retrieve relevant learning resources (PPTs, videos, documents)
- Return structured responses with curated content
- Track query analytics for improvement

## 🏗️ Architecture

```
┌─────────────┐      ┌──────────────┐      ┌─────────────┐
│   Client    │─────▶│  Express API │─────▶│  Supabase   │
│  (Web App)  │◀─────│  (Node.js)   │◀─────│  (DB + Auth)│
└─────────────┘      └──────────────┘      └─────────────┘
                            │
                            ▼
                     ┌──────────────┐
                     │   Storage    │
                     │  (PPT/Video) │
                     └──────────────┘
```

## 📋 Prerequisites

- Node.js 18+ and npm
- Supabase account (free tier works)
- Git

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone <your-repo-url>
cd learn-with-jiji
```

### 2. Install Dependencies

```bash
npm install
```

### 3. Set Up Supabase

1. Create a new project at [supabase.com](https://supabase.com)
2. Go to Settings > API to get your credentials
3. Run the migration in Supabase SQL Editor:

```bash
# Copy the SQL from supabase/migrations/001_initial_schema.sql
# Paste and execute in Supabase SQL Editor
```

### 4. Configure Environment Variables

```bash
cp .env.example .env
```

Edit `.env` with your Supabase credentials:

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
PORT=3000
NODE_ENV=development
```

### 5. Run the Server

Development mode (with auto-reload):
```bash
npm run dev
```

Production build:
```bash
npm run build
npm start
```

The API will be available at `http://localhost:3000`

## 📡 API Endpoints

### Health Check
```http
GET /api/health
```

**Response:**
```json
{
  "success": true,
  "message": "Jiji is ready to learn with you!",
  "timestamp": "2026-02-09T10:30:00.000Z"
}
```

### Ask Jiji (Main Endpoint)

```http
POST /api/ask-jiji
Content-Type: application/json
Authorization: Bearer <optional-jwt-token>
```

**Request Body:**
```json
{
  "query": "Explain RAG"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "answer": "RAG (Retrieval Augmented Generation) is a technique that enhances AI responses...",
    "resources": [
      {
        "id": "uuid",
        "title": "Introduction to RAG",
        "type": "ppt",
        "url": "https://...",
        "description": "Learn the fundamentals of RAG..."
      },
      {
        "id": "uuid",
        "title": "RAG Architecture Deep Dive",
        "type": "video",
        "url": "https://...",
        "description": "A comprehensive video walkthrough..."
      }
    ],
    "query_id": "uuid"
  }
}
```

**Error Response:**
```json
{
  "success": false,
  "error": "Invalid request",
  "details": [...]
}
```

## 🔐 Authentication & Security

### Row Level Security (RLS)

The database implements comprehensive RLS policies:

#### Profiles Table
- ✅ Users can view/update only their own profile
- ✅ Profiles auto-created on signup via trigger

#### Queries Table
- ✅ Users can view only their own query history
- ✅ Unauthenticated users can still query (stored with NULL user_id)
- ✅ Service role can view all queries for analytics

#### Resources Table
- ✅ All resources are publicly readable (for learning)
- ✅ Only service role can create/update resources
- ✅ Prevents unauthorized content modification

#### Storage Policies
- ✅ Public read access for learning content
- ✅ Upload restricted to service role
- ✅ Signed URLs with expiry for secure access

### Security Best Practices Implemented

1. **No Secrets in Code**: All credentials in environment variables
2. **Input Validation**: Zod schemas validate all requests
3. **Helmet.js**: Security headers automatically set
4. **CORS**: Configurable allowed origins
5. **JWT Validation**: Optional bearer token authentication
6. **SQL Injection Prevention**: Supabase client handles parameterization
7. **RLS Enforcement**: Database-level access control

### Authentication Flow

```javascript
// Optional authentication (doesn't block unauthenticated users)
POST /api/ask-jiji
Authorization: Bearer eyJhbGc...

// The middleware:
// 1. Extracts JWT from Authorization header
// 2. Validates token with Supabase
// 3. Attaches user info to request
// 4. Continues if valid, logs warning if missing
```

For production:
- Enable required authentication in `src/middleware/auth.ts`
- Use Supabase Auth for user signup/login
- Issue JWT tokens to authenticated users

## 🗄️ Database Schema

### Tables

**profiles**
- `id` (UUID, FK to auth.users)
- `email` (TEXT, unique)
- `full_name` (TEXT, nullable)
- `created_at`, `updated_at` (TIMESTAMP)

**queries**
- `id` (UUID, PK)
- `user_id` (UUID, FK to profiles, nullable)
- `query_text` (TEXT)
- `response_text` (TEXT, nullable)
- `created_at` (TIMESTAMP)

**resources**
- `id` (UUID, PK)
- `title` (TEXT)
- `description` (TEXT, nullable)
- `resource_type` (ENUM: ppt, video, document, image)
- `file_url` (TEXT, nullable)
- `storage_path` (TEXT, nullable)
- `tags` (TEXT[], for search)
- `created_at`, `updated_at` (TIMESTAMP)

### Sample Data Included

The migration includes 5 sample resources covering:
- RAG (Retrieval Augmented Generation)
- Large Language Models
- Prompt Engineering
- Vector Embeddings

## 🧪 Testing the API

### Using cURL

```bash
# Health check
curl http://localhost:3000/api/health

# Ask Jiji
curl -X POST http://localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "Explain RAG"}'
```

### Using Postman

1. Import the following request:
   - URL: `http://localhost:3000/api/ask-jiji`
   - Method: POST
   - Body (JSON):
     ```json
     {
       "query": "What are LLMs?"
     }
     ```

2. Optional: Add authorization header for authenticated requests:
   - Key: `Authorization`
   - Value: `Bearer <your-jwt-token>`

## 📁 Project Structure

```
learn-with-jiji/
├── src/
│   ├── config/
│   │   └── supabase.ts          # Supabase client configuration
│   ├── controllers/
│   │   └── jijiController.ts    # Main business logic
│   ├── middleware/
│   │   ├── auth.ts              # JWT authentication
│   │   └── errorHandler.ts      # Error handling
│   ├── routes/
│   │   └── index.ts             # API route definitions
│   ├── types/
│   │   └── index.ts             # TypeScript interfaces
│   ├── utils/
│   │   └── validation.ts        # Zod validation schemas
│   └── server.ts                # Express app entry point
├── supabase/
│   └── migrations/
│       └── 001_initial_schema.sql  # Database setup
├── .env.example                 # Environment template
├── .gitignore
├── package.json
├── tsconfig.json
└── README.md
```

## 🔄 How It Works

### Request Flow

1. **Client sends query** → POST /api/ask-jiji
2. **Validation** → Zod schema validates input
3. **Authentication** → Optional JWT verification
4. **Mock AI Response** → Generated based on keywords
5. **Resource Search** → Query Supabase for matching resources
6. **Signed URLs** → Generate temporary access URLs for files
7. **Save Analytics** → Store query in database
8. **Return Response** → JSON with answer + resources

### Resource Matching Algorithm

```typescript
// Simplified matching logic:
1. Extract keywords from user query
2. Search resources where:
   - Title contains keyword (case-insensitive), OR
   - Tags array contains keyword
3. Limit to top 5 results
4. Generate signed URLs for secure access
```

## 📦 Adding New Resources

### Via SQL

```sql
INSERT INTO public.resources (title, description, resource_type, tags, storage_path)
VALUES (
  'New Learning Resource',
  'Description here',
  'ppt',
  ARRAY['tag1', 'tag2', 'tag3'],
  'folder/filename.pptx'
);
```

### Via API (Service Role Required)

```bash
curl -X POST https://your-project.supabase.co/rest/v1/resources \
  -H "apikey: your-service-role-key" \
  -H "Content-Type: application/json" \
  -d '{
    "title": "New Resource",
    "resource_type": "video",
    "tags": ["ai", "tutorial"]
  }'
```

## 🚀 Deployment

### Environment Variables for Production

```env
SUPABASE_URL=https://your-production-project.supabase.co
SUPABASE_ANON_KEY=your-production-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-production-service-key
PORT=8080
NODE_ENV=production
ALLOWED_ORIGINS=https://yourapp.com,https://www.yourapp.com
```

### Deploy to Various Platforms

**Vercel / Netlify**
```bash
npm run build
# Deploy dist/ folder
```

**Railway / Render**
```bash
# Set start command: npm start
# Add environment variables in dashboard
```

**Docker**
```dockerfile
FROM node:18
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
RUN npm run build
CMD ["npm", "start"]
```

## 🔧 One Improvement with More Time

### Implement Vector Semantic Search

**Current State**: Keyword-based matching using PostgreSQL text search

**Proposed Enhancement**: 
Use pgvector extension for semantic similarity search

**Benefits**:
- Better understanding of query intent
- More relevant resource matching
- Handles synonyms and related concepts

**Implementation Plan**:

```sql
-- Add pgvector extension
CREATE EXTENSION vector;

-- Add embedding column to resources
ALTER TABLE resources 
ADD COLUMN embedding vector(1536);

-- Create index for fast similarity search
CREATE INDEX ON resources 
USING ivfflat (embedding vector_cosine_ops);
```

```typescript
// Generate embeddings for queries and resources
import { OpenAI } from 'openai';

const generateEmbedding = async (text: string) => {
  const response = await openai.embeddings.create({
    model: 'text-embedding-ada-002',
    input: text,
  });
  return response.data[0].embedding;
};

// Semantic search
const searchSemanticResources = async (query: string) => {
  const embedding = await generateEmbedding(query);
  
  const { data } = await supabase.rpc('match_resources', {
    query_embedding: embedding,
    match_threshold: 0.7,
    match_count: 5
  });
  
  return data;
};
```

This would dramatically improve search relevance and user experience.

## 📝 License

MIT

## 👥 Author

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your Profile](https://linkedin.com/in/yourprofile)

## 🙏 Acknowledgments

- VeidaLabs for the assignment opportunity
- Supabase for excellent documentation
- The Node.js and TypeScript communities

---

**Built with ❤️ for VeidaLabs Software Developer Hiring Assignment**
