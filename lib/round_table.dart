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
  const RoundTable({super.key, required this.deal, this.names = const []});
  final GameRound Function() deal;
  final List<String> names;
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

  String get _word =>
      localizedWord(_round.word, Localizations.localeOf(context).languageCode);

  String _playerLabel(int index) {
    final name = index < widget.names.length ? widget.names[index] : '';
    return name.isEmpty
        ? context.l10n.playerNumber(index + 1)
        : '${index + 1} · $name';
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
    if (_revealed) _viewed.add(_player);
  });

  void _backToCards() => setState(() {
    _revealed = false;
    _stage = _Stage.cards;
  });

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
    final phase = switch (_stage) {
      _Stage.cards => context.l10n.dealTitle,
      _Stage.privateCard => context.l10n.privateCard,
      _Stage.clues => context.l10n.clueTitle,
      _Stage.vote => context.l10n.voteTitle,
      _Stage.result => context.l10n.resultTitle,
    };
    return PopScope<void>(
      canPop: _stage == _Stage.result,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        bottomNavigationBar: switch (_stage) {
          _Stage.privateCard => _roundAction(
            PrimaryAction(
              context.l10n.backToCards,
              Icons.grid_view_rounded,
              _backToCards,
            ),
          ),
          _Stage.vote => _roundAction(
            PrimaryAction(
              context.l10n.showResult,
              Icons.how_to_vote_outlined,
              _suspects.length == _round.spies.length ? _finishVote : null,
            ),
            status: _round.spies.length > 1
                ? context.l10n.selectionProgress(
                    _suspects.length,
                    _round.spies.length,
                  )
                : null,
          ),
          _ => null,
        },
        body: SafeArea(
          child: SingleChildScrollView(
            key: _stage == _Stage.cards && _viewed.length < _round.players
                ? PageStorageKey('cards-$_roundNumber')
                : ValueKey(_stage),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: _stage == _Stage.privateCard
                                ? context.l10n.backToCards
                                : context.l10n.backToSetup,
                            onPressed: _leave,
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const SizedBox(width: 8),
                          Expanded(child: Text(phase, style: heading(19))),
                          const LanguageSwitch(compact: true),
                        ],
                      ),
                      const Divider(height: 28, color: rule),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.topCenter,
                          children: [...previous, ?current],
                        ),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0, 0.03),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: Column(
                          key: ValueKey(
                            '$_roundNumber-${_stage.name}-$_player-$_clue',
                          ),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: switch (_stage) {
                            _Stage.cards => _cards(),
                            _Stage.privateCard => _privateCard(),
                            _Stage.clues => _clues(),
                            _Stage.vote => _vote(),
                            _Stage.result => _result(),
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roundAction(Widget button, {String? status}) => DecoratedBox(
    decoration: const BoxDecoration(
      color: paper,
      border: Border(top: BorderSide(color: rule)),
    ),
    child: SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (status != null) ...[
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      status,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: muted),
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                button,
              ],
            ),
          ),
        ),
      ),
    ),
  );

  List<Widget> _cards() {
    final ready = _viewed.length == _round.players;
    return [
      Text(
        ready ? context.l10n.allCardsViewed : context.l10n.chooseCard,
        style: heading(26),
      ),
      if (ready) ...[
        const SizedBox(height: 6),
        Text(context.l10n.readyForClues, style: const TextStyle(color: muted)),
      ],
      const SizedBox(height: 16),
      Semantics(
        liveRegion: true,
        child: Text(
          context.l10n.viewedProgress(_viewed.length, _round.players),
          style: heading(16),
        ),
      ),
      const SizedBox(height: 8),
      AnimatedProgress(_viewed.length / _round.players),
      const SizedBox(height: 16),
      if (ready) ...[
        PrimaryAction(
          context.l10n.startClues,
          Icons.forum_outlined,
          () => setState(() => _stage = _Stage.clues),
        ),
        const SizedBox(height: 16),
      ],
      PlayerCards(
        labels: List.generate(_round.players, _playerLabel),
        viewed: _viewed,
        onPick: _pick,
      ),
    ];
  }

  List<Widget> _privateCard() {
    final spy = _round.spies.contains(_player);
    return [
      Text(_playerLabel(_player), style: heading(26)),
      const SizedBox(height: 8),
      Text(
        _revealed ? context.l10n.passBackHelp : context.l10n.handoffHelp,
        style: const TextStyle(color: muted),
      ),
      const SizedBox(height: 18),
      SpoilerCard(
        revealed: _revealed,
        animate: !_hideInstantly,
        onTap: _toggleCover,
        isSpy: spy,
        title: spy ? context.l10n.spyCard(_round.spies.length) : _word,
        caption: spy ? context.l10n.spyHelp : context.l10n.wordHelp,
      ),
    ];
  }

  List<Widget> _clues() {
    final speaker = (_round.firstSpeaker + _clue) % _round.players;
    final last = _clue + 1 == _round.players;
    return [
      Text(
        context.l10n.clueProgress(_clue + 1, _round.players),
        style: heading(18),
      ),
      const SizedBox(height: 10),
      AnimatedProgress((_clue + 1) / _round.players),
      const SizedBox(height: 20),
      _Face(
        icon: Icons.forum_outlined,
        title: _playerLabel(speaker),
        caption: context.l10n.speakerHelp,
      ),
      const SizedBox(height: 20),
      if (!last)
        PrimaryAction(
          context.l10n.nextSpeaker,
          Icons.arrow_forward_rounded,
          () => setState(() => _clue++),
        ),
      if (last)
        PrimaryAction(
          context.l10n.goVote,
          Icons.how_to_vote_outlined,
          () => setState(() => _stage = _Stage.vote),
        )
      else
        TextButton(
          onPressed: () => setState(() => _stage = _Stage.vote),
          child: Text(context.l10n.goVote),
        ),
    ];
  }

  List<Widget> _vote() => [
    Text(context.l10n.pickSuspect, style: heading(30)),
    const SizedBox(height: 8),
    Text(
      _round.spies.length == 1
          ? context.l10n.voteHelp
          : context.l10n.multiVoteHelp(_round.spies.length),
      style: const TextStyle(color: muted, height: 1.6),
    ),
    const SizedBox(height: 18),
    Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        for (var i = 0; i < _round.players; i++)
          ChoiceChip(
            label: Text(_playerLabel(i)),
            selectedColor: const Color(0xFFDDEADC),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            selected: _suspects.contains(i),
            onSelected:
                !_suspects.contains(i) &&
                    _round.spies.length > 1 &&
                    _suspects.length == _round.spies.length
                ? null
                : (selected) => setState(() {
                    if (_round.spies.length == 1) _suspects.clear();
                    if (selected) {
                      _suspects.add(i);
                    } else {
                      _suspects.remove(i);
                    }
                  }),
          ),
      ],
    ),
  ];

  List<Widget> _result() {
    final caught = _round.caughtAll(_suspects);
    final spies = _round.spies.toList()..sort();
    final spyNames = spies.map(_playerLabel).join(context.l10n.listSeparator);
    return [
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.85, end: 1),
        duration: const Duration(milliseconds: 650),
        curve: Curves.elasticOut,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: _Face(
          icon: caught
              ? Icons.emoji_events_outlined
              : Icons.theater_comedy_outlined,
          color: caught ? forest : brick,
          title: caught
              ? context.l10n.groupWon(spies.length)
              : context.l10n.spyWon(spies.length),
          caption: spies.length == 1
              ? context.l10n.resultBody(spyNames, _word)
              : context.l10n.multiResultBody(spyNames, _word),
        ),
      ),
      const SizedBox(height: 16),
      Card(
        elevation: 0,
        color: const Color(0xFFE8EDE2),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.l10n.scoreAfter(_roundNumber), style: heading(16)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 24,
                runSpacing: 6,
                children: [
                  Text(context.l10n.groupScore(_groupWins), style: heading(18)),
                  Text(
                    spies.length == 1
                        ? context.l10n.spyScore(_roundNumber - _groupWins)
                        : context.l10n.spiesScore(_roundNumber - _groupWins),
                    style: heading(18),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      PrimaryAction(context.l10n.playAgain, Icons.refresh_rounded, _replay),
      TextButton(onPressed: _leave, child: Text(context.l10n.backToSetup)),
    ];
  }
}

class _Face extends StatelessWidget {
  const _Face({
    required this.icon,
    required this.title,
    required this.caption,
    this.color = forest,
  });
  final IconData icon;
  final String title;
  final String caption;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 275),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
    ),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 30),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0x66FFE9AB)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: cream, size: 38),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: heading(30, color: cream),
          ),
          const SizedBox(height: 12),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
              height: 1.65,
            ),
          ),
        ],
      ),
    ),
  );
}
