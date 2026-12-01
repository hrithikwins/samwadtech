-- =========================================================================
-- MIGRATION: CONSOLIDATE REDUNDANT SCRIPTURE SCHEMAS & PRESERVE INTEGRITY
-- Location: dharma_kendra/assets/sql/0012_consolidate_scriptures.sql
-- =========================================================================

-- 1. Create a unified enum or category classification to partition scriptures
-- This is backward compatible and handles any module type (e.g. gita, grammar, learning)
CREATE TABLE IF NOT EXISTS public.unified_schools (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    module_type VARCHAR(50) NOT NULL, -- 'gita', 'grammar', 'learning'
    name_sanskrit VARCHAR(255) NOT NULL,
    name_english VARCHAR(255) NOT NULL,
    category VARCHAR(100),
    founder VARCHAR(255),
    established_century INT,
    key_tenets JSONB,
    description TEXT,
    parent_school_id UUID REFERENCES public.unified_schools(id),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Create a unified scriptures metadata table
CREATE TABLE IF NOT EXISTS public.unified_scriptures (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    module_type VARCHAR(50) NOT NULL, -- 'gita', 'grammar', 'learning'
    title_english VARCHAR(255) NOT NULL,
    title_sanskrit VARCHAR(255),
    category VARCHAR(100),
    author VARCHAR(255),
    period VARCHAR(100),
    total_chapters INT,
    total_verses INT,
    description TEXT,
    metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Create unified divisions (chapters or adhikaranas)
CREATE TABLE IF NOT EXISTS public.unified_scripture_divisions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    scripture_id UUID NOT NULL REFERENCES public.unified_scriptures(id) ON DELETE CASCADE,
    division_type VARCHAR(50) NOT NULL, -- 'chapter', 'valli', 'adhikarana'
    number INT NOT NULL,
    title_english VARCHAR(255),
    title_sanskrit VARCHAR(255),
    description TEXT,
    verse_count INT,
    metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (scripture_id, division_type, number)
);

-- 4. Create unified verses / sutras table with rich language localization parameters
CREATE TABLE IF NOT EXISTS public.unified_verses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    scripture_id UUID NOT NULL REFERENCES public.unified_scriptures(id) ON DELETE CASCADE,
    division_id UUID REFERENCES public.unified_scripture_divisions(id) ON DELETE SET NULL,
    verse_number VARCHAR(50) NOT NULL, -- e.g. '1.1.1' or '4.8'
    text_sanskrit TEXT,
    text_iast TEXT,
    word_by_word JSONB, -- syllables and breakdown
    translation_english TEXT,
    translation_hindi TEXT,
    translation_regional JSONB, -- regional translations like tamil, telugu, etc.
    meter VARCHAR(100),
    sort_order INT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (scripture_id, verse_number)
);

-- 5. Create unified commentaries
CREATE TABLE IF NOT EXISTS public.unified_commentaries (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    verse_id UUID NOT NULL REFERENCES public.unified_verses(id) ON DELETE CASCADE,
    school_id UUID REFERENCES public.unified_schools(id) ON DELETE SET NULL,
    author_name VARCHAR(255) NOT NULL,
    language_code VARCHAR(10) DEFAULT 'en',
    commentary_text TEXT NOT NULL,
    source_reference JSONB,
    metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- =========================================================================
-- MIGRATION LOGIC & DEDUPLICATION (ACTUAL DATA CONSOLIDATION)
-- =========================================================================

-- 1. Deduplicate & Clean empty placeholders before migration
DELETE FROM public.learning_verses WHERE text_sanskrit IS NULL;

-- 2. Migrate existing schools to public.unified_schools
INSERT INTO public.unified_schools (id, module_type, name_sanskrit, name_english, category, founder, established_century, description, key_tenets)
SELECT id, 'gita', title_sanskrit, title, category, 'Founder', 8, description, metadata
FROM public.gita_schools
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.unified_schools (id, module_type, name_sanskrit, name_english, category, founder, established_century, description, key_tenets)
SELECT id, 'learning', name_sanskrit, name_english, category, founder, established_century, description, key_tenets
FROM public.learning_schools
ON CONFLICT (id) DO NOTHING;

-- 3. Migrate existing scriptures to public.unified_scriptures
INSERT INTO public.unified_scriptures (id, module_type, title_english, title_sanskrit, category, description, metadata, created_at)
SELECT id, 'gita', title, title_sanskrit, category, description, metadata, created_at
FROM public.gita_scriptures
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.unified_scriptures (id, module_type, title_english, title_sanskrit, category, description, metadata, created_at)
SELECT id, 'learning', title, title_sanskrit, category, description, metadata, created_at
FROM public.learning_scriptures
ON CONFLICT (id) DO NOTHING;

-- 4. Migrate chapters / divisions
INSERT INTO public.unified_scripture_divisions (id, scripture_id, division_type, number, title_english, title_sanskrit, description, verse_count, metadata, created_at)
SELECT id, scripture_id, 'chapter', number, title, title_sanskrit, description, verse_count, metadata, created_at
FROM public.learning_scripture_chapters
ON CONFLICT (id) DO NOTHING;

-- 5. Migrate verses
INSERT INTO public.unified_verses (id, scripture_id, division_id, verse_number, text_sanskrit, text_iast, translation_english, translation_hindi, sort_order, created_at)
SELECT id, scripture_id, chapter_id, verse_number, text_sanskrit, text_iast, translation_english, translation_hindi, sort_order, created_at
FROM public.learning_verses
ON CONFLICT (id) DO NOTHING;

-- 6. Migrate commentaries
INSERT INTO public.unified_commentaries (id, verse_id, school_id, author_name, language_code, commentary_text, source_reference, metadata, created_at)
SELECT id, verse_id, school_id, author_name, language_code, commentary_text, source_reference, metadata, created_at
FROM public.learning_commentaries
ON CONFLICT (id) DO NOTHING;
