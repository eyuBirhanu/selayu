import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:selayu/game.dart';
import 'package:selayu/words_en.dart';
import 'package:selayu/main.dart';
import 'package:selayu/player_cards.dart';
import 'package:selayu/table_style.dart';

/// The button behind a label, tooltip or key, to check if it is enabled.
FilledButton buttonIn(WidgetTester tester, Finder parent) =>
    tester.widget<FilledButton>(
      find.descendant(of: parent, matching: find.byType(FilledButton)),
    );

void main() {
  testWidgets('About shows the app version and developer credits', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Selayu',
      packageName: 'com.eyubirhanu.selayu',
      version: '1.0.2',
      buildNumber: '7',
      buildSignature: '',
    );
    await tester.pumpWidget(const SelayuApp(initialLocale: Locale('en')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('About Selayu'));
    await tester.tap(find.text('About Selayu'));
    await tester.pumpAndSettle();
    final about = find.byType(AlertDialog);
    final logo = find.descendant(
      of: about,
      matching: find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is JebenaIcon,
      ),
    );
    expect(tester.getSize(logo), const Size.square(50));
    expect(
      find.descendant(of: about, matching: find.text('Version 1.0.2')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: about, matching: find.text('Developed by')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: about, matching: find.text('Eyu Birhanu')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: about, matching: find.text('GitHub')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: about, matching: find.text('LinkedIn')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: about, matching: find.byType(TextButton)),
      findsNWidgets(2),
    );
    expect(
      find.descendant(of: about, matching: find.text('Privacy policy')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: about, matching: find.text('Close')),
      findsOneWidget,
    );
  });

  testWidgets('Send feedback opens the form in the app language', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Selayu',
      packageName: 'com.eyubirhanu.selayu',
      version: '1.3.0',
      buildNumber: '15',
      buildSignature: '',
    );
    const channel = MethodChannel('plugins.flutter.io/url_launcher');
    final opened = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'launch') {
        opened.add((call.arguments as Map)['url'] as String);
      }
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    for (final (language, about, label) in [
      ('en', 'About Selayu', 'Send feedback'),
      ('am', 'ስለ ሰላዩ', 'አስተያየት ይላኩ'),
    ]) {
      await tester.pumpWidget(
        SelayuApp(key: ValueKey(language), initialLocale: Locale(language)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(about));
      await tester.tap(find.text(about));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(
        opened.last,
        'https://selayu.eyubirhanu.site/feedback.html?lang=$language&v=1.3.0',
      );
    }
  });

  testWidgets('startup loads settings before showing the bilingual guide', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 560);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final startup = Completer<({Locale locale, bool showGuide})>();
    final savedLanguages = <Locale>[];
    var guideSeen = false;
    await tester.pumpWidget(
      SelayuApp(
        loadStartup: () => startup.future,
        saveLocale: (locale) async {
          savedLanguages.add(locale);
        },
        saveGuideSeen: () async {
          guideSeen = true;
        },
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('ጨዋታውን ጀምር'), findsNothing);
    startup.complete((locale: const Locale('am'), showGuide: true));
    await tester.pumpAndSettle();

    Future<void> press(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byTooltip('ወደ እንግሊዝኛ ቀይር'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);
    expect(find.text('Find the imposters'), findsOneWidget);
    final nextTop = tester.getTopLeft(find.text('Next')).dy;
    await press('Next');
    expect(find.text('Look at your card'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Next')).dy, nextTop);
    await tester.tap(find.byTooltip('Previous step'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3'), findsOneWidget);
    await press('Next');
    await press('Next');
    await press('Set up a game');
    expect(find.text('Start game'), findsOneWidget);
    expect(savedLanguages, [const Locale('en')]);
    expect(guideSeen, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      SelayuApp(
        loadStartup: () async =>
            (locale: savedLanguages.single, showGuide: !guideSeen),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Start game'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('startup falls back to the skippable guide if preferences fail', (
    tester,
  ) async {
    var saved = false;
    await tester.pumpWidget(
      SelayuApp(
        loadStartup: () async => throw StateError('Preferences unavailable'),
        saveGuideSeen: () async {
          saved = true;
        },
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ዝለል'));
    await tester.pumpAndSettle();
    expect(find.text('ጨዋታውን ጀምር'), findsOneWidget);
    expect(saved, isTrue);
  });

  for (final catchSpy in [true, false]) {
    testWidgets('private handoffs, voting and replay (caught = $catchSpy)', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(catchSpy ? 360 : 1000, 780);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const SelayuApp());
      await tester.pumpAndSettle();

      Future<void> press(String label) async {
        final control = find.text(label).last;
        await tester.ensureVisible(control);
        await tester.tap(control);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byTooltip('የጨዋታ ደንብ'));
      await tester.pumpAndSettle();
      await press('ገባኝ');
      await tester.tap(find.byTooltip('ተጫዋች ቀንስ'));
      await tester.pumpAndSettle();
      await press('የቃላት ምድቦች');
      final pack = catchSpy ? WordPack.bible : WordPack.food;
      await press(pack.label);
      await press('ምርጫዬን አስቀምጥ · ${pack.words.length} ቃላት');
      await press('ጨዋታውን ጀምር');
      final words = find.byWidgetPredicate(
        (widget) => widget is Text && pack.words.contains(widget.data),
      );
      const spyLabel = 'ሰላዩ እርስዎ ነዎት!';
      final secrets = <String>[];
      final spies = <int>[];
      // Backing out before lifting the cover must leave the seat available.
      await press('ተጫዋች 2');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('ከ3 ካርዶች 0 ታይተዋል'), findsOneWidget);
      for (final player in [3, 1, 2]) {
        expect(find.text('ፍንጭ መስጠት ጀምሩ'), findsNothing);
        await press('ተጫዋች $player');
        expect(find.text('ተጫዋች $player'), findsOneWidget);
        expect(words, findsNothing);
        expect(find.text(spyLabel), findsNothing);
        await press('ለመግለጥ ይንኩ');
        if (player == 1) {
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.inactive,
          );
          await tester.pump();
          tester.binding.handleAppLifecycleStateChanged(
            AppLifecycleState.resumed,
          );
          await tester.pump();
          expect(words, findsNothing);
          expect(find.text(spyLabel), findsNothing);
          await press('ለመግለጥ ይንኩ');
        }
        if (find.text(spyLabel).evaluate().isNotEmpty) {
          spies.add(player);
          expect(words, findsNothing);
        } else {
          secrets.add(tester.widget<Text>(words).data!);
        }
        if (player == 3) {
          await press('ለመሸፈን ይንኩ');
          expect(words, findsNothing);
          expect(find.text(spyLabel), findsNothing);
        }
        await press('ወደ ካርዶቹ ተመለስ');
        expect(words, findsNothing);
        expect(find.text(spyLabel), findsNothing);
        final seat = find.byKey(ValueKey('seat-${player - 1}'));
        if (player != 2) {
          expect(buttonIn(tester, seat).onPressed, isNull);
        } else {
          // The last card leads straight to the clue round.
          expect(seat, findsNothing);
        }
      }
      expect(spies, hasLength(1));
      expect(secrets, hasLength(2));
      expect(secrets.toSet(), hasLength(1));
      await press('ፍንጭ መስጠት ጀምሩ');
      await press('ወደ ድምፅ አሰጣጥ');
      expect(buttonIn(tester, find.byType(PrimaryAction)).onPressed, isNull);
      await press('ተጫዋች ${catchSpy ? spies.single : spies.single % 3 + 1}');
      await press('ውጤቱን አሳይ');
      expect(find.text(catchSpy ? 'ሰላዩን አገኛችሁ!' : 'ሰላዩ አሸነፈ!'), findsOneWidget);
      await press('ሌላ ዙር ተጫወቱ');
      expect(find.text('ከ3 ካርዶች 0 ታይተዋል'), findsOneWidget);
      await tester.tap(find.byTooltip('ወደ ዝግጅት ተመለስ'));
      await tester.pumpAndSettle();
      await press('ዙሩን አቋርጥ');
      expect(find.text('ጨዋታውን ጀምር'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('24 players, named seats, custom packs and a bilingual round', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 780);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final saved = <Locale>[];
    await tester.pumpWidget(
      SelayuApp(saveLocale: (locale) async => saved.add(locale)),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> press(String text) => tap(find.text(text).last);
    await tap(find.byTooltip('ወደ እንግሊዝኛ ቀይር'));
    expect(saved.last, const Locale('en'));
    await tap(find.byTooltip('How to play'));
    expect(find.text('Give a clue'), findsOneWidget);
    await press('Got it');
    // Four seats allow two spies. Reducing to three must reset the setting.
    await tap(find.byTooltip('Add one spy'));
    await tap(find.byTooltip('Remove one player'));
    for (final tooltip in ['Remove one spy', 'Add one spy']) {
      expect(buttonIn(tester, find.byTooltip(tooltip)).onPressed, isNull);
    }
    await tap(find.byTooltip('Add player'));
    for (var count = 4; count < maxPlayers; count++) {
      await tap(find.byTooltip('Add player'));
    }
    expect(
      tester
          .widget<DropdownButton<int>>(find.byType(DropdownButton<int>))
          .value,
      maxPlayers,
    );
    await tap(find.byTooltip('Add one spy'));
    await tap(find.byTooltip('Add one spy'));
    await press('Player names');
    await tester.enterText(find.byType(TextField).at(0), 'ሰላም');
    await tester.enterText(find.byType(TextField).at(1), 'ሰላም');
    await press('Save names');
    await press('Word packs');
    await press('Animals');
    await press('Bible');
    await press('Use selection · 90 words');
    expect(find.text('2 categories · 90 words'), findsOneWidget);

    // Rotating the shared device must preserve the configured group.
    tester.view.physicalSize = const Size(1000, 780);
    await tester.pumpAndSettle();
    expect(find.text('2 categories · 90 words'), findsOneWidget);
    await press('Start game');
    final amharic = [...WordPack.animals.words, ...WordPack.bible.words];
    final words = {for (final w in amharic) englishWords[w]!};
    final revealedWord = find.byWidgetPredicate(
      (w) => w is Text && words.contains(w.data),
    );
    String? word;
    final spies = <int>[];
    final seats = [
      for (var i = 1; i <= maxPlayers; i++) i <= 2 ? '$i · ሰላም' : 'Player $i',
    ];
    for (var seat = maxPlayers - 1; seat >= 0; seat--) {
      expect(revealedWord, findsNothing);
      await tap(find.byKey(ValueKey('seat-$seat')));
      expect(find.text(seats[seat]), findsOneWidget);
      expect(find.text('You’re one of the spies!'), findsNothing);
      expect(revealedWord, findsNothing);
      await press('Tap to uncover');
      if (find.text('You’re one of the spies!').evaluate().isNotEmpty) {
        spies.add(seat);
        expect(revealedWord, findsNothing);
      } else {
        final actual = tester.widget<Text>(revealedWord).data!;
        if (word == null) {
          word = actual;
          await tap(find.byTooltip('Switch to Amharic'));
          final original = amharic.firstWhere((w) => englishWords[w] == word);
          expect(find.text(original), findsOneWidget);
          expect(find.text(word), findsNothing);
          expect(find.text('ለመሸፈን ይንኩ'), findsOneWidget);
          await tap(find.byTooltip('ወደ እንግሊዝኛ ቀይር'));
        }
        expect(actual, word);
      }
      await press('Back to cards');
    }
    expect(spies, hasLength(3));
    await press('Start clue round');
    final heard = <String>{};
    for (var i = 1; i <= maxPlayers; i++) {
      expect(find.text('Clue $i / $maxPlayers'), findsOneWidget);
      heard.add(
        tester
            .widget<Text>(
              find.byWidgetPredicate(
                (w) => w is Text && seats.contains(w.data),
              ),
            )
            .data!,
      );
      if (i < maxPlayers) await press('Next speaker');
    }
    expect(heard, seats.toSet());
    tester.view.physicalSize = const Size(360, 600);
    await tester.pumpAndSettle();
    await press('Go to voting');
    for (final spy in spies) {
      expect(buttonIn(tester, find.byType(PrimaryAction)).onPressed, isNull);
      await tap(find.byKey(ValueKey('suspect-$spy')));
    }
    expect(find.text('Reveal result').hitTestable(), findsOneWidget);
    await press('Reveal result');
    expect(find.text('You found all the spies!'), findsOneWidget);
    spies.sort();
    expect(
      find.text('The spies were ${spies.map((i) => seats[i]).join(', ')}.'),
      findsOneWidget,
    );
    expect(find.text(word!), findsOneWidget);
    expect(find.text('Group · 1'), findsOneWidget);
    await press('Play another round');
    expect(find.text('ሰላም'), findsNWidgets(2));
    expect(find.text('0 / 24 cards viewed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final show in [true, false]) {
    testWidgets('category hint and matching secret screens (on = $show)', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 780);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const SelayuApp(initialLocale: Locale('en')));
      await tester.pumpAndSettle();
      Future<void> tap(Finder finder) async {
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pumpAndSettle();
      }

      if (show) await tap(find.text('Show the spy the category'));
      await tap(find.text('Start game'));
      final looks = <bool, Set<Object?>>{true: {}, false: {}};
      for (var seat = 0; seat < 4; seat++) {
        await tap(find.byKey(ValueKey('seat-$seat')));
        expect(find.textContaining('Category: '), findsNothing);
        await tester.tap(find.text('Tap to uncover'));
        await tester.pump(const Duration(milliseconds: 100));
        // A double tap must not seal the card before it was read.
        await tester.tap(find.text('Back to cards'));
        await tester.pumpAndSettle();
        final spy = find.text('You’re the spy!').evaluate().isNotEmpty;
        expect(
          find.textContaining('Category: '),
          show ? findsOneWidget : findsNothing,
        );
        // Only the picture and the title color tell the spy apart.
        expect(tester.widget<RolePot>(find.byType(RolePot)).spy, spy);
        final screen = tester.widget<AnimatedContainer>(
          find
              .descendant(
                of: find.byType(Scaffold),
                matching: find.byType(AnimatedContainer),
              )
              .first,
        );
        final card = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(SpoilerCard),
                matching: find.byType(Container),
              )
              .first,
        );
        looks[spy]!.add((
          screen.decoration,
          card.decoration,
          tester.getSize(find.byType(RolePot)),
        ));
        await tap(find.text('Back to cards'));
      }
      expect(looks[true], hasLength(1));
      expect(looks[false], looks[true]);
      expect(tester.takeException(), isNull);
    });
  }
}
