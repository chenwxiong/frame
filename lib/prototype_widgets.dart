import 'package:flutter/material.dart';

import 'prototype_data.dart';

class PrototypePhoneFrame extends StatelessWidget {
  const PrototypePhoneFrame({
    super.key,
    required this.child,
    this.maxWidth = 430,
    this.expandHeight = true,
  });

  final Widget child;
  final double maxWidth;
  final bool expandHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenSize = MediaQuery.sizeOf(context);
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(0, maxWidth).toDouble()
            : maxWidth;
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : expandHeight
            ? screenSize.height
            : null;

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: width, height: height, child: child),
        );
      },
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(padding: padding, child: child),
    );
  }
}

class PhotoTile extends StatelessWidget {
  const PhotoTile({
    super.key,
    required this.colors,
    this.title,
    this.height = 124,
    this.showInk = false,
    this.child,
  });

  final List<Color> colors;
  final String? title;
  final double height;
  final bool showInk;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _TexturePainter(showInk: showInk)),
            ?_buildTitleOverlay(),
            ?child,
          ],
        ),
      ),
    );
  }

  Widget? _buildTitleOverlay() {
    final title = this.title;
    if (title == null) return null;

    return Align(
      alignment: Alignment.bottomLeft,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            shadows: [Shadow(blurRadius: 10)],
          ),
        ),
      ),
    );
  }
}

class EInkPreview extends StatelessWidget {
  const EInkPreview({
    super.key,
    required this.colors,
    this.label,
    this.aspectRatio = 1.42,
    this.compact = false,
  });

  final List<Color> colors;
  final String? label;
  final double aspectRatio;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final framePadding = compact ? 8.0 : 12.0;

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF313131),
          borderRadius: BorderRadius.circular(8),
        ),
        padding: EdgeInsets.all(framePadding),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFE5E7EB),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              PhotoTile(
                colors: _toGrayPalette(colors),
                height: double.infinity,
                showInk: true,
              ),
              Center(
                child: Icon(
                  Icons.image_outlined,
                  size: compact ? 28 : 42,
                  color: Colors.white70,
                ),
              ),
              if (label != null)
                Positioned(
                  left: 8,
                  bottom: 8,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        label!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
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

  static List<Color> _toGrayPalette(List<Color> colors) {
    return colors.map((color) {
      final red = (color.r * 255).round().clamp(0, 255).toInt();
      final green = (color.g * 255).round().clamp(0, 255).toInt();
      final blue = (color.b * 255).round().clamp(0, 255).toInt();
      final alpha = (color.a * 255).round().clamp(0, 255).toInt();
      final value = (red * 0.3 + green * 0.59 + blue * 0.11).round();
      return Color.fromARGB(alpha, value, value, value);
    }).toList();
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color connectionColor(FrameConnection connection) {
  return switch (connection) {
    FrameConnection.lanOnline => const Color(0xFF16A34A),
    FrameConnection.remoteOnline => const Color(0xFF2563EB),
    FrameConnection.offline => const Color(0xFF9CA3AF),
  };
}

class _TexturePainter extends CustomPainter {
  const _TexturePainter({required this.showInk});

  final bool showInk;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: showInk ? 0.12 : 0.18)
      ..strokeWidth = 1;
    for (var i = 0; i < 7; i++) {
      final y = size.height * (i + 1) / 8;
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 28), paint);
    }

    if (!showInk) {
      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
      canvas.drawCircle(
        Offset(size.width * 0.72, size.height * 0.24),
        size.shortestSide * 0.24,
        glowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TexturePainter oldDelegate) {
    return oldDelegate.showInk != showInk;
  }
}
