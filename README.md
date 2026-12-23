Notoq Fonts
Notoq Fonts is a Flutter typography package designed to make Arabic text styling easier and provide basic text analysis for Arabic and English content.
Features
	•	Arabic typography using Noto Sans Arabic.
	•	Five font weights:
	•	Regular (400)
	•	Medium (500)
	•	SemiBold (600)
	•	Bold (700)
	•	Black (900)
	•	Arabic, Latin, mixed, and neutral script detection.
	•	Text direction analysis.
	•	Arabic, Latin, and digit character counting.
	•	URL, email, and currency detection.
	•	Text analysis suggestions.
Getting started
Add the package to your Flutter project:
flutter pub add notoq_fonts
Import the package:
import 'package:notoq_fonts/notoq_fonts.dart';
Usage
1. Apply Arabic font
Text(
  'مرحبا بالعالم',
  style: TextStyle(
    fontFamily: NotoqFonts.arabic,
    fontSize: 24,
  ),
)
2. Analyze text
final result = Notoq.analyze('مرحبا Hello 123');

print(result.script);
print(result.direction);
print(result.arabicCharacters);
print(result.latinCharacters);
print(result.digitCharacters);
print(result.totalCharacters);
3. Detect content
final result = Notoq.analyze(
  'Visit https://example.com',
);

print(result.containsUrl);
print(result.containsEmail);
print(result.containsCurrency);
Example App
The /example directory contains a Flutter demonstration app featuring:
	•	Arabic and English language selection.
	•	Live typography previews.
	•	Five font weight previews.
	•	Adjustable font size.
	•	Text Analyzer.
	•	Text history and navigation.
To run the example:
cd example
flutter pub get
flutter run
Fonts and License
Notoq Fonts includes Noto Sans Arabic font files in multiple weights.
See the OFL.txt file included with the package for font licensing information.
Testing
Run the package tests from the root directory:
flutter test
Check code quality:
flutter analyze
Project
Notoq Fonts is a Flutter package project focused on Arabic and English typography and text analysis.