class WordItem {
  final String id;
  final String word; // Full word with diacritics / proper case
  final String plainWord; // Plain text for matching
  final String translation; // Arabic or English translation
  final String hint; // Child hint
  final String emoji; // Visual icon
  final int missingIndex; // Index of the hidden letter in plainWord
  final List<String> options; // 4 multiple choice letters for kids
  final String category; // Topic
  final String language; // 'ar' or 'en'
  final String unit; // School curriculum unit


  const WordItem({
    required this.id,
    required this.word,
    required this.plainWord,
    required this.translation,
    required this.hint,
    required this.emoji,
    required this.missingIndex,
    required this.options,
    required this.category,
    required this.language,
    required this.unit,
  });

  String get missingLetter => plainWord[missingIndex];

  String get maskedWord {
    final buffer = StringBuffer();
    for (int i = 0; i < plainWord.length; i++) {
      if (i == missingIndex) {
        buffer.write('_');
      } else {
        buffer.write(plainWord[i]);
      }
    }
    return buffer.toString();
  }
}
