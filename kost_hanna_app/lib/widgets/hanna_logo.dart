import 'package:flutter/material.dart';

/// Logo resmi Hanna Kost Pontianak (gaya app badge kotak membulat modern seperti referensi)
class HannaKostLogo extends StatelessWidget {
  final double size;
  final bool frosted;
  final List<Color>? gradientColors;

  const HannaKostLogo({
    super.key,
    this.size = 42,
    this.frosted = false,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    final colors = gradientColors ??
        const [Color(0xFF0284C7), Color(0xFF0EA5E9), Color(0xFF14B8A6)];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: frosted
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.28),
                  Colors.white.withValues(alpha: 0.12),
                ],
              )
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
        border: Border.all(
          color: frosted
              ? Colors.white.withValues(alpha: 0.35)
              : Colors.white.withValues(alpha: 0.2),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (frosted ? Colors.black : colors.first)
                .withValues(alpha: frosted ? 0.14 : 0.28),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.home_work_rounded,
                color: Colors.white,
                size: size * 0.42,
              ),
              Text(
                'HANNA',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: (size * 0.165).clamp(6.5, 13.0),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  height: 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Brand header seragam untuk Navbar & Footer seluruh website
class HannaBrandHeader extends StatelessWidget {
  final String subtitle;
  final bool darkSurface;
  final double logoSize;
  final List<Color>? gradientColors;

  const HannaBrandHeader({
    super.key,
    this.subtitle = 'PONTIANAK',
    this.darkSurface = false,
    this.logoSize = 40,
    this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        HannaKostLogo(size: logoSize, gradientColors: gradientColors),
        const SizedBox(width: 11),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'HANNA KOST',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: darkSurface ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.1,
                color: darkSurface
                    ? Colors.white.withValues(alpha: 0.72)
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
