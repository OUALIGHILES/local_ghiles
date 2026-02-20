-- =====================================================
-- 🏗️ SUPABASE DATABASE SCHEMA FOR LOCAL APP
-- =====================================================
-- هذا الملف يحتوي على جميع الجداول اللازمة لتشغيل التطبيق
-- قم بنسخ هذا الكود ولصقه في SQL Editor في Supabase

-- =====================================================
-- 0️⃣ جدول المستخدمين (Users) - بيانات الملف الشخصي
-- =====================================================
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT,
    phone TEXT UNIQUE,
    username TEXT,
    full_name TEXT,
    profile_image_url TEXT,
    country TEXT DEFAULT 'السعودية',
    city TEXT,
    is_email_verified BOOLEAN DEFAULT FALSE,
    is_phone_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 1️⃣ جدول التجار (Merchants)
-- =====================================================
CREATE TABLE IF NOT EXISTS merchants (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    store_name TEXT NOT NULL,
    description TEXT,
    logo_url TEXT,
    cover_image_url TEXT,
    category TEXT,
    address TEXT,
    whatsapp TEXT,
    instagram TEXT,
    average_rating DECIMAL DEFAULT 0.0,
    reviews_count INTEGER DEFAULT 0,
    is_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 2️⃣ جدول المنتجات (Products)
-- =====================================================
CREATE TABLE IF NOT EXISTS products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    merchant_id UUID REFERENCES merchants(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    price DECIMAL NOT NULL,
    discount_price DECIMAL,
    images_url TEXT[] DEFAULT '{}',
    category TEXT,
    stock INTEGER DEFAULT 0,
    is_available BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    sales_count INTEGER DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 3️⃣ جدول الرييلز (Reels)
-- =====================================================
CREATE TABLE IF NOT EXISTS reels (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    merchant_id UUID REFERENCES merchants(id) ON DELETE CASCADE,
    merchant_name TEXT NOT NULL,
    merchant_profile_image TEXT,
    video_url TEXT NOT NULL,
    title TEXT,
    description TEXT,
    thumbnail_url TEXT,
    likes_count INTEGER DEFAULT 0,
    comments_count INTEGER DEFAULT 0,
    views_count INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 4️⃣ جدول التقييمات (Reviews)
-- =====================================================
CREATE TABLE IF NOT EXISTS reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    customer_name TEXT NOT NULL,
    customer_profile_image TEXT,
    merchant_id UUID REFERENCES merchants(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    reel_id UUID REFERENCES reels(id) ON DELETE CASCADE,
    rating DECIMAL NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    reply TEXT,
    replied_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 5️⃣ جدول الفئات (Categories) - للأقسام الرئيسية
-- =====================================================
CREATE TABLE IF NOT EXISTS categories (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    name_ar TEXT,
    name_en TEXT,
    icon_url TEXT,
    color_code TEXT,
    sort_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 6️⃣ جدول المفضلة (Favorites)
-- =====================================================
CREATE TABLE IF NOT EXISTS favorites (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    merchant_id UUID REFERENCES merchants(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE CASCADE,
    reel_id UUID REFERENCES reels(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, merchant_id, product_id, reel_id)
);

-- =====================================================
-- 7️⃣ جدول الإعجابات بالرييلز (Reel Likes)
-- =====================================================
CREATE TABLE IF NOT EXISTS reel_likes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    reel_id UUID REFERENCES reels(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, reel_id)
);

-- =====================================================
-- 8️⃣ جدول الطلبات (Orders) - سجل الطلبات
-- =====================================================
CREATE TABLE IF NOT EXISTS orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    merchant_id UUID REFERENCES merchants(id) ON DELETE CASCADE,
    order_number TEXT UNIQUE NOT NULL,
    status TEXT DEFAULT 'pending', -- pending, accepted, preparing, ready, on_delivery, delivered, cancelled
    order_type TEXT DEFAULT 'instant', -- instant, reservation
    total_amount DECIMAL NOT NULL,
    delivery_fee DECIMAL DEFAULT 0.0,
    subtotal DECIMAL NOT NULL,
    discount_amount DECIMAL DEFAULT 0.0,
    payment_method TEXT DEFAULT 'cash', -- cash, card, apple_pay
    payment_status TEXT DEFAULT 'pending', -- pending, paid, refunded
    delivery_address TEXT,
    delivery_latitude DECIMAL,
    delivery_longitude DECIMAL,
    customer_notes TEXT,
    merchant_notes TEXT,
    estimated_prep_time INTEGER DEFAULT 30, -- دقائق
    accepted_at TIMESTAMP WITH TIME ZONE,
    prepared_at TIMESTAMP WITH TIME ZONE,
    delivered_at TIMESTAMP WITH TIME ZONE,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    cancellation_reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 9️⃣ جدول عناصر الطلب (Order Items)
-- =====================================================
CREATE TABLE IF NOT EXISTS order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    product_id UUID REFERENCES products(id) ON DELETE SET NULL,
    product_name TEXT NOT NULL, -- نسخة من اسم المنتج وقت الطلب
    product_price DECIMAL NOT NULL, -- سعر المنتج وقت الطلب
    quantity INTEGER NOT NULL DEFAULT 1,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 🔟 جدول الحجوزات (Reservations)
-- =====================================================
CREATE TABLE IF NOT EXISTS reservations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    customer_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    merchant_id UUID REFERENCES merchants(id) ON DELETE CASCADE,
    reservation_number TEXT UNIQUE NOT NULL,
    status TEXT DEFAULT 'pending', -- pending, confirmed, completed, cancelled
    reservation_type TEXT DEFAULT 'service',
    reservation_date DATE NOT NULL,
    reservation_time TIME NOT NULL,
    duration_minutes INTEGER DEFAULT 60,
    number_of_people INTEGER DEFAULT 1,
    total_amount DECIMAL NOT NULL,
    customer_notes TEXT,
    merchant_notes TEXT,
    confirmed_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    cancellation_reason TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 1️⃣1️⃣ جدول الأسئلة الشائعة (FAQs)
-- =====================================================
CREATE TABLE IF NOT EXISTS faqs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    question_ar TEXT NOT NULL,
    answer_ar TEXT NOT NULL,
    question_en TEXT,
    answer_en TEXT,
    category TEXT, -- general, orders, payments, delivery, etc.
    sort_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 1️⃣2️⃣ جدول الصفحات الثابتة (Static Pages) - للسياسات والشروط
-- =====================================================
CREATE TABLE IF NOT EXISTS static_pages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    page_key TEXT UNIQUE NOT NULL, -- privacy_policy, terms_conditions, about_us
    title_ar TEXT NOT NULL,
    content_ar TEXT NOT NULL,
    title_en TEXT,
    content_en TEXT,
    version INTEGER DEFAULT 1,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 1️⃣3️⃣ جدول تذاكر الدعم (Support Tickets) - لخدمة العملاء
-- =====================================================
CREATE TABLE IF NOT EXISTS support_tickets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    subject TEXT NOT NULL,
    message TEXT NOT NULL,
    status TEXT DEFAULT 'open', -- open, in_progress, resolved, closed
    priority TEXT DEFAULT 'normal', -- low, normal, high, urgent
    category TEXT, -- technical, billing, general, complaint
    admin_reply TEXT,
    admin_id UUID,
    resolved_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 1️⃣4️⃣ جدول رسائل المحادثة (Chat Messages) - للمحادثة مع المتجر
-- =====================================================
CREATE TABLE IF NOT EXISTS chat_messages (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    sender_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    receiver_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
    reservation_id UUID REFERENCES reservations(id) ON DELETE CASCADE,
    message_text TEXT,
    message_type TEXT DEFAULT 'text', -- text, image, location, contact
    is_read BOOLEAN DEFAULT FALSE,
    read_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 📊 INDEXES لتحسين الأداء
-- =====================================================

-- Indexes للتجار
CREATE INDEX IF NOT EXISTS idx_merchants_category ON merchants(category);
CREATE INDEX IF NOT EXISTS idx_merchants_is_verified ON merchants(is_verified);
CREATE INDEX IF NOT EXISTS idx_merchants_is_active ON merchants(is_active);
CREATE INDEX IF NOT EXISTS idx_merchants_average_rating ON merchants(average_rating DESC);

-- Indexes للمنتجات
CREATE INDEX IF NOT EXISTS idx_products_merchant_id ON products(merchant_id);
CREATE INDEX IF NOT EXISTS idx_products_category ON products(category);
CREATE INDEX IF NOT EXISTS idx_products_is_available ON products(is_available);
CREATE INDEX IF NOT EXISTS idx_products_is_featured ON products(is_featured);
CREATE INDEX IF NOT EXISTS idx_products_price ON products(price);
CREATE INDEX IF NOT EXISTS idx_products_sales_count ON products(sales_count DESC);

-- Indexes للرييلز
CREATE INDEX IF NOT EXISTS idx_reels_merchant_id ON reels(merchant_id);
CREATE INDEX IF NOT EXISTS idx_reels_is_active ON reels(is_active);
CREATE INDEX IF NOT EXISTS idx_reels_created_at ON reels(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_reels_likes_count ON reels(likes_count DESC);

-- Indexes للتقييمات
CREATE INDEX IF NOT EXISTS idx_reviews_merchant_id ON reviews(merchant_id);
CREATE INDEX IF NOT EXISTS idx_reviews_product_id ON reviews(product_id);
CREATE INDEX IF NOT EXISTS idx_reviews_customer_id ON reviews(customer_id);
CREATE INDEX IF NOT EXISTS idx_reviews_rating ON reviews(rating);
CREATE INDEX IF NOT EXISTS idx_reviews_created_at ON reviews(created_at DESC);

-- Indexes للمفضلة
CREATE INDEX IF NOT EXISTS idx_favorites_user_id ON favorites(user_id);
CREATE INDEX IF NOT EXISTS idx_favorites_product_id ON favorites(product_id);
CREATE INDEX IF NOT EXISTS idx_favorites_merchant_id ON favorites(merchant_id);

-- =====================================================
-- 🔐 ROW LEVEL SECURITY (RLS) - الأمان
-- =====================================================

-- تفعيل RLS على جميع الجداول
ALTER TABLE merchants ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE reels ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE reel_likes ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE faqs ENABLE ROW LEVEL SECURITY;
ALTER TABLE static_pages ENABLE ROW LEVEL SECURITY;
ALTER TABLE support_tickets ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- سياسات التجار (Merchants Policies)
-- =====================================================
CREATE POLICY "Anyone can view active merchants"
    ON merchants FOR SELECT
    USING (is_active = TRUE);

CREATE POLICY "Authenticated users can insert their own merchant"
    ON merchants FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own merchant"
    ON merchants FOR UPDATE
    USING (auth.uid() = user_id);

-- =====================================================
-- سياسات المنتجات (Products Policies)
-- =====================================================
CREATE POLICY "Anyone can view available products"
    ON products FOR SELECT
    USING (is_available = TRUE);

CREATE POLICY "Merchant users can insert their own products"
    ON products FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM merchants
            WHERE merchants.id = merchant_id
            AND merchants.user_id = auth.uid()
        )
    );

CREATE POLICY "Merchant users can update their own products"
    ON products FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM merchants
            WHERE merchants.id = merchant_id
            AND merchants.user_id = auth.uid()
        )
    );

-- =====================================================
-- سياسات الرييلز (Reels Policies)
-- =====================================================
CREATE POLICY "Anyone can view active reels"
    ON reels FOR SELECT
    USING (is_active = TRUE);

CREATE POLICY "Merchant users can insert their own reels"
    ON reels FOR INSERT
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM merchants
            WHERE merchants.id = merchant_id
            AND merchants.user_id = auth.uid()
        )
    );

CREATE POLICY "Merchant users can update their own reels"
    ON reels FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM merchants
            WHERE merchants.id = merchant_id
            AND merchants.user_id = auth.uid()
        )
    );

-- =====================================================
-- سياسات التقييمات (Reviews Policies)
-- =====================================================
CREATE POLICY "Anyone can view reviews"
    ON reviews FOR SELECT
    USING (TRUE);

CREATE POLICY "Authenticated users can insert their own reviews"
    ON reviews FOR INSERT
    WITH CHECK (auth.uid() = customer_id);

CREATE POLICY "Users can update their own reviews"
    ON reviews FOR UPDATE
    USING (auth.uid() = customer_id);

CREATE POLICY "Merchant users can reply to reviews on their merchant"
    ON reviews FOR UPDATE
    USING (
        EXISTS (
            SELECT 1 FROM merchants
            WHERE merchants.id = reviews.merchant_id
            AND merchants.user_id = auth.uid()
        )
    );

-- =====================================================
-- سياسات الفئات (Categories Policies)
-- =====================================================
CREATE POLICY "Anyone can view active categories"
    ON categories FOR SELECT
    USING (is_active = TRUE);

-- =====================================================
-- سياسات المفضلة (Favorites Policies)
-- =====================================================
CREATE POLICY "Users can view their own favorites"
    ON favorites FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own favorites"
    ON favorites FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own favorites"
    ON favorites FOR DELETE
    USING (auth.uid() = user_id);

-- =====================================================
-- سياسات إعجابات الرييلز (Reel Likes Policies)
-- =====================================================
CREATE POLICY "Anyone can view reel likes"
    ON reel_likes FOR SELECT
    USING (TRUE);

CREATE POLICY "Authenticated users can like reels"
    ON reel_likes FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can unlike reels"
    ON reel_likes FOR DELETE
    USING (auth.uid() = user_id);

-- =====================================================
-- سياسات المستخدمين (Users Policies)
-- =====================================================
CREATE POLICY "Users can view their own profile"
    ON users FOR SELECT
    USING (auth.uid() = auth_id);

CREATE POLICY "Users can update their own profile"
    ON users FOR UPDATE
    USING (auth.uid() = auth_id);

CREATE POLICY "Users can insert their own profile"
    ON users FOR INSERT
    WITH CHECK (auth.uid() = auth_id);

-- =====================================================
-- سياسات الطلبات (Orders Policies)
-- =====================================================
CREATE POLICY "Users can view their own orders"
    ON orders FOR SELECT
    USING (auth.uid() = customer_id);

CREATE POLICY "Users can insert their own orders"
    ON orders FOR INSERT
    WITH CHECK (auth.uid() = customer_id);

CREATE POLICY "Users can cancel their own orders"
    ON orders FOR UPDATE
    USING (auth.uid() = customer_id);

-- =====================================================
-- سياسات عناصر الطلب (Order Items Policies)
-- =====================================================
CREATE POLICY "Users can view their order items"
    ON order_items FOR SELECT
    USING (
        EXISTS (
            SELECT 1 FROM orders
            WHERE orders.id = order_items.order_id
            AND orders.customer_id = auth.uid()
        )
    );

-- =====================================================
-- سياسات الحجوزات (Reservations Policies)
-- =====================================================
CREATE POLICY "Users can view their own reservations"
    ON reservations FOR SELECT
    USING (auth.uid() = customer_id);

CREATE POLICY "Users can insert their own reservations"
    ON reservations FOR INSERT
    WITH CHECK (auth.uid() = customer_id);

CREATE POLICY "Users can cancel their own reservations"
    ON reservations FOR UPDATE
    USING (auth.uid() = customer_id);

-- =====================================================
-- سياسات الأسئلة الشائعة (FAQs Policies)
-- =====================================================
CREATE POLICY "Anyone can view active FAQs"
    ON faqs FOR SELECT
    USING (is_active = TRUE);

-- =====================================================
-- سياسات الصفحات الثابتة (Static Pages Policies)
-- =====================================================
CREATE POLICY "Anyone can view active static pages"
    ON static_pages FOR SELECT
    USING (is_active = TRUE);

-- =====================================================
-- سياسات تذاكر الدعم (Support Tickets Policies)
-- =====================================================
CREATE POLICY "Users can view their own tickets"
    ON support_tickets FOR SELECT
    USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own tickets"
    ON support_tickets FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own tickets"
    ON support_tickets FOR UPDATE
    USING (auth.uid() = user_id);

-- =====================================================
-- سياسات رسائل المحادثة (Chat Messages Policies)
-- =====================================================
CREATE POLICY "Users can view their own messages"
    ON chat_messages FOR SELECT
    USING (auth.uid() = sender_id OR auth.uid() = receiver_id);

CREATE POLICY "Users can send messages"
    ON chat_messages FOR INSERT
    WITH CHECK (auth.uid() = sender_id);

-- =====================================================
-- 🔄 TRIGGERS للتحديث التلقائي
-- =====================================================

-- Trigger لتحديث average_rating و reviews_count عند إضافة تقييم
CREATE OR REPLACE FUNCTION update_merchant_ratings()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE merchants
    SET 
        average_rating = (
            SELECT COALESCE(AVG(rating), 0.0)
            FROM reviews
            WHERE merchant_id = NEW.merchant_id
        ),
        reviews_count = (
            SELECT COUNT(*)
            FROM reviews
            WHERE merchant_id = NEW.merchant_id
        )
    WHERE id = NEW.merchant_id;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_merchant_ratings
    AFTER INSERT OR UPDATE OR DELETE ON reviews
    FOR EACH ROW
    EXECUTE FUNCTION update_merchant_ratings();

-- Trigger لتحديث likes_count عند إضافة/حذف إعجاب
CREATE OR REPLACE FUNCTION update_reel_likes_count()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE reels SET likes_count = likes_count + 1 WHERE id = NEW.reel_id;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE reels SET likes_count = likes_count - 1 WHERE id = OLD.reel_id;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_reel_likes_count
    AFTER INSERT OR DELETE ON reel_likes
    FOR EACH ROW
    EXECUTE FUNCTION update_reel_likes_count();

-- Trigger لتحديث updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_merchants_updated_at
    BEFORE UPDATE ON merchants
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_update_products_updated_at
    BEFORE UPDATE ON products
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_update_reels_updated_at
    BEFORE UPDATE ON reels
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_update_reviews_updated_at
    BEFORE UPDATE ON reviews
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- 📦 DATA SEEDING - بيانات تجريبية
-- =====================================================

-- إدخال فئات افتراضية
INSERT INTO categories (name, name_ar, name_en, icon_url, color_code, sort_order) VALUES
    ('burger', 'برجر', 'Burger', 'https://cdn-icons-png.flaticon.com/512/3075/3075977.png', '#FF6B6B', 1),
    ('pizza', 'بيتزا', 'Pizza', 'https://cdn-icons-png.flaticon.com/512/1404/1404945.png', '#4ECDC4', 2),
    ('desserts', 'حلويات', 'Desserts', 'https://cdn-icons-png.flaticon.com/512/2000/2000643.png', '#FFE66D', 3),
    ('coffee', 'قهوة', 'Coffee', 'https://cdn-icons-png.flaticon.com/512/924/924515.png', '#95E1D3', 4),
    ('shawarma', 'شاورما', 'Shawarma', 'https://cdn-icons-png.flaticon.com/512/1132/1132555.png', '#F38181', 5),
    ('healthy', 'أكل صحي', 'Healthy', 'https://cdn-icons-png.flaticon.com/512/1132/1132533.png', '#6BCB77', 6);

-- إدخال الأسئلة الشائعة الافتراضية
INSERT INTO faqs (question_ar, answer_ar, category, sort_order, is_active) VALUES
    ('كيف يمكنني تتبع طلبي؟', 'يمكنك تتبع حالة الطلب من خلال قسم الطلبات في حسابك، حيث تظهر حالة الطلب فور تحديثها من قبل المتجر.', 'orders', 1, true),
    ('هل يمكنني إلغاء الحجز بعد تأكيده؟', 'نعم، يمكنك إلغاء الحجز قبل الموعد بـ 24 ساعة على الأقل من خلال تفاصيل الحجز، أو عبر التواصل المباشر مع المتجر.', 'reservations', 2, true),
    ('ما هي وسائل الدفع المتاحة؟', 'نقبل حالياً الدفع النقدي عند الاستلام، والبطاقات الائتمانية، ومدى، بالإضافة إلى Apple Pay.', 'payments', 3, true),
    ('كيف أغير موقع التسليم؟', 'يمكنك تغيير الموقع من خلال الإعدادات أو عند تأكيد الطلب قبل إتمامه.', 'delivery', 4, true),
    ('كم يستغرق وقت التوصيل؟', 'يختلف وقت التوصيل حسب بعد المسافة وازدحام المتجر، لكن متوسط الوقت هو 30-45 دقيقة.', 'delivery', 5, true),
    ('هل هناك رسوم توصيل؟', 'تختلف رسوم التوصيل حسب المسافة والسياسة المتبعة لكل متجر. بعض المتاجر تقدم توصيل مجاني للطلبات فوق مبلغ معين.', 'payments', 6, true);

-- إدخال الصفحات الثابتة (السياسات والشروط)
INSERT INTO static_pages (page_key, title_ar, content_ar, version, is_active) VALUES
    ('privacy_policy', 'سياسة الخصوصية', 'نحن في تطبيق 2030 نولي أهمية كبرى لخصوصية بياناتك. توضح هذه السياسة كيفية جمع واستخدام وحماية المعلومات الشخصية التي تقدمها لنا.

1. جمع المعلومات: نقوم بجمع المعلومات اللازمة لتقديم خدمات التوصيل والحجز مثل الاسم، رقم الهاتف، والعنوان.

2. استخدام البيانات: تُستخدم البيانات لتحسين تجربتك وتوفير الدعم الفني وإرسال التحديثات المهمة.

3. حماية المعلومات: نطبق معايير أمان عالية لضمان عدم وصول أطراف غير مصرح لها لبياناتك.

4. مشاركة البيانات: لا نشارك بياناتك مع أطراف ثالثة إلا عند الضرورة لتقديم الخدمة أو بموافقتك الصريحة.

5. حقوقك: لديك الحق في الوصول لبياناتك، تصحيحها، أو حذفها في أي وقت من خلال الإعدادات.', 1, true),

    ('terms_conditions', 'الشروط والأحكام', 'اتفاقية الاستخدام

باستخدامك لتطبيق 2030، فإنك توافق على الالتزام بالشروط التالية:

1. شروط الحساب: يجب تقديم معلومات دقيقة وكاملة عند التسجيل في التطبيق.

2. السلوك المقبول: يمنع استخدام التطبيق في أي أغراض غير قانونية أو مخالفة للأنظمة.

3. المسؤولية: التطبيق غير مسؤول عن سوء استخدام الخدمة من قبل الأطراف الخارجية أو المتاجر.

4. التعديلات: نحتفظ بالحق في تعديل هذه الشروط في أي وقت مع إخطار المستخدمين بالتغييرات.

5. الإنهاء: قد نقوم بتعليق أو إنهاء حسابك في حالة انتهاك هذه الشروط.

6. القانون الواجب: تخضع هذه الاتفاقية لأنظمة المملكة العربية السعودية.', 1, true),

    ('about_us', 'من نحن', 'تطبيق 2030 هو منصتك الأولى لاكتشاف أفضل المتاجر والمطاعم في مدينتك. نوفر لك تجربة تسوق سهلة وسريعة مع خيارات توصيل متعددة ودفع آمن.

رؤيتنا: أن نكون التطبيق المفضل لكل عميل في المنطقة.

رسالتنا: تسهيل الوصول لأفضل المتاجر والخدمات المحلية.', 1, true);

-- =====================================================
-- 🎯 VIEWS للاستعلامات الشائعة
-- =====================================================

-- عرض المنتجات المميزة
CREATE OR REPLACE VIEW featured_products AS
SELECT 
    p.*,
    m.store_name,
    m.logo_url as merchant_logo,
    m.average_rating as merchant_rating
FROM products p
JOIN merchants m ON p.merchant_id = m.id
WHERE p.is_featured = TRUE AND p.is_available = TRUE AND m.is_active = TRUE
ORDER BY p.created_at DESC;

-- عرض الأكثر مبيعاً
CREATE OR REPLACE VIEW top_selling_products AS
SELECT 
    p.*,
    m.store_name,
    m.logo_url as merchant_logo
FROM products p
JOIN merchants m ON p.merchant_id = m.id
WHERE p.is_available = TRUE AND m.is_active = TRUE
ORDER BY p.sales_count DESC
LIMIT 20;

-- عرض الرييلز الشائعة
CREATE OR REPLACE VIEW trending_reels AS
SELECT 
    r.*,
    m.logo_url as merchant_logo_verified
FROM reels r
JOIN merchants m ON r.merchant_id = m.id
WHERE r.is_active = TRUE AND m.is_active = TRUE
ORDER BY r.likes_count DESC, r.views_count DESC, r.created_at DESC
LIMIT 50;

-- =====================================================
-- ✅ END OF SCHEMA
-- =====================================================
