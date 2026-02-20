import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app2030/core/models/merchant_model.dart';
import 'package:app2030/core/models/product_model.dart';
import 'package:app2030/core/models/reel_model.dart';
import 'package:app2030/core/models/review_model.dart';

/// خدمة Supabase للاتصال بقاعدة البيانات
/// قم بتحديث هذه القيم من لوحة تحكم Supabase الخاصة بك
class SupabaseService {
  // ⚠️ تم تحديث القيم - مشروع Supabase الخاص بك
  static const String _supabaseUrl = 'https://qekqijvbpgjflwrmizms.supabase.co';
  static const String _supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFla3FpanZicGdqZmx3cm1pem1zIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjcwOTcwNDAsImV4cCI6MjA4MjY3MzA0MH0.6Lq4rJsiYs9YDcHcSk5rQ50iVBntRNGagth-A9HJQdY';

  static SupabaseService? _instance;
  SupabaseClient? _client;

  SupabaseService._();

  static SupabaseService get instance {
    _instance ??= SupabaseService._();
    return _instance!;
  }

  SupabaseClient get client {
    if (_client == null) {
      throw Exception(
        'Supabase not initialized. Call initialize() first.',
      );
    }
    return _client!;
  }

  /// تهيئة Supabase - يجب استدعاؤها في main()
  Future<void> initialize() async {
    if (_client != null) return;

    await Supabase.initialize(
      url: _supabaseUrl,
      anonKey: _supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }

  // =====================================================
  // 🏪 Merchants (المتاجر)
  // =====================================================

  /// الحصول على جميع المتاجر النشطة
  Future<List<MerchantModel>> getMerchants({
    String? category,
    bool? isVerified,
    int limit = 20,
  }) async {
    try {
      var query = client
          .from('merchants')
          .select()
          .eq('is_active', true);

      if (category != null) {
        query = query.eq('category', category);
      }

      if (isVerified != null) {
        query = query.eq('is_verified', isVerified);
      }

      final response = await query.limit(limit);

      return (response as List)
          .map((data) => MerchantModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error getting merchants: $e');
      return [];
    }
  }

  /// الحصول على متجر معين حسب ID
  Future<MerchantModel?> getMerchantById(String id) async {
    try {
      final response = await client
          .from('merchants')
          .select()
          .eq('id', id)
          .eq('is_active', true)
          .single();

      return MerchantModel.fromMap(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ Error getting merchant: $e');
      return null;
    }
  }

  /// البحث عن المتاجر بالاسم
  Future<List<MerchantModel>> searchMerchants(String query) async {
    try {
      final response = await client
          .from('merchants')
          .select()
          .ilike('store_name', '%$query%')
          .eq('is_active', true)
          .limit(20);

      return (response as List)
          .map((data) => MerchantModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error searching merchants: $e');
      return [];
    }
  }

  // =====================================================
  // 🛍️ Products (المنتجات)
  // =====================================================

  /// الحصول على منتجات متجر معين
  Future<List<ProductModel>> getProductsByMerchantId(
    String merchantId, {
    String? category,
    int limit = 50,
  }) async {
    try {
      var query = client
          .from('products')
          .select()
          .eq('merchant_id', merchantId)
          .eq('is_available', true);

      if (category != null) {
        query = query.eq('category', category);
      }

      final response = await query.limit(limit);

      return (response as List)
          .map((data) => ProductModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error getting products: $e');
      return [];
    }
  }

  /// الحصول على منتج معين حسب ID
  Future<ProductModel?> getProductById(String id) async {
    try {
      final response = await client
          .from('products')
          .select()
          .eq('id', id)
          .single();

      return ProductModel.fromMap(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ Error getting product: $e');
      return null;
    }
  }

  /// الحصول على المنتجات المميزة
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    try {
      final response = await client
          .from('products')
          .select()
          .eq('is_featured', true)
          .eq('is_available', true)
          .limit(limit);

      return (response as List)
          .map((data) => ProductModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error getting featured products: $e');
      return [];
    }
  }

  /// الحصول على الأكثر مبيعاً
  Future<List<ProductModel>> getTopSellingProducts({int limit = 10}) async {
    try {
      final response = await client
          .from('products')
          .select()
          .eq('is_available', true)
          .order('sales_count', ascending: false)
          .limit(limit);

      return (response as List)
          .map((data) => ProductModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error getting top selling products: $e');
      return [];
    }
  }

  /// البحث عن المنتجات
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final response = await client.rpc('search_products', params: {
        'search_query': query,
      });

      return (response as List)
          .map((data) => ProductModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error searching products: $e');
      // Fallback: بحث بسيط
      return _simpleProductSearch(query);
    }
  }

  /// بحث بسيط (fallback)
  Future<List<ProductModel>> _simpleProductSearch(String query) async {
    try {
      final response = await client
          .from('products')
          .select()
          .or('name.ilike.%$query%,description.ilike.%$query%')
          .eq('is_available', true)
          .limit(20);

      return (response as List)
          .map((data) => ProductModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error in simple product search: $e');
      return [];
    }
  }

  /// الحصول على منتجات حسب الفئة
  Future<List<ProductModel>> getProductsByCategory(
    String category, {
    int limit = 20,
  }) async {
    try {
      final response = await client
          .from('products')
          .select()
          .eq('category', category)
          .eq('is_available', true)
          .limit(limit);

      return (response as List)
          .map((data) => ProductModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error getting products by category: $e');
      return [];
    }
  }

  // =====================================================
  // 🎬 Reels (الفيديوهات)
  // =====================================================

  /// الحصول على جميع الرييلز النشطة
  Future<List<ReelModel>> getReels({
    bool forYou = true,
    String? merchantId,
    int limit = 20,
  }) async {
    try {
      PostgrestList response;
      
      if (merchantId != null) {
        // حالة وجود merchantId
        if (forYou) {
          response = await client
              .from('reels')
              .select()
              .eq('is_active', true)
              .eq('merchant_id', merchantId)
              .order('likes_count', ascending: false)
              .limit(limit);
        } else {
          response = await client
              .from('reels')
              .select()
              .eq('is_active', true)
              .eq('merchant_id', merchantId)
              .limit(limit);
        }
      } else {
        // حالة عدم وجود merchantId
        if (forYou) {
          response = await client
              .from('reels')
              .select()
              .eq('is_active', true)
              .order('likes_count', ascending: false)
              .limit(limit);
        } else {
          response = await client
              .from('reels')
              .select()
              .eq('is_active', true)
              .limit(limit);
        }
      }

      return (response as List)
          .map((data) => _reelFromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error getting reels: $e');
      return [];
    }
  }

  /// تحويل البيانات من Supabase إلى ReelModel
  ReelModel _reelFromMap(Map<String, dynamic> data) {
    return ReelModel(
      id: data['id'] ?? '',
      merchantId: data['merchant_id'] ?? '',
      merchantName: data['merchant_name'] ?? '',
      merchantProfileImage: data['merchant_profile_image'] ?? '',
      videoUrl: data['video_url'] ?? '',
      title: data['title'],
      description: data['description'],
      thumbnailUrl: data['thumbnail_url'] ?? '',
      likesCount: data['likes_count'] ?? 0,
      commentsCount: data['comments_count'] ?? 0,
      isLikedByMe: false, // سيتم تحديثه بناءً على تفاعل المستخدم
    );
  }

  /// التحقق مما إذا كان المستخدم قد أعجب بالريل
  Future<bool> isReelLikedByUser(String reelId, String userId) async {
    try {
      final response = await client
          .from('reel_likes')
          .select()
          .eq('reel_id', reelId)
          .eq('user_id', userId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      print('❌ Error checking reel like: $e');
      return false;
    }
  }

  /// إعجاب بإحدى الرييلز
  Future<bool> likeReel(String reelId, String userId) async {
    try {
      await client.from('reel_likes').insert({
        'reel_id': reelId,
        'user_id': userId,
      });
      return true;
    } catch (e) {
      print('❌ Error liking reel: $e');
      return false;
    }
  }

  /// إزالة الإعجاب من الرييل
  Future<bool> unlikeReel(String reelId, String userId) async {
    try {
      await client
          .from('reel_likes')
          .delete()
          .eq('reel_id', reelId)
          .eq('user_id', userId);
      return true;
    } catch (e) {
      print('❌ Error unliking reel: $e');
      return false;
    }
  }

  // =====================================================
  // ⭐ Reviews (التقييمات)
  // =====================================================

  /// الحصول على تقييمات منتج معين
  Future<List<ReviewModel>> getReviewsByProductId(
    String productId, {
    int limit = 20,
  }) async {
    try {
      final response = await client
          .from('reviews')
          .select()
          .eq('product_id', productId)
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((data) => ReviewModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error getting product reviews: $e');
      return [];
    }
  }

  /// الحصول على تقييمات متجر معين
  Future<List<ReviewModel>> getReviewsByMerchantId(
    String merchantId, {
    int limit = 50,
  }) async {
    try {
      final response = await client
          .from('reviews')
          .select()
          .eq('merchant_id', merchantId)
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((data) => ReviewModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error getting merchant reviews: $e');
      return [];
    }
  }

  /// إضافة تقييم جديد
  Future<ReviewModel?> addReview(ReviewModel review) async {
    try {
      final response = await client.from('reviews').insert(review.toMap()).select().single();
      return ReviewModel.fromMap(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ Error adding review: $e');
      return null;
    }
  }

  /// الحصول على متوسط تقييمات منتج
  Future<double> getProductAverageRating(String productId) async {
    try {
      final response = await client
          .from('reviews')
          .select('rating')
          .eq('product_id', productId);

      if (response.isEmpty) return 0.0;

      final ratings = (response as List).map((r) => (r['rating'] as num).toDouble()).toList();
      return ratings.reduce((a, b) => a + b) / ratings.length;
    } catch (e) {
      print('❌ Error getting average rating: $e');
      return 0.0;
    }
  }

  // =====================================================
  // 📊 Categories (التصنيفات)
  // =====================================================

  /// الحصول على جميع التصنيفات النشطة
  Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final response = await client
          .from('categories')
          .select()
          .eq('is_active', true)
          .order('sort_order');

      return response as List<Map<String, dynamic>>;
    } catch (e) {
      print('❌ Error getting categories: $e');
      return [];
    }
  }

  // =====================================================
  // ❤️ Favorites (المفضلة)
  // =====================================================

  /// الحصول على منتجات المفضلة للمستخدم
  Future<List<ProductModel>> getUserFavoriteProducts(String userId) async {
    try {
      final response = await client
          .from('favorites')
          .select('product_id')
          .eq('user_id', userId)
          .not('product_id', 'is', null);

      final productIds = (response as List).map((f) => f['product_id'] as String).toList();

      if (productIds.isEmpty) return [];

      final products = await client
          .from('products')
          .select()
          .inFilter('id', productIds);

      return (products as List)
          .map((data) => ProductModel.fromMap(data as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error getting favorite products: $e');
      return [];
    }
  }

  /// إضافة منتج للمفضلة
  Future<bool> addToFavorites(String userId, String productId) async {
    try {
      await client.from('favorites').insert({
        'user_id': userId,
        'product_id': productId,
      });
      return true;
    } catch (e) {
      print('❌ Error adding to favorites: $e');
      return false;
    }
  }

  /// إزالة منتج من المفضلة
  Future<bool> removeFromFavorites(String userId, String productId) async {
    try {
      await client
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('product_id', productId);
      return true;
    } catch (e) {
      print('❌ Error removing from favorites: $e');
      return false;
    }
  }

  /// التحقق مما إذا كان المنتج في المفضلة
  Future<bool> isProductFavorite(String userId, String productId) async {
    try {
      final response = await client
          .from('favorites')
          .select()
          .eq('user_id', userId)
          .eq('product_id', productId)
          .maybeSingle();

      return response != null;
    } catch (e) {
      print('❌ Error checking favorite: $e');
      return false;
    }
  }

  // =====================================================
  // 👤 User Profile (الملف الشخصي للمستخدم)
  // =====================================================

  /// الحصول على ملف المستخدم الشخصي
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await client
          .from('users')
          .select()
          .eq('auth_id', userId)
          .maybeSingle();

      return response as Map<String, dynamic>?;
    } catch (e) {
      print('❌ Error getting user profile: $e');
      return null;
    }
  }

  /// تحديث ملف المستخدم الشخصي
  Future<bool> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    try {
      await client
          .from('users')
          .update(updates)
          .eq('auth_id', userId);
      return true;
    } catch (e) {
      print('❌ Error updating user profile: $e');
      return false;
    }
  }

  /// إنشاء ملف مستخدم جديد
  Future<bool> createUserProfile({
    required String userId,
    required String email,
    String? phone,
    String? username,
    String? fullName,
    String? profileImageUrl,
  }) async {
    try {
      await client.from('users').insert({
        'auth_id': userId,
        'email': email,
        'phone': phone,
        'username': username,
        'full_name': fullName,
        'profile_image_url': profileImageUrl,
      });
      return true;
    } catch (e) {
      print('❌ Error creating user profile: $e');
      return false;
    }
  }

  // =====================================================
  // 📦 Orders (الطلبات)
  // =====================================================

  /// الحصول على طلبات المستخدم
  Future<List<Map<String, dynamic>>> getUserOrders(String userId) async {
    try {
      final response = await client
          .from('orders')
          .select('''
            *,
            merchants (
              store_name,
              logo_url
            )
          ''')
          .eq('customer_id', userId)
          .order('created_at', ascending: false);

      return response as List<Map<String, dynamic>>;
    } catch (e) {
      print('❌ Error getting user orders: $e');
      return [];
    }
  }

  /// إنشاء طلب جديد
  Future<Map<String, dynamic>?> createOrder({
    required String customerId,
    required String merchantId,
    required double totalAmount,
    required double subtotal,
    String orderType = 'instant',
    String? deliveryAddress,
    String? customerNotes,
  }) async {
    try {
      final orderNumber = 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
      
      final response = await client.from('orders').insert({
        'customer_id': customerId,
        'merchant_id': merchantId,
        'order_number': orderNumber,
        'order_type': orderType,
        'total_amount': totalAmount,
        'subtotal': subtotal,
        'status': 'pending',
        'payment_method': 'cash',
        'payment_status': 'pending',
        'delivery_address': deliveryAddress,
        'customer_notes': customerNotes,
      }).select().single();

      return response as Map<String, dynamic>;
    } catch (e) {
      print('❌ Error creating order: $e');
      return null;
    }
  }

  /// إضافة عنصر للطلب
  Future<bool> addOrderItem({
    required String orderId,
    required String productId,
    required String productName,
    required double productPrice,
    required int quantity,
    String? notes,
  }) async {
    try {
      await client.from('order_items').insert({
        'order_id': orderId,
        'product_id': productId,
        'product_name': productName,
        'product_price': productPrice,
        'quantity': quantity,
        'notes': notes,
      });
      return true;
    } catch (e) {
      print('❌ Error adding order item: $e');
      return false;
    }
  }

  /// إلغاء طلب
  Future<bool> cancelOrder(String orderId, String reason) async {
    try {
      await client
          .from('orders')
          .update({
            'status': 'cancelled',
            'cancellation_reason': reason,
            'cancelled_at': DateTime.now().toIso8601String(),
          })
          .eq('id', orderId);
      return true;
    } catch (e) {
      print('❌ Error cancelling order: $e');
      return false;
    }
  }

  // =====================================================
  // ❓ FAQs (الأسئلة الشائعة)
  // =====================================================

  /// الحصول على جميع الأسئلة الشائعة
  Future<List<Map<String, dynamic>>> getFAQs() async {
    try {
      final response = await client
          .from('faqs')
          .select()
          .eq('is_active', true)
          .order('sort_order');

      return response as List<Map<String, dynamic>>;
    } catch (e) {
      print('❌ Error getting FAQs: $e');
      return [];
    }
  }

  // =====================================================
  // 📄 Static Pages (الصفحات الثابتة - السياسات والشروط)
  // =====================================================

  /// الحصول على صفحة ثابتة (سياسة الخصوصية، الشروط، إلخ)
  Future<Map<String, dynamic>?> getStaticPage(String pageKey) async {
    try {
      final response = await client
          .from('static_pages')
          .select()
          .eq('page_key', pageKey)
          .eq('is_active', true)
          .maybeSingle();

      return response as Map<String, dynamic>?;
    } catch (e) {
      print('❌ Error getting static page: $e');
      return null;
    }
  }

  // =====================================================
  // 🎫 Support Tickets (تذاكر الدعم - خدمة العملاء)
  // =====================================================

  /// إنشاء تذكرة دعم جديدة
  Future<Map<String, dynamic>?> createSupportTicket({
    required String userId,
    required String subject,
    required String message,
    String category = 'general',
    String priority = 'normal',
  }) async {
    try {
      final response = await client.from('support_tickets').insert({
        'user_id': userId,
        'subject': subject,
        'message': message,
        'category': category,
        'priority': priority,
        'status': 'open',
      }).select().single();

      return response as Map<String, dynamic>;
    } catch (e) {
      print('❌ Error creating support ticket: $e');
      return null;
    }
  }

  /// الحصول على تذاكر الدعم الخاصة بالمستخدم
  Future<List<Map<String, dynamic>>> getUserSupportTickets(String userId) async {
    try {
      final response = await client
          .from('support_tickets')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return response as List<Map<String, dynamic>>;
    } catch (e) {
      print('❌ Error getting support tickets: $e');
      return [];
    }
  }

  // =====================================================
  // ⭐ Product Reviews (تقييمات المنتجات)
  // =====================================================

  /// إضافة تقييم لمنتج
  Future<Map<String, dynamic>?> addProductReview({
    required String customerId,
    required String customerName,
    required String customerProfileImage,
    required String merchantId,
    required String productId,
    required double rating,
    required String comment,
  }) async {
    try {
      final response = await client.from('reviews').insert({
        'customer_id': customerId,
        'customer_name': customerName,
        'customer_profile_image': customerProfileImage,
        'merchant_id': merchantId,
        'product_id': productId,
        'rating': rating,
        'comment': comment,
      }).select().single();

      return response as Map<String, dynamic>;
    } catch (e) {
      print('❌ Error adding product review: $e');
      return null;
    }
  }

  // =====================================================
  // 🗑️ Delete Account (حذف الحساب)
  // =====================================================

  /// حذف حساب المستخدم
  Future<bool> deleteAccount(String userId) async {
    try {
      // حذف المستخدم من جدول users (سيحذف البيانات الأخرى تلقائياً بسبب CASCADE)
      await client
          .from('users')
          .delete()
          .eq('auth_id', userId);
      return true;
    } catch (e) {
      print('❌ Error deleting account: $e');
      return false;
    }
  }

  // =====================================================
  // 💬 Chat Messages (رسائل المحادثة)
  // =====================================================

  /// الحصول على رسائل محادثة لطلب معين
  Future<List<Map<String, dynamic>>> getOrderChatMessages(String orderId) async {
    try {
      final response = await client
          .from('chat_messages')
          .select('''
            *,
            sender:sender_id (
              full_name,
              profile_image_url
            )
          ''')
          .eq('order_id', orderId)
          .order('created_at', ascending: true);

      return response as List<Map<String, dynamic>>;
    } catch (e) {
      print('❌ Error getting order chat messages: $e');
      return [];
    }
  }

  /// الحصول على رسائل محادثة لحجز معين
  Future<List<Map<String, dynamic>>> getReservationChatMessages(String reservationId) async {
    try {
      final response = await client
          .from('chat_messages')
          .select('''
            *,
            sender:sender_id (
              full_name,
              profile_image_url
            )
          ''')
          .eq('reservation_id', reservationId)
          .order('created_at', ascending: true);

      return response as List<Map<String, dynamic>>;
    } catch (e) {
      print('❌ Error getting reservation chat messages: $e');
      return [];
    }
  }

  /// إرسال رسالة جديدة
  Future<Map<String, dynamic>?> sendChatMessage({
    required String senderId,
    required String receiverId,
    String? orderId,
    String? reservationId,
    required String messageText,
    String messageType = 'text',
  }) async {
    try {
      final response = await client.from('chat_messages').insert({
        'sender_id': senderId,
        'receiver_id': receiverId,
        'order_id': orderId,
        'reservation_id': reservationId,
        'message_text': messageText,
        'message_type': messageType,
      }).select().single();

      return response as Map<String, dynamic>;
    } catch (e) {
      print('❌ Error sending chat message: $e');
      return null;
    }
  }

  /// تحديث حالة الرسالة إلى مقروءة
  Future<bool> markMessageAsRead(String messageId) async {
    try {
      await client
          .from('chat_messages')
          .update({
            'is_read': true,
            'read_at': DateTime.now().toIso8601String(),
          })
          .eq('id', messageId);
      return true;
    } catch (e) {
      print('❌ Error marking message as read: $e');
      return false;
    }
  }

  /// تحديث جميع رسائل المحادثة كمقروءة
  Future<bool> markAllMessagesAsRead(String orderId, String userId) async {
    try {
      await client
          .from('chat_messages')
          .update({
            'is_read': true,
            'read_at': DateTime.now().toIso8601String(),
          })
          .eq('order_id', orderId)
          .eq('receiver_id', userId)
          .eq('is_read', false);
      return true;
    } catch (e) {
      print('❌ Error marking all messages as read: $e');
      return false;
    }
  }

  /// الحصول على عدد الرسائل غير المقروءة
  Future<int> getUnreadMessagesCount(String orderId, String userId) async {
    try {
      final response = await client
          .from('chat_messages')
          .select()
          .eq('order_id', orderId)
          .eq('receiver_id', userId)
          .eq('is_read', false);

      return response.length;
    } catch (e) {
      print('❌ Error getting unread messages count: $e');
      return 0;
    }
  }

  // =====================================================
  // MERCHANT SPECIFIC METHODS (طرق خاصة بالتاجر)
  // =====================================================

  /// الحصول على تاجر معين حسب user_id
  Future<MerchantModel?> getMerchantByUserId(String userId) async {
    try {
      final response = await client
          .from('merchants')
          .select()
          .eq('user_id', userId)
          .eq('is_active', true)
          .maybeSingle();

      if (response == null) return null;
      return MerchantModel.fromMap(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ Error getting merchant by user ID: $e');
      return null;
    }
  }

  /// تحديث بيانات التاجر
  Future<bool> updateMerchant(String merchantId, Map<String, dynamic> updates) async {
    try {
      await client
          .from('merchants')
          .update(updates)
          .eq('id', merchantId);
      return true;
    } catch (e) {
      print('❌ Error updating merchant: $e');
      return false;
    }
  }

  /// الحصول على إحصائيات التاجر (الأرباح، الطلبات، إلخ)
  Future<Map<String, dynamic>> getMerchantStats(String merchantId) async {
    try {
      // إجمالي الأرباح من الطلبات المكتملة
      final ordersResponse = await client
          .from('orders')
          .select('total_amount, status')
          .eq('merchant_id', merchantId);

      double totalRevenue = 0.0;
      int activeOrders = 0;
      int completedOrders = 0;

      for (var order in ordersResponse) {
        if (order['status'] == 'delivered' || order['status'] == 'completed') {
          totalRevenue += (order['total_amount'] as num).toDouble();
          completedOrders++;
        } else if (order['status'] != 'cancelled') {
          activeOrders++;
        }
      }

      // عدد المنتجات
      final productsResponse = await client
          .from('products')
          .select('id')
          .eq('merchant_id', merchantId);

      // عدد الرييلز
      final reelsResponse = await client
          .from('reels')
          .select('id')
          .eq('merchant_id', merchantId);

      // عدد التقييمات ومتوسط التقييم
      final reviewsResponse = await client
          .from('reviews')
          .select('rating')
          .eq('merchant_id', merchantId);

      double averageRating = 0.0;
      int totalReviews = reviewsResponse.length;

      if (totalReviews > 0) {
        averageRating = reviewsResponse
            .map((r) => (r['rating'] as num).toDouble())
            .reduce((a, b) => a + b) / totalReviews;
      }

      // عدد الحجوزات النشطة
      final reservationsResponse = await client
          .from('reservations')
          .select('id')
          .eq('merchant_id', merchantId)
          .inFilter('status', ['pending', 'confirmed']);

      return {
        'totalRevenue': totalRevenue,
        'activeOrders': activeOrders,
        'completedOrders': completedOrders,
        'totalProducts': productsResponse.length,
        'totalReels': reelsResponse.length,
        'averageRating': averageRating,
        'totalReviews': totalReviews,
        'activeReservations': reservationsResponse.length,
      };
    } catch (e) {
      print('❌ Error getting merchant stats: $e');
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
  }

  // =====================================================
  // PRODUCTS - Merchant Operations
  // =====================================================

  /// إضافة منتج جديد
  Future<ProductModel?> addProduct(ProductModel product) async {
    try {
      final response = await client.from('products').insert(product.toMap()).select().single();
      return ProductModel.fromMap(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ Error adding product: $e');
      return null;
    }
  }

  /// تحديث منتج موجود
  Future<bool> updateProduct(String productId, Map<String, dynamic> updates) async {
    try {
      await client
          .from('products')
          .update(updates)
          .eq('id', productId);
      return true;
    } catch (e) {
      print('❌ Error updating product: $e');
      return false;
    }
  }

  /// حذف منتج
  Future<bool> deleteProduct(String productId) async {
    try {
      await client
          .from('products')
          .delete()
          .eq('id', productId);
      return true;
    } catch (e) {
      print('❌ Error deleting product: $e');
      return false;
    }
  }

  /// تحديث حالة توفر المنتج
  Future<bool> toggleProductAvailability(String productId, bool isAvailable) async {
    try {
      await client
          .from('products')
          .update({'is_available': isAvailable})
          .eq('id', productId);
      return true;
    } catch (e) {
      print('❌ Error toggling product availability: $e');
      return false;
    }
  }

  // =====================================================
  // REELS - Merchant Operations
  // =====================================================

  /// إضافة ريل جديد
  Future<ReelModel?> addReel(ReelModel reel) async {
    try {
      final response = await client.from('reels').insert({
        'merchant_id': reel.merchantId,
        'merchant_name': reel.merchantName,
        'merchant_profile_image': reel.merchantProfileImage,
        'video_url': reel.videoUrl,
        'title': reel.title,
        'description': reel.description,
        'thumbnail_url': reel.thumbnailUrl,
        'is_active': true,
      }).select().single();
      return _reelFromMap(response as Map<String, dynamic>);
    } catch (e) {
      print('❌ Error adding reel: $e');
      return null;
    }
  }

  /// تحديث ريل موجود
  Future<bool> updateReel(String reelId, Map<String, dynamic> updates) async {
    try {
      await client
          .from('reels')
          .update(updates)
          .eq('id', reelId);
      return true;
    } catch (e) {
      print('❌ Error updating reel: $e');
      return false;
    }
  }

  /// حذف ريل
  Future<bool> deleteReel(String reelId) async {
    try {
      await client
          .from('reels')
          .delete()
          .eq('id', reelId);
      return true;
    } catch (e) {
      print('❌ Error deleting reel: $e');
      return false;
    }
  }

  // =====================================================
  // ORDERS - Merchant Operations
  // =====================================================

  /// الحصول على طلبات التاجر
  Future<List<Map<String, dynamic>>> getMerchantOrders(String merchantId) async {
    try {
      final response = await client
          .from('orders')
          .select('''
            *,
            customers (
              full_name,
              phone
            ),
            order_items (
              product_name,
              quantity,
              product_price
            )
          ''')
          .eq('merchant_id', merchantId)
          .order('created_at', ascending: false);

      return response as List<Map<String, dynamic>>;
    } catch (e) {
      print('❌ Error getting merchant orders: $e');
      return [];
    }
  }

  /// تحديث حالة الطلب
  Future<bool> updateOrderStatus(String orderId, String status, {String? merchantNotes}) async {
    try {
      Map<String, dynamic> updates = {
        'status': status,
      };

      if (status == 'accepted') {
        updates['accepted_at'] = DateTime.now().toIso8601String();
      } else if (status == 'preparing') {
        updates['accepted_at'] = DateTime.now().toIso8601String();
      } else if (status == 'ready') {
        updates['prepared_at'] = DateTime.now().toIso8601String();
      } else if (status == 'delivered') {
        updates['delivered_at'] = DateTime.now().toIso8601String();
      } else if (status == 'cancelled') {
        updates['cancelled_at'] = DateTime.now().toIso8601String();
      }

      if (merchantNotes != null) {
        updates['merchant_notes'] = merchantNotes;
      }

      await client
          .from('orders')
          .update(updates)
          .eq('id', orderId);
      return true;
    } catch (e) {
      print('❌ Error updating order status: $e');
      return false;
    }
  }

  // =====================================================
  // RESERVATIONS - Merchant Operations
  // =====================================================

  /// الحصول على حجوزات التاجر
  Future<List<Map<String, dynamic>>> getMerchantReservations(String merchantId) async {
    try {
      final response = await client
          .from('reservations')
          .select('''
            *,
            customers (
              full_name,
              phone
            )
          ''')
          .eq('merchant_id', merchantId)
          .order('reservation_date', ascending: false);

      return response as List<Map<String, dynamic>>;
    } catch (e) {
      print('❌ Error getting merchant reservations: $e');
      return [];
    }
  }

  /// تحديث حالة الحجز
  Future<bool> updateReservationStatus(String reservationId, String status, {String? merchantNotes}) async {
    try {
      Map<String, dynamic> updates = {
        'status': status,
      };

      if (status == 'confirmed') {
        updates['confirmed_at'] = DateTime.now().toIso8601String();
      } else if (status == 'completed') {
        updates['completed_at'] = DateTime.now().toIso8601String();
      } else if (status == 'cancelled') {
        updates['cancelled_at'] = DateTime.now().toIso8601String();
      }

      if (merchantNotes != null) {
        updates['merchant_notes'] = merchantNotes;
      }

      await client
          .from('reservations')
          .update(updates)
          .eq('id', reservationId);
      return true;
    } catch (e) {
      print('❌ Error updating reservation status: $e');
      return false;
    }
  }

  // =====================================================
  // REVIEWS - Merchant Operations
  // =====================================================

  /// الرد على تقييم
  Future<bool> replyToReview(String reviewId, String reply) async {
    try {
      await client
          .from('reviews')
          .update({
            'reply': reply,
            'replied_at': DateTime.now().toIso8601String(),
          })
          .eq('id', reviewId);
      return true;
    } catch (e) {
      print('❌ Error replying to review: $e');
      return false;
    }
  }

  // =====================================================
  // NOTIFICATIONS - Merchant Operations
  // =====================================================

  /// الحصول على إشعارات التاجر (طلبات جديدة، حجوزات، إلخ)
  Future<List<Map<String, dynamic>>> getMerchantNotifications(String merchantId) async {
    try {
      // الحصول على الطلبات الجديدة
      final newOrders = await client
          .from('orders')
          .select('id, order_number, status, total_amount, created_at')
          .eq('merchant_id', merchantId)
          .eq('status', 'pending')
          .order('created_at', ascending: false)
          .limit(10);

      // الحصول على الحجوزات الجديدة
      final newReservations = await client
          .from('reservations')
          .select('id, reservation_number, status, reservation_date, created_at')
          .eq('merchant_id', merchantId)
          .eq('status', 'pending')
          .order('created_at', ascending: false)
          .limit(10);

      // دمج الإشعارات
      List<Map<String, dynamic>> notifications = [];

      for (var order in newOrders) {
        notifications.add({
          'type': 'new_order',
          'id': order['id'],
          'title': 'طلب جديد',
          'message': 'طلب جديد رقم ${order['order_number']} بقيمة ${order['total_amount']} ريال',
          'createdAt': order['created_at'],
          'isRead': false,
        });
      }

      for (var reservation in newReservations) {
        notifications.add({
          'type': 'new_reservation',
          'id': reservation['id'],
          'title': 'حجز جديد',
          'message': 'حجز جديد رقم ${reservation['reservation_number']} بتاريخ ${reservation['reservation_date']}',
          'createdAt': reservation['created_at'],
          'isRead': false,
        });
      }

      // ترتيب الإشعارات حسب الأحدث
      notifications.sort((a, b) {
        final dateA = DateTime.parse(a['createdAt'].toString());
        final dateB = DateTime.parse(b['createdAt'].toString());
        return dateB.compareTo(dateA);
      });

      return notifications;
    } catch (e) {
      print('❌ Error getting merchant notifications: $e');
      return [];
    }
  }
}
