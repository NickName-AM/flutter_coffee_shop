import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/search_box.dart';
import 'package:flutter_coffee_shop/features/detail/coffee_detail_page.dart';
import 'package:flutter_coffee_shop/features/home/providers/home_providers.dart';
import 'package:flutter_coffee_shop/features/home/widgets/category_chips.dart';
import 'package:flutter_coffee_shop/features/home/widgets/coffee_grid_card.dart';
import 'package:flutter_coffee_shop/features/home/widgets/featured_coffee_card.dart';
import 'package:flutter_coffee_shop/features/profile/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  late final AnimationController _headerController;
  late final Animation<double> _headerAnimation;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(searchQueryProvider),
    );
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: 1,
    );
    _headerAnimation = CurvedAnimation(
      parent: _headerController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _headerController.dispose();
    super.dispose();
  }

  /// How many pixels of downward scroll it takes to fully collapse the header.
  static const _collapseRange = 200.0;

  bool _onScrollNotification(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;
    if (notification is ScrollUpdateNotification) {
      final delta = notification.scrollDelta ?? 0;
      if (delta > 0) {
        // Ignore the bounce-back from a top overscroll, which would
        // otherwise re-collapse the header right after it expanded.
        if (metrics.pixels <= metrics.minScrollExtent) return false;
        _headerController.stop();
        _headerController.value = (_headerController.value -
                delta / _collapseRange)
            .clamp(0.0, 1.0);
      } else if (delta < 0) {
        // Ignore the bounce-back from a bottom overscroll, which would
        // otherwise re-expand the header at the end of the list.
        if (metrics.pixels >= metrics.maxScrollExtent) return false;
        _headerController.forward();
      }
    } else if (notification is ScrollEndNotification) {
      // Snap a drag-released header to the nearest state, but never fight
      // an expand/collapse animation that is already running.
      if (!_headerController.isAnimating &&
          _headerController.value > 0 &&
          _headerController.value < 1) {
        _headerController.value > 0.5
            ? _headerController.forward()
            : _headerController.reverse();
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final filteredMenu = ref.watch(filteredMenuProvider);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizeTransition(
              sizeFactor: _headerAnimation,
              axisAlignment: -1,
              child: FadeTransition(
                opacity: _headerAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.waving_hand,
                                  color: AppPallete.yellow,
                                  size: 18,
                                ),
                                const SizedBox(width: 5),
                                Text("Hi ${profile.name}"),
                              ],
                            ),
                            Text(
                              "Let's order.",
                              style: textTheme.titleMedium!.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        ClipOval(
                          child: Image.asset(
                            profile.avatarAsset,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SearchBox(
                      controller: _searchController,
                      hintText: 'Search coffee, flavor...',
                      onChanged: (value) =>
                          ref.read(searchQueryProvider.notifier).state = value,
                    ),
                    const SizedBox(height: 25),
                    const CategoryChips(),
                    const SizedBox(height: 15),
                  ],
                ),
              ),
            ),
            Expanded(
              child: filteredMenu.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Text('Could not load the menu.\n$error'),
                ),
                data: (coffees) => coffees.isEmpty
                    ? const _EmptyMenu()
                    : NotificationListener<ScrollNotification>(
                        onNotification: _onScrollNotification,
                        child: CustomScrollView(
                          slivers: [
                            SliverToBoxAdapter(
                              child: GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  CoffeeDetailPage.route(coffees.first),
                                ),
                                child: FeaturedCoffeeCard(
                                  coffee: coffees.first,
                                ),
                              ),
                            ),
                            SliverPadding(
                              padding: const EdgeInsets.only(
                                top: 14,
                                bottom: 110,
                              ),
                              sliver: SliverGrid(
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      mainAxisSpacing: 12,
                                      crossAxisSpacing: 12,
                                      mainAxisExtent: 168,
                                    ),
                                delegate: SliverChildBuilderDelegate(
                                  childCount: coffees.length - 1,
                                  (context, index) => GestureDetector(
                                    onTap: () => Navigator.push(
                                      context,
                                      CoffeeDetailPage.route(
                                        coffees[index + 1],
                                      ),
                                    ),
                                    child: CoffeeGridCard(
                                      coffee: coffees[index + 1],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyMenu extends StatelessWidget {
  const _EmptyMenu();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.coffee_outlined, size: 48, color: AppPallete.grey),
          const SizedBox(height: 10),
          Text(
            'No coffee found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text(
            'Try a different search or category.',
            style: TextStyle(color: AppPallete.grey),
          ),
        ],
      ),
    );
  }
}
