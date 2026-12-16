import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../core/theme/app_theme.dart';

enum SacredIconType {
  panchang,
  rashi,
  gita,
  mantra,
  aarti,
  bhajan,
  puja,
  festival,
}

class SacredIcon extends StatelessWidget {
  final SacredIconType type;
  final double size;
  final Color color;
  final Color accentColor;

  const SacredIcon({
    super.key,
    required this.type,
    this.size = 28,
    this.color = AppColors.saffron,
    this.accentColor = AppColors.gold,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/${type.name}.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
