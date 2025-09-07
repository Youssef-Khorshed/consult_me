import 'package:flutter/material.dart';
import 'package:consult_me/patient/payment/presentation/view/screens/voucher_printing_screen.dart';

class VoucherPrintingExample extends StatelessWidget {
  const VoucherPrintingExample({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Sample voucher data
    final Map<String, dynamic> sampleVoucherData = {
      'invoiceNumber': 'INV-2024-001',
      'date': '2024-01-15',
      'patientName': 'أحمد محمد علي',
      'phone': '+20 123 456 789',
      'doctorName': 'د. سارة أحمد',
      'specialty': 'طب القلب',
      'appointmentTime': '2024-01-15 14:30',
      'appointmentType': 'استشارة عادية',
      'price': '150.00',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('مثال طباعة الفاتورة'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'اضغط على الزر أدناه لفتح شاشة طباعة الفاتورة',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VoucherPrintingScreen(
                      voucherData: sampleVoucherData,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
              child: const Text(
                'فتح شاشة الطباعة',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'يمكنك تعديل إعدادات الطابعة من خلال زر الإعدادات في شاشة الطباعة',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}



