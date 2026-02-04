-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create specific buckets for storage within a transaction or safely
INSERT INTO storage.buckets (id, name, public) 
VALUES ('scholarship-images', 'scholarship-images', true)
ON CONFLICT (id) DO NOTHING;

INSERT INTO storage.buckets (id, name, public) 
VALUES ('application-files', 'application-files', true)
ON CONFLICT (id) DO UPDATE SET public = true;

-- Set up security policies for storage
-- Drop existing policies first to ensure clean state on re-run
DROP POLICY IF EXISTS "Public Access Scholarship Images" ON storage.objects;
DROP POLICY IF EXISTS "Admin Upload Scholarship Images" ON storage.objects;
DROP POLICY IF EXISTS "Admin View Application Files" ON storage.objects;
DROP POLICY IF EXISTS "Public Upload Application Files" ON storage.objects;

-- Scholarship Images: Publicly viewable, Admin uploadable
CREATE POLICY "Public Access Scholarship Images" ON storage.objects FOR SELECT USING (bucket_id = 'scholarship-images');
CREATE POLICY "Admin Upload Scholarship Images" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'scholarship-images' AND auth.role() = 'authenticated'); 

-- Application Files: Admin viewable, Public uploadable (during application)
CREATE POLICY "Admin View Application Files" ON storage.objects FOR SELECT USING (bucket_id = 'application-files' AND auth.role() = 'authenticated');
CREATE POLICY "Public Upload Application Files" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'application-files');

-- USERS & ROLES
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT,
  role TEXT DEFAULT 'user' CHECK (role IN ('admin', 'user')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc', now())
);

-- Trigger to create profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, role)
  VALUES (new.id, new.email, 'user')
  ON CONFLICT (id) DO NOTHING; -- Handle existing profile gracefully
  RETURN new;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Drop trigger if exists to allow recreation
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE PROCEDURE public.handle_new_user();

-- SCHOLARSHIPS
CREATE TABLE IF NOT EXISTS public.scholarships (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  eligibility TEXT NOT NULL,
  deadline TIMESTAMP WITH TIME ZONE NOT NULL,
  benefits TEXT NOT NULL,
  image_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc', now()),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc', now())
);

-- APPLICATIONS
CREATE TABLE IF NOT EXISTS public.applications (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  scholarship_id UUID REFERENCES public.scholarships(id) ON DELETE CASCADE,
  applicant_name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT NOT NULL,
  address TEXT NOT NULL,
  academic_info TEXT NOT NULL, -- JSON or text summary
  motivation TEXT NOT NULL,
  file_urls TEXT[], -- Array of file URLs
  status TEXT DEFAULT 'under_review' CHECK (status IN ('under_review', 'accepted', 'rejected')),
  submitted_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc', now())
);

-- ANNOUNCEMENTS
CREATE TABLE IF NOT EXISTS public.announcements (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc', now())
);

-- ENABLE RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.scholarships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.applications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;

-- Helper function to check admin role (bypasses RLS to avoid recursion)
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles
    WHERE id = auth.uid() AND role = 'admin'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- POLICIES
-- Drop existing policies first
DROP POLICY IF EXISTS "Users can see own profile" ON public.profiles;
DROP POLICY IF EXISTS "Admins can view all profiles" ON public.profiles;
DROP POLICY IF EXISTS "Public view scholarships" ON public.scholarships;
DROP POLICY IF EXISTS "Admins manage scholarships" ON public.scholarships;
DROP POLICY IF EXISTS "Public submit applications" ON public.applications;
DROP POLICY IF EXISTS "Admins view applications" ON public.applications;
DROP POLICY IF EXISTS "Admins update applications" ON public.applications;
DROP POLICY IF EXISTS "Public view announcements" ON public.announcements;
DROP POLICY IF EXISTS "Admins manage announcements" ON public.announcements;

-- Profiles: Users see own, Admins see all
CREATE POLICY "Users can see own profile" ON public.profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Admins can view all profiles" ON public.profiles FOR SELECT USING (
  public.is_admin()
);

-- Scholarships: Everyone reads, Admins write
CREATE POLICY "Public view scholarships" ON public.scholarships FOR SELECT USING (true);
CREATE POLICY "Admins manage scholarships" ON public.scholarships FOR ALL USING (
  public.is_admin()
);

-- Applications: Everyone inserts (applies), Admins view/manage
-- Modifying to allow reading own application would require user_id tracking. 
-- For now, to fix the INSERT+SELECT violation, we can either:
-- 1. Grant SELECT to public (bad).
-- 2. Grant SELECT based on email (insecure if spoofed).
-- 3. BEST: Rely on client generating ID so we don't need to SELECT the row back to get the ID.
--    This requires changing the Dart code.
--
-- HOWEVER, to enable the "View Applicants" feature `Admins view applications` must work.
-- It uses `public.is_admin()`.

CREATE POLICY "Public submit applications" ON public.applications FOR INSERT WITH CHECK (true);

-- Allow admins to do everything
CREATE POLICY "Admins manage applications" ON public.applications FOR ALL USING (
  public.is_admin()
);
-- Note: 'Admins manage applications' covers SELECT, UPDATE, DELETE for admins.
-- We can remove the separate view/update policies for admins to simplify.

-- Announcements: Everyone reads, Admins write
CREATE POLICY "Public view announcements" ON public.announcements FOR SELECT USING (true);
CREATE POLICY "Admins manage announcements" ON public.announcements FOR ALL USING (
  public.is_admin()
);

-- Seeding an initial admin (Instruction only: User must sign up then manually update role in DB)

