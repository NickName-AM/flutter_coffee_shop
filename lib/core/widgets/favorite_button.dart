import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/app_notice.dart';
import 'package:flutter_coffee_shop/features/favorites/providers/favorites_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Circular heart toggle used on every coffee surface (featured card, grid
/// tile, detail page) so the gesture means the same thing everywhere.
///
/// Pops on the way into favorites; silent on the way out.
class FavoriteButton extends ConsumerStatefulWidget {
  final String coffeeId;

  /// Name used in the confirmation notice. Pass null to stay quiet — the
  /// favorites grid already shows the removal by dropping the tile.
  final String? coffeeName;

  final double size;
  final Color background;
  final Color? border;

  const FavoriteButton({
    super.key,
    required this.coffeeId,
    this.coffeeName,
    this.size = 36,
    this.background = AppPallete.white,
    this.border,
  });

  @override
  ConsumerState<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends ConsumerState<FavoriteButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pop;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _pop = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.28), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.28, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    ref.read(favoritesProvider.notifier).toggle(widget.coffeeId);
    // Read back rather than tracking locally, so the animation follows the
    // provider even if something else toggled the same coffee.
    final isFavorite = ref.read(favoritesProvider).contains(widget.coffeeId);
    if (isFavorite) _controller.forward(from: 0);

    final name = widget.coffeeName;
    if (name != null) {
      showAppNotice(
        context,
        isFavorite ? '$name added to favorites' : '$name removed from favorites',
        icon: isFavorite ? Icons.favorite_rounded : Icons.heart_broken_rounded,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = ref.watch(
      favoritesProvider.select((ids) => ids.contains(widget.coffeeId)),
    );

    return Semantics(
      button: true,
      selected: isFavorite,
      label: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      child: GestureDetector(
        onTap: _toggle,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: widget.size,
          height: widget.size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: widget.background,
            shape: BoxShape.circle,
            border: widget.border == null
                ? null
                : Border.all(color: widget.border!),
          ),
          child: ScaleTransition(
            scale: _pop,
            child: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              size: widget.size * 0.5,
              color: isFavorite ? AppPallete.danger : AppPallete.ink,
            ),
          ),
        ),
      ),
    );
  }
}
