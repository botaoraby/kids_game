import 'package:flutter/material.dart';

import '../data/curriculum_data.dart';
import 'exam_screen.dart';

class ScienceBookletExamScreen extends StatelessWidget {
  const ScienceBookletExamScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('امتحان العلوم'),
          actions: [
            IconButton(
              tooltip: 'ابدأ التحدي التفاعلي',
              icon: const Icon(Icons.quiz_rounded),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ExamScreen(
                      grade: ExamQuestion.grade4Name,
                      term: ExamQuestion.term1Name,
                      initialSubject: 'Science',
                      initialExamType: 'final',
                    ),
                  ),
                );
              },
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.menu_book_rounded), text: 'الأسئلة'),
              Tab(icon: Icon(Icons.fact_check_rounded), text: 'نموذج الإجابة'),
            ],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Text(
                  'صفحات الملزمة بالترتيب الأصلي، ونموذج الإجابة في قسم منفصل.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    _BookletPageSection(firstPage: 1, pageCount: 25),
                    _BookletPageSection(firstPage: 26, pageCount: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookletPageSection extends StatefulWidget {
  final int firstPage;
  final int pageCount;

  const _BookletPageSection({
    required this.firstPage,
    required this.pageCount,
  });

  @override
  State<_BookletPageSection> createState() => _BookletPageSectionState();
}

class _BookletPageSectionState extends State<_BookletPageSection> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _assetForPage(int index) {
    final pageNumber = widget.firstPage + index;
    return 'assets/images/science_booklet/page_${pageNumber.toString().padLeft(2, '0')}.jpg';
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  void _showZoomedPage() {
    final asset = _assetForPage(_currentPage);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: Text('تكبير الصفحة ${_currentPage + 1}'),
            leading: IconButton(
              tooltip: 'إغلاق',
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Image.asset(
                asset,
                key: ValueKey(
                    'science-booklet-zoom-${widget.firstPage + _currentPage}'),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                key: const ValueKey('science-booklet-previous-page'),
                tooltip: 'الصفحة السابقة',
                onPressed: _currentPage == 0
                    ? null
                    : () => _goToPage(_currentPage - 1),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              Text(
                '${_currentPage + 1} / ${widget.pageCount}',
                key: const ValueKey('science-booklet-page-count'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              IconButton(
                tooltip: 'تكبير الصفحة',
                onPressed: _showZoomedPage,
                icon: const Icon(Icons.zoom_in_rounded),
              ),
              IconButton(
                key: const ValueKey('science-booklet-next-page'),
                tooltip: 'الصفحة التالية',
                onPressed: _currentPage == widget.pageCount - 1
                    ? null
                    : () => _goToPage(_currentPage + 1),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            key: PageStorageKey<String>(
              'science-booklet-${widget.firstPage}',
            ),
            controller: _pageController,
            itemCount: widget.pageCount,
            onPageChanged: (page) => setState(() => _currentPage = page),
            itemBuilder: (context, index) {
              final pageNumber = widget.firstPage + index;
              return Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                child: Image.asset(
                  _assetForPage(index),
                  key: ValueKey(
                    'science-booklet-page-${pageNumber.toString().padLeft(2, '0')}',
                  ),
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Text('تعذر تحميل صفحة الملزمة: $error'),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
