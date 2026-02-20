import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app2030/core/routing/route_paths.dart';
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
  String _selectedCategory = "all";

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final productsAsync = ref.watch(merchantProductsProvider);
    final categoriesAsync = ref.watch(merchantCategoriesProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            isDark ? const Color(0xFF121212) : const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          elevation: 0.5,
          actions: [
            IconButton(
                icon: Icon(Icons.search,
                    color: isDark ? Colors.white70 : Colors.grey),
                onPressed: () {}),
            const SizedBox(width: 8),
            _buildAddNewButton(context, isDark),
            const SizedBox(width: 16),
          ],
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios,
                color: isDark ? Colors.white : Colors.black, size: 20),
            onPressed: () => context.pop(),
          ),
          title: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              dropdownColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
              value: _currentView,
              icon: Icon(Icons.keyboard_arrow_down,
                  color: isDark ? Colors.white : Colors.black, size: 20),
              onChanged: (String? newValue) {
                setState(() => _currentView = newValue!);
              },
              items: <String>['المنتجات', 'التصنيفات']
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value,
                      style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                          fontSize: 16)),
                );
              }).toList(),
            ),
          ),
          centerTitle: true,
        ),
        body: productsAsync.when(
          data: (products) {
            // Filter by category if selected
            final filteredProducts = _selectedCategory == "all"
                ? products
                : products.where((p) => p.category == _selectedCategory).toList();

            return _currentView == "المنتجات"
                ? _buildProductsView(filteredProducts, isDark)
                : _buildCategoriesView(products, isDark);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 40, color: Colors.red),
                  const SizedBox(height: 10),
                  Text("فشل تحميل المنتجات: $err",
                      style: TextStyle(
                          color: Colors.red.shade400, fontFamily: 'Cairo')),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      ref.invalidate(merchantProductsProvider);
                    },
                    child: const Text("إعادة المحاولة",
                        style: TextStyle(fontFamily: 'Cairo')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductsView(List<ProductModel> products, bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      physics: const BouncingScrollPhysics(),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: _buildProductCard(
              context: context,
              product: products[index],
              isDark: isDark),
        );
      },
    );
  }

  Widget _buildCategoriesView(List<ProductModel> products, bool isDark) {
    // Extract unique categories from products
    final categories = products.map((p) => p.category).toSet().toList();
    final categoryCounts = <String, int>{};
    for (var product in products) {
      categoryCounts[product.category] = (categoryCounts[product.category] ?? 0) + 1;
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      physics: const BouncingScrollPhysics(),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final count = categoryCounts[category] ?? 0;
        final categoryProducts = products.where((p) => p.category == category).toList();
        final availableCount = categoryProducts.where((p) => p.isAvailable).length;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
            ],
            border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.05)
                    : Colors.grey.shade100),
          ),
          child: Row(
            children: [
              PopupMenuButton<String>(
                color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                icon: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: const Color(0xFF4CAF50).withOpacity(0.3))),
                  child: const Icon(Icons.more_horiz,
                      color: Color(0xFF4CAF50), size: 20),
                ),
                onSelected: (value) {
                  if (value == "delete") {
                    _showDeleteCategoryDialog(category, categoryProducts);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                      value: "delete",
                      child: Row(children: [
                        const Icon(Icons.delete_outline,
                            color: Colors.red, size: 18),
                        const SizedBox(width: 8),
                        Text("إخفاء التصنيف",
                            style: TextStyle(
                                color: Colors.red, fontFamily: 'Cairo'))
                      ])),
                ],
              ),
              const SizedBox(width: 8),
              Switch(
                value: availableCount > 0,
                activeColor: const Color(0xFF4CAF50),
                onChanged: (val) {
                  // Toggle all products in this category
                  for (var product in categoryProducts) {
                    _toggleProductAvailability(product.id, val);
                  }
                },
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category,
                      style: TextStyle(
                          fontSize: 15,
                          color: isDark ? Colors.white : Colors.black,
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w600)),
                  Text("$availableCount من $count منتجات متاحة",
                      style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white60 : Colors.grey,
                          fontFamily: 'Cairo')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAddNewButton(BuildContext context, bool isDark) {
    return PopupMenuButton<String>(
      color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
      offset: const Offset(0, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      onSelected: (value) {
        if (value == "product") {
          _showAddProductBottomSheet(context);
        } else if (value == "category") {
          _showAddCategoryBottomSheet(context);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
            color: const Color(0xFF4CAF50),
            borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: const [
            Text("أضف جديد",
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                    fontSize: 13)),
            SizedBox(width: 6),
            Icon(Icons.add, color: Colors.white, size: 18),
          ],
        ),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(
            value: "product",
            child: Row(children: [
              const Icon(Icons.fastfood_outlined, size: 18),
              const SizedBox(width: 8),
              Text("منتج جديد",
                  style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontFamily: 'Cairo'))
            ])),
        PopupMenuItem(
            value: "category",
            child: Row(children: [
              const Icon(Icons.category_outlined, size: 18),
              const SizedBox(width: 8),
              Text("تصنيف جديد",
                  style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontFamily: 'Cairo'))
            ])),
      ],
    );
  }

  void _showAddProductBottomSheet(BuildContext context, {ProductModel? editProduct}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddProductBottomSheet(
        isEditing: editProduct != null,
        editProduct: editProduct,
        onSave: (name, price, desc, category, qty, images) async {
          // Get merchant ID
          final merchantId = await ref.read(currentMerchantIdProvider.future);
          
          if (editProduct != null) {
            // Update existing product
            final updates = {
              'name': name,
              'price': price,
              'description': desc,
              'category': category,
              'stock': qty,
              'images_url': images,
            };
            final success = await SupabaseService.instance.updateProduct(editProduct.id, updates);
            if (success && mounted) {
              ref.invalidate(merchantProductsProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("تم تحديث المنتج بنجاح",
                      style: TextStyle(fontFamily: 'Cairo')),
                  backgroundColor: Colors.green,
                ),
              );
            }
          } else {
            // Add new product
            final newProduct = ProductModel(
              id: '',
              merchantId: merchantId,
              name: name,
              description: desc,
              price: price,
              category: category,
              stock: qty,
              imagesUrl: images,
              isAvailable: true,
              createdAt: DateTime.now(),
            );
            
            final created = await SupabaseService.instance.addProduct(newProduct);
            if (created != null && mounted) {
              ref.invalidate(merchantProductsProvider);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("تم إضافة المنتج بنجاح",
                      style: TextStyle(fontFamily: 'Cairo')),
                  backgroundColor: Colors.green,
                ),
              );
            }
          }
          
          if (mounted) {
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  void _showAddCategoryBottomSheet(BuildContext context, {int? editIndex}) {
    // Categories are now extracted from products automatically
    // This method is kept for future implementation of custom categories
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("التصنيفات تُستخرج تلقائياً من المنتجات",
            style: TextStyle(fontFamily: 'Cairo')),
        backgroundColor: Colors.orange,
      ),
    );
  }

  Widget _buildProductCard(
      {required BuildContext context,
      required ProductModel product,
      required bool isDark}) {
    return Container(
      decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 15,
                  offset: const Offset(0, 5))
          ],
          border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey.shade100)),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                child: Container(
                    height: 180,
                    width: double.infinity,
                    color: isDark
                        ? Colors.white.withOpacity(0.02)
                        : Colors.grey.shade50,
                    child: product.imagesUrl.isNotEmpty
                        ? Image.network(
                            product.imagesUrl[0],
                            height: 120,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.fastfood, size: 50),
                              );
                            },
                          )
                        : Container(
                            color: Colors.grey.shade300,
                            child: const Icon(Icons.fastfood, size: 50),
                          )),
              ),
              Positioned(
                top: 15,
                right: 15,
                child: PopupMenuButton<String>(
                  color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E1E1E).withOpacity(0.8)
                            : Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFF4CAF50).withOpacity(0.5))),
                    child: const Icon(Icons.more_horiz,
                        color: Color(0xFF4CAF50), size: 20),
                  ),
                  onSelected: (value) {
                    if (value == "delete") {
                      _showDeleteProductDialog(product.id);
                    } else if (value == "edit") {
                      _showAddProductBottomSheet(context, editProduct: product);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                        value: "edit",
                        child: Row(children: [
                          const Icon(Icons.edit_outlined, size: 18),
                          const SizedBox(width: 8),
                          Text("تعديل المنتج",
                              style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black,
                                  fontFamily: 'Cairo'))
                        ])),
                    PopupMenuItem(
                        value: "delete",
                        child: Row(children: [
                          const Icon(Icons.delete_outline,
                              color: Colors.red, size: 18),
                          const SizedBox(width: 8),
                          Text("حذف نهائي",
                              style: TextStyle(
                                  color: Colors.red, fontFamily: 'Cairo'))
                        ])),
                  ],
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        product.name,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            fontSize: 17,
                            color: isDark ? Colors.white : Colors.black),
                      ),
                      Text(
                        "${product.price} SAR",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            fontSize: 18,
                            color: Color(0xFF4CAF50)),
                      ),
                    ]),
                Text(
                  product.category,
                  style: const TextStyle(
                      color: Color(0xFF4CAF50),
                      fontSize: 12,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  product.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      height: 1.5),
                ),
                const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider()),
                Row(
                  children: [
                    Switch(
                        value: product.isAvailable,
                        activeColor: const Color(0xFF4CAF50),
                        onChanged: (val) =>
                            _toggleProductAvailability(product.id, val)),
                    const SizedBox(width: 4),
                    Text(
                        product.isAvailable ? "متاح للطلب" : "غير متاح حالياً",
                        style: TextStyle(
                            color: isDark ? Colors.white60 : Colors.black45,
                            fontSize: 12,
                            fontFamily: 'Cairo')),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                          color: product.isAvailable
                              ? const Color(0xFF4CAF50).withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20)),
                      child: Text(
                          product.isAvailable
                              ? "${product.stock} قطعة"
                              : "خارج المخزون",
                          style: TextStyle(
                              color: product.isAvailable
                                  ? const Color(0xFF4CAF50)
                                  : Colors.grey,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                              fontSize: 11)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleProductAvailability(String productId, bool isAvailable) async {
    await SupabaseService.instance.toggleProductAvailability(productId, isAvailable);
    ref.invalidate(merchantProductsProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isAvailable ? "تم تفعيل المنتج" : "تم تعطيل المنتج",
            style: const TextStyle(fontFamily: 'Cairo'),
          ),
          backgroundColor: isAvailable ? Colors.green : Colors.orange,
        ),
      );
    }
  }

  void _showDeleteProductDialog(String productId) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          title: Text("حذف المنتج",
              style: TextStyle(color: isDark ? Colors.white : Colors.black)),
          content: Text("هل أنت متأكد من رغبتك في حذف هذا المنتج نهائياً؟",
              style:
                  TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("إلغاء",
                  style:
                      TextStyle(color: isDark ? Colors.white60 : Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                final success = await SupabaseService.instance.deleteProduct(productId);
                if (success && mounted) {
                  ref.invalidate(merchantProductsProvider);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("تم الحذف بنجاح",
                          style: TextStyle(fontFamily: 'Cairo')),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text("حذف", style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteCategoryDialog(String category, List<ProductModel> products) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          title: const Text("إخفاء التصنيف",
              style: TextStyle(fontFamily: 'Cairo')),
          content: Text(
              "هل تريد إخفاء تصنيف '$category'؟ سيتم تعطيل جميع المنتجات (${products.length}) في هذا التصنيف.",
              style: const TextStyle(fontFamily: 'Cairo')),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("إلغاء")),
            TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  // Disable all products in this category
                  for (var product in products) {
                    await SupabaseService.instance.toggleProductAvailability(product.id, false);
                  }
                  ref.invalidate(merchantProductsProvider);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("تم إخفاء التصنيف و${products.length} منتجات",
                            style: const TextStyle(fontFamily: 'Cairo')),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                },
                child: const Text("إخفاء", style: TextStyle(color: Colors.red))),
          ],
        ),
      ),
    );
  }
}

class AddProductBottomSheet extends StatefulWidget {
  final Function(String, double, String, String, int, List<String>) onSave;
  final bool isEditing;
  final ProductModel? editProduct;

  const AddProductBottomSheet({
    super.key,
    required this.onSave,
    this.isEditing = false,
    this.editProduct,
  });

  @override
  State<AddProductBottomSheet> createState() => _AddProductBottomSheetState();
}

class _AddProductBottomSheetState extends State<AddProductBottomSheet> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _descController;
  late String _selectedCategory;
  late int _quantity;
  List<String> _imagesUrl = [];

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.editProduct?.name ?? "");
    _priceController = TextEditingController(
        text: widget.editProduct?.price.toString() ?? "");
    _descController =
        TextEditingController(text: widget.editProduct?.description ?? "");
    _selectedCategory = widget.editProduct?.category ?? "برغر";
    _quantity = widget.editProduct?.stock ?? 0;
    _imagesUrl = widget.editProduct?.imagesUrl ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 25,
          left: 24,
          right: 24),
      decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    widget.isEditing
                        ? "تعديل تفاصيل المنتج"
                        : "إضافة منتج جديد للمتجر",
                    style: TextStyle(
                        fontSize: 18,
                        color: isDark ? Colors.white : Colors.black,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.bold)),
                IconButton(
                    icon: Icon(Icons.close_rounded,
                        color: isDark ? Colors.white70 : Colors.black),
                    onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 20),
            _buildLabel("اسم المنتج", isDark),
            _buildInput(_nameController, "مثلاً: بيتزا بيبروني وسط", isDark),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      _buildLabel("السعر (ريال)", isDark),
                      _buildInput(_priceController, "25", isDark,
                          keyboardType: TextInputType.number)
                    ])),
                const SizedBox(width: 15),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      _buildLabel("التصنيف", isDark),
                      _buildDropdown(isDark)
                    ])),
              ],
            ),
            const SizedBox(height: 16),
            _buildLabel("وصف المنتج (اختياري)", isDark),
            _buildInput(
                _descController, "أضف تفاصيل المكونات ليرتها العميل...", isDark,
                maxLines: 3),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildLabel("الكمية المتوفرة حالياً", isDark),
                Row(
                  children: [
                    _buildCounterBtn(
                        Icons.add, () => setState(() => _quantity++), isDark),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text("$_quantity",
                            style: TextStyle(
                                fontSize: 18,
                                color: isDark ? Colors.white : Colors.black,
                                fontWeight: FontWeight.bold))),
                    _buildCounterBtn(Icons.remove, () {
                      if (_quantity > 0) setState(() => _quantity--);
                    }, isDark),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 35),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4CAF50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15))),
                onPressed: () {
                  if (_nameController.text.isNotEmpty &&
                      _priceController.text.isNotEmpty) {
                    widget.onSave(
                        _nameController.text,
                        double.tryParse(_priceController.text) ?? 0.0,
                        _descController.text,
                        _selectedCategory,
                        _quantity,
                        _imagesUrl.isEmpty
                            ? ['https://cdn-icons-png.flaticon.com/512/3075/3075977.png']
                            : _imagesUrl);
                    Navigator.pop(context);
                  }
                },
                child: Text(
                    widget.isEditing ? "تحديث المنتج" : "إضافة للمتجر الآن",
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                        fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, bool isDark) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white70 : Colors.black87,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo')),
      );

  Widget _buildInput(TextEditingController controller, String hint, bool isDark,
          {int maxLines = 1, TextInputType? keyboardType}) =>
      TextField(
          controller: controller,
          maxLines: maxLines,
          textAlign: TextAlign.right,
          keyboardType: keyboardType,
          style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontFamily: 'Cairo',
              fontSize: 14),
          decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                  color: isDark ? Colors.white38 : Colors.grey, fontSize: 13),
              filled: true,
              fillColor:
                  isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none)));

  Widget _buildDropdown(bool isDark) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
            color:
                isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(15)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            isExpanded: true,
            dropdownColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
            value: _selectedCategory,
            items: [
              "برغر",
              "بيتزا",
              "المشروبات الباردة",
              "الوجبات الرئيسية",
              "الحلويات"
            ]
                .map((String val) => DropdownMenuItem(
                    value: val,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(val,
                          style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                              fontFamily: 'Cairo',
                              fontSize: 13)),
                    )))
                .toList(),
            onChanged: (val) => setState(() => _selectedCategory = val!),
          ),
        ),
      );

  Widget _buildCounterBtn(IconData icon, VoidCallback onTap, bool isDark) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: const Color(0xFF4CAF50), size: 22)),
      );
}
