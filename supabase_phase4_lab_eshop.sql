-- Phase 4: Lab Tests & E-Shop Migration Schema

-- Lab Test Categories
CREATE TABLE IF NOT EXISTS public.lab_test_categories (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Name" TEXT NOT NULL,
    "Icon" TEXT,
    "Description" TEXT,
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Lab Tests (Specific tests within a category)
CREATE TABLE IF NOT EXISTS public.lab_tests (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "TestCategoryId" UUID REFERENCES public.lab_test_categories("Id") ON DELETE CASCADE,
    "TestName" TEXT NOT NULL,
    "Description" TEXT,
    "Amount" DECIMAL(10, 2),
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- User Lab Test Bookings
CREATE TABLE IF NOT EXISTS public.user_lab_tests (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Userid" UUID REFERENCES auth.users(id) NOT NULL,
    "TestId" UUID REFERENCES public.lab_tests("Id"),
    "TestCatId" UUID REFERENCES public.lab_test_categories("Id"),
    "TestFor" TEXT,
    "TestAmount" TEXT,
    "SampleCollectDate" DATE,
    "SampleCollectTime" TEXT,
    "PaymentType" TEXT,
    "Status" TEXT DEFAULT 'pending' CHECK ("Status" IN ('pending', 'confirmed', 'cancelled', 'completed')),
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Medicine Types
CREATE TABLE IF NOT EXISTS public.medicine_types (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Name" TEXT NOT NULL,
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Medicines
CREATE TABLE IF NOT EXISTS public.medicines (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Medicinename" TEXT NOT NULL,
    "Medicinecompany" TEXT,
    "Medicinetype" UUID REFERENCES public.medicine_types("Id"),
    "Medicinetypename" TEXT, -- Redundant but matching model
    "Productcategory" TEXT,
    "Productcategoryname" TEXT,
    "Medicineprice" TEXT,
    "Medicineimage" TEXT,
    "Uom" TEXT,
    "Stockqnty" TEXT,
    "MedicineDesc" TEXT,
    "ImageUrl" TEXT,
    "Status" BOOLEAN DEFAULT true,
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Shopping Cart
CREATE TABLE IF NOT EXISTS public.cart (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Productid" UUID REFERENCES public.medicines("Id") ON DELETE CASCADE,
    "Productname" TEXT,
    "Productcategoryid" TEXT,
    "Productcategoryname" TEXT,
    "Productimageurl" TEXT,
    "Productprice" TEXT,
    "Productqnty" TEXT,
    "Createdby" UUID REFERENCES auth.users(id) NOT NULL,
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    "Cartstatus" TEXT DEFAULT 'active'
);

-- Orders
CREATE TABLE IF NOT EXISTS public.orders (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Userid" UUID REFERENCES auth.users(id) NOT NULL,
    "TotalAmount" DECIMAL(10, 2),
    "PaymentMethod" TEXT,
    "Status" TEXT DEFAULT 'pending',
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- Order Details (Items in an order)
CREATE TABLE IF NOT EXISTS public.order_details (
    "Id" UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    "Orderid" UUID REFERENCES public.orders("Id") ON DELETE CASCADE,
    "Productid" UUID REFERENCES public.medicines("Id"),
    "ProductName" TEXT,
    "ProductPrice" TEXT,
    "ProductQnty" TEXT,
    "Createdat" TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL
);

-- RLS Policies

ALTER TABLE public.lab_test_categories ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read for lab_test_categories" ON public.lab_test_categories FOR SELECT USING (true);

ALTER TABLE public.lab_tests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read for lab_tests" ON public.lab_tests FOR SELECT USING (true);

ALTER TABLE public.user_lab_tests ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own lab tests" ON public.user_lab_tests FOR SELECT USING (auth.uid() = "Userid");
CREATE POLICY "Users can insert their own lab tests" ON public.user_lab_tests FOR INSERT WITH CHECK (auth.uid() = "Userid");
CREATE POLICY "Users can update their own lab tests" ON public.user_lab_tests FOR UPDATE USING (auth.uid() = "Userid");

ALTER TABLE public.medicine_types ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read for medicine_types" ON public.medicine_types FOR SELECT USING (true);

ALTER TABLE public.medicines ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Allow public read for medicines" ON public.medicines FOR SELECT USING (true);

ALTER TABLE public.cart ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can manage their own cart" ON public.cart USING (auth.uid() = "Createdby");

ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own orders" ON public.orders FOR SELECT USING (auth.uid() = "Userid");

ALTER TABLE public.order_details ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Users can view their own order details" ON public.order_details FOR SELECT 
USING ("Orderid" IN (SELECT "Id" FROM public.orders WHERE "Userid" = auth.uid()));
