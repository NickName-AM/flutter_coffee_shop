import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/core/theme/app_pallete.dart';
import 'package:flutter_coffee_shop/core/widgets/search_box.dart';
import 'package:flutter_coffee_shop/features/detail/coffee_detail_page.dart';
import 'package:flutter_coffee_shop/features/home/providers/home_providers.dart';
import 'package:flutter_coffee_shop/features/home/widgets/category_chips.dart';
import 'package:flutter_coffee_shop/features/home/widgets/coffee_card.dart';
import 'package:flutter_coffee_shop/features/profile/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(searchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final filteredMenu = ref.watch(filteredMenuProvider);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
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
                      "Let's do order.",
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
            Expanded(
              child: filteredMenu.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Text('Could not load the menu.\n$error'),
                ),
                data: (coffees) => coffees.isEmpty
                    ? const _EmptyMenu()
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 90),
                        itemCount: coffees.length,
                        itemBuilder: (context, index) => GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            CoffeeDetailPage.route(coffees[index]),
                          ),
                          child: CoffeeCard(coffee: coffees[index]),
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
