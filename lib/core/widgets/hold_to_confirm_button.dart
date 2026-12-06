import 'dart:async';

import 'package:flutter/services.dart';
import 'package:halden/core/theme/app_spacing.dart';
import 'package:halden/core/theme/motion.dart';
import 'package:halden/core/theme/theme_context.dart';
import 'package:material_ui/material_ui.dart';

/// Deliberate "hold to confirm" safety pattern for destructive actions
/// (end session early, reset progress). Fills left→right over [holdDuration]
/// while pressed; releasing early snaps back quickly.
class HoldToConfirmButton extends StatefulWidget {
  const HoldToConfirmButton({
    required this.label,
    required this.holdingLabel,
    required this.onConfirmed,
    this.holdDuration = const Duration(milliseconds: 1500),
    this.destructive = true,
    super.key,
  });

  final String label;
  final String holdingLabel;
  final VoidCallback onConfirmed;
  final Duration holdDuration;
  final bool destructive;

  @override
  State<HoldToConfirmButton> createState() => _HoldToConfirmButtonState();
}

class _HoldToConfirmButtonState extends State<HoldToConfirmButton> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.holdDuration,
    reverseDuration: const Duration(milliseconds: 200),
  )..addStatusListener(_onStatus);

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      unawaited(HapticFeedback.heavyImpact());
      widget.onConfirmed();
    }
  }

  void _start() {
    unawaited(HapticFeedback.lightImpact());
    _controller.forward();
  }

  void _cancel() {
    if (!_controller.isCompleted) _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final accent = widget.destructive ? c.danger : c.brand;
    return Semantics(
      button: true,
      label: '${widget.label}. Press and hold to confirm.',
      onLongPress: widget.onConfirmed,
      child: GestureDetector(
        onTapDown: (_) => _start(),
        onTapUp: (_) => _cancel(),
        onTapCancel: _cancel,
        child: ClipRRect(
          borderRadius: Radii.button,
          child: SizedBox(
            height: 56,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final holding = _controller.value > 0;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.1),
                        border: Border.all(color: accent.withValues(alpha: 0.35)),
                        borderRadius: Radii.button,
                      ),
                    ),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: Curves.linear.transform(_controller.value),
                      child: ColoredBox(color: accent),
                    ),
                    Center(
                      child: AnimatedSwitcher(
                        duration: Motion.fast,
                        child: Text(
                          holding ? widget.holdingLabel : widget.label,
                          key: ValueKey(holding),
                          style: context.text.labelLarge!.copyWith(
                            color: _controller.value > 0.5 ? Colors.white : accent,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
