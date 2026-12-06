import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/chunky_box.dart';

// THE PICTURE ON EVERY EMPTY SCREEN: A WHITE TILE IN A DASHED MINT CIRCLE,
// WITH A SMALL ROUND BADGE (A TICK, A PLUS, A MAGNIFIER...).
// IT POPS IN GENTLY THE FIRST TIME IT SHOWS
class EmptyPicture extends StatelessWidget {
  const EmptyPicture({
    super.key,
    required this.picture,
    required this.badgeIcon,
    this.badgeColor = AppColors.freshOk,
    this.size = 180,
  });

  final String picture; // AN SVG FROM assets/
  final IconData badgeIcon;
  final Color badgeColor;
  final double size; // THE CIRCLE'S WIDTH

  @override
  Widget build(BuildContext context) {
    // 1 - EVERYTHING GROWS WITH THE CIRCLE
    final tileSize = size * 0.53;
    final badgeSize = size * 0.2;

    // 2 - THE PICTURE ON A FLOATING WHITE TILE, THE BADGE ON ITS CORNER
    final tile = Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: tileSize,
          height: tileSize,
          padding: EdgeInsets.all(tileSize * 0.19),
          decoration: chunkyBox(radius: tileSize * 0.25, floating: true),
          child: SvgPicture.asset(picture),
        ),
        Positioned(
          right: -badgeSize / 3,
          bottom: -badgeSize / 3,
          child: Container(
            width: badgeSize,
            height: badgeSize,
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.inkPrimary, width: 2),
            ),
            child: Icon(
              badgeIcon,
              size: badgeSize * 0.6,
              color: AppColors.surface,
            ),
          ),
        ),
      ],
    );

    // 3 - THE DASHED CIRCLE, AND A SMALL POP WHEN IT FIRST APPEARS
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _DashedCirclePainter(),
          child: Center(child: tile),
        ),
      ),
    );
  }
}

// A MINT CIRCLE WITH A DASHED INK OUTLINE
class _DashedCirclePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 1;

    // 1 - THE MINT FILL
    canvas.drawCircle(center, radius, Paint()..color = AppColors.freshOkSoft);

    // 2 - THE DASHES: 40 SHORT ARCS AROUND THE CIRCLE
    final outline = Paint()
      ..color = AppColors.inkPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const dashCount = 40;
    const step = 2 * pi / dashCount;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var index = 0; index < dashCount; index++) {
      canvas.drawArc(rect, index * step, step * 0.55, false, outline);
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter oldDelegate) => false;
}
