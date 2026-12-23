import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notoq_fonts/notoq_fonts.dart';

void main() {
  runApp(const NotoqPreviewApp());
}

class NotoqPreviewApp extends StatelessWidget {
  const NotoqPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notoq Fonts',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F1E8),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF795548),
        ),
      ),
      home: const NotoqHomePage(),
    );
  }
}

class NotoqHomePage extends StatefulWidget {
  const NotoqHomePage({super.key});

  @override
  State<NotoqHomePage> createState() => _NotoqHomePageState();
}

class _NotoqHomePageState extends State<NotoqHomePage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _isArabic = true;
  double _fontSize = 25;

  final List<String> _history = [];
  int _historyIndex = -1;

  String tr(String arabic, String english) {
    return _isArabic ? arabic : english;
  }

  NotoqAnalysis get analysis {
    return Notoq.analyze(_controller.text);
  }

  @override
  void initState() {
    super.initState();
    _controller.addListener(_update);
  }

  void _update() {
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_update);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _saveText() {
    final text = _controller.text.trim();

    if (text.isEmpty) {
      _showMessage(tr('اكتب نصًا أولاً', 'Enter some text first'));
      return;
    }

    setState(() {
      if (_historyIndex < _history.length - 1) {
        _history.removeRange(_historyIndex + 1, _history.length);
      }

      if (_history.isEmpty || _history.last != text) {
        _history.add(text);
      }

      _historyIndex = _history.length - 1;
    });

    _showMessage(tr('تم حفظ النص', 'Text saved'));
  }

  void _previousText() {
    if (_historyIndex <= 0) return;

    setState(() {
      _historyIndex--;
      _controller.text = _history[_historyIndex];
    });
  }

  void _nextText() {
    if (_historyIndex >= _history.length - 1) return;

    setState(() {
      _historyIndex++;
      _controller.text = _history[_historyIndex];
    });
  }

  void _clearHistory() {
    setState(() {
      _history.clear();
      _historyIndex = -1;
    });

    _showMessage(tr('تم مسح السجل', 'History cleared'));
  }

  void _resetText() {
    setState(() {
      _controller.clear();
    });
  }

  Future<void> _copyText() async {
    if (_controller.text.isEmpty) {
      _showMessage(tr('لا يوجد نص لنسخه', 'There is no text to copy'));
      return;
    }

    await Clipboard.setData(
      ClipboardData(text: _controller.text),
    );

    if (!mounted) return;

    _showMessage(tr('تم نسخ النص', 'Text copied'));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _scriptName(TextScript script) {
    switch (script) {
      case TextScript.arabic:
        return tr('عربي فقط', 'Arabic only');
      case TextScript.latin:
        return tr('إنجليزي فقط', 'English only');
      case TextScript.mixed:
        return tr('عربي وإنجليزي', 'Arabic and English');
      case TextScript.neutral:
        return tr('محايد', 'Neutral');
    }
  }

  String _directionName(TextDirectionHint direction) {
    switch (direction) {
      case TextDirectionHint.rightToLeft:
        return tr('من اليمين لليسار', 'Right to left');
      case TextDirectionHint.leftToRight:
        return tr('من اليسار لليمين', 'Left to right');
      case TextDirectionHint.mixed:
        return tr('مختلط', 'Mixed');
      case TextDirectionHint.neutral:
        return tr('غير محدد', 'Neutral');
    }
  }

  String _scriptDescription(TextScript script) {
    switch (script) {
      case TextScript.arabic:
        return tr(
          'تم اكتشاف أحرف عربية فقط في النص.',
          'Only Arabic characters were detected.',
        );
      case TextScript.latin:
        return tr(
          'تم اكتشاف أحرف إنجليزية فقط في النص.',
          'Only Latin characters were detected.',
        );
      case TextScript.mixed:
        return tr(
          'النص يحتوي على أحرف عربية وإنجليزية معًا.',
          'The text contains both Arabic and English characters.',
        );
      case TextScript.neutral:
        return tr(
          'لم يتم اكتشاف أحرف عربية أو إنجليزية.',
          'No Arabic or English letters were detected.',
        );
    }
  }

  String _directionDescription(TextDirectionHint direction) {
    switch (direction) {
      case TextDirectionHint.rightToLeft:
        return tr(
          'الاتجاه المتوقع للكتابة من اليمين إلى اليسار.',
          'The expected writing direction is right to left.',
        );
      case TextDirectionHint.leftToRight:
        return tr(
          'الاتجاه المتوقع للكتابة من اليسار إلى اليمين.',
          'The expected writing direction is left to right.',
        );
      case TextDirectionHint.mixed:
        return tr(
          'النص يحتوي على أحرف من اتجاهين مختلفين.',
          'The text contains characters from two directions.',
        );
      case TextDirectionHint.neutral:
        return tr(
          'لم يتم تحديد اتجاه واضح للنص.',
          'No clear text direction was detected.',
        );
    }
  }

  List<String> _getSuggestions(NotoqAnalysis result) {
    final suggestions = <String>[];

    if (result.text.trim().isEmpty) {
      suggestions.add(
        tr(
          'اكتب نصًا في مربع التجربة لبدء التحليل.',
          'Enter text in the preview box to start analysis.',
        ),
      );
      return suggestions;
    }

    if (result.script == TextScript.mixed) {
      suggestions.add(
        tr(
          'اختبر ظهور العربية والإنجليزية معًا.',
          'Test Arabic and English together.',
        ),
      );
    }

    if (result.containsUrl) {
      suggestions.add(
        tr(
          'تحقق من ظهور الرابط داخل النص العربي.',
          'Check how the URL appears inside Arabic text.',
        ),
      );
    }

    if (result.containsEmail) {
      suggestions.add(
        tr(
          'تحقق من ترتيب أحرف البريد الإلكتروني.',
          'Check the order of characters in the email address.',
        ),
      );
    }

    if (result.containsCurrency) {
      suggestions.add(
        tr(
          'اختبر ترتيب الأرقام ورموز العملات.',
          'Test the order of numbers and currency symbols.',
        ),
      );
    }

    if (result.arabicCharacters > 0 &&
        result.digitCharacters > 0) {
      suggestions.add(
        tr(
          'اختبر ظهور الأرقام داخل الجمل العربية.',
          'Test numbers inside Arabic sentences.',
        ),
      );
    }

    if (suggestions.isEmpty) {
      suggestions.add(
        tr(
          'لم يتم اكتشاف حالات إضافية تحتاج إلى اختبار.',
          'No additional test cases were detected.',
        ),
      );
    }

    return suggestions;
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 22),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF795548)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4E342E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required String value,
    required String description,
  }) {
    return Card(
      color: Colors.white,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF795548),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3E2723),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              description,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF665B55),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String label, int value) {
    return Expanded(
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 15,
            horizontal: 5,
          ),
          child: Column(
            children: [
              Text(
                '$value',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF795548),
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF4E342E),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _weightPreview(String name, FontWeight weight) {
    return Expanded(
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF795548),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isArabic ? 'مرحبا' : 'Hello',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: NotoqFonts.arabic,
                  fontSize: 23,
                  fontWeight: weight,
                  color: const Color(0xFF3E2723),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusCard({
    required String title,
    required String description,
    required bool active,
  }) {
    return Card(
      color: Colors.white,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              active ? Icons.check_circle : Icons.info_outline,
              color: active ? Colors.green.shade700 : Colors.grey,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4E342E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF665B55),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    active
                        ? tr('تم اكتشافه', 'Detected')
                        : tr('لم يتم اكتشافه', 'Not detected'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: active ? Colors.green.shade700 : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _historySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(
          tr('سجل النصوص', 'Text History'),
          Icons.history,
        ),
        Text(
          tr(
            'احفظ النص الحالي ثم تنقّل بين النصوص التي حفظتها.',
            'Save the current text and navigate through saved texts.',
          ),
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF665B55),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _historyIndex > 0 ? _previousText : null,
                icon: const Icon(Icons.arrow_back),
                label: Text(tr('السابق', 'Previous')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed:
                    _historyIndex < _history.length - 1 ? _nextText : null,
                icon: const Icon(Icons.arrow_forward),
                label: Text(tr('التالي', 'Next')),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                tr(
                  'النصوص المحفوظة: ${_history.length}',
                  'Saved texts: ${_history.length}',
                ),
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF4E342E),
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _history.isNotEmpty ? _clearHistory : null,
              icon: const Icon(Icons.delete_outline),
              label: Text(tr('مسح السجل', 'Clear History')),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = analysis;

    return Directionality(
      textDirection:
          _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF795548),
          foregroundColor: Colors.white,
          title: const Text(
            'Notoq Fonts',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButton<bool>(
                value: _isArabic,
                dropdownColor: Colors.white,
                underline: const SizedBox(),
                iconEnabledColor: Colors.white,
                style: const TextStyle(color: Colors.white),
                items: const [
                  DropdownMenuItem(
                    value: true,
                    child: Text('العربية'),
                  ),
                  DropdownMenuItem(
                    value: false,
                    child: Text('English'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _isArabic = value;
                  });
                },
              ),
            ),
          ],
        ),
        body: Shortcuts(
          shortcuts: {
            LogicalKeySet(
              LogicalKeyboardKey.control,
              LogicalKeyboardKey.arrowUp,
            ): const _PreviousIntent(),
            LogicalKeySet(
              LogicalKeyboardKey.control,
              LogicalKeyboardKey.arrowDown,
            ): const _NextIntent(),
          },
          child: Actions(
            actions: {
              _PreviousIntent: CallbackAction<_PreviousIntent>(
                onInvoke: (intent) {
                  _previousText();
                  return null;
                },
              ),
              _NextIntent: CallbackAction<_NextIntent>(
                onInvoke: (intent) {
                  _nextText();
                  return null;
                },
              ),
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcome(),

                  _sectionTitle(
                    tr('تجربة النص', 'Text Preview'),
                    Icons.edit_note,
                  ),

                  TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: tr(
                        'اكتب نصًا عربيًا أو إنجليزيًا هنا...',
                        'Type Arabic or English text here...',
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    style: TextStyle(
                      fontFamily: NotoqFonts.arabic,
                      fontSize: _fontSize,
                      color: const Color(0xFF3E2723),
                    ),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _saveText,
                        icon: const Icon(Icons.save),
                        label: Text(tr('حفظ', 'Save')),
                      ),
                      OutlinedButton.icon(
                        onPressed: _copyText,
                        icon: const Icon(Icons.copy),
                        label: Text(tr('نسخ', 'Copy')),
                      ),
                      OutlinedButton.icon(
                        onPressed: _resetText,
                        icon: const Icon(Icons.refresh),
                        label: Text(tr('مسح النص', 'Reset')),
                      ),
                    ],
                  ),

                  _historySection(),

                  _sectionTitle(
                    tr('حجم الخط', 'Font Size'),
                    Icons.format_size,
                  ),

                  Row(
                    children: [
                      const Icon(Icons.text_fields),
                      Expanded(
                        child: Slider(
                          value: _fontSize,
                          min: 14,
                          max: 48,
                          divisions: 17,
                          label: _fontSize.round().toString(),
                          onChanged: (value) {
                            setState(() {
                              _fontSize = value;
                            });
                          },
                        ),
                      ),
                      Text(_fontSize.round().toString()),
                    ],
                  ),

                  _sectionTitle(
                    tr('أوزان الخط', 'Font Weights'),
                    Icons.font_download,
                  ),

                  Row(
                    children: [
                      _weightPreview('Regular', FontWeight.w400),
                      _weightPreview('Medium', FontWeight.w500),
                    ],
                  ),
                  Row(
                    children: [
                      _weightPreview('SemiBold', FontWeight.w600),
                      _weightPreview('Bold', FontWeight.w700),
                      _weightPreview('Black', FontWeight.w900),
                    ],
                  ),

                  _sectionTitle(
                    tr('تحليل النص', 'Text Analyzer'),
                    Icons.analytics,
                  ),

                  Row(
                    children: [
                      _metric(
                        tr('عربي', 'Arabic'),
                        result.arabicCharacters,
                      ),
                      _metric(
                        tr('لاتيني', 'Latin'),
                        result.latinCharacters,
                      ),
                      _metric(
                        tr('أرقام', 'Digits'),
                        result.digitCharacters,
                      ),
                      _metric(
                        tr('الإجمالي', 'Total'),
                        result.totalCharacters,
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  _infoCard(
                    title: tr('نوع النص', 'Text Script'),
                    value: _scriptName(result.script),
                    description: _scriptDescription(result.script),
                  ),

                  _infoCard(
                    title: tr('اتجاه النص', 'Text Direction'),
                    value: _directionName(result.direction),
                    description: _directionDescription(result.direction),
                  ),

                  _sectionTitle(
                    tr('المحتوى المكتشف', 'Detected Content'),
                    Icons.search,
                  ),

                  _statusCard(
                    title: 'URL',
                    description: tr(
                      'يكشف وجود رابط موقع إلكتروني مثل https://example.com.',
                      'Detects a website link such as https://example.com.',
                    ),
                    active: result.containsUrl,
                  ),

                  _statusCard(
                    title: 'Email',
                    description: tr(
                      'يكشف وجود عنوان بريد إلكتروني مثل name@example.com.',
                      'Detects an email address such as name@example.com.',
                    ),
                    active: result.containsEmail,
                  ),

                  _statusCard(
                    title: tr('العملة', 'Currency'),
                    description: tr(
                      'يكشف أنماط العملات مثل 250 YER أو 20 USD.',
                      'Detects currency patterns such as 250 YER or 20 USD.',
                    ),
                    active: result.containsCurrency,
                  ),

                  _sectionTitle(
                    tr('اقتراحات التحليل', 'Analysis Suggestions'),
                    Icons.lightbulb_outline,
                  ),

                  ..._getSuggestions(result).map(
                    (suggestion) => Card(
                      color: Colors.white,
                      child: ListTile(
                        leading: const Icon(
                          Icons.tips_and_updates,
                          color: Color(0xFF795548),
                        ),
                        title: Text(
                          suggestion,
                          style: const TextStyle(
                            color: Color(0xFF4E342E),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Center(
                    child: Text(
                      'Notoq Fonts',
                      style: TextStyle(
                        color: Colors.brown.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcome() {
    return Card(
      color: const Color(0xFFE9D8C5),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                'مرحبًا بك في Notoq Fonts',
                'Welcome to Notoq Fonts',
              ),
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4E342E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                'مكتبة خطوط عربية مع أدوات لتجربة النصوص وتحليلها.',
                'An Arabic font library with tools to preview and analyze text.',
              ),
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF4E342E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviousIntent extends Intent {
  const _PreviousIntent();
}

class _NextIntent extends Intent {
  const _NextIntent();
}