import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_am.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('am'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Selayu'**
  String get appName;

  /// No description provided for @edition.
  ///
  /// In en, this message translates to:
  /// **'Amharic edition'**
  String get edition;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About Selayu'**
  String get aboutTitle;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'A bilingual Amharic–English word game for 3–24 players sharing one device.'**
  String get aboutDescription;

  /// No description provided for @developerCredit.
  ///
  /// In en, this message translates to:
  /// **'Developed by'**
  String get developerCredit;

  /// No description provided for @profileLinkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the link'**
  String get profileLinkUnavailable;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

  /// No description provided for @loadingApp.
  ///
  /// In en, this message translates to:
  /// **'Loading Selayu'**
  String get loadingApp;

  /// No description provided for @guideWelcome.
  ///
  /// In en, this message translates to:
  /// **'Find the imposters'**
  String get guideWelcome;

  /// No description provided for @guideWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Gather 3–24 players around one phone. Everyone except the imposters sees the same secret word. The imposters have to bluff.'**
  String get guideWelcomeBody;

  /// No description provided for @guideVote.
  ///
  /// In en, this message translates to:
  /// **'Give clues, then vote'**
  String get guideVote;

  /// No description provided for @guideVoteBody.
  ///
  /// In en, this message translates to:
  /// **'Each player gives a clue without saying the word. Pick one suspect per imposter. The group wins if it finds them all.'**
  String get guideVoteBody;

  /// No description provided for @skipGuide.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipGuide;

  /// No description provided for @guideBack.
  ///
  /// In en, this message translates to:
  /// **'Previous step'**
  String get guideBack;

  /// No description provided for @guideProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String guideProgress(int step, int total);

  /// No description provided for @nextGuideStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextGuideStep;

  /// No description provided for @finishGuide.
  ///
  /// In en, this message translates to:
  /// **'Set up a game'**
  String get finishGuide;

  /// No description provided for @rules.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get rules;

  /// No description provided for @posterTitle.
  ///
  /// In en, this message translates to:
  /// **'Who’s\nthe spy?'**
  String get posterTitle;

  /// No description provided for @posterCopy.
  ///
  /// In en, this message translates to:
  /// **'Some players know the word. Others have to bluff.\nListen to the clues and find out who.'**
  String get posterCopy;

  /// No description provided for @ruleSetup.
  ///
  /// In en, this message translates to:
  /// **'Gather your players'**
  String get ruleSetup;

  /// No description provided for @ruleSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the number of players and spies. At least two players get the secret word. Add names if you like and choose your word packs.'**
  String get ruleSetupBody;

  /// No description provided for @ruleCards.
  ///
  /// In en, this message translates to:
  /// **'Look at your card'**
  String get ruleCards;

  /// No description provided for @ruleCardsBody.
  ///
  /// In en, this message translates to:
  /// **'Pick your own card from the table in any order. Tap its cover in private, then return to the table. Viewed cards are sealed. Start the clues when everyone is ready.'**
  String get ruleCardsBody;

  /// No description provided for @ruleClues.
  ///
  /// In en, this message translates to:
  /// **'Give a clue'**
  String get ruleClues;

  /// No description provided for @ruleCluesBody.
  ///
  /// In en, this message translates to:
  /// **'Take turns giving a clue without saying the word. Whoever draws a spy card listens and tries to blend in.'**
  String get ruleCluesBody;

  /// No description provided for @ruleVote.
  ///
  /// In en, this message translates to:
  /// **'Choose your suspects'**
  String get ruleVote;

  /// No description provided for @ruleVoteBody.
  ///
  /// In en, this message translates to:
  /// **'Vote by a show of hands. Pick one suspect for each spy. Break ties with another vote. The group scores if it identifies every spy.'**
  String get ruleVoteBody;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @allTopics.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allTopics;

  /// No description provided for @listSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get listSeparator;

  /// No description provided for @setup.
  ///
  /// In en, this message translates to:
  /// **'Game setup'**
  String get setup;

  /// No description provided for @groupSizeQuestion.
  ///
  /// In en, this message translates to:
  /// **'How many are playing?'**
  String get groupSizeQuestion;

  /// No description provided for @playerRange.
  ///
  /// In en, this message translates to:
  /// **'{min}–{max} players'**
  String playerRange(int min, int max);

  /// No description provided for @removePlayer.
  ///
  /// In en, this message translates to:
  /// **'Remove one player'**
  String get removePlayer;

  /// No description provided for @chooseSize.
  ///
  /// In en, this message translates to:
  /// **'Choose group size'**
  String get chooseSize;

  /// No description provided for @addPlayer.
  ///
  /// In en, this message translates to:
  /// **'Add player'**
  String get addPlayer;

  /// No description provided for @playerNames.
  ///
  /// In en, this message translates to:
  /// **'Player names'**
  String get playerNames;

  /// No description provided for @optionalNames.
  ///
  /// In en, this message translates to:
  /// **'Add names if you like'**
  String get optionalNames;

  /// No description provided for @wordPacks.
  ///
  /// In en, this message translates to:
  /// **'Word packs'**
  String get wordPacks;

  /// No description provided for @choosePacks.
  ///
  /// In en, this message translates to:
  /// **'Choose packs'**
  String get choosePacks;

  /// No description provided for @packSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 category} other{{count} categories}} · {words} words'**
  String packSummary(int count, int words);

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @namesHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter names in seating order. Leave a field blank to use its player number.'**
  String get namesHelp;

  /// No description provided for @saveNames.
  ///
  /// In en, this message translates to:
  /// **'Save names'**
  String get saveNames;

  /// No description provided for @playerNumber.
  ///
  /// In en, this message translates to:
  /// **'Player {number}'**
  String playerNumber(int number);

  /// No description provided for @choosePacksHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose a single pack or mix a few favorites.'**
  String get choosePacksHelp;

  /// No description provided for @savePacks.
  ///
  /// In en, this message translates to:
  /// **'Use selection · {words} words'**
  String savePacks(int words);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @exitTitle.
  ///
  /// In en, this message translates to:
  /// **'End this round?'**
  String get exitTitle;

  /// No description provided for @exitHelp.
  ///
  /// In en, this message translates to:
  /// **'Returning to setup will end the current round.'**
  String get exitHelp;

  /// No description provided for @keepPlaying.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get keepPlaying;

  /// No description provided for @exitRound.
  ///
  /// In en, this message translates to:
  /// **'End round'**
  String get exitRound;

  /// No description provided for @dealTitle.
  ///
  /// In en, this message translates to:
  /// **'Player cards'**
  String get dealTitle;

  /// No description provided for @clueTitle.
  ///
  /// In en, this message translates to:
  /// **'Clue round'**
  String get clueTitle;

  /// No description provided for @voteTitle.
  ///
  /// In en, this message translates to:
  /// **'Group vote'**
  String get voteTitle;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Round result'**
  String get resultTitle;

  /// No description provided for @backToSetup.
  ///
  /// In en, this message translates to:
  /// **'Back to setup'**
  String get backToSetup;

  /// No description provided for @spyCard.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You’re the spy!} other{You’re one of the spies!}}'**
  String spyCard(int count);

  /// No description provided for @spyHelp.
  ///
  /// In en, this message translates to:
  /// **'Listen to the others, guess the word, and give a clue of your own.'**
  String get spyHelp;

  /// No description provided for @wordHelp.
  ///
  /// In en, this message translates to:
  /// **'This is your secret word. Remember it for the clue round.'**
  String get wordHelp;

  /// No description provided for @handoffHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen to yourself. Your secret is under the cover.'**
  String get handoffHelp;

  /// No description provided for @hideCard.
  ///
  /// In en, this message translates to:
  /// **'Tap to cover'**
  String get hideCard;

  /// No description provided for @showCard.
  ///
  /// In en, this message translates to:
  /// **'Tap to uncover'**
  String get showCard;

  /// No description provided for @seatingHelp.
  ///
  /// In en, this message translates to:
  /// **'Count around the group from 1 in seating order before you begin.'**
  String get seatingHelp;

  /// No description provided for @clueProgress.
  ///
  /// In en, this message translates to:
  /// **'Clue {number} / {total}'**
  String clueProgress(int number, int total);

  /// No description provided for @speakerHelp.
  ///
  /// In en, this message translates to:
  /// **'Your turn. Give one clue without saying the secret word.'**
  String get speakerHelp;

  /// No description provided for @nextSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Next speaker'**
  String get nextSpeaker;

  /// No description provided for @goVote.
  ///
  /// In en, this message translates to:
  /// **'Go to voting'**
  String get goVote;

  /// No description provided for @pickSuspect.
  ///
  /// In en, this message translates to:
  /// **'Who do you suspect?'**
  String get pickSuspect;

  /// No description provided for @voteHelp.
  ///
  /// In en, this message translates to:
  /// **'Vote by a show of hands, then select the player with the most votes. If there’s a tie, vote again among the tied players.'**
  String get voteHelp;

  /// No description provided for @showResult.
  ///
  /// In en, this message translates to:
  /// **'Reveal result'**
  String get showResult;

  /// No description provided for @groupWon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You found the spy!} other{You found all the spies!}}'**
  String groupWon(int count);

  /// No description provided for @spyWon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The spy wins!} other{The spies win!}}'**
  String spyWon(int count);

  /// No description provided for @resultBody.
  ///
  /// In en, this message translates to:
  /// **'The spy was {player}.\nThe secret word was «{word}».'**
  String resultBody(String player, String word);

  /// No description provided for @scoreAfter.
  ///
  /// In en, this message translates to:
  /// **'Score after round {number}'**
  String scoreAfter(int number);

  /// No description provided for @groupScore.
  ///
  /// In en, this message translates to:
  /// **'Group · {wins}'**
  String groupScore(int wins);

  /// No description provided for @spyScore.
  ///
  /// In en, this message translates to:
  /// **'Spy · {wins}'**
  String spyScore(int wins);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play another round'**
  String get playAgain;

  /// No description provided for @packFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get packFood;

  /// No description provided for @packPlaces.
  ///
  /// In en, this message translates to:
  /// **'Places'**
  String get packPlaces;

  /// No description provided for @packObjects.
  ///
  /// In en, this message translates to:
  /// **'Objects'**
  String get packObjects;

  /// No description provided for @packAnimals.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get packAnimals;

  /// No description provided for @packNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get packNature;

  /// No description provided for @packJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get packJobs;

  /// No description provided for @packPlay.
  ///
  /// In en, this message translates to:
  /// **'Sports & games'**
  String get packPlay;

  /// No description provided for @packTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get packTransport;

  /// No description provided for @packCulture.
  ///
  /// In en, this message translates to:
  /// **'Ethiopian culture'**
  String get packCulture;

  /// No description provided for @packBible.
  ///
  /// In en, this message translates to:
  /// **'Bible'**
  String get packBible;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch to Amharic'**
  String get changeLanguage;

  /// No description provided for @spyCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of spies'**
  String get spyCountLabel;

  /// No description provided for @spyCountHelp.
  ///
  /// In en, this message translates to:
  /// **'At least two players get the word.'**
  String get spyCountHelp;

  /// No description provided for @fewerSpies.
  ///
  /// In en, this message translates to:
  /// **'Remove one spy'**
  String get fewerSpies;

  /// No description provided for @moreSpies.
  ///
  /// In en, this message translates to:
  /// **'Add one spy'**
  String get moreSpies;

  /// No description provided for @chooseCard.
  ///
  /// In en, this message translates to:
  /// **'Choose your card'**
  String get chooseCard;

  /// No description provided for @allCardsViewed.
  ///
  /// In en, this message translates to:
  /// **'Everyone is ready'**
  String get allCardsViewed;

  /// No description provided for @readyForClues.
  ///
  /// In en, this message translates to:
  /// **'Put the phone where the group can see it and start the clue round.'**
  String get readyForClues;

  /// No description provided for @passBackHelp.
  ///
  /// In en, this message translates to:
  /// **'Remember your card, then return to the table before passing the phone.'**
  String get passBackHelp;

  /// No description provided for @chooseCardHelp.
  ///
  /// In en, this message translates to:
  /// **'Anyone can go next. Tap your name or number and take the phone.'**
  String get chooseCardHelp;

  /// No description provided for @viewedProgress.
  ///
  /// In en, this message translates to:
  /// **'{seen} / {total} cards viewed'**
  String viewedProgress(int seen, int total);

  /// No description provided for @sealedCard.
  ///
  /// In en, this message translates to:
  /// **'Viewed · sealed'**
  String get sealedCard;

  /// No description provided for @privateCard.
  ///
  /// In en, this message translates to:
  /// **'Private card'**
  String get privateCard;

  /// No description provided for @backToCards.
  ///
  /// In en, this message translates to:
  /// **'Back to cards'**
  String get backToCards;

  /// No description provided for @startClues.
  ///
  /// In en, this message translates to:
  /// **'Start clue round'**
  String get startClues;

  /// No description provided for @multiVoteHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose the {count} players with the most votes. If players tie for the last spot, vote again among them.'**
  String multiVoteHelp(int count);

  /// No description provided for @selectionProgress.
  ///
  /// In en, this message translates to:
  /// **'{selected} / {count} suspects selected'**
  String selectionProgress(int selected, int count);

  /// No description provided for @multiResultBody.
  ///
  /// In en, this message translates to:
  /// **'The spies were {players}.\nThe secret word was «{word}».'**
  String multiResultBody(String players, String word);

  /// No description provided for @spiesScore.
  ///
  /// In en, this message translates to:
  /// **'Spies · {wins}'**
  String spiesScore(int wins);

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['am', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'am':
      return AppLocalizationsAm();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
