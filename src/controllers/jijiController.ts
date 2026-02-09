import { Response } from 'express';
import { supabase } from '../config/supabase';
import { AuthRequest } from '../middleware/auth';
import { askJijiSchema } from '../utils/validation';
import { AskJijiResponse, Resource, Query } from '../types';

/**
 * Mock AI responses for different query topics
 * In production, this would call an actual AI service
 */
const getMockedResponse = (query: string): string => {
  const lowerQuery = query.toLowerCase();

  if (lowerQuery.includes('rag') || lowerQuery.includes('retrieval augmented')) {
    return `RAG (Retrieval Augmented Generation) is a technique that enhances AI responses by combining retrieval of relevant information with generative AI. It works by first retrieving relevant documents from a knowledge base, then using those documents as context for the AI to generate more accurate, grounded responses. This helps reduce hallucinations and provides factual, source-based answers.`;
  }

  if (lowerQuery.includes('llm') || lowerQuery.includes('language model')) {
    return `Large Language Models (LLMs) are AI models trained on vast amounts of text data to understand and generate human-like text. They use transformer architecture and can perform tasks like text completion, translation, summarization, and question answering. Examples include GPT-4, Claude, and Llama.`;
  }

  if (lowerQuery.includes('prompt') || lowerQuery.includes('prompting')) {
    return `Prompt engineering is the practice of designing effective inputs (prompts) for AI models to get desired outputs. Good prompts are clear, specific, provide context, and may include examples. Techniques include few-shot learning, chain-of-thought prompting, and role-based prompting.`;
  }

  if (lowerQuery.includes('vector') || lowerQuery.includes('embedding')) {
    return `Vector embeddings are numerical representations of text that capture semantic meaning. They convert words, sentences, or documents into arrays of numbers in a high-dimensional space, where similar meanings are positioned closer together. This enables semantic search and similarity matching.`;
  }

  // Default response
  return `Great question! Based on your query about "${query}", I'd recommend exploring the learning resources I've found for you below. These materials cover fundamental concepts and practical applications that will help you understand this topic better.`;
};

/**
 * Search for relevant resources based on query keywords
 */
const searchResources = async (query: string): Promise<Resource[]> => {
  const keywords = query.toLowerCase().split(' ');

  // Search resources by matching tags or title
  const { data, error } = await supabase
    .from('resources')
    .select('*')
    .or(
      keywords
        .map(keyword => `title.ilike.%${keyword}%,tags.cs.{${keyword}}`)
        .join(',')
    )
    .limit(5);

  if (error) {
    console.error('Error searching resources:', error);
    return [];
  }

  return data || [];
};

/**
 * Save query to database for analytics
 */
const saveQuery = async (
  userId: string | undefined,
  queryText: string,
  responseText: string
): Promise<string | null> => {
  const { data, error } = await supabase
    .from('queries')
    .insert({
      user_id: userId || null,
      query_text: queryText,
      response_text: responseText,
    })
    .select('id')
    .single();

  if (error) {
    console.error('Error saving query:', error);
    return null;
  }

  return data?.id || null;
};

/**
 * Main controller: Handle /ask-jiji endpoint
 */
export const askJiji = async (req: AuthRequest, res: Response) => {
  try {
    // Validate request body
    const validation = askJijiSchema.safeParse(req.body);

    if (!validation.success) {
      return res.status(400).json({
        success: false,
        error: 'Invalid request',
        details: validation.error.errors,
      });
    }

    const { query } = validation.data;
    const userId = req.user?.id;

    // Generate mocked AI response
    const answerText = getMockedResponse(query);

    // Search for relevant resources
    const resources = await searchResources(query);

    // Get signed URLs for resources with storage paths
    const resourcesWithUrls = await Promise.all(
      resources.map(async (resource) => {
        let url = resource.file_url || '';

        // If resource has storage_path, generate signed URL
        if (resource.storage_path) {
          const { data } = await supabase.storage
            .from('learning-content')
            .createSignedUrl(resource.storage_path, 3600); // 1 hour expiry

          if (data?.signedUrl) {
            url = data.signedUrl;
          }
        }

        return {
          id: resource.id,
          title: resource.title,
          type: resource.resource_type,
          url,
          description: resource.description,
        };
      })
    );

    // Save query for analytics
    const queryId = await saveQuery(userId, query, answerText);

    // Return structured response
    const response: AskJijiResponse = {
      success: true,
      data: {
        answer: answerText,
        resources: resourcesWithUrls,
        query_id: queryId || 'unknown',
      },
    };

    res.json(response);
  } catch (error) {
    console.error('Error in askJiji:', error);
    res.status(500).json({
      success: false,
      error: 'Failed to process your query',
    });
  }
};

/**
 * Health check endpoint
 */
export const healthCheck = async (req: AuthRequest, res: Response) => {
  try {
    // Test database connection
    const { error } = await supabase.from('resources').select('count').limit(1);

    if (error) {
      return res.status(503).json({
        success: false,
        error: 'Database connection failed',
      });
    }

    res.json({
      success: true,
      message: 'Jiji is ready to learn with you!',
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    res.status(503).json({
      success: false,
      error: 'Service unavailable',
    });
  }
};
