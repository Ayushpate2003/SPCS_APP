-- PHASE 2: Profile & Emergency Contacts Update
-- Run this if you already have the initial "profiles" table.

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
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'Users can view their own emergency contacts.') THEN
        CREATE POLICY "Users can view their own emergency contacts." ON public.emergency_contacts FOR SELECT USING ( auth.uid() = profile_id );
    END IF;
    
    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'Users can insert their own emergency contacts.') THEN
        CREATE POLICY "Users can insert their own emergency contacts." ON public.emergency_contacts FOR INSERT WITH CHECK ( auth.uid() = profile_id );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'Users can update their own emergency contacts.') THEN
        CREATE POLICY "Users can update their own emergency contacts." ON public.emergency_contacts FOR UPDATE USING ( auth.uid() = profile_id );
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE policyname = 'Users can delete their own emergency contacts.') THEN
        CREATE POLICY "Users can delete their own emergency contacts." ON public.emergency_contacts FOR DELETE USING ( auth.uid() = profile_id );
    END IF;
END $$;
