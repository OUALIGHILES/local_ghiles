# 🔧 Merchant Pages - Real Data Integration Summary

## ✅ Completed Updates

### 1. **SupabaseService Enhanced** (`lib/core/services/supabase_service.dart`)
Added the following merchant-specific methods:
- `getMerchantByUserId()` - Get merchant profile
- `updateMerchant()` - Update merchant data
- `getMerchantStats()` - Get comprehensive stats
- `addProduct()`, `updateProduct()`, `deleteProduct()` - Product CRUD
- `addReel()`, `updateReel()`, `deleteReel()` - Reel CRUD
- `getMerchantOrders()` - Get merchant orders
- `updateOrderStatus()` - Update order status
- `getMerchantReservations()` - Get reservations
- `updateReservationStatus()` - Update reservation status
- `replyToReview()` - Reply to customer reviews
- `getMerchantNotifications()` - Get merchant notifications

### 2. **Merchant Providers Created** (`lib/features/merchant/dashboard/presentation/providers/merchant_provider.dart`)
New providers for real-time data:
- `currentMerchantProvider` - Current merchant data
- `merchantStatsProvider` - Comprehensive statistics
- `merchantProductsProvider` - All merchant products
- `merchantReelsProvider` - All merchant reels
- `merchantOrdersProvider` - All merchant orders
- `merchantReservationsProvider` - All reservations
- `merchantReviewsProvider` - All reviews
- `merchantNotificationsProvider` - Notifications
- `storeSettingsProvider` - Store settings
- Form providers for product, reel, and settings

---

## 📋 Pages That Need Updates

### **Priority 1 - Core Business Pages** (Must Fix First)

#### 1. `products_page.dart` ❌
**Current Issue:** Uses hardcoded `_productsList`
**Solution:** Use `merchantProductsProvider`

```dart
// Replace this:
final List<ProductItem> _productsList = [...];

// With this:
final productsAsync = ref.watch(merchantProductsProvider);
```

#### 2. `merchant_orders_list_page.dart` ❌
**Current Issue:** Uses hardcoded `orders` list
**Solution:** Use `merchantOrdersProvider`

```dart
// Replace this:
List<Map<String, dynamic>> orders = [...];

// With this:
final ordersAsync = ref.watch(merchantOrdersProvider);
```

#### 3. `merchant_reservations_page.dart` ❌
**Current Issue:** Uses hardcoded `_allReservations`
**Solution:** Use `merchantReservationsProvider`

```dart
// Replace this:
final List<Map<String, dynamic>> _allReservations = [...];

// With this:
final reservationsAsync = ref.watch(merchantReservationsProvider);
```

#### 4. `reviews_page.dart` ❌
**Current Issue:** Uses hardcoded `actualReviews`
**Solution:** Use `merchantReviewsProvider`

```dart
// Replace this:
final List<ReviewData> actualReviews = [...];

// With this:
final reviewsAsync = ref.watch(merchantReviewsProvider);
```

---

### **Priority 2 - Content Management**

#### 5. `manage_reels_page.dart` ❌
**Current Issue:** Uses hardcoded `_myReels`
**Solution:** Use `merchantReelsProvider`

```dart
// Replace this:
List<ReelModel> _myReels = [...];

// With this:
final reelsAsync = ref.watch(merchantReelsProvider);
```

#### 6. `store_settings_page.dart` ❌
**Current Issue:** Static form data
**Solution:** Use `storeSettingsProvider` and `updateMerchant()`

```dart
// Load settings:
final settingsAsync = ref.watch(storeSettingsProvider);

// Update settings:
await SupabaseService.instance.updateMerchant(merchantId, updates);
```

---

### **Priority 3 - Analytics & Reports**

#### 7. `reports_page.dart` ❌
**Current Issue:** Uses fake `StateProvider` values
**Solution:** Use `merchantStatsProvider`

```dart
// Replace these:
final visits = ref.watch(totalVisitsProvider);
final ordersTotal = ref.watch(totalOrdersProvider);

// With this:
final stats = ref.watch(merchantStatsProvider);
final revenue = stats['totalRevenue'];
final orders = stats['activeOrders'] + stats['completedOrders'];
```

#### 8. `merchant_dashboard.dart` ⚠️
**Current Issue:** `merchantStatsProvider` reads from fake orders
**Solution:** Now fixed! Uses `getMerchantStats()` from Supabase

---

### **Priority 4 - Secondary Features**

#### 9. `offers_page.dart` ❌
**Current Issue:** Uses hardcoded `_offersList`
**Solution:** Create offers from products with `discount_price`

```dart
// Get products with discounts:
final productsAsync = ref.watch(merchantProductsProvider);
final offers = products.where((p) => p.discountPrice != null).toList();
```

#### 10. `notifications_page.dart` ❌
**Current Issue:** Static notifications
**Solution:** Use `merchantNotificationsProvider`

```dart
final notificationsAsync = ref.watch(merchantNotificationsProvider);
```

#### 11. `promotions_page.dart` ❌
**Current Issue:** Local state only
**Solution:** Integrate with notifications or create campaigns table

---

### **Priority 5 - Additional Pages**

#### 12-18. Other Pages ❌
- `booking_chat_page.dart` - Use `chat_messages` table
- `merchant_location_page.dart` - Update `merchants.address`
- `merchant_bank_account_page.dart` - Create `bank_accounts` table
- `merchant_subscriptions_page.dart` - Create `subscriptions` table
- `cost_calculator_page.dart` - Static (OK)
- `store_preview_page.dart` - Use `merchantProvider`
- `partners_page.dart` - Static (OK)

---

## 🚀 Implementation Steps

### For Each Page:

1. **Add Provider Import:**
```dart
import 'package:app2030/features/merchant/dashboard/presentation/providers/merchant_provider.dart';
```

2. **Convert to ConsumerStatefulWidget:**
```dart
class MyPage extends ConsumerStatefulWidget {
  const MyPage({super.key});
  
  @override
  ConsumerState<MyPage> createState() => _MyPageState();
}
```

3. **Watch Provider & Handle States:**
```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final dataAsync = ref.watch(someProvider);
  
  return dataAsync.when(
    data: (data) => _buildContent(data),
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (err, stack) => _buildError(err.toString()),
  );
}
```

4. **Call Service Methods for Actions:**
```dart
void _onSave() async {
  await SupabaseService.instance.updateProduct(productId, updates);
  ref.invalidate(merchantProductsProvider); // Refresh data
}
```

---

## 📝 Example: Complete Products Page Update

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app2030/core/models/product_model.dart';
import 'package:app2030/core/services/supabase_service.dart';
import 'package:app2030/features/merchant/dashboard/presentation/providers/merchant_provider.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  String _currentView = "المنتجات";

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final productsAsync = ref.watch(merchantProductsProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        // ... appbar code ...
        body: productsAsync.when(
          data: (products) => _currentView == "المنتجات"
              ? _buildProductsView(products, isDark)
              : _buildCategoriesView(products, isDark),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text("Error: $err")),
        ),
      ),
    );
  }

  Widget _buildProductsView(List<ProductModel> products, bool isDark) {
    return ListView.builder(
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(product, isDark);
      },
    );
  }

  void _toggleProductAvailability(String productId, bool isAvailable) async {
    await SupabaseService.instance.toggleProductAvailability(productId, isAvailable);
    ref.invalidate(merchantProductsProvider);
  }

  void _deleteProduct(String productId) async {
    await SupabaseService.instance.deleteProduct(productId);
    ref.invalidate(merchantProductsProvider);
  }
}
```

---

## ✅ Testing Checklist

- [ ] Products page loads real products from database
- [ ] Can add new product and see it in list
- [ ] Can edit product and see updates
- [ ] Can delete product
- [ ] Can toggle product availability
- [ ] Orders page shows real orders
- [ ] Can update order status
- [ ] Reservations page shows real reservations
- [ ] Reviews page shows real customer reviews
- [ ] Can reply to reviews
- [ ] Reels page shows real reels
- [ ] Dashboard shows real statistics
- [ ] Reports page shows real analytics

---

## 🔑 Key Points

1. **Always use `ref.invalidate()`** after mutations to refresh data
2. **Handle loading states** with `.when()` for better UX
3. **Use `currentMerchantIdProvider`** to get merchant ID
4. **All service methods return `Future<>`** - use `async/await`
5. **Error handling** is built into service methods (returns empty lists on error)

---

## 📞 Need Help?

For each page update, follow the pattern:
1. Import providers
2. Convert to ConsumerStatefulWidget
3. Watch provider with `ref.watch()`
4. Handle data with `.when()`
5. Call service methods for actions
6. Invalidate provider to refresh

This ensures all merchant pages fetch REAL data from Supabase! 🎉
