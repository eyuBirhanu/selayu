import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game.dart';
import 'table_style.dart';
import 'language.dart';
import 'player_cards.dart';
import 'privacy.dart';
import 'words_en.dart';

enum _Stage { cards, privateCard, clues, vote, result }

class RoundTable extends StatefulWidget {
  const RoundTable({
    super.key,
    required this.deal,
    this.names = const [],
    this.showCategory = false,
  });
  final GameRound Function() deal;
  final List<String> names;

  /// Adds the word's category to every private card.
  final bool showCategory;
  @override
  State<RoundTable> createState() => _RoundTableState();
}

class _RoundTableState extends State<RoundTable> with WidgetsBindingObserver {
  late GameRound _round;
  _Stage _stage = _Stage.cards;
  final _viewed = <int>{};
  bool _revealed = false;
  bool _hideInstantly = false;
  int _player = 0;
  int _clue = 0;
  int _roundNumber = 1;
  int _groupWins = 0;
  final _suspects = <int>{};
  bool _confirmingExit = false;

  /// Runs right after a reveal, so a double tap can't seal an unread card.
  Timer? _justRevealed;

  String get _word =>
      localizedWord(_round.word, Localizations.localeOf(context).languageCode);

  String _playerLabel(int index) {
    final name = index < widget.names.length ? widget.names[index] : '';
    return name.isEmpty
        ? context.l10n.playerNumber(index + 1)
        : '${index + 1} · $name';
  }

  /// For rows that already show the seat number.
  String _shortLabel(int index) {
    final name = index < widget.names.length ? widget.names[index] : '';
    return name.isEmpty ? context.l10n.playerNumber(index + 1) : name;
  }

  @override
  void initState() {
    super.initState();
    _round = widget.deal();
    WidgetsBinding.instance.addObserver(this);
    setSecureScreen(true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    setSecureScreen(false);
    _justRevealed?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _revealed) {
      setState(() {
        _revealed = false;
        _hideInstantly = true;
      });
    }
  }

  void _pick(int seat) {
    if (_viewed.contains(seat)) return;
    setState(() {
      _player = seat;
      _revealed = false;
      _stage = _Stage.privateCard;
    });
  }

  void _toggleCover() => setState(() {
    _revealed = !_revealed;
    _hideInstantly = false;
    HapticFeedback.mediumImpact();
    if (_revealed) {
      _viewed.add(_player);
      _justRevealed?.cancel();
      _justRevealed = Timer(const Duration(milliseconds: 450), () {});
    }
  });

  void _backToCards() {
    if (_justRevealed?.isActive ?? false) return;
    setState(() {
      _revealed = false;
      _stage = _Stage.cards;
    });
  }

  void _replay() => setState(() {
    _round = widget.deal();
    _player = 0;
    _clue = 0;
    _roundNumber++;
    _suspects.clear();
    _viewed.clear();
    _revealed = false;
    _stage = _Stage.cards;
  });

  void _finishVote() {
    if (_suspects.length != _round.spies.length || _stage != _Stage.vote) {
      return;
    }
    setState(() {
      if (_round.caughtAll(_suspects)) _groupWins++;
      _stage = _Stage.result;
    });
  }

  Future<void> _leave() async {
    if (_stage == _Stage.privateCard) {
      _backToCards();
      return;
    }
    if (_confirmingExit) return;
    if (_stage == _Stage.result) {
      Navigator.pop(context);
      return;
    }
    _confirmingExit = true;
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.exitTitle),
        content: Text(context.l10n.exitHelp),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.l10n.keepPlaying),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.l10n.exitRound),
          ),
        ],
      ),
    );
    _confirmingExit = false;
    if (mounted && leave == true) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final players = _round.players;
    final dealt = _viewed.length / players;
    final (phase, progress) = switch (_stage) {
      _Stage.cards => (l10n.dealTitle, .05 + dealt * .45),
      _Stage.privateCard => (l10n.privateCard, .05 + dealt * .45),
      _Stage.clues => (l10n.clueTitle, .5 + (_clue + 1) / players * .35),
      _Stage.vote => (l10n.voteTitle, .93),
      _Stage.result => (l10n.resultTitle, 1.0),
    };
    final secret = _stage == _Stage.privateCard && _revealed;
    final caught = _round.caughtAll(_suspects);
    final background = switch (_stage) {
      _Stage.privateCard when _revealed => forest,
      _Stage.result => caught ? gold : coral,
      _ => paper,
    };
    final allSeen = _viewed.length == players;
    return PopScope<void>(
      canPop: _stage == _Stage.result,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: secret ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            color: background,
            child: Stack(
              children: [
                if (_stage == _Stage.result && caught)
                  const Positioned.fill(child: Confetti()),
                SafeArea(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  tooltip: _stage == _Stage.privateCard
                                      ? l10n.backToCards
                                      : l10n.backToSetup,
                                  onPressed: _leave,
                                  color: secret ? Colors.white : ink,
                                  icon: Icon(
                                    _stage == _Stage.privateCard
                                        ? Icons.arrow_back_rounded
                                        : Icons.close_rounded,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: _stage == _Stage.result
                                      ? const SizedBox.shrink()
                                      : AnimatedProgress(
                                          progress,
                                          label: phase,
                                        ),
                                ),
                                const SizedBox(width: 14),
                                const LanguageSwitch(),
                              ],
                            ),
                            Expanded(
                              child: CenteredScroll(
                                key: _stage == _Stage.cards && !allSeen
                                    ? PageStorageKey('cards-$_roundNumber')
                                    : ValueKey(
                                        '$_roundNumber-${_stage.name}'
                                        '-$_player-$_clue',
                                      ),
                                top:
                                    _stage == _Stage.vote ||
                                    _stage == _Stage.cards && !allSeen,
                                child: Column(
                                  children: switch (_stage) {
                                    _Stage.cards =>
                                      allSeen ? _ready() : _cards(),
                                    _Stage.privateCard => _privateCard(),
                                    _Stage.clues => _clues(),
                                    _Stage.vote => _vote(),
                                    _Stage.result => _result(),
                                  },
                                ),
                              ),
                            ),
                            ..._actions(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _actions() {
    final l10n = context.l10n;
    void vote() => setState(() => _stage = _Stage.vote);
    return switch (_stage) {
      _Stage.cards when _viewed.length < _round.players => const [],
      _Stage.cards => [
        PrimaryAction(
          l10n.startClues,
          () => setState(() => _stage = _Stage.clues),
        ),
      ],
      _Stage.privateCard when !_viewed.contains(_player) => [
        PrimaryAction(l10n.showCard, _toggleCover),
      ],
      _Stage.privateCard => [
        PrimaryAction(l10n.backToCards, _backToCards, warm: true),
        _secondary(
          _revealed ? l10n.hideCard : l10n.showCard,
          _toggleCover,
          color: _revealed ? Colors.white : muted,
        ),
      ],
      _Stage.clues when _clue + 1 < _round.players => [
        PrimaryAction(l10n.nextSpeaker, () => setState(() => _clue++)),
        _secondary(l10n.goVote, vote),
      ],
      _Stage.clues => [PrimaryAction(l10n.goVote, vote)],
      _Stage.vote => [
        if (_round.spies.length > 1)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.selectionProgress(_suspects.length, _round.spies.length),
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted),
              ),
            ),
          )
        else
          const SizedBox(height: 8),
        PrimaryAction(
          l10n.showResult,
          _suspects.length == _round.spies.length ? _finishVote : null,
        ),
      ],
      _Stage.result => [
        PrimaryAction(l10n.playAgain, _replay),
        _secondary(l10n.backToSetup, _leave, color: ink),
      ],
    };
  }

  Widget _secondary(
    String label,
    VoidCallback onPressed, {
    Color color = muted,
  }) => TextButton(
    style: TextButton.styleFrom(foregroundColor: color),
    onPressed: onPressed,
    child: Text(label, textAlign: TextAlign.center),
  );

  double get _mascotSize =>
      (MediaQuery.sizeOf(context).height * .3).clamp(120.0, 250.0);

  Widget _title(String text, {double size = 28}) => Semantics(
    header: true,
    child: Text(text, textAlign: TextAlign.center, style: heading(size)),
  );

  Widget _note(String text, {Color color = muted}) => Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(color: color, fontSize: 16, height: 1.55),
  );

  List<Widget> _cards() => [
    _title(context.l10n.chooseCard),
    const SizedBox(height: 4),
    Semantics(
      liveRegion: true,
      child: _note(context.l10n.viewedProgress(_viewed.length, _round.players)),
    ),
    const SizedBox(height: 18),
    PlayerCards(
      labels: List.generate(_round.players, _shortLabel),
      viewed: _viewed,
      onPick: _pick,
    ),
  ];

  List<Widget> _ready() => [
    Mascot(size: _mascotSize),
    const SizedBox(height: 16),
    _title(context.l10n.allCardsViewed),
    const SizedBox(height: 8),
    _note(context.l10n.readyForClues),
  ];

  List<Widget> _privateCard() {
    final l10n = context.l10n;
    final spy = _round.spies.contains(_player);
    return [
      SpoilerCard(
        revealed: _revealed,
        animate: !_hideInstantly,
        onTap: _toggleCover,
        cover: Column(
          children: [
            SpeechBubble(_playerLabel(_player)),
            Mascot(size: _mascotSize),
            const SizedBox(height: 16),
            _note(l10n.handoffHelp),
          ],
        ),
        title: spy ? l10n.spyCard(_round.spies.length) : _word,
        category: widget.showCategory
            ? l10n.categoryIs(_round.category.displayName(context))
            : null,
        caption: spy ? l10n.spyHelp : l10n.wordHelp,
      ),
    ];
  }

  List<Widget> _clues() => [
    Text(
      context.l10n.clueProgress(_clue + 1, _round.players),
      style: heading(16, color: muted),
    ),
    const SizedBox(height: 14),
    SpeechBubble(_playerLabel((_round.firstSpeaker + _clue) % _round.players)),
    Mascot(size: _mascotSize, tilt: _clue.isEven ? -.06 : .06),
    const SizedBox(height: 16),
    _note(context.l10n.speakerHelp),
  ];

  List<Widget> _vote() {
    final count = _round.spies.length;
    final full = count > 1 && _suspects.length == count;
    return [
      _title(context.l10n.pickSuspect),
      const SizedBox(height: 6),
      _note(
        count == 1 ? context.l10n.voteHelp : context.l10n.multiVoteHelp(count),
      ),
      const SizedBox(height: 18),
      for (var i = 0; i < _round.players; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: _suspectRow(i, full),
        ),
    ];
  }

  Widget _suspectRow(int seat, bool full) {
    final selected = _suspects.contains(seat);
    return Semantics(
      selected: selected,
      child: Chunky(
        key: ValueKey('suspect-$seat'),
        face: selected ? mint : paper,
        edge: selected ? forest : rule,
        outline: selected ? forest : rule,
        radius: 20,
        minHeight: 68,
        onPressed: full && !selected
            ? null
            : () => setState(() {
                if (_round.spies.length == 1) _suspects.clear();
                if (!selected) {
                  _suspects.add(seat);
                } else {
                  _suspects.remove(seat);
                }
              }),
        child: Row(
          children: [
            SeatBadge(seat),
            const SizedBox(width: 14),
            Expanded(child: Text(_shortLabel(seat), style: heading(18))),
            if (selected) const Icon(Icons.check_circle, color: forest),
          ],
        ),
      ),
    );
  }

  List<Widget> _result() {
    final l10n = context.l10n;
    final caught = _round.caughtAll(_suspects);
    final spies = _round.spies.toList()..sort();
    final spyNames = spies.map(_playerLabel).join(l10n.listSeparator);
    return [
      _title(
        caught ? l10n.groupWon(spies.length) : l10n.spyWon(spies.length),
        size: 36,
      ),
      const SizedBox(height: 14),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1),
        duration: const Duration(milliseconds: 700),
        curve: Curves.elasticOut,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Mascot(
          size: _mascotSize * .85,
          tilt: caught ? -.24 : .08,
          shadow: const Color(0x2830253E),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        spies.length == 1
            ? l10n.resultBody(spyNames)
            : l10n.multiResultBody(spyNames),
        textAlign: TextAlign.center,
        style: heading(18),
      ),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.fromLTRB(30, 12, 30, 14),
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(color: Color(0x3830253E), offset: Offset(0, 5)),
          ],
        ),
        child: Column(
          children: [
            _note(l10n.secretWord),
            Text(_word, textAlign: TextAlign.center, style: heading(29)),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(l10n.scoreAfter(_roundNumber), style: const TextStyle(color: ink)),
      const SizedBox(height: 2),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 24,
        children: [
          Text(l10n.groupScore(_groupWins), style: heading(18)),
          Text(
            spies.length == 1
                ? l10n.spyScore(_roundNumber - _groupWins)
                : l10n.spiesScore(_roundNumber - _groupWins),
            style: heading(18),
          ),
        ],
      ),
    ];
  }
}
