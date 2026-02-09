#!/bin/bash

# Learn with Jiji - API Test Script
# This script tests all API endpoints

API_URL="http://localhost:3000/api"

echo "=================================="
echo "Learn with Jiji - API Test Script"
echo "=================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test 1: Health Check
echo -e "${YELLOW}Test 1: Health Check${NC}"
echo "GET $API_URL/health"
echo ""
curl -s -w "\nHTTP Status: %{http_code}\n" $API_URL/health | jq '.'
echo ""
echo "-----------------------------------"
echo ""

# Test 2: Ask about RAG
echo -e "${YELLOW}Test 2: Ask about RAG${NC}"
echo "POST $API_URL/ask-jiji"
echo '{"query": "Explain RAG"}'
echo ""
curl -s -w "\nHTTP Status: %{http_code}\n" \
  -X POST $API_URL/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "Explain RAG"}' | jq '.'
echo ""
echo "-----------------------------------"
echo ""

# Test 3: Ask about LLMs
echo -e "${YELLOW}Test 3: Ask about Large Language Models${NC}"
echo "POST $API_URL/ask-jiji"
echo '{"query": "What are LLMs?"}'
echo ""
curl -s -w "\nHTTP Status: %{http_code}\n" \
  -X POST $API_URL/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "What are LLMs?"}' | jq '.'
echo ""
echo "-----------------------------------"
echo ""

# Test 4: Ask about Prompt Engineering
echo -e "${YELLOW}Test 4: Ask about Prompt Engineering${NC}"
echo "POST $API_URL/ask-jiji"
echo '{"query": "How do I write better prompts?"}'
echo ""
curl -s -w "\nHTTP Status: %{http_code}\n" \
  -X POST $API_URL/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "How do I write better prompts?"}' | jq '.'
echo ""
echo "-----------------------------------"
echo ""

# Test 5: Ask about Vector Embeddings
echo -e "${YELLOW}Test 5: Ask about Vector Embeddings${NC}"
echo "POST $API_URL/ask-jiji"
echo '{"query": "What are vector embeddings?"}'
echo ""
curl -s -w "\nHTTP Status: %{http_code}\n" \
  -X POST $API_URL/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "What are vector embeddings?"}' | jq '.'
echo ""
echo "-----------------------------------"
echo ""

# Test 6: Invalid request (query too short)
echo -e "${YELLOW}Test 6: Validation Error (query too short)${NC}"
echo "POST $API_URL/ask-jiji"
echo '{"query": "AI"}'
echo ""
curl -s -w "\nHTTP Status: %{http_code}\n" \
  -X POST $API_URL/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{"query": "AI"}' | jq '.'
echo ""
echo "-----------------------------------"
echo ""

# Test 7: Invalid request (missing query)
echo -e "${YELLOW}Test 7: Validation Error (missing query)${NC}"
echo "POST $API_URL/ask-jiji"
echo '{}'
echo ""
curl -s -w "\nHTTP Status: %{http_code}\n" \
  -X POST $API_URL/ask-jiji \
  -H "Content-Type: application/json" \
  -d '{}' | jq '.'
echo ""
echo "-----------------------------------"
echo ""

# Test 8: 404 Error
echo -e "${YELLOW}Test 8: Route Not Found${NC}"
echo "GET $API_URL/invalid-route"
echo ""
curl -s -w "\nHTTP Status: %{http_code}\n" $API_URL/invalid-route | jq '.'
echo ""
echo "-----------------------------------"
echo ""

echo -e "${GREEN}All tests completed!${NC}"
echo ""
echo "Summary:"
echo "✓ Health check endpoint"
echo "✓ Ask Jiji with various queries"
echo "✓ Validation error handling"
echo "✓ 404 error handling"
