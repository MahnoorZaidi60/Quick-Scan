import 'package:flutter/material.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import '../utils/app_colors.dart';
import '../models/scan_model.dart';
import '../services/hive_service.dart';

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScreenshotController _screenshotController = ScreenshotController();
  bool isQRCode = true;

  void _saveCode() async {
    if (_controller.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter some text first")),
      );
      return;
    }

    final newGen = ScanModel(
      code: _controller.text,
      format: isQRCode ? 'QR Code' : 'CODE 128',
      date: DateTime.now(),
      isGenerated: true,
    );

    await HiveService.addScan(newGen);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved to History")),
      );
      FocusScope.of(context).unfocus();
    }
  }

  Future<void> _shareImage() async {
    if (_controller.text.isEmpty) return;

    final directory = await getApplicationDocumentsDirectory();
    final image = await _screenshotController.capture();

    if (image == null) return;

    final imagePath = await File('${directory.path}/qr_code.png').create();
    await imagePath.writeAsBytes(image);

    await Share.shareXFiles(
      [XFile(imagePath.path)],
      text: 'Created with QuickScan',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Generate Code", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => isQRCode = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isQRCode ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "QR Code",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isQRCode ? Colors.white : Colors.black54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => isQRCode = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !isQRCode ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "Barcode",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: !isQRCode ? Colors.white : Colors.black54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),


            Center(
              child: Screenshot(
                controller: _screenshotController,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: _controller.text.isEmpty
                      ? SizedBox(
                    height: 200,
                    width: 200,
                    child: Center(
                      child: Icon(
                        isQRCode ? Icons.qr_code_2 : Icons.bar_chart,
                        size: 80,
                        color: Colors.grey.shade300,
                      ),
                    ),
                  )
                      : BarcodeWidget(
                    barcode: isQRCode ? Barcode.qrCode() : Barcode.code128(),
                    data: _controller.text,
                    width: 200,
                    height: 200,
                    color: Colors.black,
                    backgroundColor: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),


            TextField(
              controller: _controller,
              onChanged: (val) => setState(() {}),
              decoration: InputDecoration(
                hintText: "Enter text or URL here",
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: const Icon(Icons.edit, color: Colors.grey),


                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () {
                    setState(() {
                      _controller.clear();
                    });
                  },
                )
                    : null,
              ),
            ),

            const SizedBox(height: 20),


            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _controller.text.isEmpty ? null : _shareImage,
                    icon: const Icon(Icons.share),
                    label: const Text("Share Image"),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _controller.text.isEmpty ? null : _saveCode,
                    icon: const Icon(Icons.save),
                    label: const Text("Save"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}