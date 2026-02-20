# 🔗 Supabase Integration Guide - LOCAL App

## 📋 Overview

This guide explains how to connect your Flutter app to Supabase backend for real data instead of mock data.

---

## 🚀 Setup Steps

### 1. Create Supabase Account & Project

1. Go to [supabase.com](https://supabase.com)
2. Sign up for a free account
3. Create a new project
4. Save your **Project URL** and **API Key** (anon/public key)

---

### 2. Run the SQL Schema

1. Open your Supabase project dashboard
2. Go to **SQL Editor** (in the left sidebar)
3. Click **"New Query"**
4. Copy and paste the entire content from `supabase_schema.sql` file
5. Click **"Run"** to execute all the SQL commands

This will create:
- ✅ All necessary tables (merchants, products, reels, reviews, etc.)
- ✅ Indexes for performance
- ✅ Row Level Security (RLS) policies
- ✅ Triggers for automatic updates
- ✅ Sample categories data

---

### 3. Update Supabase Credentials

Open `lib/core/services/supabase_service.dart` and replace:

```dart
static const String _supabaseUrl = 'YOUR_SUPABASE_URL';
static const String _supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';
```

With your actual credentials:
- **URL**: `https://xxxxx.supabase.co` (from project settings)
- **API Key**: The `anon` `public` key (from API settings)

---

### 4. Install Dependencies

Run in your terminal:

```bash
flutter pub get
```

This will install the `supabase_flutter` package.

---

### 5. Add Sample Data (Optional)

To test the app with real data, you can insert sample records:

```sql
-- Insert a sample merchant
INSERT INTO merchants (id, store_name, description, logo_url, cover_image_url, category, is_verified, is_active)
VALUES 
  (gen_random_uuid(), 'وهمي برجر', 'أفضل برجر في المدينة', 
   'https://cdn-icons-png.flaticon.com/512/3075/3075977.png',
   'https://images.unsplash.com/photo-1594212699903-ec8a3eca50f5?q=80&w=1000',
   'برجر', true, true);

-- Insert sample products
INSERT INTO products (merchant_id, name, description, price, images_url, category, is_available, is_featured)
SELECT 
  id, 'برجر دبل تشيز', 'برجر مشوي مع جبنة شيدر', 45.0,
  ARRAY['https://images.unsplash.com/photo-1568901346375-23c9450c58cd?q=80&w=500'],
  'برجر', true, true
FROM merchants WHERE store_name = 'وهمي برجر';

-- Insert sample reels
INSERT INTO reels (merchant_id, merchant_name, merchant_profile_image, video_url, title, description, is_active)
SELECT 
  id, store_name, logo_url,
  'https://assets.mixkit.co/videos/preview/mixkit-serving-a-delicious-hamburger-with-fries-34313-large.mp4',
  'أفضل برجر', 'جربوا البرجر الجديد 🍔', true
FROM merchants WHERE store_name = 'وهمي برجر';
```

---

## 📱 App Architecture

### File Structure

```
lib/
├── core/
│   ├── models/           # Data models (Merchant, Product, Reel, Review)
│   ├── services/
│   │   └── supabase_service.dart    # Supabase API calls
│   └── config/
├── features/
│   └── customer/
│       └── home/
│           └── presentation/
│               ├── pages/            # UI screens
│               └── providers/        # Riverpod state management
└── main.dart                          # App entry point (initializes Supabase)
```

---

## 🔄 Data Flow

```
User Action → Page (Widget) → Provider (Riverpod) → SupabaseService → Supabase Database
                                                              ↓
User Update ← Page Refresh ← Provider Update ← Response ←
```

---

## 📊 Database Tables

### Key Tables:

| Table | Purpose |
|-------|---------|
| `merchants` | Store information (name, logo, description, etc.) |
| `products` | Products for each merchant |
| `reels` | Short videos (like TikTok/Reels) |
| `reviews` | Customer reviews and ratings |
| `categories` | Product/merchant categories |
| `favorites` | User's favorite products |
| `reel_likes` | Likes on reels |

---

## 🎯 Updated Pages

The following pages now use **real data** from Supabase:

### 1. **Home Screen** (`home_screen.dart`)
- ✅ Categories from database
- ✅ Featured products
- ✅ Top selling products
- ✅ Nearby merchants

### 2. **Reels Page** (`reels_page.dart`)
- ✅ Real video reels from merchants
- ✅ Like/follow functionality
- ✅ Tab switching (Following / For You)

### 3. **Search Results** (`search_results_page.dart`)
- ✅ Real-time product search
- ✅ Filter by name/description

### 4. **Store Details** (`store_details_page.dart`)
- ✅ Merchant information
- ✅ All products from that merchant
- ✅ Follow/unfollow feature

### 5. **Product Details** (`product_details_page.dart`)
- ✅ Product information
- ✅ Real customer reviews
- ✅ Add to cart functionality

---

## 🔧 Providers (State Management)

### Available Providers:

```dart
// Merchants
merchantsProvider               // All merchants
merchantsByCategoryProvider     // Filter by category
merchantByIdProvider           // Single merchant

// Products
productsByMerchantProvider     // Products from specific merchant
productsByCategoryProvider     // Products by category
productByIdProvider            // Single product
featuredProductsProvider       // Featured products
topSellingProductsProvider     // Best sellers
searchProductsProvider         // Search products

// Reels
reelsProvider                  // All reels (For You)
followingReelsProvider         // Following tab
reelsByMerchantProvider        // Reels from specific merchant

// Reviews
reviewsByProductProvider       // Product reviews
reviewsByMerchantProvider      // Merchant reviews
productAverageRatingProvider   // Average rating

// Categories
categoriesProvider             // All categories

// Home Data (Combined)
homeScreenDataProviders        // All home screen data
```

---

## 🎨 UI States

Each page handles 3 states:

1. **Loading** ⏳ - Shows CircularProgressIndicator
2. **Success** ✅ - Displays real data
3. **Error** ❌ - Shows error message with retry button

---

## 🐛 Troubleshooting

### Common Issues:

#### 1. "Supabase not initialized"
- Make sure you called `SupabaseService.instance.initialize()` in `main()`
- Check your internet connection

#### 2. "Invalid API key"
- Verify you're using the `anon` key (not `service_role`)
- Check for extra spaces in the key

#### 3. "Table does not exist"
- Run the SQL schema in Supabase SQL Editor
- Make sure all tables were created successfully

#### 4. "No data showing"
- Check if tables have data (insert sample data)
- Verify RLS policies allow public read access
- Check console logs for errors

#### 5. "Permission denied"
- Review Row Level Security (RLS) policies
- Make sure `is_active = true` for public content

---

## 📝 Testing

### Test the connection:

1. Run the app: `flutter run`
2. Check console logs for:
   - `✅ Supabase initialized successfully`
3. Navigate to home screen
4. You should see data loading from Supabase

### Check logs:
```
✅ Supabase initialized successfully
📊 Fetching merchants...
📊 Fetching products...
```

---

## 🔐 Security Notes

- ✅ Row Level Security (RLS) is enabled
- ✅ Public can only view active merchants/products
- ✅ Only authenticated users can create content
- ✅ Users can only modify their own data

---

## 📚 Additional Resources

- [Supabase Documentation](https://supabase.com/docs)
- [Flutter Supabase Package](https://pub.dev/packages/supabase_flutter)
- [Riverpod Documentation](https://riverpod.dev/)

---

## 🎉 Next Steps

1. ✅ **Done**: Home screen with real data
2. ✅ **Done**: Reels page with videos
3. ✅ **Done**: Search functionality
4. ✅ **Done**: Store details with products
5. ✅ **Done**: Product reviews

### Future Enhancements:
- [ ] User authentication (login/signup)
- [ ] Shopping cart & checkout
- [ ] Order tracking
- [ ] Push notifications
- [ ] Image upload for merchants
- [ ] Payment integration

---

## 📞 Support

If you encounter any issues:
1. Check the troubleshooting section above
2. Review Supabase dashboard logs
3. Check Flutter console for error messages
4. Verify database schema matches `supabase_schema.sql`

---

**Good luck with your app! 🚀**
