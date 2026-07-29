import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';

/// Pill selector whose white thumb slides between options with a liquid feel.
///
/// The leading edge follows the eased position while the trailing edge lags
/// behind it, so the pill elongates as it launches; past the midpoint the lag
/// inverts and the trailing edge runs ahead, squeezing the pill against the
/// wall it just hit before it reforms at its resting width.
class LiquidSegmentedControl extends StatefulWidget {
  /// Kept short on purpose — the squash reads as liquid only while the motion
  /// is quick enough to feel like one gesture rather than a slide.
  static const duration = Duration(milliseconds: 260);

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const LiquidSegmentedControl({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  State<LiquidSegmentedControl> createState() => _LiquidSegmentedControlState();
}

class _LiquidSegmentedControlState extends State<LiquidSegmentedControl>
    with SingleTickerProviderStateMixin {
  /// Position of the leading edge over time. No overshoot — all the character
  /// comes from the lag below.
  static const _travelCurve = Curves.easeOutCubic;

  /// Peak elongation/compression as a fraction of one segment. Turn this up
  /// for a wetter, more rubbery pill; down for a firmer one.
  static const _squish = 0.62;

  /// How far the trailing edge lags the leading one, in segments.
  ///
  /// Positive in the first half (pill stretches), negative in the second
  /// (pill compresses), and exactly zero at both ends so the thumb starts and
  /// finishes at its true resting width.
  static double _lag(double t) =>
      _squish * math.sin(math.pi * t) * (1 - 2 * t);

  late final AnimationController _controller;
  late int _from;
  late int _to;

  @override
  void initState() {
    super.initState();
    _from = _to = widget.selectedIndex;
    _controller = AnimationController(
      vsync: this,
      duration: LiquidSegmentedControl.duration,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(LiquidSegmentedControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex == _to) return;
    _from = _to;
    _to = widget.selectedIndex;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppPallete.surface,
        borderRadius: BorderRadius.circular(999),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segment = constraints.maxWidth / widget.options.length;

          return Stack(
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final t = _controller.value;
                  final travelled =
                      _from + (_to - _from) * _travelCurve.transform(t);
                  final width = segment * (1 + _lag(t));

                  // Going right the right edge leads, going left the left
                  // edge does; the trailing edge is then just one width back.
                  final movingRight = _to >= _from;
                  final left = movingRight
                      ? travelled * segment + segment - width
                      : travelled * segment;

                  return Positioned(
                    top: 0,
                    bottom: 0,
                    left: left.clamp(0.0, constraints.maxWidth - width),
                    width: width,
                    child: child!,
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppPallete.white,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  for (var index = 0; index < widget.options.length; index++)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onSelected(index),
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 180),
                            textAlign: TextAlign.center,
                            style: textTheme.labelLarge!.copyWith(
                              fontWeight: FontWeight.w600,
                              color: index == widget.selectedIndex
                                  ? AppPallete.ink
                                  : AppPallete.textMuted,
                            ),
                            child: Text(widget.options[index]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
