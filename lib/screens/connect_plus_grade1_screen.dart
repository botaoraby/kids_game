import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ConnectPlusGrade1Screen extends StatelessWidget {
  const ConnectPlusGrade1Screen({super.key});

  static const _finalExamsAsset = 'assets/data/Connect Plus 1 Final Exams.pdf';
  static const _revisionAsset =
      'assets/data/Connect Plus 1 Final Revision Illustrated.pdf';

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Connect Plus 1 • المراجعة النهائية'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.quiz_rounded), text: 'نماذج الامتحانات'),
              Tab(icon: Icon(Icons.menu_book_rounded), text: 'المذكرة المصورة'),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              SfPdfViewer.asset(_finalExamsAsset),
              SfPdfViewer.asset(_revisionAsset),
            ],
          ),
        ),
      ),
    );
  }
}
