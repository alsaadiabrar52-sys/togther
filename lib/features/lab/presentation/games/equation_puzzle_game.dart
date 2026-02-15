import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class EquationPuzzleGame extends StatefulWidget {
  const EquationPuzzleGame({super.key});

  @override
  State<EquationPuzzleGame> createState() => _EquationPuzzleGameState();
}

class _EquationPuzzleGameState extends State<EquationPuzzleGame> {
  int _currentLevel = 0;
  int _score = 0;

  // Only the chemical parts are shuffled, operators are fixed
  final List<Map<String, dynamic>> _puzzles = [
    {
      'title': 'تفاعل الماء',
      'emoji': '💧',
      'parts': ['H₂', 'O₂', 'H₂O'], // only chemicals
      'template': [0, '+', 1, '→', 2], // 0,1,2 = slot indices for parts
      'color': const Color(0xFF00D9FF),
    },
    {
      'title': 'تفاعل الملح',
      'emoji': '🧂',
      'parts': ['Na', 'Cl', 'NaCl'],
      'template': [0, '+', 1, '→', 2],
      'color': const Color(0xFFFF9F43),
    },
    {
      'title': 'تفاعل التعادل',
      'emoji': '⚗️',
      'parts': ['HCl', 'NaOH', 'NaCl + H₂O'],
      'template': [0, '+', 1, '→', 2],
      'color': const Color(0xFF7B2FFF),
    },
  ];

  late List<String> _available; // shuffled chemical parts
  late List<String?> _placed; // slots for chemical parts only
  int _slotCount = 3; // always 3 chemical slots
  bool _solved = false;

  @override
  void initState() {
    super.initState();
    _loadLevel();
  }

  void _loadLevel() {
    final puzzle = _puzzles[_currentLevel];
    final parts = List<String>.from(puzzle['parts']);
    _slotCount = parts.length;
    _placed = List.filled(_slotCount, null);
    _available = List.from(parts)..shuffle();
    _solved = false;
  }

  void _onPieceTap(String piece) {
    if (_solved) return;
    int nextSlot = _placed.indexOf(null);
    if (nextSlot == -1) return;

    setState(() {
      _placed[nextSlot] = piece;
      _available.remove(piece);
    });

    if (!_placed.contains(null)) {
      _checkAnswer();
    }
  }

  void _onSlotTap(int index) {
    if (_solved || _placed[index] == null) return;
    setState(() {
      _available.add(_placed[index]!);
      _placed[index] = null;
    });
  }

  void _checkAnswer() {
    final correctParts = List<String>.from(_puzzles[_currentLevel]['parts']);
    bool correct = true;
    for (int i = 0; i < correctParts.length; i++) {
      if (_placed[i] != correctParts[i]) {
        correct = false;
        break;
      }
    }

    if (correct) {
      setState(() {
        _solved = true;
        _score++;
      });

      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        if (_currentLevel < _puzzles.length - 1) {
          setState(() {
            _currentLevel++;
            _loadLevel();
          });
        } else {
          _showResult();
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'الترتيب غير صحيح، حاول مرة أخرى! 🔄',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          backgroundColor: const Color(0xFFFF4757),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 1),
        ),
      );
      setState(() {
        _available.addAll(_placed.whereType<String>());
        _placed = List.filled(_slotCount, null);
        _available.shuffle();
      });
    }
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
              const Text('🎊', style: TextStyle(fontSize: 60)),
              const SizedBox(height: 15),
              Text(
                'أنجزت كل المعادلات!',
                style: GoogleFonts.cairo(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'حللت $_score من ${_puzzles.length} معادلات 🧬',
                style: GoogleFonts.cairo(color: Colors.white54, fontSize: 14),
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

  /// Build the equation display with fixed operators and tappable slots
  Widget _buildEquationRow() {
    final puzzle = _puzzles[_currentLevel];
    final template = puzzle['template'] as List;
    final Color themeColor = puzzle['color'] as Color;

    List<Widget> widgets = [];
    int slotIndex = 0;

    for (var item in template) {
      if (item is String) {
        // Fixed operator (+, →)
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              item,
              style: GoogleFonts.cairo(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white38,
              ),
            ),
          ),
        );
      } else {
        // Tappable slot
        int si = slotIndex;
        slotIndex++;
        bool filled = _placed[si] != null;
        widgets.add(
          GestureDetector(
            onTap: () => _onSlotTap(si),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              constraints: const BoxConstraints(minWidth: 55),
              decoration: BoxDecoration(
                color: filled
                    ? (_solved
                          ? const Color(0xFF2ED8A3).withValues(alpha: 0.2)
                          : themeColor.withValues(alpha: 0.15))
                    : Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: filled
                      ? (_solved
                            ? const Color(0xFF2ED8A3)
                            : themeColor.withValues(alpha: 0.4))
                      : Colors.white.withValues(alpha: 0.1),
                  width: _solved ? 2 : 1,
                ),
              ),
              child: Text(
                _placed[si] ?? '?',
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: filled
                      ? (_solved ? const Color(0xFF2ED8A3) : Colors.white)
                      : Colors.white.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
        );
      }
    }
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 8,
      children: widgets,
    );
  }

  @override
  Widget build(BuildContext context) {
    final puzzle = _puzzles[_currentLevel];
    final Color themeColor = puzzle['color'] as Color;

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
                    '🧬 تركيب المعادلات',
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
                      '${_currentLevel + 1}/${_puzzles.length}',
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        color: themeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Progress
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (_currentLevel + 1) / _puzzles.length,
                  backgroundColor: Colors.white.withValues(alpha: 0.08),
                  valueColor: AlwaysStoppedAnimation<Color>(themeColor),
                  minHeight: 5,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Level title
            Text(puzzle['emoji'], style: const TextStyle(fontSize: 50)),
            const SizedBox(height: 12),
            Text(
              puzzle['title'],
              style: GoogleFonts.cairo(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'رتّب المواد الكيميائية في أماكنها الصحيحة',
              style: GoogleFonts.cairo(color: Colors.white38, fontSize: 13),
            ),

            const SizedBox(height: 35),

            // Equation with fixed operators
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildEquationRow(),
            ),

            if (_solved)
              Padding(
                padding: const EdgeInsets.only(top: 15),
                child: Text(
                  '✅ صحيح! أحسنت!',
                  style: GoogleFonts.cairo(
                    color: const Color(0xFF2ED8A3),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),

            const Spacer(),

            // Available pieces (only chemical symbols)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      '🧩 اضغط على العنصر لوضعه',
                      style: GoogleFonts.cairo(
                        color: Colors.white38,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: _available.map((piece) {
                        return GestureDetector(
                          onTap: () => _onPieceTap(piece),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  themeColor,
                                  themeColor.withValues(alpha: 0.7),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: themeColor.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Text(
                              piece,
                              style: GoogleFonts.cairo(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
