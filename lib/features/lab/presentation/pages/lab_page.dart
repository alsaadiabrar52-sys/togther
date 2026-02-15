import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chemistry_initiative/features/lab/presentation/widgets/smart_assistant.dart';

enum ReactionType { neutralization, precipitation, combustion, oxidation, none }

enum DifficultyLevel { easy, medium, advanced }

class Chemical {
  final String name;
  final String symbol;
  final Color color;
  final String description;
  final String emoji;
  final bool isMetal;

  const Chemical({
    required this.name,
    required this.symbol,
    required this.color,
    required this.description,
    required this.emoji,
    this.isMetal = false,
  });
}

class ReactionResult {
  final String title;
  final String product;
  final String explanation;
  final Color finalColor;
  final String emoji;
  final ReactionType type;

  const ReactionResult({
    required this.title,
    required this.product,
    required this.explanation,
    required this.finalColor,
    required this.emoji,
    this.type = ReactionType.none,
  });
}

class LabPage extends StatefulWidget {
  const LabPage({super.key});

  @override
  State<LabPage> createState() => _LabPageState();
}

class _LabPageState extends State<LabPage> with TickerProviderStateMixin {
  DifficultyLevel _difficulty = DifficultyLevel.easy;
  String _assistantMsg = "أهلاً بك! انقر على مادتين كيميائيتين لبدء التجربة.";
  bool _showGuide = true;

  final List<Chemical> _chemicals = const [
    Chemical(
      name: "حمض (HCl)",
      symbol: "HCl",
      color: Color(0xFFFF4757),
      description: "حمض قوي، كن حذراً!",
      emoji: "🧪",
    ),
    Chemical(
      name: "قاعدة (NaOH)",
      symbol: "NaOH",
      color: Color(0xFF3742FA),
      description: "قاعدة قوية، تستخدم في الصابون.",
      emoji: "💧",
    ),
    Chemical(
      name: "كاشف pH",
      symbol: "pH",
      color: Color(0xFFA855F7),
      description: "يتغير لونه مع الأحماض والقواعد.",
      emoji: "🔮",
    ),
    Chemical(
      name: "نترات الفضة",
      symbol: "AgNO3",
      color: Color(0xFF2ED8A3),
      description: "مادة تستخدم للكشف عن الكلوريدات.",
      emoji: "✨",
    ),
    Chemical(
      name: "ملح طعام",
      symbol: "NaCl",
      color: Color(0xFFFF9F43),
      description: "ملح الطعام العادي.",
      emoji: "🧂",
    ),
    Chemical(
      name: "مغنيسيوم",
      symbol: "Mg",
      color: Color(0xFF778CA3),
      description: "فلز خفيف يحترق بوميض باهر.",
      emoji: "⚡",
      isMetal: true,
    ),
    Chemical(
      name: "نحاس",
      symbol: "Cu",
      color: Color(0xFFE77F67),
      description: "معدن موصل للكهرباء.",
      emoji: "🥇",
      isMetal: true,
    ),
    Chemical(
      name: "زنك",
      symbol: "Zn",
      color: Color(0xFF546E7A),
      description: "معدن يستخدم في الجلفنة.",
      emoji: "🔩",
      isMetal: true,
    ),
  ];

  final Map<String, ReactionResult> _reactions = {
    "HCl+NaOH": const ReactionResult(
      title: "تفاعل التعادل",
      product: "ملح (NaCl) + ماء (H2O)",
      explanation:
          "يتفاعل الحمض مع القاعدة لينتجا ملحاً وماء، وهذا من أهم التفاعلات الأساسية.",
      finalColor: Color(0xFF576574),
      emoji: "🌊",
      type: ReactionType.neutralization,
    ),
    "HCl+pH": const ReactionResult(
      title: "كشف الحمض",
      product: "وسط حمضي (أحمر)",
      explanation:
          "تغير لون الكاشف إلى الأحمر يشير بوضوح إلى أن الوسط حمضي وقوي.",
      finalColor: Color(0xFFFF4757),
      emoji: "🔴",
    ),
    "NaOH+pH": const ReactionResult(
      title: "كشف القاعدة",
      product: "وسط قاعدي (أزرق)",
      explanation:
          "تغير لون الكاشف إلى الأزرق يؤكد أن المادة المضافة هي قاعدة.",
      finalColor: Color(0xFF3742FA),
      emoji: "🔵",
    ),
    "AgNO3+NaCl": const ReactionResult(
      title: "تفاعل الترسيب",
      product: "راسب أبيض (AgCl)",
      explanation:
          "تفاعل نترات الفضة مع الملح كون مادة صلبة بيضاء تسمى الراسب.",
      finalColor: Colors.white,
      emoji: "🏔️",
      type: ReactionType.precipitation,
    ),
    "HCl+Mg": const ReactionResult(
      title: "تفاعل أكسدة واختزال",
      product: "غاز هيدروجين (H2)",
      explanation:
          "تفاعل الحمض مع المغنيسيوم حرر غاز الهيدروجين على شكل فقاعات.",
      finalColor: Color(0xFF778CA3),
      emoji: "🫧",
      type: ReactionType.oxidation,
    ),
  };

  final List<Chemical> _selectedItems = [];
  ReactionResult? _result;
  bool _isPlaying = false;
  Color _currentColor = const Color(0xFF00D9FF).withValues(alpha: 0.2);
  double _fill = 0.35;

  late AnimationController _mainAnim;
  late AnimationController _reactionAnim;

  @override
  void initState() {
    super.initState();
    _mainAnim = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    _reactionAnim = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _mainAnim.dispose();
    _reactionAnim.dispose();
    super.dispose();
  }

  void _onElementSelected(Chemical chem) {
    if (_isPlaying ||
        _selectedItems.any((e) => e.symbol == chem.symbol) ||
        _selectedItems.length >= 2) {
      return;
    }

    setState(() {
      _selectedItems.add(chem);
      _currentColor = Color.lerp(
        _currentColor,
        chem.color.withValues(alpha: 0.3),
        0.5,
      )!;
      _fill = math.min(0.8, _fill + 0.15);

      if (_selectedItems.length == 1) {
        _assistantMsg = "رائع! الآن اختر المادة الثانية لنرى ماذا سيحدث.";
      }
    });

    if (_selectedItems.length == 2) _runExperiment();
  }

  void _runExperiment() async {
    setState(() {
      _isPlaying = true;
      _assistantMsg = "انتظر قليلاً... بدأ التفاعل الكيميائي! ⚗️";
    });
    _reactionAnim.repeat(reverse: true);

    await Future.delayed(const Duration(seconds: 2));

    String? key;
    for (var k in _reactions.keys) {
      var parts = k.split('+');
      if (_selectedItems.any((e) => e.symbol == parts[0]) &&
          _selectedItems.any((e) => e.symbol == parts[1])) {
        key = k;
        break;
      }
    }

    if (mounted) {
      setState(() {
        _isPlaying = false;
        _reactionAnim.stop();
        if (key != null) {
          _result = _reactions[key];
          _currentColor = _result!.finalColor.withValues(alpha: 0.6);
          _assistantMsg =
              "نجحت التجربة! 🎉 لقد قمت بإنتاج ${_result!.product}.";
        } else {
          _result = const ReactionResult(
            title: "تفاعل غير معروف",
            product: "لا يوجد منتج جديد",
            explanation: "لم نلاحظ تفاعلاً كيميائياً نشطاً بين هاتين المادتين.",
            finalColor: Color(0xFF576574),
            emoji: "❓",
            type: ReactionType.none,
          );
          _assistantMsg =
              "هممم.. يبدو أن هاتين المادتين لا تتفاعلان معاً. حاول مرة أخرى! 🔄";
        }
      });
    }
  }

  void _clear() {
    setState(() {
      _selectedItems.clear();
      _result = null;
      _isPlaying = false;
      _currentColor = const Color(0xFF00D9FF).withValues(alpha: 0.2);
      _fill = 0.35;
      _assistantMsg = "المختبر جاهز لتجربة جديدة! اختر مادتين. 🧪";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: Stack(
        children: [
          // Background Glow
          AnimatedBuilder(
            animation: _mainAnim,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.3),
                    radius: 1.5,
                    colors: [
                      _currentColor.withValues(alpha: 0.15),
                      const Color(0xFF0D1B2A),
                    ],
                  ),
                ),
              );
            },
          ),

          SafeArea(
            child: Column(
              children: [
                _buildAppBar(),

                SmartAssistant(
                  message: _assistantMsg,
                  isWarning: _result?.title == "تفاعل غير معروف",
                ),

                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: Listenable.merge([_mainAnim, _reactionAnim]),
                      builder: (context, child) {
                        return _buildLabApparatus();
                      },
                    ),
                  ),
                ),

                _buildInteractionsPanel(),
              ],
            ),
          ),

          if (_result != null) _buildResultOverlay(),

          if (_showGuide) _buildGuideOverlay(),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    final diffColors = {
      DifficultyLevel.easy: const Color(0xFF2ED8A3),
      DifficultyLevel.medium: const Color(0xFFFF9F43),
      DifficultyLevel.advanced: const Color(0xFFFF4757),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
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
            onPressed: () => Navigator.pop(context),
          ),
          // Difficulty Toggle
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: DifficultyLevel.values.map((d) {
                bool sel = d == _difficulty;
                return GestureDetector(
                  onTap: () => setState(() => _difficulty = d),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: sel
                          ? LinearGradient(
                              colors: [
                                diffColors[d]!,
                                diffColors[d]!.withValues(alpha: 0.7),
                              ],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      d == DifficultyLevel.easy
                          ? 'سهل'
                          : d == DifficultyLevel.medium
                          ? 'متوسط'
                          : 'متقدم',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: sel ? Colors.white : Colors.white38,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.restart_alt_rounded,
                color: Colors.white70,
                size: 18,
              ),
            ),
            onPressed: _clear,
          ),
        ],
      ),
    );
  }

  Widget _buildLabApparatus() {
    double shake = _isPlaying
        ? math.sin(_mainAnim.value * 20 * math.pi) * 4
        : 0;
    return Transform.translate(
      offset: Offset(shake, 0),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer Glow
          Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _currentColor.withValues(alpha: 0.25),
                  blurRadius: 80,
                  spreadRadius: 15,
                ),
              ],
            ),
          ),
          // Advanced Beaker
          CustomPaint(
            size: const Size(200, 260),
            painter: ProfessionalBeakerPainter(
              color: _currentColor,
              fill: _fill,
              anim: _mainAnim.value,
              isReacting: _isPlaying,
            ),
          ),
          // Selected Items Display
          Positioned(
            top: 20,
            child: Row(
              children: List.generate(2, (i) {
                bool has = _selectedItems.length > i;
                return Container(
                  width: 60,
                  height: 60,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: has
                        ? _selectedItems[i].color.withValues(alpha: 0.15)
                        : Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: has
                          ? _selectedItems[i].color.withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.1),
                      width: 2,
                    ),
                    boxShadow: has
                        ? [
                            BoxShadow(
                              color: _selectedItems[i].color.withValues(
                                alpha: 0.2,
                              ),
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: Center(
                    child: has
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _selectedItems[i].emoji,
                                style: const TextStyle(fontSize: 18),
                              ),
                              Text(
                                _selectedItems[i].symbol,
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            '➕',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInteractionsPanel() {
    return Container(
      height: 200,
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF00D9FF).withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🧪', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(
                "انقر على المادة لاختيارها",
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold,
                  color: Colors.white54,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _chemicals.length,
              itemBuilder: (context, idx) {
                final chem = _chemicals[idx];
                bool sel = _selectedItems.any((e) => e.symbol == chem.symbol);
                return GestureDetector(
                  onTap: () => _onElementSelected(chem),
                  child: _buildChemCard(chem, sel),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChemCard(Chemical chem, bool sel) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 95,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        gradient: sel
            ? LinearGradient(
                colors: [
                  chem.color.withValues(alpha: 0.3),
                  chem.color.withValues(alpha: 0.1),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
            : null,
        color: sel ? null : Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: sel
              ? chem.color.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.08),
          width: sel ? 2 : 1,
        ),
        boxShadow: sel
            ? [
                BoxShadow(
                  color: chem.color.withValues(alpha: 0.2),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(chem.emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(height: 4),
          Text(
            chem.name,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              height: 1.2,
              color: sel ? Colors.white : Colors.white60,
            ),
          ),
          Text(
            chem.symbol,
            style: GoogleFonts.cairo(
              fontSize: 10,
              color: sel ? chem.color : Colors.white38,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultOverlay() {
    final typeColors = {
      ReactionType.neutralization: const Color(0xFF00D9FF),
      ReactionType.precipitation: const Color(0xFF2ED8A3),
      ReactionType.combustion: const Color(0xFFFF6B35),
      ReactionType.oxidation: const Color(0xFFA855F7),
      ReactionType.none: const Color(0xFF576574),
    };
    final accentColor = typeColors[_result!.type] ?? const Color(0xFF00D9FF);

    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.75),
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withValues(alpha: 0.15),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_result!.emoji, style: const TextStyle(fontSize: 55)),
                    const SizedBox(height: 18),
                    Text(
                      _result!.title,
                      style: GoogleFonts.cairo(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        "نوع التفاعل: ${_getTypeName(_result!.type)}",
                        style: GoogleFonts.cairo(
                          color: accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      _result!.product,
                      style: GoogleFonts.cairo(
                        fontSize: 17,
                        color: accentColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Divider(
                      height: 30,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    Text(
                      _result!.explanation,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        color: Colors.white60,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 25),
                    GestureDetector(
                      onTap: _clear,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 36,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              accentColor,
                              accentColor.withValues(alpha: 0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          "🔄 محاولة تجربة أخرى",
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuideOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.85),
        child: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: const Color(0xFF00D9FF).withValues(alpha: 0.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00D9FF).withValues(alpha: 0.1),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🔬', style: TextStyle(fontSize: 65)),
                const SizedBox(height: 18),
                Text(
                  "مرحباً بك في المختبر الافتراضي!",
                  style: GoogleFonts.cairo(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                _buildGuideStep('👆', "انقر على مادة كيميائية من الأسفل"),
                const SizedBox(height: 12),
                _buildGuideStep('➕', "اختر مادة ثانية لبدء التفاعل"),
                const SizedBox(height: 12),
                _buildGuideStep('👀', "شاهد النتيجة والتفسير العلمي"),
                const SizedBox(height: 28),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showGuide = false;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 36,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00D9FF), Color(0xFF0077B6)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00D9FF).withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      "🚀 ابدأ التجربة",
                      style: GoogleFonts.cairo(
                        fontSize: 16,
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
      ),
    );
  }

  Widget _buildGuideStep(String emoji, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.cairo(fontSize: 14, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  String _getTypeName(ReactionType type) {
    switch (type) {
      case ReactionType.neutralization:
        return "تعادل ⚖️";
      case ReactionType.precipitation:
        return "ترسيب 🏔️";
      case ReactionType.combustion:
        return "احتراق 🔥";
      case ReactionType.oxidation:
        return "أكسدة ⚡";
      default:
        return "كيميائي 🧪";
    }
  }
}

class ProfessionalBeakerPainter extends CustomPainter {
  final Color color;
  final double fill;
  final double anim;
  final bool isReacting;

  ProfessionalBeakerPainter({
    required this.color,
    required this.fill,
    required this.anim,
    required this.isReacting,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final glassPaint = Paint()
      ..color = const Color(0xFF00D9FF).withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final liquidPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Liquid with waves
    final path = Path();
    double h = size.height * fill;
    double top = size.height - h;

    path.moveTo(0, top);
    for (double i = 0; i <= size.width; i++) {
      double wave =
          math.sin((i / size.width * 2 * math.pi) + (anim * 2 * math.pi)) *
          (isReacting ? 10 : 5);
      path.lineTo(i, top + wave);
    }
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, liquidPaint);

    // Beaker body
    final beakerPath = Path();
    beakerPath.moveTo(0, 0);
    beakerPath.lineTo(0, size.height - 20);
    beakerPath.quadraticBezierTo(0, size.height, 20, size.height);
    beakerPath.lineTo(size.width - 20, size.height);
    beakerPath.quadraticBezierTo(
      size.width,
      size.height,
      size.width,
      size.height - 20,
    );
    beakerPath.lineTo(size.width, 0);
    canvas.drawPath(beakerPath, glassPaint);

    // Graduation marks
    final markPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.15)
      ..strokeWidth = 1;
    for (int i = 1; i <= 5; i++) {
      double y = size.height * (1 - i / 6);
      canvas.drawLine(Offset(0, y), Offset(15, y), markPaint);
    }

    // Bubbles when reacting
    if (isReacting) {
      final bubblePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

      for (int i = 0; i < 6; i++) {
        double bx = size.width * 0.2 + (i * size.width * 0.12);
        double by = top + h * 0.3 - (anim * 40 + i * 15) % (h * 0.6);
        double br = 3 + (i % 3) * 2.0;
        canvas.drawCircle(Offset(bx, by), br, bubblePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant ProfessionalBeakerPainter old) => true;
}
