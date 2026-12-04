import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

void main() {
  runApp(const ArabicPrinterApp());
}

class ArabicPrinterApp extends StatelessWidget {
  const ArabicPrinterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'طابعة الهاتف العربية',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String statusMessage = 'اختر ملفاً أو صورة للطباعة مباشرة';

  // دالة اختيار وطباعة ملف PDF أو صورة
  Future<void> pickAndPrintFile({required bool isPdf}) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: isPdf ? FileType.custom : FileType.image,
        allowedExtensions: isPdf ? ['pdf'] : null,
      );

      if (result != null && result.files.single.path != null) {
        File file = File(result.files.single.path!);
        Uint8List fileBytes = await file.readAsBytes();

        setState(() {
          statusMessage = 'جاري تجهيز الملف للطباعة...';
        });

        if (isPdf) {
          // طباعة ملف PDF مباشرة
          await Printing.layoutPdf(
            onLayout: (PdfPageFormat format) async => fileBytes,
            name: result.files.single.name,
          );
        } else {
          // تحويل الصورة إلى صفحة A4 ثم طباعتها
          final doc = pw.Document();
          final image = pw.MemoryImage(fileBytes);
          doc.addPage(
            pw.Page(
              pageFormat: PdfPageFormat.a4,
              build: (pw.Context context) {
                return pw.Center(
                  child: pw.Image(image, fit: pw.BoxFit.contain),
                );
              },
            ),
          );
          await Printing.layoutPdf(
            onLayout: (PdfPageFormat format) async => doc.save(),
            name: 'صورة_مطبوعة',
          );
        }

        setState(() {
          statusMessage = 'تم إرسال الأمر للطابعة بنجاح!';
        });
      }
    } catch (e) {
      setState(() {
        statusMessage = 'حدث خطأ أثناء الطباعة، تأكد من اختيار ملف صالح.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'طابعة الهاتف - مجاني بلا حدود',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.teal.shade700,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.print_rounded, size: 90, color: Colors.teal.shade700),
            const SizedBox(height: 16),
            Text(
              statusMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 35),
            ElevatedButton.icon(
              onPressed: () => pickAndPrintFile(isPdf: true),
              icon: const Icon(Icons.picture_as_pdf, size: 28),
              label: const Text('طباعة ملف PDF', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => pickAndPrintFile(isPdf: false),
              icon: const Icon(Icons.image_rounded, size: 28),
              label: const Text('طباعة صورة (مقاس A4)', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'نسخة عربية مجانية 100% بدون إعلانات\nتعمل عبر Wi-Fi و Bluetooth و USB',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
