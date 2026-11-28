import 'package:flutter/widgets.dart';

/// Picks the Arabic or English string depending on the game language.
String tr(String language, {required String ar, required String en}) =>
    language == 'en' ? en : ar;

/// Text direction that matches the language of the word being practised.
TextDirection dirFor(String language) =>
    language == 'en' ? TextDirection.ltr : TextDirection.rtl;

/// True when [text] starts with Latin letters (used for mixed exam questions).
bool looksEnglish(String text) {
  for (final r in text.runes) {
    if ((r >= 65 && r <= 90) || (r >= 97 && r <= 122)) return true;
    if (r >= 0x0600 && r <= 0x06FF) return false;
  }
  return false;
}
