import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class PremiumNavItem {
  const PremiumNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Circle-free smooth-wave 5-tab footer:
/// - Pure active icon floats cleanly above the wave with a clear visible gap
///   (never touching or overlapping the curve).
/// - Clean labels with no underline below them.
class PremiumBottomNavBar extends StatelessWidget {
  const PremiumBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.items,
    required this.onTap,
  });

  final int selectedIndex;
  final List<PremiumNavItem> items;
  final ValueChanged<int> onTap;

  static const double _totalHeight = 76;
  static const double _barTop = 18;

  @override
  Widget build(BuildContext context) {
    final count = items.length;

    return Container(
      color: AppColors.creamBackground,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: _totalHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final tabWidth = width / count;

              return TweenAnimationBuilder<double>(
                tween: Tween<double>(end: selectedIndex.toDouble()),
                duration: const Duration(milliseconds: 340),
                curve: Curves.easeOutCubic,
                builder: (context, animatedIndex, _) {
                  final centerX = (animatedIndex + 0.5) * tabWidth;

                  return Stack(
                    children: [
                      // 1. White bar with smooth gentle wave curve (bottom of wave at y=48)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _SmoothWaveBarPainter(
                            centerX: centerX,
                            barTop: _barTop,
                            tabWidth: tabWidth,
                          ),
                        ),
                      ),

                      // 2. Pure floating active icon (y=4..29 => ~9px clear gap above wave bottom)
                      Positioned(
                        left: centerX - 16,
                        top: 4,
                        child: IgnorePointer(
                          child: SizedBox(
                            width: 32,
                            height: 28,
                            child: Center(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                transitionBuilder: (child, animation) =>
                                    ScaleTransition(
                                  scale: CurvedAnimation(
                                    parent: animation,
                                    curve: Curves.easeOutBack,
                                  ),
                                  child: child,
                                ),
                                child: Icon(
                                  items[selectedIndex].activeIcon,
                                  key: ValueKey<int>(selectedIndex),
                                  color: AppColors.secondaryMaroon,
                                  size: 25,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // 3. Five tab columns with clean spacing and no underline
                      Positioned(
                        left: 0,
                        right: 0,
                        top: _barTop,
                        bottom: 0,
                        child: Row(
                          children: List.generate(count, (index) {
                            final item = items[index];
                            final selected = index == selectedIndex;

                            return Expanded(
                              child: InkWell(
                                onTap: () => onTap(index),
                                splashColor: AppColors.primarySaffron
                                    .withValues(alpha: 0.14),
                                highlightColor: Colors.transparent,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    AnimatedOpacity(
                                      duration:
                                          const Duration(milliseconds: 160),
                                      opacity: selected ? 0.0 : 1.0,
                                      child: Icon(
                                        item.icon,
                                        size: 22,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: AnimatedDefaultTextStyle(
                                          duration:
                                              const Duration(milliseconds: 220),
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: selected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: selected
                                                ? AppColors.secondaryMaroon
                                                : AppColors.textMuted,
                                          ),
                                          child: Text(
                                            item.label,
                                            maxLines: 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SmoothWaveBarPainter extends CustomPainter {
  _SmoothWaveBarPainter({
    required this.centerX,
    required this.barTop,
    required this.tabWidth,
  });

  final double centerX;
  final double barTop;
  final double tabWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final halfW = math.min(36.0, tabWidth * 0.54);
    const depth = 20.0;
    final handle = halfW * 0.48;

    final leftStart = (centerX - halfW).clamp(0.0, size.width);
    final rightEnd = (centerX + halfW).clamp(0.0, size.width);

    final path = Path()
      ..moveTo(0, barTop)
      ..lineTo(leftStart, barTop)
      ..cubicTo(
        centerX - handle,
        barTop,
        centerX - handle,
        barTop + depth,
        centerX,
        barTop + depth,
      )
      ..cubicTo(
        centerX + handle,
        barTop + depth,
        centerX + handle,
        barTop,
        rightEnd,
        barTop,
      )
      ..lineTo(size.width, barTop)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    // Soft top elevation shadow using lightweight strokes (avoids WebGL drawShadow shaders)
    final shadowOuter = Paint()
      ..color = Colors.black.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0;
    final shadowInner = Paint()
      ..color = Colors.black.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePath = Path()
      ..moveTo(0, barTop)
      ..lineTo(leftStart, barTop)
      ..cubicTo(
        centerX - handle,
        barTop,
        centerX - handle,
        barTop + depth,
        centerX,
        barTop + depth,
      )
      ..cubicTo(
        centerX + handle,
        barTop + depth,
        centerX + handle,
        barTop,
        rightEnd,
        barTop,
      )
      ..lineTo(size.width, barTop);

    final strokePaint = Paint()
      ..color = AppColors.borderWarm
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    canvas.drawPath(strokePath, shadowOuter);
    canvas.drawPath(strokePath, shadowInner);
    canvas.drawPath(strokePath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SmoothWaveBarPainter oldDelegate) =>
      oldDelegate.centerX != centerX ||
      oldDelegate.barTop != barTop ||
      oldDelegate.tabWidth != tabWidth;
}
