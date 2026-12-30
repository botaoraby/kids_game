import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ConnectPlusRevisionScreen extends StatelessWidget {
  const ConnectPlusRevisionScreen({super.key});

  static const _assetPath = 'assets/data/Connect Plus G4.pdf';

  @override
  Widget build(BuildContext context) {
    final controller = PdfViewerController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect Plus 4 • Final Revision'),
        actions: [
          IconButton(
            tooltip: 'الصفحة السابقة',
            onPressed: () => controller.jumpToPage(1),
            icon: const Icon(Icons.first_page_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SfPdfViewer.asset(
          _assetPath,
          controller: controller,
        ),
      ),
    );
  }
}
