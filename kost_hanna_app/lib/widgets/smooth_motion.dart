import 'package:flutter/material.dart';

import '../services/api_service.dart';

/// Transisi halaman 60fps halus (fade + subtle slide)
Route<T> smoothRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.025),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Animasi masuk 60fps bertahap (GPU-accelerated Fade + Slide)
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int delayMs;
  final Duration duration;
  final Offset beginOffset;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delayMs = 0,
    this.duration = const Duration(milliseconds: 420),
    this.beginOffset = const Offset(0, 0.06),
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curved);
    _slide = Tween<Offset>(
      begin: widget.beginOffset,
      end: Offset.zero,
    ).animate(curved);

    if (widget.delayMs <= 0) {
      _controller.forward();
    } else {
      Future.delayed(Duration(milliseconds: widget.delayMs), () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Kartu interaktif dengan efek hover lift 60fps yang halus
class HoverLiftCard extends StatefulWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final Color? color;
  final Color borderColor;
  final Color hoverBorderColor;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const HoverLiftCard({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.color = Colors.white,
    this.borderColor = const Color(0xFFE6EAF3),
    this.hoverBorderColor = const Color(0xFF5C6FE3),
    this.padding,
    this.onTap,
  });

  @override
  State<HoverLiftCard> createState() => _HoverLiftCardState();
}

class _HoverLiftCardState extends State<HoverLiftCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final matrix = Matrix4.identity();
    if (_hovered) {
      matrix.setTranslationRaw(0.0, -4.0, 0.0);
    }

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          transform: matrix,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: widget.borderRadius,
            border: Border.all(
              color: _hovered
                  ? widget.hoverBorderColor.withValues(alpha: 0.45)
                  : widget.borderColor,
              width: _hovered ? 1.3 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1E3A8A)
                    .withValues(alpha: _hovered ? 0.12 : 0.045),
                blurRadius: _hovered ? 26 : 14,
                offset: Offset(0, _hovered ? 12 : 5),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Gambar jaringan dengan transisi fade-in 60fps & fallback gradien modern
class SmoothNetworkImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;

  const SmoothNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final fallback =
        placeholder ??
        Container(
          width: width,
          height: height,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFEEF1F8), Color(0xFFE6F6F0)],
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.king_bed_outlined,
              size: 42,
              color: Color(0xFF9FB0DD),
            ),
          ),
        );

    final resolvedUrl = ApiService.normalizeMediaUrl(url);
    final Widget content = (resolvedUrl == null || resolvedUrl.isEmpty)
        ? fallback
        : Image.network(
            resolvedUrl,
            width: width,
            height: height,
            fit: fit,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded) return child;
              return AnimatedOpacity(
                opacity: frame == null ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: child,
              );
            },
            errorBuilder: (_, _, _) => fallback,
          );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}
