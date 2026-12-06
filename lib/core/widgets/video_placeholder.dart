import 'package:halden/core/theme/app_colors.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:halden/core/widgets/pressable.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Stand-in for technique / follow-along videos until the production
/// footage exists. Keeps the final layout (aspect ratio, play affordance,
/// duration label) so swapping in a real player is a local change.
///
// TODO(video): replace with a `video_player` backed widget that streams
/// from the CMS (Supabase storage) with adaptive bitrate.
class VideoPlaceholder extends StatelessWidget {
  const VideoPlaceholder({
    this.label,
    this.onPlay,
    this.aspectRatio = 16 / 10,
    this.borderRadius = Radii.card,
    this.compact = false,
    this.overlay,
    super.key,
  });

  /// Caption in the corner, e.g. "Technique video · 0:45".
  final String? label;
  final VoidCallback? onPlay;
  final double aspectRatio;
  final BorderRadius borderRadius;

  /// Smaller play button for grid thumbnails.
  final bool compact;

  /// Optional widget stacked on top (chips, favourite button).
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final playSize = compact ? 40.0 : 64.0;
    return Semantics(
      label: label ?? 'Video',
      button: onPlay != null,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [BrandColors.forestRaised, BrandColors.forestDeep],
                  ),
                ),
              ),
              // Soft horizon lines suggest a mat / floor without content.
              const CustomPaint(painter: _HorizonPainter()),
              Center(
                child: Pressable(
                  onTap: onPlay,
                  child: Container(
                    width: playSize,
                    height: playSize,
                    decoration: BoxDecoration(
                      color: BrandColors.mint,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: BrandColors.mint.withValues(alpha: 0.35), blurRadius: 24)],
                    ),
                    child: Icon(LucideIcons.play, size: playSize * 0.4, color: BrandColors.forestDeep),
                  ),
                ),
              ),
              if (label != null)
                Positioned(
                  left: Insets.sm,
                  bottom: Insets.sm,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(Radii.pill),
                    ),
                    child: Text(
                      label!,
                      style: context.text.labelMedium!.copyWith(
                        color: BrandColors.offWhite,
                        fontFeatures: tabularFigures,
                      ),
                    ),
                  ),
                ),
              ?overlay,
            ],
          ),
        ),
      ),
    );
  }
}

class _HorizonPainter extends CustomPainter {
  const _HorizonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = BrandColors.offWhite.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 1; i <= 3; i++) {
      final y = size.height * (0.62 + i * 0.09);
      final path = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(size.width / 2, y - 14, size.width, y + 6);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_HorizonPainter oldDelegate) => false;
}
