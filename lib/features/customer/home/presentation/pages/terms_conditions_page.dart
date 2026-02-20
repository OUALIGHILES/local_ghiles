import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// ✅ استيراد مزود الشروط والأحكام
import 'package:app2030/features/customer/home/presentation/providers/home_providers.dart';

class TermsConditionsPage extends ConsumerWidget {
  const TermsConditionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ مراقبة الشروط والأحكام من المزود
    final termsAsync = ref.watch(termsConditionsProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text("الشروط والأحكام",
              style:
                  TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
          centerTitle: true,
        ),
        body: termsAsync.when(
          data: (terms) {
            if (terms == null) {
              return const Center(
                child: Text("لا توجد شروط وأحكام حالياً",
                    style: TextStyle(fontFamily: 'Cairo', color: Colors.grey)),
              );
            }
            
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(terms['title_ar'] ?? 'الشروط والأحكام',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo')),
                  const SizedBox(height: 15),
                  Text(
                    terms['content_ar'] ?? '',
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
