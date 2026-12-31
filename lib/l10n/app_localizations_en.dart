// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Selayu';

  @override
  String get aboutTitle => 'About Selayu';

  @override
  String get aboutDescription =>
      'A bilingual Amharic–English word game for 3–24 players sharing one device.';

  @override
  String get developerCredit => 'Developed by';

  @override
  String get profileLinkUnavailable => 'Couldn’t open the link';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get loadingApp => 'Loading Selayu';

  @override
  String get guideWelcome => 'Find the imposters';

  @override
  String get guideWelcomeBody =>
      'Gather 3–24 players around one phone. Everyone except the imposters sees the same secret word. The imposters have to bluff.';

  @override
  String get guideVote => 'Give clues, then vote';

  @override
  String get guideVoteBody =>
      'Each player gives a clue without saying the word. Pick one suspect per imposter. The group wins if it finds them all.';

  @override
  String get skipGuide => 'Skip';

  @override
  String get guideBack => 'Previous step';

  @override
  String guideProgress(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get nextGuideStep => 'Next';

  @override
  String get finishGuide => 'Set up a game';

  @override
  String get rules => 'How to play';

  @override
  String get posterTitle => 'Who’s the spy?';

  @override
  String get ruleSetup => 'Gather your players';

  @override
  String get ruleSetupBody =>
      'Choose the number of players and spies. At least two players get the secret word. Add names if you like and choose your word packs.';

  @override
  String get ruleCards => 'Look at your card';

  @override
  String get ruleCardsBody =>
      'Pick your own card from the table in any order. Tap its cover in private, then return to the table. Viewed cards are sealed. Start the clues when everyone is ready.';

  @override
  String get ruleClues => 'Give a clue';

  @override
  String get ruleCluesBody =>
      'Take turns giving a clue without saying the word. Whoever draws a spy card listens and tries to blend in.';

  @override
  String get ruleVote => 'Choose your suspects';

  @override
  String get ruleVoteBody =>
      'Vote by a show of hands. Pick one suspect for each spy. Break ties with another vote. The group scores if it identifies every spy.';

  @override
  String get gotIt => 'Got it';

  @override
  String get allTopics => 'All categories';

  @override
  String get listSeparator => ', ';

  @override
  String get removePlayer => 'Remove one player';

  @override
  String get chooseSize => 'Choose group size';

  @override
  String get addPlayer => 'Add player';

  @override
  String get playerNames => 'Player names';

  @override
  String get optionalNames => 'Add names if you like';

  @override
  String get wordPacks => 'Word packs';

  @override
  String packSummary(int count, int words) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0 · $words words';
  }

  @override
  String get startGame => 'Start game';

  @override
  String get namesHelp =>
      'Enter names in seating order. Leave a field blank to use its player number.';

  @override
  String get saveNames => 'Save names';

  @override
  String playerNumber(int number) {
    return 'Player $number';
  }

  @override
  String get choosePacksHelp => 'Choose a single pack or mix a few favorites.';

  @override
  String savePacks(int words) {
    return 'Use selection · $words words';
  }

  @override
  String get close => 'Close';

  @override
  String get exitTitle => 'End this round?';

  @override
  String get exitHelp => 'Returning to setup will end the current round.';

  @override
  String get keepPlaying => 'Keep playing';

  @override
  String get exitRound => 'End round';

  @override
  String get dealTitle => 'Player cards';

  @override
  String get clueTitle => 'Clue round';

  @override
  String get voteTitle => 'Group vote';

  @override
  String get resultTitle => 'Round result';

  @override
  String get backToSetup => 'Back to setup';

  @override
  String spyCard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You’re one of the spies!',
      one: 'You’re the spy!',
    );
    return '$_temp0';
  }

  @override
  String get spyHelp =>
      'Listen to the others, guess the word, and give a clue of your own.';

  @override
  String get wordHelp =>
      'This is your secret word. Remember it for the clue round.';

  @override
  String get handoffHelp => 'Make sure nobody else can see the screen.';

  @override
  String get hideCard => 'Tap to cover';

  @override
  String get showCard => 'Tap to uncover';

  @override
  String clueProgress(int number, int total) {
    return 'Clue $number / $total';
  }

  @override
  String get speakerHelp =>
      'Your turn. Give one clue without saying the secret word.';

  @override
  String get nextSpeaker => 'Next speaker';

  @override
  String get goVote => 'Go to voting';

  @override
  String get pickSuspect => 'Who do you suspect?';

  @override
  String get voteHelp =>
      'Vote by a show of hands, then select the player with the most votes. If there’s a tie, vote again among the tied players.';

  @override
  String get showResult => 'Reveal result';

  @override
  String groupWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You found all the spies!',
      one: 'You found the spy!',
    );
    return '$_temp0';
  }

  @override
  String spyWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The spies win!',
      one: 'The spy wins!',
    );
    return '$_temp0';
  }

  @override
  String resultBody(String player) {
    return 'The spy was $player.';
  }

  @override
  String scoreAfter(int number) {
    return 'Score after round $number';
  }

  @override
  String groupScore(int wins) {
    return 'Group · $wins';
  }

  @override
  String spyScore(int wins) {
    return 'Spy · $wins';
  }

  @override
  String get playAgain => 'Play another round';

  @override
  String get packFood => 'Food';

  @override
  String get packPlaces => 'Places';

  @override
  String get packObjects => 'Objects';

  @override
  String get packAnimals => 'Animals';

  @override
  String get packNature => 'Nature';

  @override
  String get packJobs => 'Jobs';

  @override
  String get packPlay => 'Sports & games';

  @override
  String get packTransport => 'Transport';

  @override
  String get packCulture => 'Ethiopian culture';

  @override
  String get packBible => 'Bible';

  @override
  String get changeLanguage => 'Switch to Amharic';

  @override
  String get fewerSpies => 'Remove one spy';

  @override
  String get moreSpies => 'Add one spy';

  @override
  String get chooseCard => 'Choose your card';

  @override
  String get allCardsViewed => 'Everyone is ready';

  @override
  String get readyForClues =>
      'Put the phone where the group can see it and start the clue round.';

  @override
  String viewedProgress(int seen, int total) {
    return '$seen / $total cards viewed';
  }

  @override
  String get sealedCard => 'Viewed · sealed';

  @override
  String get privateCard => 'Private card';

  @override
  String get backToCards => 'Back to cards';

  @override
  String get startClues => 'Start clue round';

  @override
  String multiVoteHelp(int count) {
    return 'Choose the $count players with the most votes. If players tie for the last spot, vote again among them.';
  }

  @override
  String selectionProgress(int selected, int count) {
    return '$selected / $count suspects selected';
  }

  @override
  String multiResultBody(String players) {
    return 'The spies were $players.';
  }

  @override
  String spiesScore(int wins) {
    return 'Spies · $wins';
  }

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get players => 'Players';

  @override
  String get spies => 'Spies';

  @override
  String get secretWord => 'The secret word';

  @override
  String get categoryHint => 'Show the spy the category';

  @override
  String get categoryHintHelp => 'Makes bluffing easier.';

  @override
  String categoryIs(String name) {
    return 'Category: $name';
  }
}
