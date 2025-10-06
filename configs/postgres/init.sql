-- Postopus2 Database Initialization Script
-- This script creates the initial database structure

-- Create extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- Create regions table
CREATE TABLE IF NOT EXISTS regions (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    vk_group_id VARCHAR(50),
    telegram_channel_id VARCHAR(50),
    wordpress_site_url VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create communities table
CREATE TABLE IF NOT EXISTS communities (
    id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    vk_id VARCHAR(50) NOT NULL UNIQUE,
    region_id INTEGER REFERENCES regions(id) ON DELETE SET NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    last_sync_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create posts table
CREATE TABLE IF NOT EXISTS posts (
    id SERIAL PRIMARY KEY,
    vk_post_id VARCHAR(50) NOT NULL,
    community_id INTEGER REFERENCES communities(id) ON DELETE CASCADE,
    region_id INTEGER REFERENCES regions(id) ON DELETE SET NULL,
    title TEXT,
    content TEXT NOT NULL,
    author_name VARCHAR(200),
    author_id VARCHAR(50),
    post_url VARCHAR(500),
    image_urls TEXT[],
    video_urls TEXT[],
    likes_count INTEGER DEFAULT 0,
    reposts_count INTEGER DEFAULT 0,
    comments_count INTEGER DEFAULT 0,
    views_count INTEGER DEFAULT 0,
    published_at TIMESTAMP WITH TIME ZONE,
    ai_analysis JSONB,
    ai_confidence FLOAT,
    relevance_score FLOAT,
    category VARCHAR(100),
    status VARCHAR(50) DEFAULT 'pending',
    is_published BOOLEAN DEFAULT FALSE,
    published_to_telegram BOOLEAN DEFAULT FALSE,
    published_to_wordpress BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create AI models table
CREATE TABLE IF NOT EXISTS ai_models (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    model_type VARCHAR(50) NOT NULL,
    version VARCHAR(50),
    is_active BOOLEAN DEFAULT TRUE,
    config JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create system logs table
CREATE TABLE IF NOT EXISTS system_logs (
    id SERIAL PRIMARY KEY,
    level VARCHAR(20) NOT NULL,
    message TEXT NOT NULL,
    module VARCHAR(100),
    data JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_regions_name ON regions(name);
CREATE INDEX IF NOT EXISTS idx_regions_active ON regions(is_active);

CREATE INDEX IF NOT EXISTS idx_communities_vk_id ON communities(vk_id);
CREATE INDEX IF NOT EXISTS idx_communities_region_id ON communities(region_id);
CREATE INDEX IF NOT EXISTS idx_communities_active ON communities(is_active);

CREATE INDEX IF NOT EXISTS idx_posts_vk_post_id ON posts(vk_post_id);
CREATE INDEX IF NOT EXISTS idx_posts_community_id ON posts(community_id);
CREATE INDEX IF NOT EXISTS idx_posts_region_id ON posts(region_id);
CREATE INDEX IF NOT EXISTS idx_posts_status ON posts(status);
CREATE INDEX IF NOT EXISTS idx_posts_published_at ON posts(published_at);
CREATE INDEX IF NOT EXISTS idx_posts_relevance_score ON posts(relevance_score);
CREATE INDEX IF NOT EXISTS idx_posts_ai_confidence ON posts(ai_confidence);

CREATE INDEX IF NOT EXISTS idx_system_logs_level ON system_logs(level);
CREATE INDEX IF NOT EXISTS idx_system_logs_created_at ON system_logs(created_at);

-- Create triggers for updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_regions_updated_at BEFORE UPDATE ON regions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_communities_updated_at BEFORE UPDATE ON communities
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_posts_updated_at BEFORE UPDATE ON posts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_ai_models_updated_at BEFORE UPDATE ON ai_models
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Insert initial data
INSERT INTO regions (name, description) VALUES
('Малмыжский район', 'Малмыжский район Кировской области'),
('Киров', 'Город Киров'),
('Слободской', 'Город Слободской'),
('Вятские Поляны', 'Город Вятские Поляны'),
('Котельнич', 'Город Котельнич')
ON CONFLICT (name) DO NOTHING;

INSERT INTO ai_models (name, model_type, version, config) VALUES
('qwen2.5-7b', 'classification', '7b', '{"confidence_threshold": 0.7, "max_tokens": 2048}'),
('sentence-transformer', 'embedding', 'all-MiniLM-L6-v2', '{"dimension": 384}'),
('sentiment-analyzer', 'sentiment', 'rubert', '{"language": "ru"}')
ON CONFLICT (name) DO NOTHING;

-- Create views for analytics
CREATE OR REPLACE VIEW post_analytics AS
SELECT 
    r.name as region_name,
    COUNT(p.id) as total_posts,
    COUNT(CASE WHEN p.status = 'published' THEN 1 END) as published_posts,
    COUNT(CASE WHEN p.status = 'pending' THEN 1 END) as pending_posts,
    AVG(p.relevance_score) as avg_relevance,
    AVG(p.ai_confidence) as avg_confidence,
    SUM(p.likes_count) as total_likes,
    SUM(p.views_count) as total_views
FROM regions r
LEFT JOIN posts p ON r.id = p.region_id
GROUP BY r.id, r.name;

-- Grant permissions
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO postopus;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO postopus;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA public TO postopus;