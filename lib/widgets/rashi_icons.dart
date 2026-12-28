import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Premium minimal vector zodiac icons for all 12 Vedic Rashis.
/// Replaces inconsistent Android system emojis with uniform fine-line SVGs.
class RashiIcon extends StatelessWidget {
  final String rashiKey;
  final double size;
  final Color? color;
  final bool showBadge;
  final bool selected;

  const RashiIcon({
    super.key,
    required this.rashiKey,
    this.size = 28,
    this.color,
    this.showBadge = true,
    this.selected = false,
  });

  static const Map<String, String> _svgPaths = {
    // Aries — Ram horns
    'mesha':
        '<path d="M12 20V11c0-3.5-2.2-6-5-6-2 0-3 1.4-3 3m8 3c0-3.5 2.2-6 5-6 2 0 3 1.4 3 3"/>',
    // Taurus — Bull head & horns
    'vrishabha':
        '<circle cx="12" cy="14" r="5"/><path d="M5 5c1 4 3.5 5 7 5s6-1 7-5"/>',
    // Gemini — Pillars
    'mithuna':
        '<path d="M6 5c3.5 1.5 8.5 1.5 12 0M6 19c3.5-1.5 8.5-1.5 12 0M9 6v12M15 6v12"/>',
    // Cancer — Swirling twin arcs
    'karka':
        '<circle cx="8" cy="10" r="2.6"/><circle cx="16" cy="14" r="2.6"/><path d="M10.6 9.5C13 6.5 17.5 6.5 19.5 9M13.4 14.5C11 17.5 6.5 17.5 4.5 15"/>',
    // Leo — Lion loop
    'simha':
        '<circle cx="8" cy="13.5" r="3.2"/><path d="M11 12c.8-4.5 3.6-6.5 6-5.5 2 .8 2.2 3.2 1 5.8-.9 2-1.2 4.2.5 5.2 1 .6 2 .2 2.5-.8"/>',
    // Virgo — M with loop
    'kanya':
        '<path d="M4.5 18V9c0-2 1.2-3 2.5-3s2.5 1 2.5 3v9m0-9c0-2 1.2-3 2.5-3s2.5 1 2.5 3v9m0-7c1.6-2.5 4.2-2.2 4.2.5 0 3.2-2.5 5.8-5.2 7.5M14.5 15c1.5 2 3.2 3 5 3"/>',
    // Libra — Scales & sun arc
    'tula':
        '<path d="M4 18h16M4 14h4.2a4 4 0 0 1 7.6 0H20"/>',
    // Scorpio — M with arrow tail
    'vrishchika':
        '<path d="M4 18V9c0-2 1.2-3 2.5-3s2.5 1 2.5 3v9m0-9c0-2 1.2-3 2.5-3s2.5 1 2.5 3v6.5c0 2 1.2 3 3 3h2.5m-2-2.5L20 18.5 17.5 21"/>',
    // Sagittarius — Archer arrow
    'dhanu':
        '<path d="M5 19L19 5M12 5h7v7M8 10l6 6"/>',
    // Capricorn — Sea-goat glyph
    'makara':
        '<path d="M4.5 8c2-2 4.5-1 4.5 2v9m0-9c0-2.5 2-4 3.8-3 1.5.8 1.7 2.8 1.2 5l-.8 3.5c-.5 2.2 1 4 3 4 2.2 0 3.6-1.6 3.6-3.5s-1.5-3.2-3.2-3.2-2.8 1.2-2.8 2.8"/>',
    // Aquarius — Twin waves
    'kumbha':
        '<path d="M4 9.5l3-3 3 3 3-3 3 3 3-3M4 16l3-3 3 3 3-3 3 3 3-3"/>',
    // Pisces — Twin fish arcs
    'meena':
        '<path d="M6.5 4.5c3.2 4.5 3.2 10.5 0 15M17.5 4.5c-3.2 4.5-3.2 10.5 0 15M5 12h14"/>',
  };

  static Color accentFor(String key) {
    switch (key) {
      case 'mesha':
      case 'simha':
      case 'dhanu':
        return const Color(0xFFE65100); // Fire — Warm Saffron
      case 'vrishabha':
      case 'kanya':
      case 'makara':
        return const Color(0xFF2E7D32); // Earth — Deep Forest
      case 'mithuna':
      case 'tula':
      case 'kumbha':
        return const Color(0xFF1565C0); // Air — Royal Blue
      case 'karka':
      case 'vrishchika':
      case 'meena':
        return const Color(0xFF6A1B9A); // Water — Deep Plum
      default:
        return const Color(0xFFE65100);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseAccent = accentFor(rashiKey);
    final strokeColor = color ??
        (selected
            ? (isDark ? const Color(0xFFFFB74D) : const Color(0xFFD84315))
            : (isDark ? Color.lerp(baseAccent, Colors.white, 0.42)! : baseAccent));

    final body = _svgPaths[rashiKey] ?? _svgPaths['mesha']!;
    final hex =
        '#${strokeColor.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
    final svg = '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="$hex" stroke-width="1.85" stroke-linecap="round" stroke-linejoin="round">
  $body
</svg>
''';

    final glyph = SvgPicture.string(
      svg,
      width: size,
      height: size,
    );

    if (!showBadge) return glyph;

    final badgeSize = size * 1.78;
    return Container(
      width: badgeSize,
      height: badgeSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: strokeColor.withValues(alpha: isDark ? 0.16 : 0.1),
        border: Border.all(
          color: strokeColor.withValues(alpha: selected ? 0.55 : 0.22),
          width: 1,
        ),
      ),
      child: glyph,
    );
  }
}
