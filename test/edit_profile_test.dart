import 'package:flutter/material.dart';
import 'package:flutter_coffee_shop/data/providers.dart';
import 'package:flutter_coffee_shop/features/profile/edit_profile_page.dart';
import 'package:flutter_coffee_shop/features/profile/providers/profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hosts EditProfilePage behind a push so the save flow can actually pop.
Widget _host(ProviderContainer container) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.push(context, EditProfilePage.route()),
            child: const Text('open editor'),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  late ProviderContainer container;
  late SharedPreferences prefs;

  Future<void> openEditor(WidgetTester tester) async {
    await tester.pumpWidget(_host(container));
    await tester.tap(find.text('open editor'));
    await tester.pumpAndSettle();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
  });

  testWidgets('editing name and email saves, pops and persists', (
    tester,
  ) async {
    await openEditor(tester);

    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Nick Maharjan');
    await tester.enterText(find.byType(TextFormField).at(1), 'nick@kaffe.shop');
    await tester.pump();

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    // State updated...
    expect(container.read(profileProvider).name, 'Nick Maharjan');
    expect(container.read(profileProvider).email, 'nick@kaffe.shop');

    // ...persisted...
    expect(prefs.getString('profile_v1'), contains('Nick Maharjan'));

    // ...the editor popped, and the user was told.
    expect(find.text('Edit profile'), findsNothing);
    expect(find.text('open editor'), findsOneWidget);
    expect(find.text('Profile updated'), findsOneWidget);

    // Let the notice time out so no timer outlives the test.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('invalid input blocks the save and keeps the editor open', (
    tester,
  ) async {
    await openEditor(tester);
    final before = container.read(profileProvider);

    await tester.enterText(find.byType(TextFormField).at(0), '');
    await tester.enterText(find.byType(TextFormField).at(1), 'not-an-email');
    await tester.pump();

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Edit profile'), findsOneWidget);
    expect(container.read(profileProvider).name, before.name);
    expect(container.read(profileProvider).email, before.email);
  });

  testWidgets('picking a new avatar is saved and read back', (tester) async {
    await openEditor(tester);
    final original = container.read(profileProvider).avatarAsset;
    final replacement = avatarChoices.firstWhere(
      (asset) => asset != original,
    );

    await tester.tap(find.text('Change photo'));
    await tester.pumpAndSettle();

    // The sheet shows one circle per bundled choice; tap the replacement.
    await tester.tap(
      find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Image),
          )
          .at(avatarChoices.indexOf(replacement)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(container.read(profileProvider).avatarAsset, replacement);
    expect(prefs.getString('profile_v1'), contains(replacement));

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
