import 'package:flutter_test/flutter_test.dart';
import 'package:notoq_fonts/notoq_fonts.dart';

void main() {
  group('Notoq Text Analyzer', () {
    test('Detects Arabic text', () {
      final result = Notoq.analyze(
        '\u{0645}\u{0631}\u{062D}\u{0628}\u{0627}',
      );
      expect(result.script, TextScript.arabic);
    });

    test('Detects English text', () {
      final result = Notoq.analyze('Hello');
      expect(result.script, TextScript.latin);
    });

    test('Detects mixed text', () {
      final result = Notoq.analyze(
        'Hello \u{0645}\u{0631}\u{062D}\u{0628}\u{0627}',
      );
      expect(result.script, TextScript.mixed);
    });

    test('Detects digits', () {
      final result = Notoq.analyze('123');
      expect(result.digitCharacters, 3);
    });

    test('Detects URLs', () {
      final result = Notoq.analyze('Visit https://example.com');
      expect(result.containsUrl, true);
    });

    test('Detects email addresses', () {
      final result = Notoq.analyze('Contact test@example.com');
      expect(result.containsEmail, true);
    });

    test('Detects currency', () {
      final result = Notoq.analyze('Price 100 USD');
      expect(result.containsCurrency, true);
    });

    test('Handles empty text', () {
      final result = Notoq.analyze('');
      expect(result.totalCharacters, 0);
      expect(result.script, TextScript.neutral);
      expect(result.direction, TextDirectionHint.neutral);
    });

    test('Handles whitespace only', () {
      final result = Notoq.analyze('   ');
      expect(result.script, TextScript.neutral);
      expect(result.direction, TextDirectionHint.neutral);
    });

    test('Detects Arabic-Indic digits', () {
      final result = Notoq.analyze(
        '\u{0661}\u{0662}\u{0663}',
      );
      expect(result.digitCharacters, 3);
    });

    test('Detects English and Arabic with numbers', () {
      final result = Notoq.analyze(
        'Order 123 \u{0645}\u{0631}\u{062D}\u{0628}\u{0627}',
      );
      expect(result.script, TextScript.mixed);
      expect(result.digitCharacters, 3);
    });

    test('Detects Markdown URLs', () {
      final result = Notoq.analyze(
        '[website](https://example.com)',
      );
      expect(result.containsUrl, true);
    });

    test('Detects Arabic right-to-left direction', () {
      final result = Notoq.analyze(
        '\u{0645}\u{0631}\u{062D}\u{0628}\u{0627}',
      );
      expect(result.direction, TextDirectionHint.rightToLeft);
    });

    test('Detects English left-to-right direction', () {
      final result = Notoq.analyze('Hello');
      expect(result.direction, TextDirectionHint.leftToRight);
    });

    test('Detects mixed direction', () {
      final result = Notoq.analyze(
        'Hello \u{0645}\u{0631}\u{062D}\u{0628}\u{0627}',
      );
      expect(result.direction, TextDirectionHint.mixed);
    });

    test('Keeps numbers neutral in direction detection', () {
      final result = Notoq.analyze('12345');
      expect(result.direction, TextDirectionHint.neutral);
    });
  });
}