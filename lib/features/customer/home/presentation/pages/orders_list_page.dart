import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:app2030/core/routing/route_paths.dart';
import 'package:app2030/main.dart';
// ✅ استيراد مزود الطلبات الحقيقي
import 'package:app2030/features/customer/home/presentation/providers/home_providers.dart';
import 'package:app2030/features/customer/home/presentation/providers/orders_provider.dart';

class OrdersListPage extends ConsumerWidget {
  const OrdersListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    // ✅ الحصول على المستخدم الحالي (مؤقتاً نستخدم ID تجريبي حتى تطبيق المصادقة)
    // ملاحظة: عند تطبيق المصادقة، استبدل هذا بـ auth.uid()
    final currentUserId = '00000000-0000-0000-0000-000000000001'; // سيتم استبداله بـ auth.uid() عند تطبيق المصادقة
    
    // ✅ مراقبة الطلبات الحقيقية من المزود
    final ordersAsync = ref.watch(userOrdersProvider(currentUserId));

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          elevation: 0.5,
          title: const Text(
            "طلباتي",
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Cairo'),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: ordersAsync.when(
          data: (orders) {
            if (orders.isEmpty) {
              return _buildEmptyState(context);
            }
            
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...orders.map((order) => _buildOrderCardFromMap(context, order, isDark)),
              ],
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (err, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 40, color: Colors.red),
                  const SizedBox(height: 10),
                  Text("فشل تحميل الطلبات: $err",
                      style: TextStyle(color: Colors.red.shade400, fontFamily: 'Cairo')),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      ref.invalidate(userOrdersProvider(currentUserId));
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

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          Text("لا توجد طلبات بعد",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                  color: Colors.grey.shade500)),
          const SizedBox(height: 10),
          Text("ابدأ التسوق الآن!",
              style: TextStyle(
                  fontSize: 14,
                  fontFamily: 'Cairo',
                  color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  // ✅ بناء بطاقة الطلب من الموديل الحقيقي (القادم من السلة)
  Widget _buildOrderCardFromModel(
      BuildContext context, OrderModel order, bool isDark) {
    final data = {
      "id": order.id,
      "storeName": order.storeName,
      "status": order.status,
      "statusColor": Colors.orange, // لون افتراضي للطلبات الجديدة
      "date": "${order.date.year}-${order.date.month}-${order.date.day}",
      "price": "${order.totalAmount} SAR",
      "amount": order.totalAmount,
      "type": "طلب من السلة",
      "items": "منتجات السلة"
    };
    return _buildOrderCardFromMap(context, data, isDark);
  }

  Widget _buildOrderCardFromMap(
      BuildContext context, Map<String, dynamic> order, bool isDark) {
    return InkWell(
      onTap: () {
        final chatData = {
          'orderId': order['id'],
          'storeName': order['storeName'],
          'orderType': order['type'],
          'orderTime': order['date'],
          'totalAmount': order['amount'],
          'orderStatus': order['status'],
        };
        context.push(RoutePaths.chat, extra: chatData);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .primary
                          .withOpacity(0.1),
                      child: Icon(Icons.receipt_long,
                          color: Theme.of(context).colorScheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order['storeName'],
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                fontFamily: 'Cairo')),
                        Text(order['id'],
                            style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                                fontFamily: 'Cairo')),
                      ],
                    ),
                  ],
                ),
                _buildStatusBadge(order['status'], order['statusColor']),
              ],
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(thickness: 0.5),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined,
                        size: 14, color: Colors.grey),
                    const SizedBox(width: 5),
                    Text("${order['items']} | ${order['date']}",
                        style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontFamily: 'Cairo')),
                  ],
                ),
                Text(
                  order['price'],
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 15,
                      fontFamily: 'Cairo'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 11,
            fontFamily: 'Cairo'),
      ),
    );
  }
}
