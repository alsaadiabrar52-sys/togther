import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MaterialSelectorGame extends StatefulWidget {
  const MaterialSelectorGame({super.key});

  @override
  State<MaterialSelectorGame> createState() => _MaterialSelectorGameState();
}

class _MaterialSelectorGameState extends State<MaterialSelectorGame> {
  int _currentQuestion = 0;
  int _score = 0;
  int? _selected;
  bool _answered = false;

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'أي من المواد التالية موصلة للكهرباء؟',
      'emoji': '⚡',
      'options': [
        {'text': 'الخشب', 'emoji': '🪵'},
        {'text': 'النحاس', 'emoji': '🥇'},
        {'text': 'البلاستيك', 'emoji': '🧊'},
        {'text': 'الزجاج', 'emoji': '🔮'},
      ],
      'correct': 1,
      'color': const Color(0xFFFF9F43),
    },
    {
      'question': 'ما المادة التي تنجذب للمغناطيس؟',
      'emoji': '🧲',
      'options': [
        {'text': 'الألمنيوم', 'emoji': '📎'},
        {'text': 'الحديد', 'emoji': '🔩'},
        {'text': 'الذهب', 'emoji': '✨'},
        {'text': 'النحاس', 'emoji': '🥇'},
      ],
      'correct': 1,
      'color': const Color(0xFF3742FA),
    },
    {
      'question': 'أي المواد شفافة؟',
      'emoji': '👓',
      'options': [
        {'text': 'الحديد', 'emoji': '🔩'},
        {'text': 'الخشب', 'emoji': '🪵'},
        {'text': 'الزجاج', 'emoji': '🔮'},
        {'text': 'الورق', 'emoji': '📄'},
      ],
      'correct': 2,
      'color': const Color(0xFF2ED8A3),
    },
    {
      'question': 'ما المادة الأكثر صلابة؟',
      'emoji': '💎',
      'options': [
        {'text': 'المطاط', 'emoji': '🟠'},
        {'text': 'الماس', 'emoji': '💎'},
        {'text': 'الشمع', 'emoji': '🕯️'},
        {'text': 'الطين', 'emoji': '🏺'},
      ],
      'correct': 1,
      'color': const Color(0xFF7B2FFF),
    },
  ];

  void _onSelect(int idx) {
    if (_answered) return;
    setState(() {
      _selected = idx;
      _answered = true;
      if (idx == _questions[_currentQuestion]['correct']) {
        _score++;
      }
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      if (_currentQuestion < _questions.length - 1) {
        setState(() {
          _currentQuestion++;
          _selected = null;
          _answered = false;
        });
      } else {
        _showResult();
      }
    });
  }

  void _showResult() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (c) => Dialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _score >= _questions.length * 0.7 ? '🏆' : '💪',
                style: const TextStyle(fontSize: 60),
              ),
              const SizedBox(height: 15),
              Text(
                _score >= _questions.length * 0.7 ? 'ممتاز!' : 'حاول مرة أخرى!',
                style: GoogleFonts.cairo(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'حصلت على $_score من ${_questions.length}',
                style: GoogleFonts.cairo(color: Colors.white54, fontSize: 16),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  Navigator.of(c).pop();
                  Navigator.of(context).pop();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 36,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7B2FFF), Color(0xFF0077B6)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    '✅ تم',
                    style: GoogleFonts.cairo(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_currentQuestion];
    final Color themeColor = q['color'] as Color;

    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white70,
                        size: 18,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '🧫 اختيار المواد',
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_currentQuestion + 1}/${_questions.length}',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        color: themeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Progress Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_currentQuestion + 1) / _questions.length,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(themeColor),
                  minHeight: 5,
                ),
              ),
            ),

            const SizedBox(height: 35),

            // Question
            Text(q['emoji'], style: const TextStyle(fontSize: 55)),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                q['question'],
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ),

            const SizedBox(height: 35),

            // Options
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: (q['options'] as List).length,
                itemBuilder: (context, idx) {
                  final opt = (q['options'] as List)[idx];
                  bool isCorrect = idx == q['correct'];
                  bool isSelected = _selected == idx;
                  Color cardColor = _answered
                      ? isCorrect
                            ? const Color(0xFF2ED8A3)
                            : isSelected
                            ? const Color(0xFFFF4757)
                            : Colors.white.withValues(alpha: 0.06)
                      : Colors.white.withValues(alpha: 0.06);

                  return GestureDetector(
                    onTap: () => _onSelect(idx),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: _answered && (isCorrect || isSelected)
                            ? cardColor.withValues(alpha: 0.15)
                            : cardColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _answered && (isCorrect || isSelected)
                              ? cardColor.withValues(alpha: 0.5)
                              : Colors.white.withValues(alpha: 0.08),
                          width: _answered && (isCorrect || isSelected) ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            opt['emoji'],
                            style: const TextStyle(fontSize: 26),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              opt['text'],
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _answered && isCorrect
                                    ? const Color(0xFF2ED8A3)
                                    : _answered && isSelected
                                    ? const Color(0xFFFF4757)
                                    : Colors.white70,
                              ),
                            ),
                          ),
                          if (_answered && isCorrect)
                            const Text('✅', style: TextStyle(fontSize: 20)),
                          if (_answered && isSelected && !isCorrect)
                            const Text('❌', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
