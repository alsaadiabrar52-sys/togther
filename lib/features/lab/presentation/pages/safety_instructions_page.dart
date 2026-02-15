import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SafetyInstructionsPage extends StatefulWidget {
  const SafetyInstructionsPage({super.key});

  @override
  State<SafetyInstructionsPage> createState() => _SafetyInstructionsPageState();
}

class _SafetyInstructionsPageState extends State<SafetyInstructionsPage> {
  int _currentStep = 0;
  late PageController _pageController;

  final List<Map<String, dynamic>> _steps = [
    {
      'title': 'ارتداء القفازات',
      'description': 'القفازات تحمي يديك من المواد الكيميائية القوية.',
      'emoji': '🧤',
      'gradient': [const Color(0xFF3742FA), const Color(0xFF5352ED)],
    },
    {
      'title': 'نظارات الحماية',
      'description': 'العينان هما أغلى ما نملك، لا تنسَ ارتداء النظارات!',
      'emoji': '🥽',
      'gradient': [const Color(0xFFFF9F43), const Color(0xFFFECA57)],
    },
    {
      'title': 'لا تخلط عشوائياً',
      'description': 'لا تخلط أي مواد بدون تعليمات المعلم، قد يكون ذلك خطيراً.',
      'emoji': '⚠️',
      'gradient': [const Color(0xFFFF4757), const Color(0xFFFF6B81)],
    },
    {
      'title': 'غسل اليدين',
      'description': 'بعد انتهاء التجربة، اغسل يديك جيداً بالماء والصابون.',
      'emoji': '🧼',
      'gradient': [const Color(0xFF2ED8A3), const Color(0xFF7BED9F)],
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    '🛡️ تعليمات السلامة',
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Progress Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_steps.length, (index) {
                bool active = _currentStep == index;
                List<Color> gradient =
                    (_steps[index]['gradient'] as List<Color>);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 28 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    gradient: active ? LinearGradient(colors: gradient) : null,
                    color: active ? null : Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(5),
                  ),
                );
              }),
            ),
            const SizedBox(height: 30),
            // Card
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (index) => setState(() => _currentStep = index),
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  List<Color> gradient = (step['gradient'] as List<Color>);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: gradient[0].withValues(alpha: 0.2),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: gradient[0].withValues(alpha: 0.1),
                            blurRadius: 30,
                            offset: const Offset(0, 15),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Emoji in glowing circle
                          Container(
                            padding: const EdgeInsets.all(35),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  gradient[0].withValues(alpha: 0.15),
                                  Colors.transparent,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: gradient[0].withValues(alpha: 0.2),
                                  blurRadius: 30,
                                ),
                              ],
                            ),
                            child: Text(
                              step['emoji'],
                              style: const TextStyle(fontSize: 80),
                            ),
                          ),
                          const SizedBox(height: 35),
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: gradient,
                            ).createShader(bounds),
                            child: Text(
                              step['title'],
                              style: GoogleFonts.cairo(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 35),
                            child: Text(
                              step['description'],
                              textAlign: TextAlign.center,
                              style: GoogleFonts.cairo(
                                fontSize: 16,
                                color: Colors.white54,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            // Footer
            Padding(
              padding: const EdgeInsets.all(24),
              child: GestureDetector(
                onTap: () {
                  if (_currentStep < _steps.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    Navigator.pop(context);
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: (_steps[_currentStep]['gradient'] as List<Color>),
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (_steps[_currentStep]['gradient'] as List<Color>)[0]
                                .withValues(alpha: 0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Text(
                    _currentStep == _steps.length - 1
                        ? '✅ فهمت، لنبدأ!'
                        : 'التالي ←',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
