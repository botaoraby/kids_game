import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ConnectPlusGrade1Screen extends StatelessWidget {
  const ConnectPlusGrade1Screen({super.key});

  static const _finalExamsAsset = 'assets/data/Connect Plus 1 Final Exams.pdf';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('نماذج الامتحانات'),
      ),
      body: SafeArea(
        child: SfPdfViewer.asset(_finalExamsAsset),
      ),
    );
  }
}
