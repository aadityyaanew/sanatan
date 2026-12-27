import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme/app_theme.dart';
import '../providers/app_providers.dart';

class JapaMalaScreen extends ConsumerStatefulWidget {
  const JapaMalaScreen({super.key});

  @override
  ConsumerState<JapaMalaScreen> createState() => _JapaMalaScreenState();
}

class _JapaMalaScreenState extends ConsumerState<JapaMalaScreen>
    with SingleTickerProviderStateMixin {
  static const List<String> _mantras = [
    'ॐ नमः शिवाय',
    'ॐ गं गणपतये नमः',
    'हरे कृष्ण हरे राम',
    'ॐ नमो भगवते वासुदेवाय',
  ];

  late final AnimationController _rollCtrl;
  int _count = 0;
  int _malasCompleted = 0;
  int _selectedMantra = 0;
  double _beadOffset = 0.0; // continuous scroll offset in bead units

  @override
  void initState() {
    super.initState();
    _rollCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        setState(() {});
      });
    _loadState();
  }

  @override
  void dispose() {
    _rollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _count = prefs.getInt('japa_count') ?? 0;
      _malasCompleted = prefs.getInt('japa_malas_completed') ?? 0;
      _beadOffset = _count.toDouble();
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('japa_count', _count);
    await prefs.setInt('japa_malas_completed', _malasCompleted);
  }

  void _advanceBead() {
    final strings = ref.read(stringsProvider);
    final startOffset = _beadOffset;
    final targetOffset = startOffset + 1.0;

    final next = _count >= 108 ? 1 : _count + 1;
    if (next == 108) {
      HapticFeedback.heavyImpact();
      setState(() {
        _count = 108;
        _malasCompleted += 1;
      });
      _saveState();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.darkSaffron,
          content: Text(
            strings.pick(
              '108 Japa Mala completed! Total malas: $_malasCompleted 🙏',
              '108 जप माला पूर्ण हुई! कुल माला: $_malasCompleted 🙏',
            ),
          ),
        ),
      );
    } else {
      HapticFeedback.lightImpact();
      setState(() => _count = next);
      _saveState();
    }

    _rollCtrl.stop();
    final anim = Tween<double>(begin: startOffset, end: targetOffset).animate(
      CurvedAnimation(parent: _rollCtrl, curve: Curves.easeOutCubic),
    );
    void listener() {
      _beadOffset = anim.value;
    }

    _rollCtrl.addListener(listener);
    _rollCtrl.forward(from: 0).whenComplete(() {
      _rollCtrl.removeListener(listener);
      _beadOffset = targetOffset;
    });
  }

  void _reset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _count = 0;
      _beadOffset = 0;
    });
    _saveState();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      strings.pick('108 Rudraksha Mala', '108 रुद्राक्ष माला'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF2E2E2E)),
                    ),
                    child: Text(
                      strings.pick('Malas: $_malasCompleted', 'माला: $_malasCompleted'),
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Mantra Selector Chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _mantras.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final selected = idx == _selectedMantra;
                  return ChoiceChip(
                    label: Text(
                      _mantras[idx],
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.white70,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppColors.darkSaffron,
                    backgroundColor: const Color(0xFF161616),
                    side: BorderSide(
                      color: selected
                          ? AppColors.darkSaffron
                          : const Color(0xFF2A2A2A),
                    ),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedMantra = idx);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Counter Badge
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$_count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  ' / 108',
                  style: TextStyle(
                    color: Color(0xFF9E9E9E),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            // Real 3D Vertical Rudraksha Mala (tap or swipe down to roll)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _advanceBead,
                onVerticalDragEnd: (details) {
                  if ((details.primaryVelocity ?? 0).abs() > 80) {
                    _advanceBead();
                  }
                },
                child: SizedBox(
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _RudrakshaMala3DPainter(offset: _beadOffset),
                  ),
                ),
              ),
            ),

            // Hint & Reset
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  Text(
                    strings.pick(
                      'Tap or swipe down on the mala to chant',
                      'जप करने के लिए माला पर टैप या नीचे स्वाइप करें',
                    ),
                    style: const TextStyle(
                      color: Color(0xFF9E9E9E),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.refresh_rounded, color: Colors.white54, size: 18),
                    label: Text(
                      strings.pick('Reset Count', 'गिनती रीसेट करें'),
                      style: const TextStyle(
                        color: Colors.white54,
                        fontWeight: FontWeight.w600,
                      ),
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
}

class _RudrakshaMala3DPainter extends CustomPainter {
  final double offset;
  const _RudrakshaMala3DPainter({required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2 + 24;
    final cy = size.height / 2;

    // Subtle sacred golden thread through the center of the mala
    final threadPaint = Paint()
      ..color = const Color(0xFF8C5A2B).withValues(alpha: 0.65)
      ..strokeWidth = 3.0;
    canvas.drawLine(Offset(cx, 12), Offset(cx, size.height - 12), threadPaint);

    // Draw 9 beads along a 3D perspective vertical arc (-4 .. +4)
    final baseIdx = offset.floor();
    final frac = offset - baseIdx;

    final beads = <({double rel, int beadNumber})>[];
    for (int d = -4; d <= 4; d++) {
      final rel = d - frac;
      final beadNumber = ((baseIdx + d) % 108 + 108) % 108;
      beads.add((rel: rel, beadNumber: beadNumber));
    }

    // Sort far-to-near so the center bead overlaps neighbors cleanly
    beads.sort((a, b) => b.rel.abs().compareTo(a.rel.abs()));

    for (final b in beads) {
      final norm = (b.rel / 4.2).clamp(-1.0, 1.0);
      final depth = math.cos(norm * math.pi / 2).clamp(0.0, 1.0);
      final y = cy + math.sin(norm * math.pi / 2) * (size.height * 0.44);
      final radius = 16.0 + 38.0 * depth;
      final isGuruBead = b.beadNumber == 0;

      // Golden tassel on the Guru bead (bead #108 / 0)
      if (isGuruBead && depth > 0.45) {
        final tasselPath = Path()
          ..moveTo(cx - radius * 0.78, y)
          ..lineTo(cx - radius * 1.9, y - radius * 0.48)
          ..quadraticBezierTo(
            cx - radius * 2.05,
            y,
            cx - radius * 1.85,
            y + radius * 0.52,
          )
          ..close();
        final tasselPaint = Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFF8F00), Color(0xFFFFD54F)],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ).createShader(
            Rect.fromLTWH(cx - radius * 2.1, y - radius * 0.55, radius * 1.4, radius * 1.1),
          );
        canvas.drawPath(tasselPath, tasselPaint);
      }

      // Soft ambient drop shadow behind bead
      final shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.45 * depth)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(Offset(cx, y + 6), radius * 0.96, shadowPaint);

      // 3D sphere shading (warm Rudraksha orange-brown with specular highlight)
      final sphereRect = Rect.fromCircle(center: Offset(cx, y), radius: radius);
      final beadPaint = Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.32, -0.35),
          radius: 0.95,
          colors: [
            Color.lerp(const Color(0xFFFFB74D), Colors.black, (1 - depth) * 0.55)!,
            Color.lerp(const Color(0xFFC65A11), Colors.black, (1 - depth) * 0.6)!,
            Color.lerp(const Color(0xFF4E1D07), Colors.black, (1 - depth) * 0.7)!,
          ],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(sphereRect);
      canvas.drawCircle(Offset(cx, y), radius, beadPaint);

      // Vertical Rudraksha mukhi grooves (5 textured ridges)
      final groovePaint = Paint()
        ..color = const Color(0xFF2B0E03).withValues(alpha: 0.55 * depth)
        ..strokeWidth = 1.6 + 1.8 * depth
        ..style = PaintingStyle.stroke;

      for (int g = -2; g <= 2; g++) {
        final gx = g * (radius * 0.28);
        final path = Path()
          ..moveTo(cx + gx * 0.35, y - radius * 0.92)
          ..quadraticBezierTo(cx + gx * 1.15, y, cx + gx * 0.35, y + radius * 0.92);
        canvas.drawPath(path, groovePaint);
      }

      // Subtle warm highlight rim on the active center bead
      if (b.rel.abs() < 0.35) {
        final rimPaint = Paint()
          ..color = const Color(0xFFFFD54F).withValues(alpha: 0.45)
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;
        canvas.drawCircle(Offset(cx, y), radius, rimPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RudrakshaMala3DPainter oldDelegate) =>
      oldDelegate.offset != offset;
}
