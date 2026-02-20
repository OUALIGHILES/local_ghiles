import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app2030/core/routing/route_paths.dart';
import 'package:app2030/core/models/product_model.dart';
// ✅ استيراد مزود البحث الحقيقي
import 'package:app2030/features/customer/home/presentation/providers/home_providers.dart';

class SearchResultsPage extends ConsumerStatefulWidget {
  const SearchResultsPage({super.key});

  @override
  ConsumerState<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends ConsumerState<SearchResultsPage> {
  int activeFiltersCount = 0;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back,
                color: isDark ? Colors.white : Colors.black),
            onPressed: () => context.pop(),
          ),
          title: _buildAppBarSearchField(isDark),
          actions: [
            _buildFilterIconBadge(isDark),
          ],
        ),
        body: _buildSearchResultsList(isDark),
      ),
    );
  }

  Widget _buildSearchResultsList(bool isDark) {
    // ✅ استخدام مزود البحث الحقيقي
    if (_searchQuery.isEmpty) {
      return _buildEmptyState();
    }
    
    final searchResultsAsync = ref.watch(searchProductsProvider(_searchQuery));
    
    return searchResultsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return const Center(
            child: Text("لا توجد نتائج تطابق بحثك",
                style: TextStyle(
                    fontSize: 16, color: Colors.grey, fontFamily: 'Cairo')),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: products.length,
          itemBuilder: (context, index) =>
              _buildSearchCard(products[index], isDark),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (err, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 40, color: Colors.red),
            const SizedBox(height: 10),
            Text("حدث خطأ في البحث",
                style: TextStyle(color: Colors.grey.shade500, fontFamily: 'Cairo')),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                ref.invalidate(searchProductsProvider(_searchQuery));
              },
              child: const Text("إعادة المحاولة",
                  style: TextStyle(fontFamily: 'Cairo')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          Text("ابحث عن منتج أو متجر",
              style: TextStyle(color: Colors.grey.shade500, fontFamily: 'Cairo', fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildAppBarSearchField(bool isDark) {
    return Container(
      height: 45,
      decoration: BoxDecoration(
        color:
            isDark ? Colors.white.withOpacity(0.05) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        onChanged: (value) {
          setState(() => _searchQuery = value);
        },
        autofocus: true,
        style: const TextStyle(fontFamily: 'Cairo'),
        decoration: const InputDecoration(
          hintText: "ابحث عن وجبة...",
          hintStyle: TextStyle(fontSize: 14, fontFamily: 'Cairo'),
          prefixIcon: Icon(Icons.search, size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  Widget _buildFilterIconBadge(bool isDark) {
    return IconButton(
      icon: Icon(Icons.tune, color: isDark ? Colors.white : Colors.black),
      onPressed: () => _showFilterBottomSheet(),
    );
  }

  Widget _buildSearchCard(ProductModel product, bool isDark) {
    return InkWell(
      onTap: () {
        context.push(RoutePaths.productDetails, extra: product);
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
                blurRadius: 10)
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: product.imagesUrl.isNotEmpty
                  ? Image.network(product.imagesUrl[0],
                      width: 80, height: 80, fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 80, height: 80,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.fastfood),
                        );
                      })
                  : Container(
                      width: 80, height: 80,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.fastfood),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(product.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo')),
                      Text("${product.price} SAR",
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo')),
                    ],
                  ),
                  Text(product.description,
                      style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.grey,
                          fontSize: 11,
                          fontFamily: 'Cairo'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 14),
                      const Text(" 4.9",
                          style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 10),
                      const Icon(Icons.location_on,
                          color: Colors.blue, size: 14),
                      Text(" ${product.category}",
                          style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const FilterBottomSheet(),
    ).then((value) {
      if (value != null) {
        setState(() => activeFiltersCount = value);
      }
    });
  }
}

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  int selectedRating = 4;
  String deliveryType = "Free";
  String orderType = "Direct";
  double distance = 50.0;

  final TextEditingController _minPriceController =
      TextEditingController(text: "15");
  final TextEditingController _maxPriceController =
      TextEditingController(text: "200");

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle("التقييم"),
                    _buildRatingSelection(isDark),
                    _buildSectionTitle("التوصيل"),
                    _buildDeliveryToggle(isDark),
                    _buildSectionTitle("نوع الطلب"),
                    _buildOrderTypeToggle(isDark),
                    _buildSectionTitle("المبلغ (SAR)"),
                    _buildPriceInputSquares(isDark),
                    _buildSectionTitle("المسافة (${distance.round()} كم)"),
                    Slider(
                      value: distance,
                      min: 0,
                      max: 100,
                      activeColor: Theme.of(context).colorScheme.primary,
                      onChanged: (v) => setState(() => distance = v),
                    ),
                  ],
                ),
              ),
            ),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => context.pop()), // ✅ تحديث GoRouter
        const Text("الفلاتر",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo')),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildSectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                fontFamily: 'Cairo')),
      );

  Widget _buildPriceInputSquares(bool isDark) {
    return Row(
      children: [
        Expanded(child: _priceField("من", _minPriceController, isDark)),
        const SizedBox(width: 20),
        Expanded(child: _priceField("إلى", _maxPriceController, isDark)),
      ],
    );
  }

  Widget _priceField(
      String label, TextEditingController controller, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: Colors.grey, fontFamily: 'Cairo')),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'Cairo'),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            fillColor:
                isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50,
            filled: true,
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                    color: Theme.of(context).dividerColor.withOpacity(0.1))),
          ),
        ),
      ],
    );
  }

  Widget _buildRatingSelection(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(5, (index) {
        int val = index + 1;
        bool isSel = selectedRating == val;
        return InkWell(
          onTap: () => setState(() => selectedRating = val),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSel
                  ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                  : (isDark ? Colors.white10 : Colors.white),
              border: Border.all(
                  color: isSel
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).dividerColor.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(children: [
              Text("$val "),
              const Icon(Icons.star, color: Colors.amber, size: 16)
            ]),
          ),
        );
      }),
    );
  }

  Widget _buildDeliveryToggle(bool isDark) {
    return Row(
      children: [
        Expanded(
            child: _buildChoiceChip("مجاني", deliveryType == "Free", isDark,
                () => setState(() => deliveryType = "Free"))),
        const SizedBox(width: 20),
        Expanded(
            child: _buildChoiceChip("مدفوع", deliveryType == "Fee", isDark,
                () => setState(() => deliveryType = "Fee"))),
      ],
    );
  }

  Widget _buildOrderTypeToggle(bool isDark) {
    return Row(
      children: [
        Expanded(
            child: _buildChoiceChip("مباشر", orderType == "Direct", isDark,
                () => setState(() => orderType = "Direct"))),
        const SizedBox(width: 20),
        Expanded(
            child: _buildChoiceChip("حجز", orderType == "Appointment", isDark,
                () => setState(() => orderType = "Appointment"))),
      ],
    );
  }

  Widget _buildChoiceChip(
      String label, bool isSelected, bool isDark, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
              : (isDark ? Colors.white10 : Colors.white),
          border: Border.all(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).dividerColor.withOpacity(0.1)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(label,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : (isDark ? Colors.white70 : Colors.black))),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
            child: ElevatedButton(
                onPressed: () => context.pop(4),
                child: const Text("تطبيق",
                    style:
                        TextStyle(color: Colors.white, fontFamily: 'Cairo')))),
        const SizedBox(width: 15),
        TextButton(
          onPressed: () {
            setState(() {
              selectedRating = 4;
              deliveryType = "Free";
              distance = 50.0;
            });
            context.pop(0);
          },
          child: const Text("إعادة ضبط",
              style: TextStyle(color: Colors.red, fontFamily: 'Cairo')),
        ),
      ],
    );
  }
}
