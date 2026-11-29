import 'dart:math';

const minPlayers = 3;
const maxPlayers = 24;

int maxSpiesFor(int players) => players - 2;

enum WordPack {
  mixed('ሁሉም', []),
  food('ምግብ', [
    'እንጀራ',
    'ሽሮ',
    'ዶሮ ወጥ',
    'ጥብስ',
    'ገንፎ',
    'ፍርፍር',
    'ቂንጬ',
    'አጥሚት',
    'ዳቦ',
    'አይብ',
    'ክትፎ',
    'ጎመን',
    'ጨጨብሳ',
    'ቆሎ',
    'ሳምቡሳ',
    'በሶ',
  ]),
  places('ቦታዎች', [
    'ገበያ',
    'ትምህርት ቤት',
    'ሲኒማ ቤት',
    'ሙዚየም',
    'ቤተ መጻሕፍት',
    'መናፈሻ',
    'ስታዲየም',
    'አውሮፕላን ማረፊያ',
    'ወፍጮ ቤት',
    'ሆቴል',
    'መዋኛ ገንዳ',
    'ዳቦ ቤት',
    'ፖስታ ቤት',
    'ፀጉር ቤት',
    'አውቶቡስ ተራ',
    'ሆስፒታል',
  ]),
  objects('ዕቃዎች', [
    'ጀበና',
    'መሶብ',
    'ምጣድ',
    'ዣንጥላ',
    'ማንኪያ',
    'ሰዓት',
    'መስታወት',
    'ቁልፍ',
    'ሻማ',
    'ማበጠሪያ',
    'መቀስ',
    'ሻንጣ',
    'ትራስ',
    'ኩባያ',
    'ከበሮ',
    'ማንቆርቆሪያ',
  ]),
  animals('እንስሳት', [
    'አንበሳ',
    'ዝሆን',
    'ቀጭኔ',
    'የሜዳ አህያ',
    'ጦጣ',
    'ተኩላ',
    'ጅብ',
    'ጎሽ',
    'ግመል',
    'በግ',
    'ፍየል',
    'ፈረስ',
    'አዞ',
    'ኤሊ',
    'ንብ',
    'ቢራቢሮ',
  ]),
  nature('ተፈጥሮ', [
    'ተራራ',
    'ወንዝ',
    'ሐይቅ',
    'ፏፏቴ',
    'ደመና',
    'ቀስተ ደመና',
    'ጎርፍ',
    'ዋሻ',
    'በረዶ',
    'ነፋስ',
    'ጫካ',
    'በረሃ',
    'ጨረቃ',
    'ኮከብ',
    'እሳተ ገሞራ',
    'ውቅያኖስ',
  ]),
  jobs('ሙያዎች', [
    'መምህር',
    'ሐኪም',
    'አብራሪ',
    'አናጺ',
    'ገበሬ',
    'ሹፌር',
    'ጋዜጠኛ',
    'ልብስ ሰፊ',
    'ሰዓሊ',
    'ጠበቃ',
    'ተዋናይ',
    'ፎቶግራፍ አንሺ',
    'ዘፋኝ',
    'ግንበኛ',
    'ነጋዴ',
    'ዳኛ',
  ]),
  play('ስፖርትና ጨዋታ', [
    'እግር ኳስ',
    'ቅርጫት ኳስ',
    'ዋና',
    'ማራቶን',
    'ቦክስ',
    'ቴኒስ',
    'ቮሊቦል',
    'ጠረጴዛ ቴኒስ',
    'ገመድ ዝላይ',
    'ድብብቆሽ',
    'ከፍታ ዝላይ',
    'ቼዝ',
    'ዳማ',
    'ገበጣ',
    'ጉግስ',
    'ትግል',
  ]),
  transport('መጓጓዣ', [
    'ባቡር',
    'ብስክሌት',
    'ታክሲ',
    'ባጃጅ',
    'አውቶቡስ',
    'ሞተር ሳይክል',
    'አውሮፕላን',
    'ጀልባ',
    'መርከብ',
    'ሄሊኮፕተር',
    'ሰረገላ',
    'ጋሪ',
    'አምቡላንስ',
    'የጭነት መኪና',
    'ትራክተር',
    'ሚኒባስ',
  ]),
  culture('የኢትዮጵያ ባህል', [
    'እስክስታ',
    'መሰንቆ',
    'ክራር',
    'በገና',
    'ዋሽንት',
    'ሸማ',
    'ነጠላ',
    'ጋቢ',
    'ጥልፍ',
    'ቡና ማፍላት',
    'ጥምቀት',
    'እንቁጣጣሽ',
    'ደመራ',
    'አሸንዳ',
    'ረከቦት',
    'ተረት',
  ]);

  const WordPack(this.label, this.words);
  final String label;
  final List<String> words;

  static final topics = List<WordPack>.unmodifiable(
    values.where((p) => p != mixed),
  );
}

class GameRound {
  const GameRound({
    required this.players,
    required this.spies,
    required this.word,
    required this.firstSpeaker,
  });

  final int players;
  final Set<int> spies;
  final String word;
  final int firstSpeaker;

  bool caughtAll(Set<int> suspects) =>
      suspects.length == spies.length && spies.containsAll(suspects);
}

class Dealer {
  Dealer([Random? random]) : _random = random ?? Random();

  final Random _random;
  final Map<int, List<String>> _remaining = {};
  final Map<int, String> _lastWord = {};

  GameRound deal(int players, WordPack pack, {int spyCount = 1}) =>
      dealFromPacks(
        players,
        pack == WordPack.mixed ? WordPack.topics : [pack],
        spyCount: spyCount,
      );

  GameRound dealFromPacks(
    int players,
    Iterable<WordPack> packs, {
    int spyCount = 1,
  }) {
    RangeError.checkValueInInterval(players, minPlayers, maxPlayers, 'players');
    RangeError.checkValueInInterval(
      spyCount,
      1,
      maxSpiesFor(players),
      'spyCount',
    );
    final selected = packs.toSet();
    if (selected.isEmpty || selected.contains(WordPack.mixed)) {
      throw ArgumentError.value(packs, 'packs', 'Select one or more topics');
    }
    final key = selected.fold(0, (mask, pack) => mask | (1 << pack.index));
    final deck = _remaining.putIfAbsent(key, () => []);
    if (deck.isEmpty) {
      deck.addAll(selected.expand((pack) => pack.words).toSet());
      deck.shuffle(_random);
      if (deck.last == _lastWord[key]) {
        final last = deck.removeLast();
        deck.insert(0, last);
      }
    }
    final word = deck.removeLast();
    _lastWord[key] = word;
    final seats = List.generate(players, (seat) => seat)..shuffle(_random);
    return GameRound(
      players: players,
      spies: Set.unmodifiable(seats.take(spyCount)),
      word: word,
      firstSpeaker: _random.nextInt(players),
    );
  }
}
