-- ============================================
-- Soteria Arete Complete Database Schema
-- ============================================
-- This schema includes all tables needed for the health insurance claim tracking system

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 1. USERS TABLE (extends Supabase auth.users)
-- ============================================
CREATE TABLE IF NOT EXISTS public.user_profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  full_name TEXT,
  phone_number TEXT,
  aadhaar_number TEXT UNIQUE,
  date_of_birth DATE,
  address TEXT,
  city TEXT,
  state TEXT,
  pincode TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 2. SOTERIA_ARETE TABLE (Main Application Data)
-- ============================================
CREATE TABLE IF NOT EXISTS public.Soteria_Arete (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  policy_number TEXT,
  policy_holder_name TEXT NOT NULL,
  insurance_provider TEXT,
  policy_type TEXT,
  coverage_amount DECIMAL(12, 2),
  premium_amount DECIMAL(10, 2),
  policy_start_date DATE,
  policy_end_date DATE,
  status TEXT DEFAULT 'active' CHECK (status IN ('active', 'expired', 'cancelled', 'pending')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 3. CLAIMS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.claims (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  policy_id UUID REFERENCES public.Soteria_Arete(id),
  tracker_number TEXT UNIQUE NOT NULL,
  aadhaar_number TEXT NOT NULL,
  claim_amount DECIMAL(12, 2),
  claim_type TEXT,
  hospital_name TEXT,
  admission_date DATE,
  discharge_date DATE,
  claim_status TEXT DEFAULT 'pending' CHECK (claim_status IN ('pending', 'approved', 'rejected', 'under_review', 'processing')),
  claim_description TEXT,
  documents_uploaded BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 4. CLAIM DOCUMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.claim_documents (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  claim_id UUID REFERENCES public.claims(id) ON DELETE CASCADE,
  document_type TEXT NOT NULL,
  document_name TEXT NOT NULL,
  document_url TEXT NOT NULL,
  file_size INTEGER,
  uploaded_by UUID REFERENCES auth.users(id),
  uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 5. SMS NOTIFICATIONS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.sms_notifications (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  claim_id UUID REFERENCES public.claims(id),
  phone_number TEXT NOT NULL,
  message TEXT NOT NULL,
  tracker_number TEXT,
  status TEXT DEFAULT 'sent' CHECK (status IN ('sent', 'failed', 'pending')),
  sent_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 6. POLICY ANALYSIS TABLE (for AI-analyzed policies)
-- ============================================
CREATE TABLE IF NOT EXISTS public.policy_analysis (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  policy_id UUID REFERENCES public.Soteria_Arete(id),
  policy_text TEXT,
  summary TEXT,
  coverage_details JSONB,
  key_terms JSONB,
  exclusions TEXT[],
  waiting_periods TEXT,
  verdict TEXT,
  analysis_credits_used INTEGER DEFAULT 1,
  analyzed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 7. USER ACTIVITY LOG TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS public.user_activity_log (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  activity_type TEXT NOT NULL,
  activity_description TEXT,
  ip_address TEXT,
  user_agent TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 8. STEP TRACKER TABLE (for fitness integration)
-- ============================================
CREATE TABLE IF NOT EXISTS public.step_tracker (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  date DATE NOT NULL,
  steps INTEGER DEFAULT 0,
  points_earned INTEGER DEFAULT 0,
  credits_earned INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, date)
);

-- ============================================
-- INDEXES for Performance
-- ============================================
CREATE INDEX IF NOT EXISTS idx_claims_user_id ON public.claims(user_id);
CREATE INDEX IF NOT EXISTS idx_claims_tracker_number ON public.claims(tracker_number);
CREATE INDEX IF NOT EXISTS idx_claims_status ON public.claims(claim_status);
CREATE INDEX IF NOT EXISTS idx_soteria_user_id ON public.Soteria_Arete(user_id);
CREATE INDEX IF NOT EXISTS idx_soteria_status ON public.Soteria_Arete(status);
CREATE INDEX IF NOT EXISTS idx_documents_claim_id ON public.claim_documents(claim_id);
CREATE INDEX IF NOT EXISTS idx_step_tracker_user_date ON public.step_tracker(user_id, date);

-- ============================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================

-- Enable RLS on all tables
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.Soteria_Arete ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.claims ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.claim_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sms_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.policy_analysis ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_activity_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.step_tracker ENABLE ROW LEVEL SECURITY;

-- User Profiles Policies
CREATE POLICY "Users can view their own profile"
  ON public.user_profiles FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
  ON public.user_profiles FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile"
  ON public.user_profiles FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Soteria_Arete Policies
CREATE POLICY "Users can view their own policies"
  ON public.Soteria_Arete FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own policies"
  ON public.Soteria_Arete FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own policies"
  ON public.Soteria_Arete FOR UPDATE
  USING (auth.uid() = user_id);

-- Claims Policies
CREATE POLICY "Users can view their own claims"
  ON public.claims FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own claims"
  ON public.claims FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own claims"
  ON public.claims FOR UPDATE
  USING (auth.uid() = user_id);

-- Claim Documents Policies
CREATE POLICY "Users can view documents for their claims"
  ON public.claim_documents FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.claims
      WHERE claims.id = claim_documents.claim_id
      AND claims.user_id = auth.uid()
    )
  );

CREATE POLICY "Users can upload documents for their claims"
  ON public.claim_documents FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.claims
      WHERE claims.id = claim_documents.claim_id
      AND claims.user_id = auth.uid()
    )
  );

-- SMS Notifications Policies
CREATE POLICY "Users can view their own SMS notifications"
  ON public.sms_notifications FOR SELECT
  USING (auth.uid() = user_id);

-- Policy Analysis Policies
CREATE POLICY "Users can view their own policy analysis"
  ON public.policy_analysis FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own policy analysis"
  ON public.policy_analysis FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- User Activity Log Policies
CREATE POLICY "Users can view their own activity log"
  ON public.user_activity_log FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own activity log"
  ON public.user_activity_log FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Step Tracker Policies
CREATE POLICY "Users can view their own step data"
  ON public.step_tracker FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own step data"
  ON public.step_tracker FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own step data"
  ON public.step_tracker FOR UPDATE
  USING (auth.uid() = user_id);

-- ============================================
-- FUNCTIONS AND TRIGGERS
-- ============================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at trigger to relevant tables
CREATE TRIGGER update_user_profiles_updated_at
  BEFORE UPDATE ON public.user_profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_soteria_arete_updated_at
  BEFORE UPDATE ON public.Soteria_Arete
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_claims_updated_at
  BEFORE UPDATE ON public.claims
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- SAMPLE DATA (Optional - for testing)
-- ============================================

-- Insert sample Soteria_Arete data (you'll need to replace user_id with actual auth.users id)
-- INSERT INTO public.Soteria_Arete (policy_holder_name, insurance_provider, policy_type, coverage_amount, premium_amount, policy_start_date, policy_end_date, status)
-- VALUES 
--   ('John Doe', 'Star Health Insurance', 'Individual Health', 500000.00, 12000.00, '2024-01-01', '2025-01-01', 'active'),
--   ('Jane Smith', 'HDFC ERGO', 'Family Floater', 1000000.00, 25000.00, '2024-02-01', '2025-02-01', 'active'),
--   ('Bob Johnson', 'ICICI Lombard', 'Senior Citizen', 300000.00, 15000.00, '2024-03-01', '2025-03-01', 'active');

-- ============================================
-- STORAGE BUCKETS (for document uploads)
-- ============================================
-- Run these commands in Supabase Dashboard > Storage

-- Create bucket for claim documents
-- INSERT INTO storage.buckets (id, name, public) VALUES ('claim-documents', 'claim-documents', false);

-- Storage policy for claim documents
-- CREATE POLICY "Users can upload their own claim documents"
--   ON storage.objects FOR INSERT
--   WITH CHECK (bucket_id = 'claim-documents' AND auth.uid()::text = (storage.foldername(name))[1]);

-- CREATE POLICY "Users can view their own claim documents"
--   ON storage.objects FOR SELECT
--   USING (bucket_id = 'claim-documents' AND auth.uid()::text = (storage.foldername(name))[1]);

-- ============================================
-- NOTES
-- ============================================
-- 1. Run this script in your Supabase SQL Editor
-- 2. Make sure to enable Row Level Security on all tables
-- 3. Test the policies with different user accounts
-- 4. Adjust the schema based on your specific requirements
-- 5. Remember to create storage buckets for file uploads
