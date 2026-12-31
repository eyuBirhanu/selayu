// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appName => 'ሰላዩ';

  @override
  String get aboutTitle => 'ስለ ሰላዩ';

  @override
  String get aboutDescription =>
      'ከ3 እስከ 24 ተጫዋቾች በአንድ መሣሪያ የሚጫወቱት የአማርኛ የቃላት ጨዋታ።';

  @override
  String get developerCredit => 'አዘጋጅ';

  @override
  String get profileLinkUnavailable => 'አገናኙን መክፈት አልተቻለም';

  @override
  String appVersion(String version) {
    return 'ስሪት $version';
  }

  @override
  String get loadingApp => 'ሰላዩ በመጫን ላይ ነው';

  @override
  String get guideWelcome => 'ሰላዮቹን ፈልጉ';

  @override
  String get guideWelcomeBody =>
      'ከ3 እስከ 24 ተጫዋቾች በአንድ ስልክ ተጫወቱ። ከሰላዮቹ በስተቀር ሁሉም ተመሳሳይ ሚስጥራዊ ቃል ያያሉ። ሰላዮቹ ቃሉን እንደሚያውቁ ያስመስላሉ።';

  @override
  String get guideVote => 'ፍንጭ ስጡና ድምፅ ስጡ';

  @override
  String get guideVoteBody =>
      'እያንዳንዳችሁ ቃሉን ሳትናገሩ ፍንጭ ስጡ። የመረጣችኋቸው ተጠርጣሪዎች ብዛት ከሰላዮቹ ብዛት ጋር እኩል ይሁን። ሁሉንም ሰላዮች ካገኛችሁ ቡድኑ ያሸንፋል።';

  @override
  String get skipGuide => 'ዝለል';

  @override
  String get guideBack => 'ቀዳሚ ደረጃ';

  @override
  String guideProgress(int step, int total) {
    return 'ደረጃ $step / $total';
  }

  @override
  String get nextGuideStep => 'ቀጣይ';

  @override
  String get finishGuide => 'ጨዋታ አዘጋጅ';

  @override
  String get rules => 'የጨዋታ ደንብ';

  @override
  String get posterTitle => 'ሰላዩ ማነው?';

  @override
  String get ruleSetup => 'ቡድናችሁን አዘጋጁ';

  @override
  String get ruleSetupBody =>
      'የተጫዋቾችንና የሰላዮችን ብዛት ምረጡ። ቢያንስ ሁለት ተጫዋቾች ቃሉን ያገኛሉ። ከፈለጋችሁ ስም አስገቡና የቃላት ምድቦችን ምረጡ።';

  @override
  String get ruleCards => 'ካርዳችሁን እዩ';

  @override
  String get ruleCardsBody =>
      'ከማንኛውም ሰው ጀምራችሁ የራሳችሁን ካርድ ምረጡ። ለብቻችሁ ካርዱን ነክታችሁ ሚስጥሩን እዩና ወደ ካርዶቹ ተመለሱ። የታየ ካርድ ይቆለፋል። ሁሉም ሲጨርሱ ፍንጭ መስጠት ጀምሩ።';

  @override
  String get ruleClues => 'ፍንጭ ስጡ';

  @override
  String get ruleCluesBody =>
      'ቃሉን ሳትናገሩ በተራ ፍንጭ ስጡ። የሰላይ ካርድ የደረሰው ሁሉ ፍንጮቹን አዳምጦ ቃሉን እንደሚያውቅ ያስመስል።';

  @override
  String get ruleVote => 'የጠረጠራችኋቸውን ምረጡ';

  @override
  String get ruleVoteBody =>
      'በእጅ ማውጣት ድምፅ ስጡ። የመረጣችኋቸው ሰዎች ብዛት ከሰላዮቹ ብዛት ጋር እኩል ይሁን። እኩል ድምፅ ካለ ደግማችሁ ምረጡ። ቡድኑ ሁሉንም ሰላዮች ካገኘ ነጥብ ያገኛል።';

  @override
  String get gotIt => 'ገባኝ';

  @override
  String get allTopics => 'ሁሉም ምድቦች';

  @override
  String get listSeparator => '፣ ';

  @override
  String get removePlayer => 'ተጫዋች ቀንስ';

  @override
  String get chooseSize => 'የተጫዋቾችን ብዛት ምረጥ';

  @override
  String get addPlayer => 'ተጫዋች ጨምር';

  @override
  String get playerNames => 'የተጫዋቾች ስም';

  @override
  String get optionalNames => 'ከፈለጉ ስም ያስገቡ';

  @override
  String get wordPacks => 'የቃላት ምድቦች';

  @override
  String packSummary(int count, int words) {
    return '$count ምድብ · $words ቃላት';
  }

  @override
  String get startGame => 'ጨዋታውን ጀምር';

  @override
  String get namesHelp => 'በመቀመጫ ቅደም ተከተል ስማችሁን አስገቡ። ባዶ የቀረው በቁጥር ይታያል።';

  @override
  String get saveNames => 'ስሞቹን አስቀምጥ';

  @override
  String playerNumber(int number) {
    return 'ተጫዋች $number';
  }

  @override
  String get choosePacksHelp => 'አንድ ምድብ ምረጡ ወይም ብዙ ምድቦችን ቀላቅሉ።';

  @override
  String savePacks(int words) {
    return 'ምርጫዬን አስቀምጥ · $words ቃላት';
  }

  @override
  String get close => 'ዝጋ';

  @override
  String get exitTitle => 'ዙሩን ማቋረጥ ይፈልጋሉ?';

  @override
  String get exitHelp => 'ወደ ዝግጅት ሲመለሱ ይህ ዙር ያበቃል።';

  @override
  String get keepPlaying => 'ቀጥል';

  @override
  String get exitRound => 'ዙሩን አቋርጥ';

  @override
  String get dealTitle => 'የተጫዋቾች ካርዶች';

  @override
  String get clueTitle => 'የፍንጭ ዙር';

  @override
  String get voteTitle => 'ድምፅ አሰጣጥ';

  @override
  String get resultTitle => 'የጨዋታ ውጤት';

  @override
  String get backToSetup => 'ወደ ዝግጅት ተመለስ';

  @override
  String spyCard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'እርስዎ ከሰላዮቹ አንዱ ነዎት!',
      one: 'ሰላዩ እርስዎ ነዎት!',
    );
    return '$_temp0';
  }

  @override
  String get spyHelp => 'ሌሎቹን ያዳምጡ። ቃሉን ገምተው ፍንጭ ይስጡ።';

  @override
  String get wordHelp => 'የሚስጥር ቃልዎ ይህ ነው። ያስታውሱት።';

  @override
  String get handoffHelp => 'ማያ ገጹን ለብቻዎ ይዩ።';

  @override
  String get hideCard => 'ለመሸፈን ይንኩ';

  @override
  String get showCard => 'ለመግለጥ ይንኩ';

  @override
  String clueProgress(int number, int total) {
    return 'ፍንጭ $number / $total';
  }

  @override
  String get speakerHelp => 'ተራዎ ነው። የሚስጥር ቃሉን ሳይናገሩ አንድ ፍንጭ ይስጡ።';

  @override
  String get nextSpeaker => 'ቀጣይ ተጫዋች';

  @override
  String get goVote => 'ወደ ድምፅ አሰጣጥ';

  @override
  String get pickSuspect => 'ማንን ጠረጠራችሁ?';

  @override
  String get voteHelp =>
      'በእጅ ማውጣት ድምፅ ስጡ። ብዙ ድምፅ ያገኘውን ተጫዋች እዚህ ምረጡ። እኩል ከሆነ በእኩል ድምፅ ባገኙት ላይ ደግማችሁ ምረጡ።';

  @override
  String get showResult => 'ውጤቱን አሳይ';

  @override
  String groupWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ሁሉንም ሰላዮች አገኛችሁ!',
      one: 'ሰላዩን አገኛችሁ!',
    );
    return '$_temp0';
  }

  @override
  String spyWon(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ሰላዮቹ አሸነፉ!',
      one: 'ሰላዩ አሸነፈ!',
    );
    return '$_temp0';
  }

  @override
  String resultBody(String player) {
    return 'ሰላዩ «$player» ነበር።';
  }

  @override
  String scoreAfter(int number) {
    return 'ከዙር $number በኋላ';
  }

  @override
  String groupScore(int wins) {
    return 'ቡድኑ · $wins';
  }

  @override
  String spyScore(int wins) {
    return 'ሰላዩ · $wins';
  }

  @override
  String get playAgain => 'ሌላ ዙር ተጫወቱ';

  @override
  String get packFood => 'ምግብ';

  @override
  String get packPlaces => 'ቦታዎች';

  @override
  String get packObjects => 'ዕቃዎች';

  @override
  String get packAnimals => 'እንስሳት';

  @override
  String get packNature => 'ተፈጥሮ';

  @override
  String get packJobs => 'ሙያዎች';

  @override
  String get packPlay => 'ስፖርትና ጨዋታ';

  @override
  String get packTransport => 'መጓጓዣ';

  @override
  String get packCulture => 'የኢትዮጵያ ባህል';

  @override
  String get packBible => 'መጽሐፍ ቅዱስ';

  @override
  String get changeLanguage => 'ወደ እንግሊዝኛ ቀይር';

  @override
  String get fewerSpies => 'ሰላይ ቀንስ';

  @override
  String get moreSpies => 'ሰላይ ጨምር';

  @override
  String get chooseCard => 'የራስዎን ካርድ ይምረጡ';

  @override
  String get allCardsViewed => 'ሁሉም ዝግጁ ናቸው';

  @override
  String get readyForClues => 'ስልኩን ሁሉም በሚያዩበት ቦታ አስቀምጡና ፍንጭ መስጠት ጀምሩ።';

  @override
  String viewedProgress(int seen, int total) {
    return 'ከ$total ካርዶች $seen ታይተዋል';
  }

  @override
  String get sealedCard => 'ታይቷል · ተቆልፏል';

  @override
  String get privateCard => 'የግል ካርድ';

  @override
  String get backToCards => 'ወደ ካርዶቹ ተመለስ';

  @override
  String get startClues => 'ፍንጭ መስጠት ጀምሩ';

  @override
  String multiVoteHelp(int count) {
    return 'ብዙ ድምፅ ያገኙትን $count ተጫዋቾች ምረጡ። የመጨረሻው ቦታ ላይ ድምፁ እኩል ከሆነ በእኩል ድምፅ ባገኙት ላይ ደግማችሁ ምረጡ።';
  }

  @override
  String selectionProgress(int selected, int count) {
    return 'ከ$count ተጠርጣሪዎች $selected ተመርጠዋል';
  }

  @override
  String multiResultBody(String players) {
    return 'ሰላዮቹ «$players» ነበሩ።';
  }

  @override
  String spiesScore(int wins) {
    return 'ሰላዮች · $wins';
  }

  @override
  String get sendFeedback => 'አስተያየት ይላኩ';

  @override
  String get privacyPolicy => 'የግላዊነት ፖሊሲ';

  @override
  String get players => 'ተጫዋቾች';

  @override
  String get spies => 'ሰላዮች';

  @override
  String get secretWord => 'የሚስጥር ቃሉ';

  @override
  String get categoryHint => 'ለሰላዩ ምድቡን አሳይ';

  @override
  String get categoryHintHelp => 'ማስመሰልን ቀላል ያደርጋል።';

  @override
  String categoryIs(String name) {
    return 'ምድብ፦ $name';
  }
}
