import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app2030/core/models/merchant_model.dart';
import 'package:app2030/core/models/product_model.dart';
import 'package:app2030/core/models/reel_model.dart';
import 'package:app2030/core/models/review_model.dart';
import 'package:app2030/core/services/supabase_service.dart';

// =====================================================
// Merchant Auth Provider (مزود بيانات التاجر الأساسي)
// =====================================================

/// الحصول على التاجر الحالي من خلال user_id
/// ملاحظة: يجب استبدال 'current-user-id' بـ auth.uid() عند تطبيق المصادقة
final currentMerchantProvider = FutureProvider<MerchantModel?>((ref) async {
  // TODO: استبدل هذا بـ auth.uid() من Firebase/Supabase Auth
  const currentUserId = '00000000-0000-0000-0000-000000000001';
  return SupabaseService.instance.getMerchantByUserId(currentUserId);
});

/// الحصول على merchant_id للتاجر الحالي
final currentMerchantIdProvider = FutureProvider<String>((ref) async {
  final merchant = await ref.watch(currentMerchantProvider.future);
  return merchant?.id ?? '';
});

// =====================================================
// Merchant Stats Providers (مزودي إحصائيات التاجر)
// =====================================================

/// إحصائيات التاجر الشاملة
final merchantStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final merchantId = await ref.watch(currentMerchantIdProvider.future);
  if (merchantId.isEmpty) {
    return {
      'totalRevenue': 0.0,
      'activeOrders': 0,
      'completedOrders': 0,
      'totalProducts': 0,
      'totalReels': 0,
      'averageRating': 0.0,
      'totalReviews': 0,
      'activeReservations': 0,
    };
  }
  return SupabaseService.instance.getMerchantStats(merchantId);
});

/// إجمالي الأرباح
final merchantRevenueProvider = FutureProvider<double>((ref) async {
  final stats = await ref.watch(merchantStatsProvider.future);
  return stats['totalRevenue'] ?? 0.0;
});

/// الطلبات النشطة
final merchantActiveOrdersCountProvider = FutureProvider<int>((ref) async {
  final stats = await ref.watch(merchantStatsProvider.future);
  return stats['activeOrders'] ?? 0;
});

/// الطلبات المكتملة
final merchantCompletedOrdersProvider = FutureProvider<int>((ref) async {
  final stats = await ref.watch(merchantStatsProvider.future);
  return stats['completedOrders'] ?? 0;
});

/// متوسط التقييم
final merchantAverageRatingProvider = FutureProvider<double>((ref) async {
  final stats = await ref.watch(merchantStatsProvider.future);
  return stats['averageRating'] ?? 0.0;
});

/// إجمالي التقييمات
final merchantTotalReviewsProvider = FutureProvider<int>((ref) async {
  final stats = await ref.watch(merchantStatsProvider.future);
  return stats['totalReviews'] ?? 0;
});

// =====================================================
// Products Providers (مزودي المنتجات للتاجر)
// =====================================================

/// جميع منتجات التاجر
final merchantProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final merchantId = await ref.watch(currentMerchantIdProvider.future);
  if (merchantId.isEmpty) return [];
  return SupabaseService.instance.getProductsByMerchantId(merchantId);
});

/// منتجات التاجر حسب الفئة
final merchantProductsByCategoryProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, category) async {
  final merchantId = await ref.watch(currentMerchantIdProvider.future);
  if (merchantId.isEmpty) return [];
  
  final allProducts = await SupabaseService.instance.getProductsByMerchantId(merchantId);
  if (category == 'all') return allProducts;
  return allProducts.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
});

/// منتج معين بالتاجر
final merchantProductByIdProvider =
    FutureProvider.family<ProductModel?, String>((ref, productId) async {
  return SupabaseService.instance.getProductById(productId);
});

/// مزود حالة نموذج المنتج (للإضافة/التعديل)
final merchantProductFormProvider = StateNotifierProvider<ProductFormNotifier, Map<String, dynamic>>((ref) {
  return ProductFormNotifier();
});

class ProductFormNotifier extends StateNotifier<Map<String, dynamic>> {
  ProductFormNotifier() : super({
    'name': '',
    'description': '',
    'price': 0.0,
    'category': '',
    'stock': 0,
    'images_url': <String>[],
    'is_available': true,
  });

  void updateField(String key, dynamic value) {
    state = {...state, key: value};
  }

  void reset() {
    state = {
      'name': '',
      'description': '',
      'price': 0.0,
      'category': '',
      'stock': 0,
      'images_url': <String>[],
      'is_available': true,
    };
  }
}

// =====================================================
// Reels Providers (مزودي الرييلز للتاجر)
// =====================================================

/// جميع رييلز التاجر
final merchantReelsProvider = FutureProvider<List<ReelModel>>((ref) async {
  final merchantId = await ref.watch(currentMerchantIdProvider.future);
  if (merchantId.isEmpty) return [];
  return SupabaseService.instance.getReels(merchantId: merchantId, limit: 50);
});

/// ريل معين بالتاجر
final merchantReelByIdProvider =
    FutureProvider.family<ReelModel?, String>((ref, reelId) async {
  final merchantId = await ref.watch(currentMerchantIdProvider.future);
  if (merchantId.isEmpty) return null;
  
  final reels = await SupabaseService.instance.getReels(merchantId: merchantId, limit: 50);
  if (reels.isEmpty) return null;
  return reels.firstWhere((r) => r.id == reelId, orElse: () => ReelModel(
    id: '',
    merchantId: '',
    merchantName: '',
    merchantProfileImage: '',
    videoUrl: '',
    thumbnailUrl: '',
  ));
});

/// مزود حالة نموذج الرييل (للإضافة/التعديل)
final merchantReelFormProvider = StateNotifierProvider<ReelFormNotifier, Map<String, dynamic>>((ref) {
  return ReelFormNotifier();
});

class ReelFormNotifier extends StateNotifier<Map<String, dynamic>> {
  ReelFormNotifier() : super({
    'title': '',
    'description': '',
    'videoUrl': '',
    'thumbnailUrl': '',
  });

  void updateField(String key, dynamic value) {
    state = {...state, key: value};
  }

  void reset() {
    state = {
      'title': '',
      'description': '',
      'videoUrl': '',
      'thumbnailUrl': '',
    };
  }
}

// =====================================================
// Orders Providers (مزودي الطلبات للتاجر)
// =====================================================

/// جميع طلبات التاجر
final merchantOrdersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final merchantId = await ref.watch(currentMerchantIdProvider.future);
  if (merchantId.isEmpty) return [];
  return SupabaseService.instance.getMerchantOrders(merchantId);
});

/// الطلبات النشطة للتاجر (غير المكتملة)
final merchantActiveOrdersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final allOrders = await ref.watch(merchantOrdersProvider.future);
  return allOrders.where((o) => 
    o['status'] != 'delivered' && 
    o['status'] != 'completed' && 
    o['status'] != 'cancelled'
  ).toList();
});

/// طلب معين بالتاجر
final merchantOrderByIdProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, orderId) async {
  final orders = await ref.watch(merchantOrdersProvider.future);
  return orders.firstWhere((o) => o['id'] == orderId, orElse: () => {});
});

// =====================================================
// Reservations Providers (مزودي الحجوزات للتاجر)
// =====================================================

/// جميع حجوزات التاجر
final merchantReservationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final merchantId = await ref.watch(currentMerchantIdProvider.future);
  if (merchantId.isEmpty) return [];
  return SupabaseService.instance.getMerchantReservations(merchantId);
});

/// الحجوزات النشطة للتاجر
final merchantActiveReservationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final allReservations = await ref.watch(merchantReservationsProvider.future);
  return allReservations.where((r) => 
    r['status'] == 'pending' || r['status'] == 'confirmed'
  ).toList();
});

/// حجز معين بالتاجر
final merchantReservationByIdProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, reservationId) async {
  final reservations = await ref.watch(merchantReservationsProvider.future);
  return reservations.firstWhere((r) => r['id'] == reservationId, orElse: () => {});
});

// =====================================================
// Reviews Providers (مزودي التقييمات للتاجر)
// =====================================================

/// جميع تقييمات التاجر
final merchantReviewsProvider = FutureProvider<List<ReviewModel>>((ref) async {
  final merchantId = await ref.watch(currentMerchantIdProvider.future);
  if (merchantId.isEmpty) return [];
  return SupabaseService.instance.getReviewsByMerchantId(merchantId, limit: 100);
});

/// تقييمات منتج معين من التاجر
final merchantProductReviewsProvider =
    FutureProvider.family<List<ReviewModel>, String>((ref, productId) async {
  return SupabaseService.instance.getReviewsByProductId(productId, limit: 50);
});

// =====================================================
// Notifications Providers (مزودي الإشعارات للتاجر)
// =====================================================

/// إشعارات التاجر
final merchantNotificationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final merchantId = await ref.watch(currentMerchantIdProvider.future);
  if (merchantId.isEmpty) return [];
  return SupabaseService.instance.getMerchantNotifications(merchantId);
});

/// عدد الإشعارات غير المقروءة
final merchantUnreadNotificationsCountProvider = FutureProvider<int>((ref) async {
  final notifications = await ref.watch(merchantNotificationsProvider.future);
  return notifications.where((n) => !(n['isRead'] ?? false)).length;
});

// =====================================================
// Store Settings Providers (مزودي إعدادات المتجر)
// =====================================================

/// بيانات إعدادات المتجر
final storeSettingsProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final merchant = await ref.watch(currentMerchantProvider.future);
  if (merchant == null) return null;
  
  return {
    'store_name': merchant.storeName,
    'description': merchant.description,
    'category': merchant.category,
    'address': merchant.address,
    'whatsapp': merchant.whatsapp,
    'instagram': merchant.instagram,
    'logo_url': merchant.logoUrl,
    'cover_image_url': merchant.coverImageUrl,
  };
});

/// مزود حالة نموذج إعدادات المتجر
final storeSettingsFormProvider = StateNotifierProvider<StoreSettingsFormNotifier, Map<String, dynamic>>((ref) {
  return StoreSettingsFormNotifier();
});

class StoreSettingsFormNotifier extends StateNotifier<Map<String, dynamic>> {
  StoreSettingsFormNotifier() : super({
    'store_name': '',
    'description': '',
    'category': '',
    'address': '',
    'whatsapp': '',
    'instagram': '',
    'logo_url': '',
    'cover_image_url': '',
  });

  void updateField(String key, dynamic value) {
    state = {...state, key: value};
  }

  void setAll(Map<String, dynamic> data) {
    state = {...data};
  }

  void reset() {
    state = {
      'store_name': '',
      'description': '',
      'category': '',
      'address': '',
      'whatsapp': '',
      'instagram': '',
      'logo_url': '',
      'cover_image_url': '',
    };
  }
}

// =====================================================
// Categories Provider (مزود التصنيفات)
// =====================================================

/// التصنيفات المتاحة للمنتجات
final merchantCategoriesProvider = FutureProvider<List<String>>((ref) async {
  final categories = await SupabaseService.instance.getCategories();
  return categories.map((c) => (c['name_ar'] ?? c['name'] ?? '') as String).toList();
});
