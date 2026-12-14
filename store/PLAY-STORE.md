# Selayu on Google Play: everything to paste

Files in this folder:

| File | Where it goes in Play Console |
|---|---|
| `Selayu-1.2.1.aab` | Testing / Production → Create release → App bundles |
| `icon-512.png` | Store listing → App icon (512×512) |
| `listing/feature-graphic.png` | Store listing → Feature graphic (1024×500) |
| `listing/screenshot-1.png` … `-8.png` | Store listing → Phone screenshots (upload in order) |

Package name: `com.eyubirhanu.selayu` (permanent). Version 1.2.1 (code 13). Target SDK 36, min SDK 24 (Android 7.0+).
Signed with your upload key. Keep Play App Signing **on** (the default).

---

## 1. Create app

- App name: `ሰላዩ Selayu: Amharic Spy Game`
- Default language: **English (United States) – en-US** (then add an Amharic listing, below)
- App or game: **Game**
- Free or paid: **Free**

## 2. Store listing (English, default)

**App name** (28/30)
```
ሰላዩ Selayu: Amharic Spy Game
```

**Short description** (74/80)
```
Who's the spy? A party game in Amharic for 3–24 friends on one phone.
```

**Full description**
```
Selayu (ሰላዩ) is the Amharic edition of the spy party game. Gather 3 to 24 friends around one phone. Everyone gets the same secret word, except the spies. Take turns giving one clue each, then vote to catch the spy.

HOW TO PLAY
• Choose the number of players and spies
• Pass the phone: each player checks their card in secret
• Take turns giving one clue about the word, without saying it
• Vote for who you think the spy is
• If the spy stays hidden, the spy wins the round

FEATURES
• 404 words in 10 categories: food, places, objects, animals, nature, jobs, sports and games, transport, Ethiopian culture, and 50 Bible words
• Words we all know, like injera, jebena, Timket and bajaj
• Play in Amharic or English
• 3 to 24 players, with one or more spies
• Choose one category or mix several
• Screenshots are blocked while cards are on screen, so no one can peek
• Works fully offline
• No ads, no accounts, no data collection

WHY SELAYU
On campus, many students struggled to play English-only versions of this game, because not everyone knows every English word. Selayu brings it home with words in our own language.

Free and open source: github.com/eyuBirhanu/selayu
```

**Category:** Game → **Word**. Tags: Party, Word, Card, Social deduction (pick what Play offers).
**Contact email:** your support email (required, shown publicly).
**Website:** `https://github.com/eyuBirhanu/selayu`
**Privacy policy:** `https://eyubirhanu.github.io/selayu/privacy-policy.html`

## 3. Amharic listing (Store listing → Manage translations → Add Amharic – am)

**Short description**
```
ሰላዩ ማነው? ከ3 እስከ 24 ጓደኞች በአንድ ስልክ የሚጫወቱት የአማርኛ ጨዋታ።
```

**Full description**
```
ሰላዩ የአማርኛ የፓርቲ ጨዋታ ነው። ከ3 እስከ 24 ጓደኞች በአንድ ስልክ ይጫወታሉ። ሁሉም ተጫዋች ተመሳሳይ ሚስጥራዊ ቃል ያገኛል፣ ከሰላዩ በስተቀር።

እንዴት ይጫወታል?
• የተጫዋቾችንና የሰላዮችን ብዛት ይምረጡ
• ሁሉም ተጫዋች ካርዱን በሚስጥር ያያል
• በየተራ አንድ ፍንጭ ይሰጣሉ፣ ቃሉን ሳይናገሩ
• ሰላዩ ማን እንደሆነ ድምፅ ይሰጣሉ
• ሰላዩ ካልተያዘ ያሸንፋል

ምን ይዟል?
• 404 ቃላት በ10 ምድቦች፣ 50 የመጽሐፍ ቅዱስ ቃላትን ጨምሮ
• በአማርኛ ወይም በእንግሊዝኛ
• ያለ ኢንተርኔት ይሰራል
• ማስታወቂያ የለውም፣ መለያ አያስፈልግም፣ መረጃ አይሰበስብም
```
Use the same graphics, or upload the same screenshots again.

## 4. App content (Policy → App content)

| Form | Answer |
|---|---|
| Privacy policy | `https://eyubirhanu.github.io/selayu/privacy-policy.html` |
| App access | **All functionality is available without special access** |
| Ads | **No, my app does not contain ads** |
| Content rating | Email, category **Game**. Answer **No** to everything: violence, sexuality, language, controlled substances, gambling, user interaction/chat, sharing location, digital purchases. Expected result: Everyone / PEGI 3 |
| Target audience | **13–15, 16–17, 18 and over**. (Skipping under-13 avoids the extra Families policy review. You can add younger groups later.) Appeals to children: **No** |
| News app | No |
| Data safety | Collects data: **No**. Shares data: **No**. (No internet permission, no SDKs that collect data.) Encryption in transit / deletion request: not applicable since nothing is collected |
| Government app | No |
| Financial features | My app doesn't provide any financial features |
| Health | No health features |
| Account deletion | Not applicable: no accounts |

## 5. Countries

Production → Countries/regions: **Ethiopia**, plus the diaspora: United States, Canada, United Kingdom, Germany, Sweden, Norway, Israel, Saudi Arabia, United Arab Emirates, Australia, Kenya, South Africa. (Or simply "all countries".)

## 6. Release notes (What's new)

```
<en-US>
First Play Store release. 404 words in 10 categories, including 50 Bible words. Play in Amharic or English.
</en-US>
<am>
በPlay Store የመጀመሪያው እትም። 404 ቃላት በ10 ምድቦች፣ 50 የመጽሐፍ ቅዱስ ቃላትን ጨምሮ።
</am>
```

## 7. Closed test (12 testers, 14 days)

1. Testing → Closed testing → Create track → upload `Selayu-1.2.1.aab`.
2. Testers: create a Google Group (e.g. `selayu-testers@googlegroups.com`) and add it, so people can join themselves. Aim for 20 people, since some drop out.
3. Each tester must open the opt-in link, accept, **install from Play**, and keep it installed for 14 days.
4. Message to send your community (Telegram / X):

```
I'm putting Selayu on the Play Store and need 20 testers for 14 days.

1. Join this group with your Gmail: <Google Group link>
2. Open this link and tap "Become a tester": <opt-in link>
3. Install Selayu from the Play Store and keep it for 14 days

Play a round or two with friends and tell me what you think. Thank you!
```

5. Write down feedback and anything you change. You'll need it for the production application.

## 8. Apply for production (after 14 days)

Draft answers (edit with what really happened):

- **How did you recruit testers?** Students from my campus and members of my Telegram/X community who already played the GitHub version.
- **How did testers engage?** They played real group rounds at gatherings, tried both languages and the different categories, and sent feedback on Telegram.
- **What feedback did you get and what did you change?** (Fill in: e.g. word corrections, translations, layout on small phones.)
- **Who is the app for?** Amharic speakers in Ethiopia and the diaspora who want a party game in their own language.
- **Is it ready?** Yes. It is stable, offline, has been tested on several devices, and is already used through GitHub releases.

## 9. After launch

- Production release: start a **staged rollout at 20%**, then 100% after a few days without crashes.
- Check Android vitals daily for the first week.
- Play Store link: `https://play.google.com/store/apps/details?id=com.eyubirhanu.selayu`
- Each update: raise the version in `pubspec.yaml` (e.g. `1.2.2+14`), run `flutter build appbundle --release`, upload.

## Keep safe forever

- `C:\Users\HP\selayu-upload.jks` + its passwords + alias: two backups (password manager + offline drive)
- `android/key.properties` (never commit it)
- Google account 2-step verification on
