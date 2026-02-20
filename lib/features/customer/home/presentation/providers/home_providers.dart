import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app2030/core/models/merchant_model.dart';
import 'package:app2030/core/models/product_model.dart';
import 'package:app2030/core/models/reel_model.dart';
import 'package:app2030/core/models/review_model.dart';
import 'package:app2030/core/services/supabase_service.dart';

// =====================================================
// 🏪 Merchants Providers (مزودي المتاجر)
// =====================================================

/// الحصول على جميع المتاجر النشطة
final merchantsProvider = FutureProvider<List<MerchantModel>>((ref) async {
  return SupabaseService.instance.getMerchants(limit: 50);
});

/// الحصول على المتاجر حسب الفئة
final merchantsByCategoryProvider =
    FutureProvider.family<List<MerchantModel>, String>((ref, category) async {
  return SupabaseService.instance.getMerchants(category: category, limit: 30);
});

/// الحصول على متجر معين
final merchantByIdProvider =
    FutureProvider.family<MerchantModel?, String>((ref, id) async {
  return SupabaseService.instance.getMerchantById(id);
});

/// البحث عن المتاجر
final searchMerchantsProvider =
    FutureProvider.family<List<MerchantModel>, String>((ref, query) async {
  return SupabaseService.instance.searchMerchants(query);
});

// =====================================================
// 🛍️ Products Providers (مزودي المنتجات)
// =====================================================

/// الحصول على منتجات متجر معين
final productsByMerchantProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, merchantId) async {
  return SupabaseService.instance.getProductsByMerchantId(merchantId);
});

/// الحصول على منتجات حسب الفئة
final productsByCategoryProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, category) async {
  return SupabaseService.instance.getProductsByCategory(category);
});

/// الحصول على منتج معين
final productByIdProvider =
    FutureProvider.family<ProductModel?, String>((ref, id) async {
  return SupabaseService.instance.getProductById(id);
});

/// الحصول على المنتجات المميزة
final featuredProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  return SupabaseService.instance.getFeaturedProducts(limit: 10);
});

/// الحصول على الأكثر مبيعاً
final topSellingProductsProvider =
    FutureProvider<List<ProductModel>>((ref) async {
  return SupabaseService.instance.getTopSellingProducts(limit: 10);
});

/// البحث عن المنتجات
final searchProductsProvider =
    FutureProvider.family<List<ProductModel>, String>((ref, query) async {
  return SupabaseService.instance.searchProducts(query);
});

// =====================================================
// 🎬 Reels Providers (مزودي الرييلز)
// =====================================================

/// الحصول على جميع الرييلز (For You)
final reelsProvider = FutureProvider<List<ReelModel>>((ref) async {
  return SupabaseService.instance.getReels(forYou: true, limit: 30);
});

/// الحصول على رييلز المتاجر المتابعة
final followingReelsProvider = FutureProvider<List<ReelModel>>((ref) async {
  // ملاحظة: يحتاج لتطبيق نظام المتابعة أولاً
  return SupabaseService.instance.getReels(forYou: false, limit: 30);
});

/// الحصول على رييلز متجر معين
final reelsByMerchantProvider =
    FutureProvider.family<List<ReelModel>, String>((ref, merchantId) async {
  return SupabaseService.instance.getReels(
    merchantId: merchantId,
    limit: 20,
  );
});

// =====================================================
// ⭐ Reviews Providers (مزودي التقييمات)
// =====================================================

/// الحصول على تقييمات منتج معين
final reviewsByProductProvider =
    FutureProvider.family<List<ReviewModel>, String>((ref, productId) async {
  return SupabaseService.instance.getReviewsByProductId(productId);
});

/// الحصول على تقييمات متجر معين
final reviewsByMerchantProvider =
    FutureProvider.family<List<ReviewModel>, String>((ref, merchantId) async {
  return SupabaseService.instance.getReviewsByMerchantId(merchantId);
});

/// متوسط تقييمات منتج
final productAverageRatingProvider =
    FutureProvider.family<double, String>((ref, productId) async {
  return SupabaseService.instance.getProductAverageRating(productId);
});

// =====================================================
// 📊 Categories Providers (مزودي التصنيفات)
// =====================================================

/// الحصول على جميع التصنيفات
final categoriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return SupabaseService.instance.getCategories();
});

// =====================================================
// ❤️ Favorites Provider State (حالة المفضلة)
// =====================================================

/// مزود حالة المفضلة
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Map<String, bool>>((ref) {
  return FavoritesNotifier();
});

class FavoritesNotifier extends StateNotifier<Map<String, bool>> {
  FavoritesNotifier() : super({});

  void toggleFavorite(String productId) {
    final currentState = {...state};
    currentState[productId] = !(currentState[productId] ?? false);
    state = currentState;
  }

  bool isFavorite(String productId) {
    return state[productId] ?? false;
  }
}

// =====================================================
// 🎬 Reel Likes Provider State (حالة إعجابات الرييلز)
// =====================================================

/// مزود حالة إعجابات الرييلز
final reelLikesProvider = StateNotifierProvider<ReelLikesNotifier, Map<String, bool>>((ref) {
  return ReelLikesNotifier();
});

class ReelLikesNotifier extends StateNotifier<Map<String, bool>> {
  ReelLikesNotifier() : super({});

  void toggleLike(String reelId) {
    final currentState = {...state};
    currentState[reelId] = !(currentState[reelId] ?? false);
    state = currentState;
  }

  bool isLiked(String reelId) {
    return state[reelId] ?? false;
  }
}

// =====================================================
// 🏠 Home Screen Data Providers (مزودي بيانات الرئيسية)
// =====================================================

/// بيانات الشاشة الرئيسية المجمعة
final homeScreenDataProviders = FutureProvider<HomeScreenData>((ref) async {
  final categories = await ref.watch(categoriesProvider.future);
  final featuredProducts = await ref.watch(featuredProductsProvider.future);
  final topSelling = await ref.watch(topSellingProductsProvider.future);
  final merchants = await ref.watch(merchantsProvider.future);

  return HomeScreenData(
    categories: categories,
    featuredProducts: featuredProducts,
    topSellingProducts: topSelling,
    nearbyMerchants: merchants.take(5).toList(),
  );
});

class HomeScreenData {
  final List<Map<String, dynamic>> categories;
  final List<ProductModel> featuredProducts;
  final List<ProductModel> topSellingProducts;
  final List<MerchantModel> nearbyMerchants;

  HomeScreenData({
    required this.categories,
    required this.featuredProducts,
    required this.topSellingProducts,
    required this.nearbyMerchants,
  });
}

// =====================================================
// 👤 User Profile Providers (مزودي الملف الشخصي)
// =====================================================

/// الحصول على ملف المستخدم الشخصي
final userProfileProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, userId) async {
  return SupabaseService.instance.getUserProfile(userId);
});

/// مزود حالة بيانات المستخدم للتعديل
final userFormDataProvider = StateNotifierProvider<UserFormNotifier, Map<String, dynamic>>((ref) {
  return UserFormNotifier();
});

class UserFormNotifier extends StateNotifier<Map<String, dynamic>> {
  UserFormNotifier() : super({
    'username': '',
    'phone': '',
    'full_name': '',
    'profile_image_url': '',
  });

  void updateField(String key, dynamic value) {
    state = {...state, key: value};
  }

  void setAll(Map<String, dynamic> data) {
    state = {...data};
  }
}

// =====================================================
// 📦 Orders Providers (مزودي الطلبات)
// =====================================================

/// الحصول على طلبات المستخدم
final userOrdersProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, userId) async {
  return SupabaseService.instance.getUserOrders(userId);
});

/// مزود حالة إنشاء طلب
final orderFormProvider = StateNotifierProvider<OrderFormNotifier, Map<String, dynamic>>((ref) {
  return OrderFormNotifier();
});

class OrderFormNotifier extends StateNotifier<Map<String, dynamic>> {
  OrderFormNotifier() : super({
    'merchantId': '',
    'totalAmount': 0.0,
    'subtotal': 0.0,
    'orderType': 'instant',
    'deliveryAddress': '',
    'customerNotes': '',
  });

  void updateField(String key, dynamic value) {
    state = {...state, key: value};
  }
}

// =====================================================
// ❓ FAQ Provider (مزود الأسئلة الشائعة)
// =====================================================

/// الحصول على الأسئلة الشائعة
final faqsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return SupabaseService.instance.getFAQs();
});

// =====================================================
// 📄 Static Pages Providers (مزودي الصفحات الثابتة)
// =====================================================

/// الحصول على سياسة الخصوصية
final privacyPolicyProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  return SupabaseService.instance.getStaticPage('privacy_policy');
});

/// الحصول على الشروط والأحكام
final termsConditionsProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  return SupabaseService.instance.getStaticPage('terms_conditions');
});

/// الحصول على صفحة من نحن
final aboutUsProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  return SupabaseService.instance.getStaticPage('about_us');
});

// =====================================================
// 🎫 Support Ticket Provider (مزود تذكرة الدعم)
// =====================================================

/// مزود إنشاء تذكرة دعم
final supportTicketFormProvider = StateNotifierProvider<SupportTicketFormNotifier, Map<String, dynamic>>((ref) {
  return SupportTicketFormNotifier();
});

class SupportTicketFormNotifier extends StateNotifier<Map<String, dynamic>> {
  SupportTicketFormNotifier() : super({
    'subject': '',
    'message': '',
    'category': 'general',
  });

  void updateField(String key, dynamic value) {
    state = {...state, key: value};
  }
}

// =====================================================
// ⭐ Product Review Form Provider (مزود نموذج التقييم)
// =====================================================

/// مزود نموذج إضافة تقييم
final productReviewFormProvider = StateNotifierProvider<ProductReviewFormNotifier, Map<String, dynamic>>((ref) {
  return ProductReviewFormNotifier();
});

class ProductReviewFormNotifier extends StateNotifier<Map<String, dynamic>> {
  ProductReviewFormNotifier() : super({
    'rating': 0.0,
    'comment': '',
    'productId': '',
    'merchantId': '',
  });

  void updateField(String key, dynamic value) {
    state = {...state, key: value};
  }

  void reset() {
    state = {
      'rating': 0.0,
      'comment': '',
      'productId': '',
      'merchantId': '',
    };
  }
}

// =====================================================
// 💬 Chat Messages Providers (مزودي رسائل المحادثة)
// =====================================================

/// الحصول على رسائل محادثة لطلب معين
final orderChatMessagesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, orderId) async {
  return SupabaseService.instance.getOrderChatMessages(orderId);
});

/// الحصول على رسائل محادثة لحجز معين
final reservationChatMessagesProvider =
    FutureProvider.family<List<Map<String, dynamic>>, String>((ref, reservationId) async {
  return SupabaseService.instance.getReservationChatMessages(reservationId);
});

/// مزود إرسال رسالة
final chatMessageFormProvider = StateNotifierProvider<ChatMessageFormNotifier, Map<String, dynamic>>((ref) {
  return ChatMessageFormNotifier();
});

class ChatMessageFormNotifier extends StateNotifier<Map<String, dynamic>> {
  ChatMessageFormNotifier() : super({
    'messageText': '',
    'messageType': 'text',
  });

  void updateField(String key, dynamic value) {
    state = {...state, key: value};
  }

  void reset() {
    state = {
      'messageText': '',
      'messageType': 'text',
    };
  }
}

/// مزود حالة المحادثة (لإدارة الإرسال والتحديث)
final chatStateProvider = StateNotifierProvider<ChatStateNotifier, ChatState>((ref) {
  return ChatStateNotifier();
});

class ChatState {
  final bool isSending;
  final String? error;
  final List<Map<String, dynamic>> messages;

  ChatState({
    this.isSending = false,
    this.error,
    this.messages = const [],
  });

  ChatState copyWith({
    bool? isSending,
    String? error,
    List<Map<String, dynamic>>? messages,
  }) {
    return ChatState(
      isSending: isSending ?? this.isSending,
      error: error ?? this.error,
      messages: messages ?? this.messages,
    );
  }
}

class ChatStateNotifier extends StateNotifier<ChatState> {
  ChatStateNotifier() : super(ChatState());

  void setSending(bool isSending) {
    state = state.copyWith(isSending: isSending);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  void addMessage(Map<String, dynamic> message) {
    state = state.copyWith(messages: [...state.messages, message]);
  }

  void setMessages(List<Map<String, dynamic>> messages) {
    state = state.copyWith(messages: messages);
  }

  void reset() {
    state = ChatState();
  }
}
