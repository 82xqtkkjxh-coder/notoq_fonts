

enum TextScript {
  arabic,
  latin,
  mixed,
  neutral,
}

enum TextDirectionHint {
  rightToLeft,
  leftToRight,
  mixed,
  neutral,
}

class NotoqFonts {
  NotoqFonts._();

  static const String arabic = 'NotoSansArabic';
}

class NotoqAnalysis {
  final String text;
  final TextScript script;
  final TextDirectionHint direction;

  final int arabicCharacters;
  final int latinCharacters;
  final int digitCharacters;
  final int totalCharacters;

  final bool containsUrl;
  final bool containsEmail;
  final bool containsCurrency;

  final List<String> suggestions;

  const NotoqAnalysis({
    required this.text,
    required this.script,
    required this.direction,
    required this.arabicCharacters,
    required this.latinCharacters,
    required this.digitCharacters,
    required this.totalCharacters,
    required this.containsUrl,
    required this.containsEmail,
    required this.containsCurrency,
    required this.suggestions,
  });
}

class Notoq {
  Notoq._();

  static NotoqAnalysis analyze(String text) {
    int arabic = 0;
    int latin = 0;
    int digits = 0;

    for (final rune in text.runes) {
      if (_isDigit(rune)) {
        digits++;
      } else if (_isArabic(rune)) {
        arabic++;
      } else if (_isLatin(rune)) {
        latin++;
      }
    }

    final script = arabic > 0 && latin > 0
        ? TextScript.mixed
        : arabic > 0
            ? TextScript.arabic
            : latin > 0
                ? TextScript.latin
                : TextScript.neutral;

    final direction = _detectDirection(arabic, latin);

    final containsUrl = RegExp(
      r'(https?:\/\/|www\.)[^\s\])]+',
      caseSensitive: false,
    ).hasMatch(text);

    final containsEmail = RegExp(
      r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
      caseSensitive: false,
    ).hasMatch(text);

    final containsCurrency = RegExp(
      r'(\d+\s?(USD|YER|SAR|EUR|\$|€|ريال|دولار))',
      caseSensitive: false,
    ).hasMatch(text);

    final suggestions = <String>[];

    if (script == TextScript.mixed) {
      suggestions.add('Test Arabic and English text together.');
    }

    if (containsUrl) {
      suggestions.add('Check URL direction inside Arabic text.');
    }

    if (containsEmail) {
      suggestions.add('Check email direction inside mixed text.');
    }

    if (containsCurrency) {
      suggestions.add('Check currency and number ordering.');
    }

    if (arabic > 0 && digits > 0) {
      suggestions.add('Test number placement inside Arabic sentences.');
    }

    if (text.trim().isEmpty) {
      suggestions.add('The text is empty.');
    }

    return NotoqAnalysis(
      text: text,
      script: script,
      direction: direction,
      arabicCharacters: arabic,
      latinCharacters: latin,
      digitCharacters: digits,
      totalCharacters: text.runes.length,
      containsUrl: containsUrl,
      containsEmail: containsEmail,
      containsCurrency: containsCurrency,
      suggestions: List.unmodifiable(suggestions),
    );
  }

  static TextDirectionHint _detectDirection(int arabic, int latin) {
    if (arabic > 0 && latin > 0) {
      return TextDirectionHint.mixed;
    }
    if (arabic > 0) {
      return TextDirectionHint.rightToLeft;
    }
    if (latin > 0) {
      return TextDirectionHint.leftToRight;
    }
    return TextDirectionHint.neutral;
  }

  static bool _isArabic(int rune) {
    return (rune >= 0x0600 && rune <= 0x06FF) ||
        (rune >= 0x0750 && rune <= 0x077F) ||
        (rune >= 0x08A0 && rune <= 0x08FF) ||
        (rune >= 0xFB50 && rune <= 0xFDFF) ||
        (rune >= 0xFE70 && rune <= 0xFEFF);
  }

  static bool _isLatin(int rune) {
    return (rune >= 0x0041 && rune <= 0x005A) ||
        (rune >= 0x0061 && rune <= 0x007A);
  }

  static bool _isDigit(int rune) {
    return (rune >= 0x0030 && rune <= 0x0039) ||
        (rune >= 0x0660 && rune <= 0x0669) ||
        (rune >= 0x06F0 && rune <= 0x06F9);
  }
}