// Captures the real game screens for the store, website and README posters.
// Usage: flutter test tool/screens_test.dart   (writes store/raw/screens)
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:selayu/game.dart';
import 'package:selayu/main.dart';
import 'package:selayu/player_cards.dart';
import 'package:selayu/round_table.dart';
import 'package:selayu/table_style.dart';

const _names = {
  'am': ['ሰላም', 'ዳዊት', 'ሄለን', 'ናሆም', 'ሳራ', 'ቢኒያም'],
  'en': ['Selam', 'Dawit', 'Helen', 'Nahom', 'Sara', 'Biniam'],
};
const _spy = 3;

Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  await (FontLoader(
    family,
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

void main() {
  final out = Directory('store/raw/screens')..createSync(recursive: true);

  setUpAll(() async {
    await _loadFont('Noto Sans Ethiopic', 'assets/fonts/NotoSansEthiopic.ttf');
    // The test runner lives in <flutter>/bin/cache/artifacts/engine/<os>.
    final artifacts = File(Platform.resolvedExecutable).parent.parent.parent;
    await _loadFont(
      'MaterialIcons',
      '${artifacts.path}/material_fonts/MaterialIcons-Regular.otf',
    );
  });

  for (final lang in ['am', 'en']) {
    for (final (device, size) in [
      ('phone', const Size(360, 760)),
      ('tablet', const Size(1100, 700)),
    ]) {
      testWidgets('$device $lang', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.view.padding = const FakeViewPadding(top: 22, bottom: 8);
        addTearDown(tester.view.reset);
        final key = GlobalKey();

        Future<void> shot(String name) async {
          await tester.pumpAndSettle();
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          await tester.runAsync(() async {
            final image = await boundary.toImage(
              pixelRatio: device == 'phone' ? 3 : 2,
            );
            final png = await image.toByteData(format: ui.ImageByteFormat.png);
            File(
              '${out.path}/$device-$lang-$name.png',
            ).writeAsBytesSync(png!.buffer.asUint8List());
          });
        }

        Future<void> tap(Finder finder) async {
          await tester.ensureVisible(finder);
          await tester.pumpAndSettle();
          await tester.tap(finder);
          await tester.pumpAndSettle();
        }

        Finder primary() => find.byType(PrimaryAction).last;
        Finder seat(int i) => find.byKey(ValueKey('seat-$i'));

        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: SelayuApp(initialLocale: Locale(lang)),
          ),
        );
        await shot('home');
        await tap(find.text(lang == 'am' ? 'የቃላት ምድቦች' : 'Word packs'));
        await shot('packs');
        await tap(find.byTooltip(lang == 'am' ? 'ዝጋ' : 'Close'));

        unawaited(
          tester
              .state<NavigatorState>(find.byType(Navigator).first)
              .push(
                MaterialPageRoute<void>(
                  builder: (_) => RoundTable(
                    names: _names[lang]!,
                    showCategory: true,
                    deal: () => const GameRound(
                      players: 6,
                      spies: {_spy},
                      word: 'እንጀራ',
                      firstSpeaker: 2,
                    ),
                  ),
                ),
              ),
        );
        await tester.pumpAndSettle();
        for (final i in [0, 2, _spy, 1, 4, 5]) {
          if (i == 1) await shot('cards');
          await tap(seat(i));
          if (i == 0) await shot('pass');
          await tap(primary());
          expect(find.byType(SpoilerCard), findsOneWidget);
          if (i == 0) await shot('word');
          if (i == _spy) await shot('spy');
          await tap(primary());
        }
        await tap(primary());
        await shot('clue');
        for (var i = 0; i < 6; i++) {
          await tap(primary());
        }
        await tap(find.byKey(const ValueKey('suspect-$_spy')));
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, 900),
        );
        await shot('vote');
        await tap(primary());
        await shot('result');
      });
    }
  }
}
