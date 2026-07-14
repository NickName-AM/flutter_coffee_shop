import 'package:flutter_coffee_shop/features/home/providers/home_providers.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/models/coffee.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  setUp(() async {
    container = ProviderContainer();
    await container.read(menuProvider.future);
  });

  tearDown(() => container.dispose());

  List<Coffee> filtered() =>
      container.read(filteredMenuProvider).requireValue;

  test('no query and no category returns the full menu', () {
    expect(filtered().length, greaterThanOrEqualTo(8));
  });

  test('category filter narrows to that category only', () {
    container.read(selectedCategoryProvider.notifier).state =
        CoffeeCategory.latte;
    final result = filtered();
    expect(result, isNotEmpty);
    expect(
      result.every((coffee) => coffee.category == CoffeeCategory.latte),
      isTrue,
    );
  });

  test('search is case-insensitive and matches name/flavor', () {
    container.read(searchQueryProvider.notifier).state = 'CARAMEL';
    final result = filtered();
    expect(result, isNotEmpty);
    expect(
      result.every(
        (coffee) =>
            coffee.name.toLowerCase().contains('caramel') ||
            coffee.flavor.toLowerCase().contains('caramel'),
      ),
      isTrue,
    );
  });

  test('query and category combine', () {
    container.read(selectedCategoryProvider.notifier).state =
        CoffeeCategory.frappuccino;
    container.read(searchQueryProvider.notifier).state = 'straw';
    final result = filtered();
    expect(result, hasLength(1));
    expect(result.first.id, 'frap_strawberry');
  });

  test('unmatched query yields an empty list', () {
    container.read(searchQueryProvider.notifier).state = 'matcha zzz';
    expect(filtered(), isEmpty);
  });
}
