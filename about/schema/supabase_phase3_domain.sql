-- Phase 3: Domain Migration Schema (Appointments, Services, Doctors)

-- Services Table
CREATE TABLE IF NOT EXISTS public.services (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Name" TEXT NOT NULL,
    "Icon" TEXT,
    "Description" TEXT,
    "Createdtime" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Sub-Services Table (Service Centers/Providers)
CREATE TABLE IF NOT EXISTS public.sub_services (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Service_id" UUID REFERENCES public.services("Id") ON DELETE CASCADE,
    "Servicecentername" TEXT NOT NULL,
    "Serviceceneraddress" TEXT,
    "Latitude" TEXT,
    "Longitude" TEXT,
    "Phone" TEXT,
    "Email" TEXT,
    "Price" DECIMAL(10, 2),
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Doctors Table
CREATE TABLE IF NOT EXISTS public.doctors (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "User_id" UUID REFERENCES auth.users(id) ON DELETE SET NULL,
    "Name" TEXT NOT NULL,
    "Department" TEXT,
    "Specialist" TEXT NOT NULL,
    "phone" TEXT,
    "About" TEXT,
    "Photo" TEXT,
    "Fees" TEXT,
    "DoctroRating" DECIMAL(2, 1) DEFAULT 0.0,
    "Experience" TEXT,
    "Location" TEXT,
    "Latitude" TEXT,
    "Longitude" TEXT,
    "Createdtime" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Availability Table (New matching Available model)
CREATE TABLE IF NOT EXISTS public.availability (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Doctorid" UUID REFERENCES public.doctors("Id") ON DELETE CASCADE,
    "Days" TEXT,
    "Times" TEXT,
    "Isactive" BOOLEAN DEFAULT true,
    "Createdtime" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Appointments Table
CREATE TABLE IF NOT EXISTS public.appointments (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Patientuid" UUID REFERENCES auth.users(id) NOT NULL,
    "Doctorid" UUID REFERENCES public.doctors("Id") NOT NULL,
    "Dates" DATE NOT NULL,
    "Timeid" TEXT NOT NULL, -- Corresponds to Availability/Time slot
    "Reasons" TEXT,
    "Paymen" TEXT, -- Matching model typo 'paymen'
    "Status" TEXT DEFAULT 'pending' CHECK ("Status" IN ('pending', 'confirmed', 'cancelled', 'completed')),
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- RLS Policies for Phase 3 (Updated column names)

ALTER TABLE public.services ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read for services" ON public.services FOR SELECT USING (true);

ALTER TABLE public.sub_services ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read for sub_services" ON public.sub_services FOR SELECT USING (true);

ALTER TABLE public.doctors ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read for doctors" ON public.doctors FOR SELECT USING (true);

ALTER TABLE public.availability ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read for availability" ON public.availability FOR SELECT USING (true);

ALTER TABLE public.appointments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view their own appointments" 
ON public.appointments FOR SELECT 
USING (auth.uid() = "Patientuid" OR auth.uid() IN (SELECT "User_id" FROM public.doctors WHERE "Id" = "Doctorid"));

CREATE POLICY "Patients can create appointments" 
ON public.appointments FOR INSERT 
WITH CHECK (auth.uid() = "Patientuid");

CREATE POLICY "Users can update their own appointments" 
ON public.appointments FOR UPDATE 
USING (auth.uid() = "Patientuid" OR auth.uid() IN (SELECT "User_id" FROM public.doctors WHERE "Id" = "Doctorid"));
