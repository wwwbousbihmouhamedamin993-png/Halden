import 'package:halden/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The Halden "steady flame" mark, drawn as vector paths traced from the
/// brand artwork. Symbol only — the brand never pairs it with a wordmark.
class HaldenFlame extends StatelessWidget {
  const HaldenFlame({this.size = 28, this.color = BrandColors.forest, this.coreColor = BrandColors.mint, super.key});

  /// Light flame for use on forest/dark surfaces (app icon style).
  const HaldenFlame.onDark({this.size = 28, super.key}) : color = BrandColors.offWhite, coreColor = BrandColors.mint;

  /// Height of the mark; width follows the artwork's aspect ratio.
  final double size;
  final Color color;
  final Color coreColor;

  static const double aspectRatio = 580 / 760;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Halden',
      image: true,
      child: SizedBox(
        height: size,
        width: size * aspectRatio,
        child: CustomPaint(painter: _FlamePainter(color, coreColor)),
      ),
    );
  }
}

class _FlamePainter extends CustomPainter {
  const _FlamePainter(this.color, this.coreColor);

  final Color color;
  final Color coreColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.height)
      ..drawPath(_outer, Paint()..color = color)
      ..drawPath(_core, Paint()..color = coreColor);
  }

  @override
  bool shouldRepaint(_FlamePainter old) => old.color != color || old.coreColor != coreColor;
}

// Paths are normalised to the artwork height (760 px) so x ∈ [0, 0.76].
final Path _outer = Path()
  ..moveTo(0.4166, 0.9705)
  ..cubicTo(0.4886, 0.9599, 0.5541, 0.9307, 0.6151, 0.8820)
  ..cubicTo(0.7724, 0.7566, 0.7975, 0.5392, 0.6759, 0.3572)
  ..cubicTo(0.6384, 0.3011, 0.6024, 0.2616, 0.4947, 0.1579)
  ..cubicTo(0.4358, 0.1011, 0.4030, 0.0675, 0.3803, 0.0404)
  ..cubicTo(0.3743, 0.0334, 0.3691, 0.0276, 0.3686, 0.0276)
  ..cubicTo(0.3680, 0.0276, 0.3639, 0.0364, 0.3593, 0.0474)
  ..cubicTo(0.3071, 0.1734, 0.2909, 0.3145, 0.3125, 0.4533)
  ..cubicTo(0.3142, 0.4641, 0.3154, 0.4732, 0.3153, 0.4734)
  ..cubicTo(0.3150, 0.4736, 0.3083, 0.4705, 0.3003, 0.4664)
  ..cubicTo(0.2530, 0.4428, 0.2228, 0.4039, 0.2064, 0.3462)
  ..cubicTo(0.2034, 0.3354, 0.1974, 0.3066, 0.1974, 0.3029)
  ..cubicTo(0.1974, 0.3001, 0.1297, 0.3661, 0.1126, 0.3855)
  ..cubicTo(0.0263, 0.4838, -0.0030, 0.5882, 0.0212, 0.7092)
  ..cubicTo(0.0505, 0.8557, 0.1717, 0.9582, 0.3322, 0.9724)
  ..cubicTo(0.3505, 0.9739, 0.4005, 0.9729, 0.4166, 0.9705)
  ..close();

final Path _core = Path()
  ..moveTo(0.4187, 0.9041)
  ..cubicTo(0.4589, 0.8971, 0.4914, 0.8809, 0.5159, 0.8557)
  ..cubicTo(0.5279, 0.8433, 0.5329, 0.8362, 0.5395, 0.8220)
  ..cubicTo(0.5603, 0.7776, 0.5555, 0.7254, 0.5266, 0.6771)
  ..cubicTo(0.5079, 0.6461, 0.4868, 0.6217, 0.4189, 0.5522)
  ..cubicTo(0.3746, 0.5067, 0.3689, 0.5014, 0.3683, 0.5042)
  ..cubicTo(0.3666, 0.5099, 0.3671, 0.5454, 0.3691, 0.5588)
  ..cubicTo(0.3711, 0.5725, 0.3759, 0.5934, 0.3796, 0.6038)
  ..cubicTo(0.3807, 0.6070, 0.3813, 0.6099, 0.3811, 0.6103)
  ..cubicTo(0.3796, 0.6116, 0.3633, 0.6025, 0.3570, 0.5968)
  ..cubicTo(0.3487, 0.5893, 0.3374, 0.5728, 0.3309, 0.5586)
  ..lineTo(0.3262, 0.5483)
  ..lineTo(0.3183, 0.5600)
  ..cubicTo(0.3080, 0.5750, 0.3011, 0.5838, 0.2770, 0.6125)
  ..cubicTo(0.2172, 0.6836, 0.2009, 0.7172, 0.2008, 0.7697)
  ..cubicTo(0.2008, 0.7907, 0.2022, 0.7989, 0.2092, 0.8168)
  ..cubicTo(0.2343, 0.8820, 0.3257, 0.9200, 0.4187, 0.9041)
  ..close();
