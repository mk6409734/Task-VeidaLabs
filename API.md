# API Documentation - Learn with Jiji

## Base URL
```
http://localhost:3000/api
```

## Authentication

Authentication is optional for the `/ask-jiji` endpoint. Include a JWT token for authenticated requests:

```http
Authorization: Bearer <jwt-token>
```

To get a JWT token, use Supabase Auth:

```javascript
const { data, error } = await supabase.auth.signInWithPassword({
  email: 'user@example.com',
  password: 'password'
});

const token = data.session.access_token;
```

## Endpoints

### 1. Health Check

Check if the API is running and database is accessible.

**Endpoint:** `GET /api/health`

**Request:**
```bash
curl http://localhost:3000/api/health
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Jiji is ready to learn with you!",
  "timestamp": "2026-02-09T10:30:00.000Z"
}
```

**Error Response:** `503 Service Unavailable`
```json
{
  "success": false,
  "error": "Database connection failed"
}
```

---

### 2. Ask Jiji

Submit a learning query and receive an AI-generated response with relevant resources.

**Endpoint:** `POST /api/ask-jiji`

**Headers:**
```
Content-Type: application/json
Authorization: Bearer <token> (optional)
```

**Request Body:**
```json
{
  "query": "string (required, 3-500 characters)"
}
```

**Example Request:**
```bash
curl -X POST http://localhost:3000/api/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{
    "query": "Explain RAG in simple terms"
  }'
```

**Success Response:** `200 OK`
```json
{
  "success": true,
  "data": {
    "answer": "RAG (Retrieval Augmented Generation) is a technique that enhances AI responses by combining retrieval of relevant information with generative AI...",
    "resources": [
      {
        "id": "550e8400-e29b-41d4-a716-446655440000",
        "title": "Introduction to RAG",
        "type": "ppt",
        "url": "https://example.com/rag-intro.pptx",
        "description": "Learn the fundamentals of RAG..."
      },
      {
        "id": "550e8400-e29b-41d4-a716-446655440001",
        "title": "RAG Architecture Deep Dive",
        "type": "video",
        "url": "https://example.com/rag-video.mp4",
        "description": "A comprehensive video walkthrough..."
      }
    ],
    "query_id": "650e8400-e29b-41d4-a716-446655440002"
  }
}
```

**Validation Error:** `400 Bad Request`
```json
{
  "success": false,
  "error": "Invalid request",
  "details": [
    {
      "code": "too_small",
      "minimum": 3,
      "path": ["query"],
      "message": "Query must be at least 3 characters long"
    }
  ]
}
```

**Server Error:** `500 Internal Server Error`
```json
{
  "success": false,
  "error": "Failed to process your query"
}
```

## Data Models

### Query Request
```typescript
{
  query: string;        // User's learning question
  user_id?: string;     // Optional UUID (auto-detected from JWT)
}
```

### Query Response
```typescript
{
  success: boolean;
  data?: {
    answer: string;           // AI-generated explanation
    resources: Resource[];    // Relevant learning materials
    query_id: string;        // UUID for analytics
  };
  error?: string;
}
```

### Resource
```typescript
{
  id: string;              // UUID
  title: string;           // Resource name
  type: string;            // ppt | video | document | image
  url: string;             // Signed URL or direct link
  description?: string;    // Brief explanation
}
```

## Query Examples

### 1. RAG (Retrieval Augmented Generation)
```json
{
  "query": "What is RAG?"
}
```

### 2. Large Language Models
```json
{
  "query": "Explain LLMs"
}
```

### 3. Prompt Engineering
```json
{
  "query": "How to write better prompts?"
}
```

### 4. Vector Embeddings
```json
{
  "query": "What are vector embeddings used for?"
}
```

## Rate Limiting

Currently no rate limiting is implemented. For production, consider:

- Rate limiting by IP address
- User-based quotas
- API key requirements

## CORS

CORS is configured via the `ALLOWED_ORIGINS` environment variable:

```env
ALLOWED_ORIGINS=http://localhost:3000,https://yourapp.com
```

Default: Allow all origins (`*`)

## Error Codes

| Status | Description |
|--------|-------------|
| 200 | Success |
| 400 | Bad Request (validation failed) |
| 401 | Unauthorized (invalid token) |
| 404 | Not Found (route doesn't exist) |
| 500 | Internal Server Error |
| 503 | Service Unavailable (database issue) |

## Postman Collection

Import this JSON to test the API:

```json
{
  "info": {
    "name": "Learn with Jiji API",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "Health Check",
      "request": {
        "method": "GET",
        "header": [],
        "url": {
          "raw": "http://localhost:3000/api/health",
          "protocol": "http",
          "host": ["localhost"],
          "port": "3000",
          "path": ["api", "health"]
        }
      }
    },
    {
      "name": "Ask Jiji - RAG",
      "request": {
        "method": "POST",
        "header": [
          {
            "key": "Content-Type",
            "value": "application/json"
          }
        ],
        "body": {
          "mode": "raw",
          "raw": "{\n  \"query\": \"Explain RAG\"\n}"
        },
        "url": {
          "raw": "http://localhost:3000/api/ask-jiji",
          "protocol": "http",
          "host": ["localhost"],
          "port": "3000",
          "path": ["api", "ask-jiji"]
        }
      }
    }
  ]
}
```
