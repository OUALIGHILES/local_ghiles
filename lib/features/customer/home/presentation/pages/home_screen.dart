import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app2030/main.dart';
import 'package:app2030/core/routing/route_paths.dart';
import 'package:app2030/core/models/merchant_model.dart';
import 'package:app2030/core/models/product_model.dart';
import 'package:app2030/core/models/reel_model.dart';
import 'package:app2030/features/customer/home/presentation/pages/reels_page.dart';
import 'package:app2030/features/customer/home/presentation/pages/profile_page.dart';
import 'package:app2030/features/customer/home/presentation/pages/favourites_page.dart';
import 'package:app2030/features/customer/home/presentation/pages/orders_list_page.dart';
// ✅ استيراد مزودي البيانات الحقيقية
import 'package:app2030/features/customer/home/presentation/providers/home_providers.dart';
import 'package:app2030/core/services/supabase_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _bottomNavIndex = 4;
  final Set<String> _likedItems = {};

  @override
  Widget build(BuildContext context) {
    Future.microtask(() {
      if (ref.read(appTypeProvider) != AppType.customer) {
        ref.read(appTypeProvider.notifier).state = AppType.customer;
      }
    });

    final bool isReelsPage = _bottomNavIndex == 2;
    final bool isGlobalDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: isReelsPage
            ? Colors.black
            : Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          top: !isReelsPage,
          child: _buildCurrentPage(),
        ),
        bottomNavigationBar: _buildBottomNavBar(isReelsPage, isGlobalDark),
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_bottomNavIndex) {
      case 4:
        return _buildHomeContent();
      case 3:
        return const FavouritesPage();
      case 2:
        return const ReelsPage();
      case 1:
        return const OrdersListPage();
      case 0:
        return const ProfilePage();
      default:
        return _buildHomeContent();
    }
  }

  Widget _buildHomeContent() {
    // ✅ مراقبة البيانات الحقيقية من المزود
    final homeDataAsync = ref.watch(homeScreenDataProviders);

    return Column(
      children: [
        _buildTopBar(),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSearchBar(),
                const SizedBox(height: 20),
                _buildPromoBanner(),
                _buildSectionHeader("اكتشف حسب التصنيف", false),
                // ✅ استخدام البيانات الحقيقية للتصنيفات
                homeDataAsync.when(
                  data: (data) => _buildCategoriesFromData(data.categories),
                  loading: () => _buildLoadingShimmer(height: 100),
                  error: (err, stack) => _buildErrorWidget("فشل تحميل التصنيفات"),
                ),
                _buildSectionHeader("اكتشف أطباق المناطق", false),
                _buildRegionsSection(),
                _buildSectionHeader("متجر بالقرب منك", false),
                // ✅ استخدام البيانات الحقيقية للمتاجر القريبة
                homeDataAsync.when(
                  data: (data) => _buildNearbyStoresFromData(data.nearbyMerchants),
                  loading: () => _buildLoadingShimmer(height: 85),
                  error: (err, stack) => _buildErrorWidget("فشل تحميل المتاجر"),
                ),
                _buildSectionHeader("عروض اليوم", true),
                // ✅ استخدام البيانات الحقيقية للمنتجات المميزة
                homeDataAsync.when(
                  data: (data) => _buildFeaturedProductsFromData(data.featuredProducts),
                  loading: () => _buildLoadingShimmer(height: 285),
                  error: (err, stack) => _buildErrorWidget("فشل تحميل العروض"),
                ),
                _buildSectionHeader("الأكثر شعبية", true),
                // ✅ استخدام البيانات الحقيقية للأكثر مبيعاً
                homeDataAsync.when(
                  data: (data) => _buildTopSellingProductsFromData(data.topSellingProducts),
                  loading: () => _buildLoadingShimmer(height: 285),
                  error: (err, stack) => _buildErrorWidget("فشل تحميل المنتجات"),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // 1. ✅ استعادة بنر العروض (Carousel-like Banner)
  Widget _buildPromoBanner() {
    return Container(
      height: 160,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: PageView.builder(
        itemCount: 3,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(left: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              image: const DecorationImage(
                image: NetworkImage(
                    'https://images.unsplash.com/photo-1504674900247-0877df9cc836?q=80&w=1000'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                  begin: Alignment.bottomRight,
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("خصم يصل إلى 50%",
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          fontFamily: 'Cairo')),
                  Text("على أول طلب لك من تطبيقنا",
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontFamily: 'Cairo')),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // 2. ✅ استعادة التصنيفات (Horizontal Categories) - تم الاستبدال بـ _buildCategoriesFromData
  // ملاحظة: تم نقل هذا الكود إلى _buildCategoriesFromData لاستخدام البيانات الحقيقية

  // 3. ✅ استعادة أطباق المناطق (Regions Section)
  Widget _buildRegionsSection() {
    final regions = ["نجدية", "حجازية", "جنوبية", "شمالية"];
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: regions.length,
        itemBuilder: (context, index) {
          return Container(
            width: 140,
            margin: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              image: const DecorationImage(
                image: NetworkImage(
                    'https://images.unsplash.com/photo-1541544741938-0af808891447?q=80&w=500'),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.black.withOpacity(0.3),
              ),
              alignment: Alignment.center,
              child: Text(regions[index],
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      fontFamily: 'Cairo')),
            ),
          );
        },
      ),
    );
  }

  // 4. ✅ رأس الأقسام (Section Header) المنقح
  Widget _buildSectionHeader(String title, bool showAll) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 25, 16, 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo')),
          if (showAll)
            TextButton(
              onPressed: () {},
              child: Text("عرض الكل",
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 13,
                      fontFamily: 'Cairo')),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.location_on,
                  color: Theme.of(context).primaryColor, size: 20),
              const SizedBox(width: 5),
              const Text("السعودية، الرويضة",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      fontFamily: 'Cairo')),
              const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
            ],
          ),
          IconButton(
            onPressed: () => context.push(RoutePaths.cart),
            icon: Icon(Icons.shopping_cart_outlined,
                color: Theme.of(context).iconTheme.color),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: InkWell(
        onTap: () => context.push(RoutePaths.searchResults),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: Theme.of(context).dividerColor.withOpacity(0.1)),
          ),
          child: const Row(
            children: [
              Icon(Icons.search, color: Colors.grey),
              SizedBox(width: 10),
              Expanded(
                  child: Text("ابحث عن متجر أو أطباق",
                      style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                          fontFamily: 'Cairo'))),
              Icon(Icons.tune, color: Colors.grey, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ تم الاستبدال بـ _buildNearbyStoresFromData و _buildFeaturedProductsFromData

  Widget _buildBadge(
      IconData icon, String label, Color bgColor, Color iconColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration:
          BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  color: iconColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo')),
        ],
      ),
    );
  }

  // =====================================================
  // ✅ Widgets جديدة للبيانات الحقيقية من Supabase
  // =====================================================

  /// بناء التصنيفات من البيانات الحقيقية
  Widget _buildCategoriesFromData(List<Map<String, dynamic>> categories) {
    if (categories.isEmpty) {
      return _buildErrorWidget("لا توجد تصنيفات متاحة");
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length > 5 ? 5 : categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final IconData icon = _getCategoryIcon(category['name'] ?? '');
          
          return Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon,
                      color: Theme.of(context).colorScheme.primary, size: 28),
                ),
                const SizedBox(height: 8),
                Text(category['name_ar'] ?? category['name'] ?? '',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo')),
              ],
            ),
          );
        },
      ),
    );
  }

  /// أيقونات للتصنيفات
  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'burger':
      case 'برجر':
        return Icons.lunch_dining;
      case 'pizza':
      case 'بيتزا':
        return Icons.local_pizza;
      case 'desserts':
      case 'حلويات':
        return Icons.cake;
      case 'coffee':
      case 'قهوة':
        return Icons.coffee;
      case 'shawarma':
      case 'شاورما':
        return Icons.kebab_dining;
      default:
        return Icons.restaurant;
    }
  }

  /// بناء المتاجر القريبة من البيانات الحقيقية
  Widget _buildNearbyStoresFromData(List<MerchantModel> merchants) {
    if (merchants.isEmpty) {
      return const SizedBox(height: 85);
    }

    return SizedBox(
      height: 85,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: merchants.length > 5 ? 5 : merchants.length,
        itemBuilder: (context, index) {
          final merchant = merchants[index];
          
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: InkWell(
              onTap: () {
                context.push(RoutePaths.storeDetails, extra: merchant);
              },
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    child: merchant.logoUrl.isNotEmpty
                        ? ClipOval(
                            child: Image.network(
                              merchant.logoUrl,
                              fit: BoxFit.cover,
                              width: 50,
                              height: 50,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(Icons.storefront, color: Colors.grey.shade400);
                              },
                            ),
                          )
                        : Icon(Icons.storefront, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: 70,
                    child: Text(
                      merchant.storeName,
                      style: const TextStyle(fontSize: 10, fontFamily: 'Cairo'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// بناء المنتجات المميزة من البيانات الحقيقية
  Widget _buildFeaturedProductsFromData(List<ProductModel> products) {
    if (products.isEmpty) {
      return _buildErrorWidget("لا توجد عروض حالياً");
    }

    return SizedBox(
      height: 285,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: products.length > 6 ? 6 : products.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final product = products[index];
          final String itemKey = "featured-${product.id}";
          final bool isLiked = _likedItems.contains(itemKey);

          return InkWell(
            onTap: () {
              context.push(RoutePaths.productDetails, extra: product);
            },
            child: Container(
              width: 250,
              margin: const EdgeInsets.only(left: 15),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Theme.of(context).dividerColor.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20)),
                        child: product.imagesUrl.isNotEmpty
                            ? Image.network(
                                product.imagesUrl[0],
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 150,
                                    color: Colors.grey.shade300,
                                    child: const Icon(Icons.fastfood, size: 50),
                                  );
                                },
                              )
                            : Container(
                                height: 150,
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.fastfood, size: 50),
                              ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.8),
                          child: IconButton(
                            icon: Icon(
                                isLiked
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red,
                                size: 20),
                            onPressed: () => setState(() => isLiked
                                ? _likedItems.remove(itemKey)
                                : _likedItems.add(itemKey)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text("${product.price} SAR",
                                style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 16),
                            const Text(" 4.9",
                                style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            _buildBadge(Icons.delivery_dining, "مجاني",
                                Colors.green.withOpacity(0.1), Colors.green),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// بناء الأكثر مبيعاً من البيانات الحقيقية
  Widget _buildTopSellingProductsFromData(List<ProductModel> products) {
    if (products.isEmpty) {
      return _buildErrorWidget("لا توجد منتجات شائعة");
    }

    return SizedBox(
      height: 285,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: products.length > 6 ? 6 : products.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final product = products[index];
          final String itemKey = "topselling-${product.id}";
          final bool isLiked = _likedItems.contains(itemKey);

          return InkWell(
            onTap: () {
              context.push(RoutePaths.productDetails, extra: product);
            },
            child: Container(
              width: 250,
              margin: const EdgeInsets.only(left: 15),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: Theme.of(context).dividerColor.withOpacity(0.05)),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(20)),
                        child: product.imagesUrl.isNotEmpty
                            ? Image.network(
                                product.imagesUrl[0],
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    height: 150,
                                    color: Colors.grey.shade300,
                                    child: const Icon(Icons.fastfood, size: 50),
                                  );
                                },
                              )
                            : Container(
                                height: 150,
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.fastfood, size: 50),
                              ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: CircleAvatar(
                          backgroundColor: Colors.white.withOpacity(0.8),
                          child: IconButton(
                            icon: Icon(
                                isLiked
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red,
                                size: 20),
                            onPressed: () => setState(() => isLiked
                                ? _likedItems.remove(itemKey)
                                : _likedItems.add(itemKey)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                product.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text("${product.price} SAR",
                                style: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Cairo')),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.star,
                                color: Colors.amber, size: 16),
                            const Text(" 4.9",
                                style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            _buildBadge(Icons.local_fire_department, "شائع",
                                Colors.orange.withOpacity(0.1), Colors.orange),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// ودجت التحميل (Shimmer Effect)
  Widget _buildLoadingShimmer({required double height}) {
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: CircularProgressIndicator(
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  /// ودجت الخطأ
  Widget _buildErrorWidget(String message) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          Text(
            message,
            style: TextStyle(color: Colors.grey.shade500, fontFamily: 'Cairo'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              ref.invalidate(homeScreenDataProviders);
            },
            child: const Text("إعادة المحاولة",
                style: TextStyle(fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(bool isReels, bool isGlobalDark) {
    return BottomNavigationBar(
      currentIndex: _bottomNavIndex,
      onTap: (index) => setState(() => _bottomNavIndex = index),
      type: BottomNavigationBarType.fixed,
      backgroundColor: isReels
          ? Colors.black
          : Theme.of(context).bottomNavigationBarTheme.backgroundColor,
      selectedItemColor: const Color(0xFF4CAF50),
      unselectedItemColor:
          isReels || isGlobalDark ? Colors.white60 : Colors.grey,
      selectedLabelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 11),
      unselectedLabelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 11),
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), label: "الحساب"),
        BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined), label: "الطلبات"),
        BottomNavigationBarItem(
            icon: Icon(Icons.play_circle_outline), label: "ريلز"),
        BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border), label: "المفضلة"),
        BottomNavigationBarItem(
            icon: Icon(Icons.home_filled), label: "الرئيسية"),
      ],
    );
  }
}
