import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class _ConnectQuestion {
  final String text;
  final List<String> choices;
  final int answer;
  final String explanation;

  const _ConnectQuestion({
    required this.text,
    required this.choices,
    required this.answer,
    required this.explanation,
  });
}

const _connectQuestions = <_ConnectQuestion>[
  _ConnectQuestion(
    text: 'What is the Paralympic Games?',
    choices: [
      'A competition for athletes with disabilities',
      'A football match',
      'A swimming lesson',
      'A school trip',
    ],
    answer: 0,
    explanation:
        'The Paralympic Games are an international competition for athletes with disabilities.',
  ),
  _ConnectQuestion(
    text: 'How often does the Paralympic Games take place?',
    choices: [
      'Every year',
      'Every two years',
      'Every four years',
      'Every month'
    ],
    answer: 2,
    explanation: 'The Paralympic Games take place every four years.',
  ),
  _ConnectQuestion(
    text: 'Which of these is a fossil fuel?',
    choices: ['Sunlight', 'Natural gas', 'Wind', 'Water'],
    answer: 1,
    explanation: 'Natural gas is one of the fossil fuels.',
  ),
  _ConnectQuestion(
    text: 'Where do we live?',
    choices: ['In a city', 'In a zoo', 'At school', 'In a museum'],
    answer: 0,
    explanation: 'A person can live in a city.',
  ),
  _ConnectQuestion(
    text: 'Who do we usually live with?',
    choices: ['Our family', 'Our teacher', 'A spider', 'A pilot'],
    answer: 0,
    explanation: 'We usually live with our family.',
  ),
  _ConnectQuestion(
    text: 'Where can people go for sports?',
    choices: ['Sports club', 'A well', 'A port', 'A factory'],
    answer: 0,
    explanation: 'People can go to a sports club for sports.',
  ),
  _ConnectQuestion(
    text: 'Which word means to give your ideas and feelings to the team?',
    choices: ['Share', 'Hide', 'Stop', 'Remove'],
    answer: 0,
    explanation: 'Share means to give ideas or feelings with others.',
  ),
  _ConnectQuestion(
    text: 'Nubian dancing is lively and:',
    choices: ['colorful', 'quiet', 'slow', 'dangerous'],
    answer: 0,
    explanation: 'Nubian dancing is lively and colorful.',
  ),
  _ConnectQuestion(
    text: 'Which system do we use when we eat?',
    choices: ['Digestive', 'Respiratory', 'Muscular', 'Nervous'],
    answer: 0,
    explanation: 'We use the digestive system when we eat.',
  ),
  _ConnectQuestion(
    text: 'The person who drives a ship is the:',
    choices: ['captain', 'farmer', 'teacher', 'scribe'],
    answer: 0,
    explanation: 'The captain drives and controls the ship.',
  ),
  _ConnectQuestion(
    text: 'Invertebrates do not have:',
    choices: ['backbones', 'bodies', 'legs', 'shells'],
    answer: 0,
    explanation: 'Invertebrates do not have backbones.',
  ),
  _ConnectQuestion(
    text: 'About what percentage of animals are invertebrates?',
    choices: ['70%', '80%', '90%', '50%'],
    answer: 2,
    explanation: 'More than 90 percent of animals are invertebrates.',
  ),
  _ConnectQuestion(
    text: 'Behaving in a way that helps society is called:',
    choices: ['citizenship', 'distance', 'pollution', 'industry'],
    answer: 0,
    explanation: 'Citizenship is behaving in ways that help society.',
  ),
  _ConnectQuestion(
    text: 'What do we call materials that come from nature?',
    choices: ['Natural resources', 'Pictures', 'Games', 'Machines'],
    answer: 0,
    explanation: 'Natural resources are materials from nature.',
  ),
  _ConnectQuestion(
    text: 'When we use our respiratory system, we:',
    choices: ['eat', 'breathe', 'drink', 'sleep'],
    answer: 1,
    explanation: 'The respiratory system helps us breathe.',
  ),
  _ConnectQuestion(
    text: 'Crude oil comes from:',
    choices: ['wells', 'houses', 'walls', 'forests'],
    answer: 0,
    explanation: 'Crude oil is taken from oil wells.',
  ),
  _ConnectQuestion(
    text: 'Plastic is made from:',
    choices: ['petroleum', 'wood', 'stone', 'glass'],
    answer: 0,
    explanation: 'Plastic is made from petroleum.',
  ),
  _ConnectQuestion(
    text: 'Water is a:',
    choices: [
      'renewable resource',
      'non-renewable resource',
      'metal',
      'fossil fuel'
    ],
    answer: 0,
    explanation: 'Water is a renewable natural resource.',
  ),
  _ConnectQuestion(
    text: 'Which word completes: “I ___ to the club yesterday.”?',
    choices: ['go', 'goes', 'went', 'going'],
    answer: 2,
    explanation: 'Went is the past form of go.',
  ),
  _ConnectQuestion(
    text: 'Scribes wrote using:',
    choices: ['hieroglyphs', 'Arabic', 'English', 'numbers only'],
    answer: 0,
    explanation: 'Ancient Egyptian scribes wrote in hieroglyphs.',
  ),
  _ConnectQuestion(
    text: 'How many governorates are in Egypt?',
    choices: ['15', '25', '27', '30'],
    answer: 2,
    explanation: 'Egypt has 27 governorates.',
  ),
  _ConnectQuestion(
    text: 'Aya Ayman Abbas is a swimming:',
    choices: ['swimmer', 'champion', 'player', 'coach'],
    answer: 1,
    explanation: 'Aya Ayman Abbas is a swimming champion.',
  ),
  _ConnectQuestion(
    text: 'Ahmed Abdel Fattah plays sitting:',
    choices: ['volleyball', 'football', 'basketball', 'hockey'],
    answer: 0,
    explanation: 'Ahmed Abdel Fattah plays sitting volleyball.',
  ),
  _ConnectQuestion(
    text: 'A predator is an animal that:',
    choices: [
      'is eaten by another animal',
      'hunts and eats other animals',
      'cannot move',
      'only eats plants'
    ],
    answer: 1,
    explanation: 'A predator hunts and eats other animals.',
  ),
  _ConnectQuestion(
    text: 'Which of these is a secondary color?',
    choices: ['Red', 'Purple', 'Blue', 'Yellow'],
    answer: 1,
    explanation: 'Purple is a secondary color.',
  ),
  _ConnectQuestion(
    text: 'Vertebrates are animals with:',
    choices: ['a backbone', 'eight legs', 'a beak', 'gills only'],
    answer: 0,
    explanation: 'Vertebrates are animals that have a backbone.',
  ),
  _ConnectQuestion(
    text: 'A violin is a:',
    choices: [
      'wind instrument',
      'string instrument',
      'glass instrument',
      'brass instrument'
    ],
    answer: 1,
    explanation: 'The violin is a string instrument.',
  ),
  _ConnectQuestion(
    text: 'Fossil fuel is:',
    choices: [
      'a renewable resource',
      'a material burned for energy',
      'a kind of plant',
      'a kind of animal'
    ],
    answer: 1,
    explanation: 'Fuel is a material burned to produce energy.',
  ),
  _ConnectQuestion(
    text: 'Which animals are the only mammals that can fly?',
    choices: ['Cats', 'Bats', 'Rats', 'Dogs'],
    answer: 1,
    explanation: 'Bats are the only mammals that can fly.',
  ),
  _ConnectQuestion(
    text: 'Reptiles are:',
    choices: ['warm-blooded', 'cold-blooded', 'invertebrates', 'mammals'],
    answer: 1,
    explanation: 'Reptiles are cold-blooded animals.',
  ),
  _ConnectQuestion(
    text: 'Fish take in oxygen through their:',
    choices: ['bills', 'gills', 'hills', 'fins'],
    answer: 1,
    explanation: 'Fish take in oxygen through their gills.',
  ),
  _ConnectQuestion(
    text: 'Natural gas is:',
    choices: [
      'a renewable resource',
      'a non-renewable resource',
      'sunlight',
      'wind'
    ],
    answer: 1,
    explanation: 'Natural gas is a non-renewable fossil fuel.',
  ),
  _ConnectQuestion(
    text: 'People will use robots:',
    choices: [
      'on farms, in factories, and in schools',
      'only in zoos',
      'only in cars',
      'only at home'
    ],
    answer: 0,
    explanation: 'Robots will be used on farms, in factories, and in schools.',
  ),
  _ConnectQuestion(
    text: 'UX is short for:',
    choices: [
      'User Experience',
      'Unique Energy',
      'United Exam',
      'Urban Exchange'
    ],
    answer: 0,
    explanation: 'UX means User Experience.',
  ),
  _ConnectQuestion(
    text: 'For the best search results, use:',
    choices: [
      'specific words',
      'common words',
      'many names',
      'personal information'
    ],
    answer: 0,
    explanation: 'Specific words produce better and safer search results.',
  ),
  _ConnectQuestion(
    text: 'Which animal can fly very fast?',
    choices: ['A dragonfly', 'A snail', 'A spider', 'A sheep'],
    answer: 0,
    explanation: 'A dragonfly can fly very fast.',
  ),
  _ConnectQuestion(
    text: 'Mammals feed their babies with:',
    choices: ['milk', 'water', 'sand', 'stones'],
    answer: 0,
    explanation: 'Mammals feed their babies with milk.',
  ),
  _ConnectQuestion(
    text: 'The only mammal that can fly is:',
    choices: ['the whale', 'the bat', 'the seal', 'the cat'],
    answer: 1,
    explanation: 'The bat is the only mammal that can fly.',
  ),
  _ConnectQuestion(
    text: 'The Braille code is used by people who:',
    choices: ['cannot see', 'cannot hear', 'cannot walk', 'cannot speak'],
    answer: 0,
    explanation: 'Blind people use Braille to read through touch.',
  ),
  _ConnectQuestion(
    text: 'Who invented Braille?',
    choices: ['Louis Braille', 'Jack', 'Louis Pasteur', 'Ahmed Zewail'],
    answer: 0,
    explanation: 'Louis Braille invented the Braille code.',
  ),
];

class ConnectPlusRevisionScreen extends StatefulWidget {
  const ConnectPlusRevisionScreen({super.key});

  @override
  State<ConnectPlusRevisionScreen> createState() =>
      _ConnectPlusRevisionScreenState();
}

class _ConnectPlusRevisionScreenState extends State<ConnectPlusRevisionScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final PdfViewerController _pdfController = PdfViewerController();
  int _questionIndex = 0;
  int? _selectedAnswer;
  int _correctAnswers = 0;
  bool _answered = false;
  bool _finished = false;

  static const _assetPath = 'assets/data/Connect Plus G4.pdf';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _chooseAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (index == _connectQuestions[_questionIndex].answer) {
        _correctAnswers++;
      }
    });
  }

  void _nextQuestion() {
    if (_questionIndex == _connectQuestions.length - 1) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _questionIndex++;
      _selectedAnswer = null;
      _answered = false;
    });
  }

  void _restart() {
    setState(() {
      _questionIndex = 0;
      _selectedAnswer = null;
      _correctAnswers = 0;
      _answered = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect Plus 4 • Final Revision'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(icon: Icon(Icons.quiz_rounded), text: 'الأسئلة والتصحيح'),
            Tab(icon: Icon(Icons.menu_book_rounded), text: 'الملزمة PDF'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabs,
          children: [
            _buildExam(),
            SfPdfViewer.asset(
              _assetPath,
              controller: _pdfController,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExam() {
    if (_finished) {
      final percentage =
          (_correctAnswers * 100 / _connectQuestions.length).round();
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                percentage >= 80
                    ? '🏆'
                    : percentage >= 50
                        ? '🎉'
                        : '💪',
                style: const TextStyle(fontSize: 72),
              ),
              const SizedBox(height: 12),
              const Text(
                'انتهى الامتحان',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '$_correctAnswers إجابات صحيحة من ${_connectQuestions.length}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text('$percentage%'),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _restart,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة الامتحان'),
              ),
            ],
          ),
        ),
      );
    }

    final question = _connectQuestions[_questionIndex];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        LinearProgressIndicator(
          value: (_questionIndex + 1) / _connectQuestions.length,
        ),
        const SizedBox(height: 10),
        Text(
          'السؤال ${_questionIndex + 1} من ${_connectQuestions.length}',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              question.text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < question.choices.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _answerButton(question, i),
          ),
        if (_answered) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _selectedAnswer == question.answer
                  ? Colors.green.withValues(alpha: 0.12)
                  : Colors.red.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '${_selectedAnswer == question.answer ? '✅ إجابة صحيحة' : '❌ إجابة خاطئة'}\n${question.explanation}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: _nextQuestion,
            child: Text(
              _questionIndex == _connectQuestions.length - 1
                  ? 'عرض النتيجة'
                  : 'السؤال التالي',
            ),
          ),
        ],
      ],
    );
  }

  Widget _answerButton(_ConnectQuestion question, int index) {
    Color? color;
    IconData? icon;
    if (_answered) {
      if (index == question.answer) {
        color = Colors.green.withValues(alpha: 0.16);
        icon = Icons.check_circle_rounded;
      } else if (index == _selectedAnswer) {
        color = Colors.red.withValues(alpha: 0.16);
        icon = Icons.cancel_rounded;
      }
    }

    return OutlinedButton(
      onPressed: () => _chooseAnswer(index),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        backgroundColor: color,
        side: BorderSide(
          color: color == null
              ? Theme.of(context).colorScheme.outline
              : (index == question.answer ? Colors.green : Colors.red),
        ),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon,
                color: index == question.answer ? Colors.green : Colors.red),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              question.choices[index],
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
