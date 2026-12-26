import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:selayu/game.dart';
import 'package:selayu/words_en.dart';

void main() {
  for (final category in WordPack.values) {
    test('${category.name} deals each word once before reshuffling', () {
      final dealer = Dealer(Random(42));
      final words = category == WordPack.mixed
          ? WordPack.values.expand((pack) => pack.words).toSet()
          : category.words.toSet();
      final drawn = <String>{};
      late GameRound last;
      for (var i = 0; i < words.length; i++) {
        last = dealer.deal(maxPlayers, category);
        expect(drawn.add(last.word), isTrue);
        expect(last.category.words, contains(last.word));
        if (category != WordPack.mixed) expect(last.category, category);
        expect(last.spies.single, inInclusiveRange(0, maxPlayers - 1));
        expect(last.firstSpeaker, inInclusiveRange(0, maxPlayers - 1));
      }
      expect(drawn, words);
      expect(dealer.deal(minPlayers, category).word, isNot(last.word));
    });
  }
  test('only supports playable group sizes', () {
    final dealer = Dealer();
    for (final count in [minPlayers - 1, maxPlayers + 1]) {
      expect(() => dealer.deal(count, WordPack.food), throwsRangeError);
    }
  });
  test('a custom mix shares one deck regardless of selection order', () {
    final dealer = Dealer(Random(4));
    final topics = [WordPack.animals, WordPack.culture];
    final expected = topics.expand((p) => p.words).toSet();
    final drawn = {
      for (var i = 0; i < expected.length; i++)
        dealer.dealFromPacks(24, i.isEven ? topics : topics.reversed).word,
    };
    expect(drawn, expected);
    expect(() => dealer.dealFromPacks(4, []), throwsArgumentError);
  });

  test(
    'every legal group and spy count gives distinct roles and two word holders',
    () {
      final dealer = Dealer(Random(15));
      for (var players = minPlayers; players <= maxPlayers; players++) {
        for (var count = 1; count <= maxSpiesFor(players); count++) {
          final round = dealer.deal(players, WordPack.mixed, spyCount: count);
          expect(round.spies, hasLength(count));
          expect(round.spies, everyElement(inInclusiveRange(0, players - 1)));
          expect(players - round.spies.length, greaterThanOrEqualTo(2));
          expect(round.caughtAll(round.spies), isTrue);
          final innocent = List.generate(
            players,
            (i) => i,
          ).firstWhere((i) => !round.spies.contains(i));
          final wrong = {...round.spies}
            ..remove(round.spies.first)
            ..add(innocent);
          expect(round.caughtAll(wrong), isFalse);
        }
      }
      for (final invalid in [0, 3, 4]) {
        expect(
          () => dealer.deal(4, WordPack.food, spyCount: invalid),
          throwsRangeError,
        );
      }
    },
  );

  test('every word has a unique English translation', () {
    expect(WordPack.topics, hasLength(10));
    expect(WordPack.bible.words, hasLength(50));
    final all = WordPack.topics.expand((p) => p.words).toList();
    expect(all, hasLength(404));
    expect(all.toSet(), hasLength(all.length));
    expect(all.where((w) => !englishWords.containsKey(w)), isEmpty);
    expect(englishWords.length, all.length);
    expect(englishWords.values.toSet(), hasLength(all.length));
  });
}
