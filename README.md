# ሰላዩ · Selayu

A hidden-word party game for 3–24 people sharing one phone. The host chooses how many spies to deal. Everyone else gets the same secret word, in Amharic or English. The group gives clues and tries to identify every spy.

<p align="center">
  <img src="docs/screenshots/01-Game-Setup.png" width="22%">
  <img src="docs/screenshots/02-Player-Cards.png" width="22%">
  <img src="docs/screenshots/03-Covered-Card.png" width="22%">
  <img src="docs/screenshots/04-Revealed-Word.png" width="22%">
</p>

## Play a first round

On first launch, follow the three-step walkthrough or tap **Skip** to go straight to setup. The **How to play** button in the lobby opens the rules anytime.

1. Tap **English** or **አማርኛ** to switch the interface. The app remembers the choice on this device. The secret word follows the interface language, so every word has an Amharic and an English version. You can also switch during a round with the language icon.
2. Tap **Add player** or select a group size from the number menu. Under **Player names**, enter names in seating order or keep numbered seats. Choose the **Number of spies**. The default is one, and at least two players receive the word.
3. Open **Choose packs** to pick from nine categories with 144 words in total. Select one pack, combine several, or play with all of them. Tap **Start game**.
4. Choose your own name or number from the card table in any order. Tap **Tap to uncover** privately. **Back to cards** hides the secret and seals the viewed card. Leaving without uncovering a card keeps it available. After everyone has looked, tap **Start clue round**.
5. The app picks a first speaker. Give one clue each and tap **Next speaker** to track turns around the group. If everyone has already spoken, tap **Go to voting**.
6. Vote by a show of hands and pick one suspect per spy. Break ties with another vote. Tap **Reveal result**. The group scores if it identifies every spy. Otherwise the spies score. **Play another round** keeps the seats, spy count, word packs, and running score. Returning to setup starts a fresh score.

## Run it from source

Open a terminal in this folder. The project was created with Flutter 3.44 and Dart 3.12.

```powershell
flutter pub get
flutter run -d chrome
```

For Android, connect a phone with USB debugging enabled and accept its debugging prompt, or start an Android emulator. Run `flutter devices` to see the device ID, then `flutter run -d DEVICE_ID` with that ID. The Android game runs offline. The iOS project can be built on a Mac with Xcode.

## Make it your own

- **Start with the words.** Edit the lists in [lib/game.dart](lib/game.dart) and add each English translation to [lib/words_en.dart](lib/words_en.dart). Each round draws from the chosen category. A deck cycles through all its words before refilling.
- **Change group setup and pack selection** in [lib/game_setup.dart](lib/game_setup.dart).
- **Edit interface translations** in [Amharic](lib/l10n/app_am.arb) and [English](lib/l10n/app_en.arb). Run `flutter gen-l10n` to regenerate the Dart localization classes.
- **Change the round flow** in [lib/round_table.dart](lib/round_table.dart). It covers passing the phone, revealing a card, giving clues, voting, and playing again.
- **Change the colors and illustrated cards** in [lib/table_style.dart](lib/table_style.dart). The bundled Noto Sans Ethiopic font and its license are in [assets/fonts](assets/fonts).
- **Edit the developer credit and profile links** in [lib/about.dart](lib/about.dart).

## Check your changes

```powershell
flutter analyze
flutter test
```

For a test install on Android, run `flutter build apk --debug`. The APK is written to `build/app/outputs/flutter-apk/app-debug.apk`.

For a smaller APK to share directly, run `flutter build apk --release --split-per-abi`. The output folder contains a separate APK for ARM64, 32-bit ARM, and x86-64. Use the APK that matches the phone's processor. A Google Play release requires production signing and an Android App Bundle.

### Release signing

Create an upload key once and keep it backed up, because every later update must be signed with the same key:

```powershell
keytool -genkey -v -keystore $env:USERPROFILE\selayu-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create `android/key.properties` (it is git-ignored):

```properties
storeFile=C:/Users/YOU/selayu-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Without this file, release builds fall back to the debug key.

## Privacy

Selayu has no accounts, ads, analytics, or network calls. It saves only the interface language and whether you finished the walkthrough. On Android, screenshots are blocked during a round so the secret word cannot leak.
