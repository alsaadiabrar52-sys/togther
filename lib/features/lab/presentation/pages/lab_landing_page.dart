import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chemistry_initiative/features/lab/presentation/pages/safety_instructions_page.dart';
import 'package:chemistry_initiative/features/lab/presentation/pages/lab_page.dart';
import 'package:chemistry_initiative/features/lab/presentation/games/tool_drag_drop_game.dart';
import 'package:chemistry_initiative/features/lab/presentation/games/material_selector_game.dart';
import 'package:chemistry_initiative/features/lab/presentation/games/equation_puzzle_game.dart';
import 'package:chemistry_initiative/features/lab/presentation/pages/final_report_page.dart';

class LabLandingPage extends StatefulWidget {
  const LabLandingPage({super.key});

  @override
  State<LabLandingPage> createState() => _LabLandingPageState();
}

class _LabLandingPageState extends State<LabLandingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _bgAnim;

  @override
  void initState() {
    super.initState();
    _bgAnim = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _bgAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgAnim,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF0D1B2A),
                  Color.lerp(
                    const Color(0xFF1B2838),
                    const Color(0xFF162447),
                    (math.sin(_bgAnim.value * math.pi * 2) + 1) / 2,
                  )!,
                  const Color(0xFF1A1A2E),
                ],
              ),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  // Floating particles
                  ...List.generate(12, (i) {
                    double t = (_bgAnim.value + i / 12) % 1.0;
                    double x = (math.sin(t * math.pi * 2 + i * 1.3) + 1) / 2;
                    double y = (math.cos(t * math.pi * 2 + i * 0.7) + 1) / 2;
                    return Positioned(
                      left: x * MediaQuery.of(context).size.width,
                      top: y * MediaQuery.of(context).size.height,
                      child: Container(
                        width: 4 + (i % 3) * 2.0,
                        height: 4 + (i % 3) * 2.0,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(
                            0xFF00D9FF,
                          ).withValues(alpha: 0.1 + (i % 4) * 0.05),
                        ),
                      ),
                    );
                  }),

                  Column(
                    children: [
                      const SizedBox(height: 30),
                      // Header with glowing icon
                      _buildHeader(),

                      const SizedBox(height: 20),

                      // Games section
                      _buildGamesSection(context),

                      const SizedBox(height: 15),

                      // Center molecule decoration
                      _buildCenterDecoration(),

                      const SizedBox(height: 15),

                      // Action buttons
                      _buildActionButtons(context),

                      const SizedBox(height: 20),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Glowing lab icon
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [Color(0xFF00D9FF), Color(0xFF0D1B2A)],
              radius: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00D9FF).withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Text('⚗️', style: TextStyle(fontSize: 45)),
        ),
        const SizedBox(height: 15),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xFF00D9FF), Color(0xFF7B2FFF), Color(0xFFFF6584)],
          ).createShader(bounds),
          child: Text(
            'مختبر العجائب',
            style: GoogleFonts.cairo(
              fontSize: 36,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '🔬 استكشف عالم الكيمياء الممتع! 🧪',
          style: GoogleFonts.cairo(
            fontSize: 15,
            color: Colors.white60,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildGamesSection(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🎮', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              'الألعاب التعليمية',
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 110,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              _buildGameCard(
                context,
                title: 'مطابقة الأدوات',
                emoji: '🔧',
                gradient: const [Color(0xFFFF6B35), Color(0xFFFF9F1C)],
                destination: const ToolDragDropGame(),
              ),
              const SizedBox(width: 12),
              _buildGameCard(
                context,
                title: 'اختيار المواد',
                emoji: '🧫',
                gradient: const [Color(0xFF00B4D8), Color(0xFF48CAE4)],
                destination: const MaterialSelectorGame(),
              ),
              const SizedBox(width: 12),
              _buildGameCard(
                context,
                title: 'تركيب المعادلات',
                emoji: '🧬',
                gradient: const [Color(0xFF7B2FFF), Color(0xFFA855F7)],
                destination: const EquationPuzzleGame(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCenterDecoration() {
    return Expanded(
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow ring
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF00D9FF).withValues(alpha: 0.15),
                  width: 2,
                ),
              ),
            ),
            // Inner glow
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF00D9FF).withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            // Center molecule emoji
            const Text('⚛️', style: TextStyle(fontSize: 70)),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          _buildStepButton(
            context,
            title: 'ابدأ التجربة',
            subtitle: 'هيا بنا نكتشف التفاعلات!',
            emoji: '🚀',
            gradient: const [Color(0xFF00D9FF), Color(0xFF0077B6)],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LabPage()),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildStepButton(
            context,
            title: 'تعليمات السلامة',
            subtitle: 'كيف نحمي أنفسنا في المختبر؟',
            emoji: '🛡️',
            gradient: const [Color(0xFFFF6584), Color(0xFFFF3366)],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SafetyInstructionsPage(),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          _buildStepButton(
            context,
            title: 'التقرير النهائي',
            subtitle: 'شاهد إنجازاتك وما تعلمته!',
            emoji: '📊',
            gradient: const [Color(0xFF7B2FFF), Color(0xFF5B21B6)],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FinalReportPage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(
    BuildContext context, {
    required String title,
    required String emoji,
    required List<Color> gradient,
    required Widget destination,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => destination),
        );
      },
      child: Container(
        width: 130,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withValues(alpha: 0.4),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepButton(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String emoji,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: gradient[0].withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: gradient[0].withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.cairo(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: Colors.white54,
                    ),
                  ),
                ],
              ),
            ),
            ShaderMask(
              shaderCallback: (bounds) =>
                  LinearGradient(colors: gradient).createShader(bounds),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
