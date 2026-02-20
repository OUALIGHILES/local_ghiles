import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// ✅ استيراد مزود سياسة الخصوصية
import 'package:app2030/features/customer/home/presentation/providers/home_providers.dart';

class PrivacyPolicyPage extends ConsumerWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ مراقبة سياسة الخصوصية من المزود
    final policyAsync = ref.watch(privacyPolicyProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("سياسة الخصوصية",
              style:
                  TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
          centerTitle: true,
        ),
        body: policyAsync.when(
          data: (policy) {
            if (policy == null) {
              return const Center(
                child: Text("لا توجد سياسة خصوصية حالياً",
                    style: TextStyle(fontFamily: 'Cairo', color: Colors.grey)),
              );
            }
            
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(policy['title_ar'] ?? 'سياسة الخصوصية',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo')),
                  const SizedBox(height: 15),
                  Text(
                    policy['content_ar'] ?? '',
                    style: const TextStyle(
                        fontSize: 14,
                        height: 1.8,
                        fontFamily: 'Cairo',
                        color: Colors.grey),
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (err, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text("فشل التحميل: $err",
                  style: TextStyle(color: Colors.red.shade400, fontFamily: 'Cairo')),
            ),
          ),
        ),
      ),
    );
  }
}
