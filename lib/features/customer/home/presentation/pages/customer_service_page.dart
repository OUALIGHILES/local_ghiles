import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app2030/main.dart';
// ✅ استيراد مزودات خدمة العملاء
import 'package:app2030/features/customer/home/presentation/providers/home_providers.dart';
import 'package:app2030/core/services/supabase_service.dart';

class CustomerServicePage extends ConsumerStatefulWidget {
  const CustomerServicePage({super.key});

  @override
  ConsumerState<CustomerServicePage> createState() => _CustomerServicePageState();
}

class _CustomerServicePageState extends ConsumerState<CustomerServicePage> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitSupportTicket() async {
    if (_subjectController.text.isEmpty || _messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("الرجاء تعبئة جميع الحقول", style: TextStyle(fontFamily: 'Cairo')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final userId = '00000000-0000-0000-0000-000000000001'; // UUID صالح مؤقتاً

    final ticket = await SupabaseService.instance.createSupportTicket(
      userId: userId,
      subject: _subjectController.text,
      message: _messageController.text,
      category: 'general',
    );

    setState(() => _isLoading = false);

    if (mounted) {
      if (ticket != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("تم إرسال رسالتك بنجاح، سنتواصل معك قريباً", style: TextStyle(fontFamily: 'Cairo')),
            backgroundColor: Colors.green,
          ),
        );
        _subjectController.clear();
        _messageController.clear();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("فشل الإرسال، حاول مرة أخرى", style: TextStyle(fontFamily: 'Cairo')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    const Color brandGreen = Color(0xFF4CAF50);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("خدمة العملاء",
              style:
                  TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold)),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              _buildHeaderIcon(brandGreen),
              const SizedBox(height: 30),

              const Align(
                alignment: Alignment.centerRight,
                child: Text("أرسل لنا رسالة",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo')),
              ),
              const SizedBox(height: 20),

              // نموذج التواصل
              _buildTextField(_subjectController, "الموضوع", Icons.subject, isDark),
              const SizedBox(height: 15),
              _buildTextField(_messageController, "نص الرسالة", Icons.message_outlined, isDark,
                  maxLines: 5),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitSupportTicket,
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandGreen,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text("إرسال الآن",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderIcon(Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(Icons.headset_mic_rounded, size: 60, color: color),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, String hint, IconData icon, bool isDark,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.05),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none),
      ),
    );
  }
}
