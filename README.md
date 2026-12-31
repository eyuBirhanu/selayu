<p align="center">
  <img src="store/listing/feature-graphic.png" alt="Selayu: Who's the spy? Four coffee pots, one of them wearing a spy mask" width="100%">
</p>

# ሰላዩ · Selayu

An Amharic spy party game for 3–24 friends sharing one Android phone. Everyone gets the same secret word, except the spy. Give clues, then vote to find who is bluffing.

[**Download the APK**](../../releases/latest) · [**Join the Google Play test**](https://selayu.eyubirhanu.site/)

<p align="center">
  <img src="store/listing/en/phone-1.png" alt="Choosing the number of players and spies" width="24%">
  <img src="store/listing/en/phone-2.png" alt="A player's card showing the secret word" width="24%">
  <img src="store/listing/en/phone-3.png" alt="The spy's card, without the word" width="24%">
  <img src="store/listing/en/phone-5.png" alt="Voting for the player who seems to be the spy" width="24%">
</p>

## Why I built it

On my campus, I watched students struggle with English-only versions of this game. If you don't know the word, you can't play. So I built one with words we all know, like injera, jebena and Timket.

## How to play

1. Choose the number of players and spies.
2. Pass the phone around. Each player looks at their card in private.
3. Take turns giving one clue, without saying the word.
4. Vote for the spy. If the spy isn't caught, the spy wins.

## Features

- 404 words in 10 categories, each in Amharic and English
- Switch language at any time, even in the middle of a round
- Screenshots are blocked while secret cards are on screen
- Works offline, with no ads, accounts or data collection

## Install

Most phones need the file ending in `arm64.apk` from the [latest release](../../releases/latest). The version in the Google Play test is newer, so its design looks different.

## Run it yourself

Built with Flutter and Dart. You need Flutter with Dart 3.12 or newer.

```bash
flutter pub get
flutter run
flutter test
```

The tests play full rounds, including one with 24 players, and check that every word has its own English translation.

| Folder | What's inside |
|---|---|
| `lib/` | The game: rules, words, screens and translations |
| `test/` | Tests for the rules and full rounds |
| `docs/` | The [Selayu website](https://selayu.eyubirhanu.site/) |
| `store/`, `promo/` | Google Play images and the files that make the promo video |

## Licence

The code is under the [MIT licence](LICENSE). The Noto Sans Ethiopic font has its own [Open Font License](assets/fonts/OFL.txt).

Made by [Eyu Birhanu](https://www.eyubirhanu.site).
