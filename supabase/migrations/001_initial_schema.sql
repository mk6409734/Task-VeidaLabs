-- Learn with Jiji - Initial Database Schema
-- This migration creates all tables, RLS policies, and storage buckets

-- ============================================================================
-- EXTENSIONS
-- ============================================================================
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- PROFILES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable RLS on profiles
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- RLS Policies for profiles
CREATE POLICY "Users can view their own profile"
    ON public.profiles
    FOR SELECT
    USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
    ON public.profiles
    FOR UPDATE
    USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile"
    ON public.profiles
    FOR INSERT
    WITH CHECK (auth.uid() = id);

-- ============================================================================
-- QUERIES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.queries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    query_text TEXT NOT NULL,
    response_text TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for better query performance
CREATE INDEX idx_queries_user_id ON public.queries(user_id);
CREATE INDEX idx_queries_created_at ON public.queries(created_at DESC);

-- Enable RLS on queries
ALTER TABLE public.queries ENABLE ROW LEVEL SECURITY;

-- RLS Policies for queries
CREATE POLICY "Users can view their own queries"
    ON public.queries
    FOR SELECT
    USING (auth.uid() = user_id OR user_id IS NULL);

CREATE POLICY "Users can insert queries"
    ON public.queries
    FOR INSERT
    WITH CHECK (auth.uid() = user_id OR user_id IS NULL);

CREATE POLICY "Service role can view all queries"
    ON public.queries
    FOR SELECT
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- RESOURCES TABLE
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.resources (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title TEXT NOT NULL,
    description TEXT,
    resource_type TEXT NOT NULL CHECK (resource_type IN ('ppt', 'video', 'document', 'image')),
    file_url TEXT,
    storage_path TEXT,
    tags TEXT[] DEFAULT '{}',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for search performance
CREATE INDEX idx_resources_tags ON public.resources USING GIN(tags);
CREATE INDEX idx_resources_type ON public.resources(resource_type);
CREATE INDEX idx_resources_title ON public.resources USING GIN(to_tsvector('english', title));

-- Enable RLS on resources
ALTER TABLE public.resources ENABLE ROW LEVEL SECURITY;

-- RLS Policies for resources (publicly readable for learning)
CREATE POLICY "Resources are publicly readable"
    ON public.resources
    FOR SELECT
    USING (true);

CREATE POLICY "Only service role can insert resources"
    ON public.resources
    FOR INSERT
    WITH CHECK (auth.jwt()->>'role' = 'service_role');

CREATE POLICY "Only service role can update resources"
    ON public.resources
    FOR UPDATE
    USING (auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- FUNCTIONS & TRIGGERS
-- ============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for profiles updated_at
CREATE TRIGGER update_profiles_updated_at
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Trigger for resources updated_at
CREATE TRIGGER update_resources_updated_at
    BEFORE UPDATE ON public.resources
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Function to automatically create profile on user signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.profiles (id, email, full_name)
    VALUES (
        NEW.id,
        NEW.email,
        NEW.raw_user_meta_data->>'full_name'
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to create profile on auth.users insert
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW
    EXECUTE FUNCTION public.handle_new_user();

-- ============================================================================
-- STORAGE BUCKETS
-- ============================================================================
-- Note: Storage buckets are typically created via Supabase Dashboard or CLI
-- This is the SQL equivalent

INSERT INTO storage.buckets (id, name, public)
VALUES ('learning-content', 'learning-content', false)
ON CONFLICT (id) DO NOTHING;

-- Storage policies for learning-content bucket
CREATE POLICY "Public can view learning content"
    ON storage.objects
    FOR SELECT
    USING (bucket_id = 'learning-content');

CREATE POLICY "Service role can upload learning content"
    ON storage.objects
    FOR INSERT
    WITH CHECK (bucket_id = 'learning-content' AND auth.jwt()->>'role' = 'service_role');

-- ============================================================================
-- SEED DATA
-- ============================================================================

-- Insert sample resources
INSERT INTO public.resources (title, description, resource_type, tags, file_url) VALUES
(
    'Introduction to RAG',
    'Learn the fundamentals of Retrieval Augmented Generation and how it enhances AI responses with factual information.',
    'ppt',
    ARRAY['rag', 'ai', 'retrieval', 'llm'],
    'https://example.com/rag-intro.pptx'
),
(
    'RAG Architecture Deep Dive',
    'A comprehensive video walkthrough of RAG system architecture, vector databases, and implementation strategies.',
    'video',
    ARRAY['rag', 'architecture', 'vector', 'database'],
    'https://example.com/rag-architecture.mp4'
),
(
    'Understanding LLMs',
    'Complete guide to Large Language Models, their training, capabilities, and limitations.',
    'ppt',
    ARRAY['llm', 'ai', 'language', 'model'],
    'https://example.com/llm-guide.pptx'
),
(
    'Prompt Engineering Masterclass',
    'Advanced techniques for crafting effective prompts to get the best results from AI models.',
    'video',
    ARRAY['prompt', 'engineering', 'ai', 'techniques'],
    'https://example.com/prompt-engineering.mp4'
),
(
    'Vector Embeddings Explained',
    'Visual guide to understanding vector embeddings, similarity search, and semantic matching.',
    'ppt',
    ARRAY['vector', 'embeddings', 'semantic', 'search'],
    'https://example.com/vectors-explained.pptx'
);

-- ============================================================================
-- GRANTS
-- ============================================================================

-- Grant necessary permissions
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;

-- ============================================================================
-- COMMENTS
-- ============================================================================

COMMENT ON TABLE public.profiles IS 'User profiles linked to auth.users';
COMMENT ON TABLE public.queries IS 'User queries and AI responses for analytics';
COMMENT ON TABLE public.resources IS 'Learning resources (PPTs, videos, documents)';

COMMENT ON POLICY "Users can view their own profile" ON public.profiles IS 'RLS: Users can only see their own profile';
COMMENT ON POLICY "Resources are publicly readable" ON public.resources IS 'RLS: All authenticated users can read resources';
COMMENT ON POLICY "Users can view their own queries" ON public.queries IS 'RLS: Users can only see their own query history';
