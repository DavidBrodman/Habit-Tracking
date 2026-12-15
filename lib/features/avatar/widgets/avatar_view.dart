import 'dart:math' as math;

import 'package:habit_spark/features/avatar/models/avatar_item.dart';
import 'package:material_ui/material_ui.dart';

/// Layered avatar widget built on a [Stack]:
/// background -> base character -> outfit -> accessory -> hat.
///
/// Uses clean vector [CustomPaint] layers for MVP and supports seamless
/// drop-in replacement via [AvatarItem.assetPath] for PNG/SVG assets later.
class AvatarView extends StatelessWidget {
  const AvatarView({
    super.key,
    required this.equipment,
    this.size = 168,
    this.borderRadius = 28,
  });

  final AvatarEquipment equipment;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.8),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Background layer
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              child: KeyedSubtree(
                key: ValueKey<String>(equipment.background?.id ?? 'bg_base'),
                child: _buildLayer(
                  item: equipment.background,
                  fallback: CustomPaint(
                    size: Size.square(size),
                    painter: _BackgroundLayerPainter(
                      item: equipment.background,
                      defaultTop: colorScheme.primaryContainer.withValues(
                        alpha: 0.55,
                      ),
                      defaultBottom: colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
              ),
            ),

            // 2. Base character layer
            CustomPaint(
              size: Size.square(size),
              painter: const _BaseCharacterPainter(),
            ),

            // 3. Outfit layer
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: equipment.outfit == null
                  ? const SizedBox.shrink(key: ValueKey<String>('outfit_none'))
                  : KeyedSubtree(
                      key: ValueKey<String>(equipment.outfit!.id),
                      child: _buildLayer(
                        item: equipment.outfit,
                        fallback: CustomPaint(
                          size: Size.square(size),
                          painter: _OutfitLayerPainter(item: equipment.outfit!),
                        ),
                      ),
                    ),
            ),

            // 4. Accessory layer
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: equipment.accessory == null
                  ? const SizedBox.shrink(key: ValueKey<String>('acc_none'))
                  : KeyedSubtree(
                      key: ValueKey<String>(equipment.accessory!.id),
                      child: _buildLayer(
                        item: equipment.accessory,
                        fallback: CustomPaint(
                          size: Size.square(size),
                          painter: _AccessoryLayerPainter(
                            item: equipment.accessory!,
                          ),
                        ),
                      ),
                    ),
            ),

            // 5. Hat layer
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: equipment.hat == null
                  ? const SizedBox.shrink(key: ValueKey<String>('hat_none'))
                  : KeyedSubtree(
                      key: ValueKey<String>(equipment.hat!.id),
                      child: _buildLayer(
                        item: equipment.hat,
                        fallback: CustomPaint(
                          size: Size.square(size),
                          painter: _HatLayerPainter(item: equipment.hat!),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayer({required AvatarItem? item, required Widget fallback}) {
    final path = item?.assetPath;
    if (path != null && path.isNotEmpty) {
      return Image.asset(path, fit: BoxFit.cover);
    }
    return fallback;
  }
}

/// Compact item thumbnail used in the Shop & Wardrobe grid.
class AvatarItemPreview extends StatelessWidget {
  const AvatarItemPreview({super.key, required this.item, this.size = 76});

  final AvatarItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final equipment = switch (item.slot) {
      AvatarSlot.background => AvatarEquipment(background: item),
      AvatarSlot.outfit => AvatarEquipment(outfit: item),
      AvatarSlot.accessory => AvatarEquipment(accessory: item),
      AvatarSlot.hat => AvatarEquipment(hat: item),
    };

    return AvatarView(equipment: equipment, size: size, borderRadius: 18);
  }
}

class _BackgroundLayerPainter extends CustomPainter {
  const _BackgroundLayerPainter({
    required this.item,
    required this.defaultTop,
    required this.defaultBottom,
  });

  final AvatarItem? item;
  final Color defaultTop;
  final Color defaultBottom;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final id = item?.id;

    switch (id) {
      case 'bg_meadow':
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF7DD3FC), Color(0xFFDCFCE7)],
            ).createShader(rect),
        );
        // Sun
        canvas.drawCircle(
          Offset(size.width * 0.78, size.height * 0.22),
          size.width * 0.11,
          Paint()..color = const Color(0xFFFDE047),
        );
        // Rolling hills
        final backHill = Path()
          ..moveTo(0, size.height * 0.76)
          ..quadraticBezierTo(
            size.width * 0.3,
            size.height * 0.62,
            size.width * 0.68,
            size.height * 0.74,
          )
          ..quadraticBezierTo(
            size.width * 0.88,
            size.height * 0.80,
            size.width,
            size.height * 0.70,
          )
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(backHill, Paint()..color = const Color(0xFF4ADE80));
        final frontHill = Path()
          ..moveTo(0, size.height * 0.84)
          ..quadraticBezierTo(
            size.width * 0.55,
            size.height * 0.72,
            size.width,
            size.height * 0.86,
          )
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(frontHill, Paint()..color = const Color(0xFF22C55E));

      case 'bg_sunset':
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFB7185), Color(0xFFF97316), Color(0xFFFDE047)],
            ).createShader(rect),
        );
        // Setting sun glow
        canvas.drawCircle(
          Offset(size.width * 0.5, size.height * 0.62),
          size.width * 0.26,
          Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.45),
        );
        canvas.drawCircle(
          Offset(size.width * 0.5, size.height * 0.62),
          size.width * 0.17,
          Paint()..color = const Color(0xFFFEF9C3),
        );
        // Horizon silhouette
        final ridge = Path()
          ..moveTo(0, size.height * 0.76)
          ..quadraticBezierTo(
            size.width * 0.35,
            size.height * 0.68,
            size.width,
            size.height * 0.78,
          )
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
        canvas.drawPath(ridge, Paint()..color = const Color(0xFF7C2D12));

      case 'bg_night_sky':
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0F172A), Color(0xFF312E81)],
            ).createShader(rect),
        );
        // Crescent moon
        final moonCenter = Offset(size.width * 0.78, size.height * 0.22);
        final moonRadius = size.width * 0.10;
        canvas.drawCircle(
          moonCenter,
          moonRadius,
          Paint()..color = const Color(0xFFFEF08A),
        );
        canvas.drawCircle(
          moonCenter.translate(moonRadius * 0.38, -moonRadius * 0.18),
          moonRadius * 0.82,
          Paint()..color = const Color(0xFF1E1B4B),
        );
        // Stars
        final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.85);
        for (final pos in const [
          Offset(0.18, 0.18),
          Offset(0.32, 0.12),
          Offset(0.22, 0.34),
          Offset(0.62, 0.14),
          Offset(0.84, 0.40),
          Offset(0.14, 0.54),
        ]) {
          canvas.drawCircle(
            Offset(size.width * pos.dx, size.height * pos.dy),
            size.width * 0.014,
            starPaint,
          );
        }

      case 'bg_aurora':
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF020617), Color(0xFF0F172A), Color(0xFF134E4A)],
            ).createShader(rect),
        );
        // Aurora ribbons
        final ribbon1 = Path()
          ..moveTo(0, size.height * 0.36)
          ..cubicTo(
            size.width * 0.28,
            size.height * 0.12,
            size.width * 0.62,
            size.height * 0.44,
            size.width,
            size.height * 0.20,
          )
          ..lineTo(size.width, size.height * 0.38)
          ..cubicTo(
            size.width * 0.62,
            size.height * 0.58,
            size.width * 0.28,
            size.height * 0.26,
            0,
            size.height * 0.52,
          )
          ..close();
        canvas.drawPath(
          ribbon1,
          Paint()
            ..shader = LinearGradient(
              colors: [
                const Color(0xFF2DD4BF).withValues(alpha: 0.65),
                const Color(0xFFA78BFA).withValues(alpha: 0.6),
                const Color(0xFF34D399).withValues(alpha: 0.65),
              ],
            ).createShader(rect),
        );
        final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
        for (final pos in const [
          Offset(0.15, 0.15),
          Offset(0.42, 0.10),
          Offset(0.75, 0.14),
          Offset(0.86, 0.32),
          Offset(0.24, 0.28),
        ]) {
          canvas.drawCircle(
            Offset(size.width * pos.dx, size.height * pos.dy),
            size.width * 0.014,
            starPaint,
          );
        }

      default:
        canvas.drawRect(
          rect,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [defaultTop, defaultBottom],
            ).createShader(rect),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundLayerPainter oldDelegate) =>
      oldDelegate.item?.id != item?.id ||
      oldDelegate.defaultTop != defaultTop ||
      oldDelegate.defaultBottom != defaultBottom;
}

class _BaseCharacterPainter extends CustomPainter {
  const _BaseCharacterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Base minimalist shirt/torso
    final torsoRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(cx, h * 0.88),
        width: w * 0.58,
        height: h * 0.38,
      ),
      topLeft: Radius.circular(w * 0.24),
      topRight: Radius.circular(w * 0.24),
    );
    canvas.drawRRect(torsoRect, Paint()..color = const Color(0xFF64748B));

    // Neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.67),
          width: w * 0.16,
          height: h * 0.12,
        ),
        Radius.circular(w * 0.06),
      ),
      Paint()..color = const Color(0xFFF2BC94),
    );

    // Ears
    final skinPaint = Paint()..color = const Color(0xFFFCD5B5);
    canvas.drawCircle(Offset(cx - w * 0.21, h * 0.49), w * 0.055, skinPaint);
    canvas.drawCircle(Offset(cx + w * 0.21, h * 0.49), w * 0.055, skinPaint);

    // Head
    canvas.drawCircle(Offset(cx, h * 0.47), w * 0.215, skinPaint);

    // Minimal hair fringe on top
    final hairPath = Path()
      ..addArc(
        Rect.fromCircle(center: Offset(cx, h * 0.46), radius: w * 0.22),
        math.pi * 1.05,
        math.pi * 0.90,
      )
      ..quadraticBezierTo(cx + w * 0.08, h * 0.35, cx, h * 0.34)
      ..quadraticBezierTo(cx - w * 0.10, h * 0.36, cx - w * 0.215, h * 0.42)
      ..close();
    canvas.drawPath(hairPath, Paint()..color = const Color(0xFF334155));

    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF1E293B);
    final eyeY = h * 0.48;
    final eyeDx = w * 0.075;
    canvas.drawCircle(Offset(cx - eyeDx, eyeY), w * 0.024, eyePaint);
    canvas.drawCircle(Offset(cx + eyeDx, eyeY), w * 0.024, eyePaint);

    // Eye catchlights
    final shinePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(cx - eyeDx + w * 0.008, eyeY - w * 0.008),
      w * 0.008,
      shinePaint,
    );
    canvas.drawCircle(
      Offset(cx + eyeDx + w * 0.008, eyeY - w * 0.008),
      w * 0.008,
      shinePaint,
    );

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFFB7185).withValues(alpha: 0.32);
    canvas.drawCircle(Offset(cx - w * 0.12, h * 0.53), w * 0.032, cheekPaint);
    canvas.drawCircle(Offset(cx + w * 0.12, h * 0.53), w * 0.032, cheekPaint);

    // Friendly smile
    final smilePaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.535),
        width: w * 0.11,
        height: h * 0.07,
      ),
      0.15 * math.pi,
      0.70 * math.pi,
      false,
      smilePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OutfitLayerPainter extends CustomPainter {
  const _OutfitLayerPainter({required this.item});

  final AvatarItem item;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final torsoRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(cx, h * 0.88),
        width: w * 0.60,
        height: h * 0.39,
      ),
      topLeft: Radius.circular(w * 0.24),
      topRight: Radius.circular(w * 0.24),
    );

    switch (item.id) {
      case 'outfit_hoodie':
        canvas.drawRRect(torsoRect, Paint()..color = item.primaryColor);
        // Hood collar rim
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, h * 0.70),
            width: w * 0.28,
            height: h * 0.12,
          ),
          0,
          math.pi,
          false,
          Paint()
            ..color = item.secondaryColor ?? Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.028
            ..strokeCap = StrokeCap.round,
        );
        // Drawstrings
        final stringPaint = Paint()
          ..color = item.secondaryColor ?? Colors.white
          ..strokeWidth = w * 0.016
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(cx - w * 0.055, h * 0.74),
          Offset(cx - w * 0.055, h * 0.87),
          stringPaint,
        );
        canvas.drawLine(
          Offset(cx + w * 0.055, h * 0.74),
          Offset(cx + w * 0.055, h * 0.87),
          stringPaint,
        );

      case 'outfit_sport':
        canvas.drawRRect(torsoRect, Paint()..color = item.primaryColor);
        // Center zip line
        final stripePaint = Paint()
          ..color = item.secondaryColor ?? Colors.white
          ..strokeWidth = w * 0.02
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(cx, h * 0.70),
          Offset(cx, h),
          stripePaint,
        );
        // Athletic chest chevron stripe
        final chevron = Path()
          ..moveTo(cx - w * 0.25, h * 0.82)
          ..lineTo(cx, h * 0.90)
          ..lineTo(cx + w * 0.25, h * 0.82);
        canvas.drawPath(
          chevron,
          Paint()
            ..color = item.secondaryColor ?? Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.032
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round,
        );

      case 'outfit_blazer':
        canvas.drawRRect(torsoRect, Paint()..color = item.primaryColor);
        // Crisp white inner shirt V
        final shirtV = Path()
          ..moveTo(cx - w * 0.09, h * 0.69)
          ..lineTo(cx, h * 0.89)
          ..lineTo(cx + w * 0.09, h * 0.69)
          ..close();
        canvas.drawPath(
          shirtV,
          Paint()..color = item.secondaryColor ?? Colors.white,
        );
        // Blazer lapels
        final lapelPaint = Paint()..color = const Color(0xFF1E293B);
        final leftLapel = Path()
          ..moveTo(cx - w * 0.09, h * 0.69)
          ..lineTo(cx - w * 0.14, h * 0.79)
          ..lineTo(cx, h * 0.89)
          ..close();
        final rightLapel = Path()
          ..moveTo(cx + w * 0.09, h * 0.69)
          ..lineTo(cx + w * 0.14, h * 0.79)
          ..lineTo(cx, h * 0.89)
          ..close();
        canvas.drawPath(leftLapel, lapelPaint);
        canvas.drawPath(rightLapel, lapelPaint);

      case 'outfit_cape':
        // Sweeping hero cape drape
        final cape = Path()
          ..moveTo(cx - w * 0.22, h * 0.70)
          ..lineTo(cx - w * 0.38, h)
          ..lineTo(cx + w * 0.38, h)
          ..lineTo(cx + w * 0.22, h * 0.70)
          ..close();
        canvas.drawPath(cape, Paint()..color = item.primaryColor);
        // Inner dark tunic
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromCenter(
              center: Offset(cx, h * 0.89),
              width: w * 0.44,
              height: h * 0.36,
            ),
            topLeft: Radius.circular(w * 0.16),
            topRight: Radius.circular(w * 0.16),
          ),
          Paint()..color = const Color(0xFF1E293B),
        );
        // Golden clasp & collar cord
        final goldPaint = Paint()..color = item.secondaryColor ?? Colors.amber;
        canvas.drawLine(
          Offset(cx - w * 0.14, h * 0.73),
          Offset(cx + w * 0.14, h * 0.73),
          Paint()
            ..color = item.secondaryColor ?? Colors.amber
            ..strokeWidth = w * 0.022,
        );
        canvas.drawCircle(Offset(cx - w * 0.14, h * 0.73), w * 0.032, goldPaint);
        canvas.drawCircle(Offset(cx + w * 0.14, h * 0.73), w * 0.032, goldPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OutfitLayerPainter oldDelegate) =>
      oldDelegate.item.id != item.id;
}

class _AccessoryLayerPainter extends CustomPainter {
  const _AccessoryLayerPainter({required this.item});

  final AvatarItem item;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    switch (item.id) {
      case 'acc_glasses':
        final eyeY = h * 0.48;
        final eyeDx = w * 0.082;
        final radius = w * 0.062;
        final lensFill = Paint()
          ..color = (item.secondaryColor ?? Colors.lightBlue).withValues(
            alpha: 0.28,
          );
        final framePaint = Paint()
          ..color = item.primaryColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.022;

        canvas.drawCircle(Offset(cx - eyeDx, eyeY), radius, lensFill);
        canvas.drawCircle(Offset(cx + eyeDx, eyeY), radius, lensFill);
        canvas.drawCircle(Offset(cx - eyeDx, eyeY), radius, framePaint);
        canvas.drawCircle(Offset(cx + eyeDx, eyeY), radius, framePaint);
        // Bridge
        canvas.drawLine(
          Offset(cx - eyeDx + radius, eyeY),
          Offset(cx + eyeDx - radius, eyeY),
          framePaint,
        );

      case 'acc_scarf':
        // Hanging tail
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx + w * 0.05, h * 0.70, w * 0.09, h * 0.22),
            Radius.circular(w * 0.04),
          ),
          Paint()..color = item.primaryColor,
        );
        // Accent stripe on tail
        canvas.drawRect(
          Rect.fromLTWH(cx + w * 0.05, h * 0.83, w * 0.09, h * 0.03),
          Paint()..color = item.secondaryColor ?? Colors.amber,
        );
        // Neck wrap
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, h * 0.69),
              width: w * 0.34,
              height: h * 0.10,
            ),
            Radius.circular(w * 0.05),
          ),
          Paint()..color = item.primaryColor,
        );
        // Gold stripe on wrap
        canvas.drawLine(
          Offset(cx - w * 0.12, h * 0.69),
          Offset(cx + w * 0.12, h * 0.69),
          Paint()
            ..color = item.secondaryColor ?? Colors.amber
            ..strokeWidth = w * 0.018
            ..strokeCap = StrokeCap.round,
        );

      case 'acc_headphones':
        // Headband arc
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, h * 0.47), radius: w * 0.245),
          math.pi * 1.02,
          math.pi * 0.96,
          false,
          Paint()
            ..color = item.primaryColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.035
            ..strokeCap = StrokeCap.round,
        );
        // Earcups
        final cupPaint = Paint()..color = item.primaryColor;
        final padPaint = Paint()..color = item.secondaryColor ?? Colors.white;
        for (final sign in const [-1.0, 1.0]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(cx + sign * w * 0.245, h * 0.49),
                width: w * 0.08,
                height: h * 0.14,
              ),
              Radius.circular(w * 0.04),
            ),
            cupPaint,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(cx + sign * w * 0.22, h * 0.49),
                width: w * 0.03,
                height: h * 0.11,
              ),
              Radius.circular(w * 0.02),
            ),
            padPaint,
          );
        }

      case 'acc_spark_aura':
        // Soft golden halo ring
        canvas.drawCircle(
          Offset(cx, h * 0.47),
          w * 0.34,
          Paint()
            ..color = item.primaryColor.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = w * 0.028,
        );
        // Sparkling 4-point stars
        final sparkPaint = Paint()..color = item.secondaryColor ?? Colors.amber;
        final sparkBorder = Paint()..color = item.primaryColor;
        for (final spec in const [
          (0.18, 0.24, 0.06),
          (0.84, 0.26, 0.055),
          (0.14, 0.62, 0.045),
          (0.86, 0.60, 0.05),
        ]) {
          final center = Offset(w * spec.$1, h * spec.$2);
          final r = w * spec.$3;
          _drawFourPointStar(canvas, center, r, sparkBorder);
          _drawFourPointStar(canvas, center, r * 0.65, sparkPaint);
        }
    }
  }

  void _drawFourPointStar(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _AccessoryLayerPainter oldDelegate) =>
      oldDelegate.item.id != item.id;
}

class _HatLayerPainter extends CustomPainter {
  const _HatLayerPainter({required this.item});

  final AvatarItem item;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    switch (item.id) {
      case 'hat_beanie':
        // Pom-pom
        canvas.drawCircle(
          Offset(cx, h * 0.16),
          w * 0.05,
          Paint()..color = item.secondaryColor ?? Colors.white,
        );
        // Dome
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, h * 0.35),
            width: w * 0.44,
            height: h * 0.32,
          ),
          math.pi,
          math.pi,
          true,
          Paint()..color = item.primaryColor,
        );
        // Ribbed cuff
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, h * 0.34),
              width: w * 0.46,
              height: h * 0.08,
            ),
            Radius.circular(w * 0.04),
          ),
          Paint()..color = item.secondaryColor ?? Colors.orangeAccent,
        );

      case 'hat_cap':
        // Cap dome
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, h * 0.36),
            width: w * 0.44,
            height: h * 0.28,
          ),
          math.pi,
          math.pi,
          true,
          Paint()..color = item.primaryColor,
        );
        // Cap visor extending right
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(cx - w * 0.18, h * 0.32, w * 0.48, h * 0.065),
            Radius.circular(w * 0.04),
          ),
          Paint()..color = item.primaryColor,
        );
        // Front badge dot
        canvas.drawCircle(
          Offset(cx, h * 0.28),
          w * 0.032,
          Paint()..color = item.secondaryColor ?? Colors.white,
        );

      case 'hat_wizard':
        // Pointed cone
        final cone = Path()
          ..moveTo(cx - w * 0.20, h * 0.34)
          ..lineTo(cx + w * 0.04, h * 0.07)
          ..lineTo(cx + w * 0.20, h * 0.34)
          ..close();
        canvas.drawPath(cone, Paint()..color = item.primaryColor);
        // Wide brim
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(cx, h * 0.34),
            width: w * 0.58,
            height: h * 0.09,
          ),
          Paint()..color = item.primaryColor,
        );
        // Golden ribbon band
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(cx, h * 0.31),
            width: w * 0.36,
            height: h * 0.035,
          ),
          Paint()..color = item.secondaryColor ?? Colors.amber,
        );
        // Small star on hat
        canvas.drawCircle(
          Offset(cx + w * 0.01, h * 0.22),
          w * 0.028,
          Paint()..color = item.secondaryColor ?? Colors.amber,
        );

      case 'hat_crown':
        final crown = Path()
          ..moveTo(cx - w * 0.18, h * 0.32)
          ..lineTo(cx - w * 0.21, h * 0.16)
          ..lineTo(cx - w * 0.08, h * 0.24)
          ..lineTo(cx, h * 0.11)
          ..lineTo(cx + w * 0.08, h * 0.24)
          ..lineTo(cx + w * 0.21, h * 0.16)
          ..lineTo(cx + w * 0.18, h * 0.32)
          ..close();
        canvas.drawPath(crown, Paint()..color = item.primaryColor);
        // Crown rim highlight
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(cx, h * 0.31),
              width: w * 0.38,
              height: h * 0.05,
            ),
            Radius.circular(w * 0.025),
          ),
          Paint()..color = const Color(0xFFCA8A04),
        );
        // Jewels
        canvas.drawCircle(
          Offset(cx, h * 0.25),
          w * 0.026,
          Paint()..color = item.secondaryColor ?? Colors.red,
        );
        canvas.drawCircle(
          Offset(cx - w * 0.11, h * 0.27),
          w * 0.018,
          Paint()..color = const Color(0xFF10B981),
        );
        canvas.drawCircle(
          Offset(cx + w * 0.11, h * 0.27),
          w * 0.018,
          Paint()..color = const Color(0xFF38BDF8),
        );
    }
  }

  @override
  bool shouldRepaint(covariant _HatLayerPainter oldDelegate) =>
      oldDelegate.item.id != item.id;
}
