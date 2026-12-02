import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:otterly/core/app_constants.dart';
import 'package:otterly/providers/social_profile_provider.dart';
import 'package:otterly/screens/profile/profile_screen.dart';
import 'package:otterly/screens/search/search_screen.dart';
import 'package:otterly/widgets/avatar_selector.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<ProviderContainer> loadedContainer() async {
    final container = ProviderContainer();
    container.read(socialProfileProvider);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return container;
  }

  group('Friend request privacy', () {
    test(
      'Mutuals-only hides incoming requests without mutual friends',
      () async {
        final container = await loadedContainer();
        addTearDown(container.dispose);
        final notifier = container.read(socialProfileProvider.notifier);

        // Fransiska's only mutuals are Georgina and Celine; Kevin also shares
        // Garini. Removing Georgina and Celine leaves Fransiska with none.
        await notifier.removeFriend('stu_georgina');
        await notifier.removeFriend('stu_celine');

        var state = container.read(socialProfileProvider);
        expect(
          state.incomingRequests.map((s) => s.id),
          containsAll(['stu_fransiska', 'stu_kevin']),
        );
        expect(state.hiddenIncomingRequestsCount, 0);

        await notifier.updatePrivacySettings(
          allowRequestsFromMutualsOnly: true,
        );
        state = container.read(socialProfileProvider);
        expect(state.incomingRequests.map((s) => s.id), ['stu_kevin']);
        expect(state.hiddenIncomingRequestsCount, 1);

        await notifier.updatePrivacySettings(
          allowRequestsFromMutualsOnly: false,
        );
        state = container.read(socialProfileProvider);
        expect(state.incomingRequests, hasLength(2));
      },
    );
  });

  group('Post search', () {
    test('searchPosts matches content and hides blocked authors', () async {
      final container = await loadedContainer();
      addTearDown(container.dispose);
      final notifier = container.read(socialProfileProvider.notifier);

      var state = container.read(socialProfileProvider);
      expect(state.searchPosts('danus').map((p) => p.authorId), ['stu_nadia']);
      expect(state.searchPosts('').where((p) => p.isOwnPost), isNotEmpty);

      await notifier.blockUser('stu_nadia');
      state = container.read(socialProfileProvider);
      expect(state.searchPosts('danus'), isEmpty);
    });
  });

  group('SearchScreen', () {
    testWidgets(
      'result opens profile, clear empties the field, posts tab works',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: MaterialApp(home: SearchScreen())),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), 'nadia');
        await tester.pumpAndSettle();
        expect(find.textContaining('@nadiasantoso'), findsOneWidget);
        expect(find.text('Posts (1)'), findsOneWidget);

        // Tapping a student result opens their profile.
        await tester.tap(find.textContaining('@nadiasantoso'));
        await tester.pumpAndSettle();
        expect(find.byType(ProfileScreen), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // Clear button empties the text field, not just the results.
        await tester.tap(find.byTooltip('Clear search'));
        await tester.pumpAndSettle();
        final field = tester.widget<TextField>(find.byType(TextField));
        expect(field.controller!.text, isEmpty);
        expect(find.text('Suggested Students'), findsOneWidget);

        // Posts category shows real results instead of a placeholder.
        await tester.tap(find.text('Posts'));
        await tester.pumpAndSettle();
        expect(find.text('Latest Posts'), findsOneWidget);
        expect(find.textContaining('coming soon'), findsNothing);
      },
    );
  });

  group('AvatarSelector', () {
    testWidgets('fits a narrow phone card without overflowing', (tester) async {
      String? picked;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                child: AvatarSelector(
                  selectedAvatar: AppConstants.pinkAvatarPath,
                  onChanged: (value) => picked = value,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byType(GestureDetector).last);
      expect(picked, AppConstants.blueAvatarPath);
    });
  });
}
