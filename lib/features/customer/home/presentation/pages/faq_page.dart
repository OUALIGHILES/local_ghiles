import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
// ✅ استيراد مزود الأسئلة الشائعة
import 'package:app2030/features/customer/home/presentation/providers/home_providers.dart';

class FAQPage extends ConsumerWidget {
  const FAQPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const Color brandGreen = Color(0xFF4CAF50);
    
    // ✅ مراقبة الأسئلة الشائعة من المزود
    final faqsAsync = ref.watch(faqsProvider);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
          title: const Text("الأسئلة الشائعة",
              style:
                  TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
          centerTitle: true,
        ),
        body: faqsAsync.when(
          data: (faqs) {
            if (faqs.isEmpty) {
              return const Center(
                child: Text("لا توجد أسئلة شائعة حالياً",
                    style: TextStyle(fontFamily: 'Cairo', color: Colors.grey)),
              );
            }
            
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Icon(Icons.quiz_outlined, size: 80, color: brandGreen),
                const SizedBox(height: 20),
                Text(
                  "كيف يمكننا مساعدتك اليوم؟",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Cairo',
                      color: isDark ? Colors.white : Colors.black87),
                ),
                const SizedBox(height: 30),
                ...faqs.map((faq) => Container(
                      margin: const EdgeInsets.only(bottom: 15),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                            color: isDark ? Colors.grey[800]! : Colors.grey[200]!),
                      ),
                      child: ExpansionTile(
                        iconColor: brandGreen,
                        collapsedIconColor: Colors.grey,
                        shape: const Border(),
                        title: Text(faq['question_ar'] ?? '',
                            style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Text(faq['answer_ar'] ?? '',
                                style: const TextStyle(
                                    fontFamily: 'Cairo',
                                    color: Colors.grey,
                                    fontSize: 13,
                                    height: 1.6)),
                          ),
                        ],
                      ),
                    )),
              ],
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (err, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text("فشل تحميل الأسئلة: $err",
                  style: TextStyle(color: Colors.red.shade400, fontFamily: 'Cairo')),
            ),
          ),
        ),
      ),
    );
  }
}
