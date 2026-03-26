-- Supabase Auth & Profiles Schema

-- 1. Create a table for public profiles
-- This table stores extended user information linked to the auth.users table.
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  first_name TEXT,
  last_name TEXT,
  phone TEXT,
  location TEXT,
  gender TEXT,
  age TEXT,
  role TEXT DEFAULT 'Patient'::text,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Enable Row Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 3. Create policies for the profiles table

-- Allow users to view their own profile
CREATE POLICY "Users can view their own profile."
  ON public.profiles FOR SELECT
  USING ( auth.uid() = id );

-- Allow users to update their own profile
CREATE POLICY "Users can update their own profile."
  ON public.profiles FOR UPDATE
  USING ( auth.uid() = id );

-- Allow users to insert their own profile
CREATE POLICY "Users can insert their own profile."
  ON public.profiles FOR INSERT
  WITH CHECK ( auth.uid() = id );

-- 4. Create a trigger to automatically insert a profile row when a new user signs up
-- The trigger extracts custom data from the user_metadata JSON in auth.users
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  INSERT INTO public.profiles (id, first_name, last_name, phone, location, gender, age, role)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'first_name',
    NEW.raw_user_meta_data->>'last_name',
    NEW.raw_user_meta_data->>'phone',
    NEW.raw_user_meta_data->>'location',
    NEW.raw_user_meta_data->>'gender',
    NEW.raw_user_meta_data->>'age',
    COALESCE(NEW.raw_user_meta_data->>'role', 'Patient')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- PHASE 2: Profile & Emergency Contacts
-- Run these after the initial schema is set up.

-- 1. Add address and postcode to profiles
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS address TEXT,
ADD COLUMN IF NOT EXISTS postcode TEXT;

-- 2. Create emergency_contacts table
CREATE TABLE IF NOT EXISTS public.emergency_contacts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  profile_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  person_name TEXT NOT NULL,
  phone_number TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Enable RLS on emergency_contacts
ALTER TABLE public.emergency_contacts ENABLE ROW LEVEL SECURITY;

-- 4. Create policies for emergency_contacts
CREATE POLICY "Users can view their own emergency contacts."
  ON public.emergency_contacts FOR SELECT
  USING ( auth.uid() = profile_id );

CREATE POLICY "Users can insert their own emergency contacts."
  ON public.emergency_contacts FOR INSERT
  WITH CHECK ( auth.uid() = profile_id );

CREATE POLICY "Users can update their own emergency contacts."
  ON public.emergency_contacts FOR UPDATE
  USING ( auth.uid() = profile_id );

CREATE POLICY "Users can delete their own emergency contacts."
  ON public.emergency_contacts FOR DELETE
  USING ( auth.uid() = profile_id );
