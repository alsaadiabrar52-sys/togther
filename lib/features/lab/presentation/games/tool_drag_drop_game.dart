import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ToolDragDropGame extends StatefulWidget {
  const ToolDragDropGame({super.key});

  @override
  State<ToolDragDropGame> createState() => _ToolDragDropGameState();
}

class _ToolDragDropGameState extends State<ToolDragDropGame> {
  final List<Map<String, dynamic>> _tools = [
    {'name': 'دورق مخروطي', 'emoji': '🧪', 'color': const Color(0xFF00D9FF)},
    {'name': 'ميزان حساس', 'emoji': '⚖️', 'color': const Color(0xFF2ED8A3)},
    {'name': 'نظارات حماية', 'emoji': '🥽', 'color': const Color(0xFFFF9F43)},
    {'name': 'موقد بنسن', 'emoji': '🔥', 'color': const Color(0xFFFF4757)},
    {'name': 'مجهر', 'emoji': '🔬', 'color': const Color(0xFF7B2FFF)},
    {'name': 'أنبوب اختبار', 'emoji': '🧫', 'color': const Color(0xFFA855F7)},
  ];

  late List<Map<String, dynamic>> _shuffledNames;
  final Map<int, int> _matched = {};
  int _score = 0;
  int? _selectedToolIndex;
  int? _selectedNameIndex;

  @override
  void initState() {
    super.initState();
    _shuffledNames = List.from(_tools)..shuffle();
  }

  void _onToolTap(int toolIndex) {
    if (_matched.containsKey(toolIndex)) return;
    setState(() {
      _selectedToolIndex = toolIndex;
      _selectedNameIndex = null;
    });
    _tryMatch();
  }

  void _onNameTap(int nameIndex) {
    // Check if this name is already matched
    if (_matched.values.contains(nameIndex)) return;
    setState(() {
      _selectedNameIndex = nameIndex;
    });
    _tryMatch();
  }

  void _tryMatch() {
    if (_selectedToolIndex == null || _selectedNameIndex == null) return;

    String toolName = _tools[_selectedToolIndex!]['name'];
    String selectedName = _shuffledNames[_selectedNameIndex!]['name'];

    if (toolName == selectedName) {
      setState(() {
        _matched[_selectedToolIndex!] = _selectedNameIndex!;
        _score++;
        _selectedToolIndex = null;
        _selectedNameIndex = null;
      });

      if (_score == _tools.length) {
        Future.delayed(const Duration(milliseconds: 300), _showSuccess);
      }
    } else {
      final ti = _selectedToolIndex;
      final ni = _selectedNameIndex;
      setState(() {
        _selectedToolIndex = null;
        _selectedNameIndex = null;
      });

      // Flash incorrect feedback briefly
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '❌ غير متطابق! حاول مجدداً',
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

      // Keep selections briefly to show error
      setState(() {
        _selectedToolIndex = ti;
        _selectedNameIndex = ni;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _selectedToolIndex = null;
            _selectedNameIndex = null;
          });
        }
      });
    }
  }

  void _showSuccess() {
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
              const Text('🎉', style: TextStyle(fontSize: 60)),
              const SizedBox(height: 15),
              Text(
                'أحسنت! أنجزت المطابقة!',
                style: GoogleFonts.cairo(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'لقد تعرّفت على جميع أدوات المختبر 🔬',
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
                      colors: [Color(0xFF2ED8A3), Color(0xFF0077B6)],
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
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: SafeArea(
        child: SingleChildScrollView(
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
                      '🔧 مطابقة الأدوات',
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
                        color: const Color(0xFF2ED8A3).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$_score/${_tools.length}',
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2ED8A3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Instructions
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D9FF).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF00D9FF).withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('👆', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'اضغط على الأداة ثم اضغط على اسمها المطابق',
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF00D9FF),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Section label: Tools
              Text(
                '🧪 الأدوات',
                style: GoogleFonts.cairo(
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),

              // Tools grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.center,
                  children: List.generate(_tools.length, (i) {
                    bool matched = _matched.containsKey(i);
                    bool selected = _selectedToolIndex == i;
                    Color c = _tools[i]['color'] as Color;
                    return GestureDetector(
                      onTap: () => _onToolTap(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: matched
                              ? c.withValues(alpha: 0.2)
                              : selected
                              ? c.withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: matched
                                ? c.withValues(alpha: 0.5)
                                : selected
                                ? c
                                : Colors.white.withValues(alpha: 0.08),
                            width: selected ? 2.5 : 1,
                          ),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                    color: c.withValues(alpha: 0.35),
                                    blurRadius: 20,
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _tools[i]['emoji'],
                              style: const TextStyle(fontSize: 32),
                            ),
                            if (matched)
                              const Text('✅', style: TextStyle(fontSize: 14)),
                            if (selected && !matched)
                              Container(
                                margin: const EdgeInsets.only(top: 4),
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 25),

              // Section label: Names
              Text(
                '📝 الأسماء',
                style: GoogleFonts.cairo(
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),

              // Names grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: List.generate(_shuffledNames.length, (i) {
                    bool used = _matched.values.contains(i);
                    bool nameSelected = _selectedNameIndex == i;
                    Color c = _shuffledNames[i]['color'] as Color;
                    return GestureDetector(
                      onTap: used ? null : () => _onNameTap(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: used
                              ? c.withValues(alpha: 0.1)
                              : nameSelected
                              ? c.withValues(alpha: 0.15)
                              : Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: used
                                ? c.withValues(alpha: 0.3)
                                : nameSelected
                                ? c
                                : Colors.white.withValues(alpha: 0.1),
                            width: nameSelected ? 2 : 1,
                          ),
                          boxShadow: nameSelected
                              ? [
                                  BoxShadow(
                                    color: c.withValues(alpha: 0.25),
                                    blurRadius: 12,
                                  ),
                                ]
                              : null,
                        ),
                        child: Text(
                          _shuffledNames[i]['name'],
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: used
                                ? c.withValues(alpha: 0.5)
                                : nameSelected
                                ? c
                                : Colors.white70,
                            decoration: used
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
