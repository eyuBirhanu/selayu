import 'package:flutter/material.dart';

import 'game.dart';
import 'round_table.dart';
import 'table_style.dart';
import 'language.dart';

const _packIcons = {
  WordPack.mixed: Icons.shuffle_rounded,
  WordPack.food: Icons.restaurant_rounded,
  WordPack.places: Icons.place_outlined,
  WordPack.objects: Icons.chair_outlined,
  WordPack.animals: Icons.pets_outlined,
  WordPack.nature: Icons.landscape_outlined,
  WordPack.jobs: Icons.work_outline_rounded,
  WordPack.play: Icons.sports_soccer_outlined,
  WordPack.transport: Icons.directions_bus_outlined,
  WordPack.culture: Icons.music_note_outlined,
  WordPack.bible: Icons.menu_book_outlined,
};

int _wordCount(Set<WordPack> packs) =>
    packs.expand((pack) => pack.words).toSet().length;

class GameSetup extends StatefulWidget {
  const GameSetup({super.key});

  @override
  State<GameSetup> createState() => _GameSetupState();
}

class _GameSetupState extends State<GameSetup> {
  final _dealer = Dealer();
  final _names = List.filled(maxPlayers, '');
  int _players = 4;
  int _spies = 1;
  bool _showCategory = false;
  Set<WordPack> _packs = WordPack.topics.toSet();

  void _setPlayers(int count) => setState(() {
    _players = count;
    _spies = _spies.clamp(1, maxSpiesFor(count));
  });

  Future<void> _editNames() async {
    final names = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _NameEditor(names: _names.take(_players).toList()),
    );
    if (mounted && names != null) {
      setState(() => _names.setRange(0, names.length, names));
    }
  }

  Future<void> _chooseTopics() async {
    final packs = await showModalBottomSheet<Set<WordPack>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _TopicPicker(initial: _packs),
    );
    if (mounted && packs != null) setState(() => _packs = packs);
  }

  void _play() {
    final names = List<String>.unmodifiable(_names.take(_players));
    final packs = Set<WordPack>.unmodifiable(_packs);
    final spies = _spies;
    final showCategory = _showCategory;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoundTable(
          names: names,
          showCategory: showCategory,
          deal: () =>
              _dealer.dealFromPacks(names.length, packs, spyCount: spies),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = _packs.length == WordPack.topics.length;
    final named = _names.take(_players).where((name) => name.isNotEmpty);
    final topicName = all
        ? context.l10n.allTopics
        : _packs
              .map((p) => p.displayName(context))
              .join(context.l10n.listSeparator);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: paper,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: rule, width: 2),
          ),
          child: Column(
            children: [
              _SettingRow(
                title: context.l10n.players,
                trailing: _Stepper(
                  lessTooltip: context.l10n.removePlayer,
                  moreTooltip: context.l10n.addPlayer,
                  onLess: _players > minPlayers
                      ? () => _setPlayers(_players - 1)
                      : null,
                  onMore: _players < maxPlayers
                      ? () => _setPlayers(_players + 1)
                      : null,
                  value: Tooltip(
                    message: context.l10n.chooseSize,
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _players,
                        menuMaxHeight: 320,
                        isDense: true,
                        iconSize: 18,
                        iconEnabledColor: muted,
                        dropdownColor: paper,
                        borderRadius: BorderRadius.circular(16),
                        style: heading(
                          20,
                        ).copyWith(fontFamily: 'Noto Sans Ethiopic'),
                        items: [
                          for (var i = minPlayers; i <= maxPlayers; i++)
                            DropdownMenuItem(value: i, child: Text('$i')),
                        ],
                        onChanged: (value) {
                          if (value != null) _setPlayers(value);
                        },
                      ),
                    ),
                  ),
                ),
              ),
              _SettingRow(
                title: context.l10n.spies,
                trailing: _Stepper(
                  lessTooltip: context.l10n.fewerSpies,
                  moreTooltip: context.l10n.moreSpies,
                  onLess: _spies > 1 ? () => setState(() => _spies--) : null,
                  onMore: _spies < maxSpiesFor(_players)
                      ? () => setState(() => _spies++)
                      : null,
                  value: Semantics(
                    liveRegion: true,
                    child: Text('$_spies', style: heading(20)),
                  ),
                ),
              ),
              _SettingRow(
                title: context.l10n.wordPacks,
                subtitle: topicName,
                detail: context.l10n.packSummary(
                  _packs.length,
                  _wordCount(_packs),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: muted),
                onTap: _chooseTopics,
              ),
              _SettingRow(
                title: context.l10n.playerNames,
                subtitle: named.isEmpty
                    ? context.l10n.optionalNames
                    : named.join(context.l10n.listSeparator),
                trailing: const Icon(Icons.chevron_right_rounded, color: muted),
                onTap: _editNames,
              ),
              MergeSemantics(
                child: _SettingRow(
                  last: true,
                  title: context.l10n.categoryHint,
                  subtitle: context.l10n.categoryHintHelp,
                  trailing: Switch(
                    value: _showCategory,
                    activeTrackColor: forest,
                    onChanged: (value) => setState(() => _showCategory = value),
                  ),
                  onTap: () => setState(() => _showCategory = !_showCategory),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        PrimaryAction(context.l10n.startGame, _play, warm: true),
      ],
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.title,
    required this.trailing,
    this.subtitle,
    this.detail,
    this.onTap,
    this.last = false,
  });
  final String title;
  final Widget trailing;
  final String? subtitle;
  final String? detail;
  final VoidCallback? onTap;
  final bool last;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.fromLTRB(16, 9, 12, 9),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: rule, width: 2)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: heading(17)),
                for (final line in [?subtitle, ?detail])
                  Text(
                    line,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: muted, fontSize: 14),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    ),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.lessTooltip,
    required this.moreTooltip,
    required this.onLess,
    required this.onMore,
    required this.value,
  });
  final String lessTooltip;
  final String moreTooltip;
  final VoidCallback? onLess;
  final VoidCallback? onMore;
  final Widget value;

  Widget _button(String tooltip, IconData icon, VoidCallback? onPressed) =>
      Tooltip(
        message: tooltip,
        child: SizedBox(
          width: 48,
          child: Chunky(
            onPressed: onPressed,
            outline: rule,
            foreground: forest,
            radius: 14,
            padding: EdgeInsets.zero,
            child: Icon(icon, size: 22),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _button(lessTooltip, Icons.remove_rounded, onLess),
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 54),
        child: Center(widthFactor: 1, child: value),
      ),
      _button(moreTooltip, Icons.add_rounded, onMore),
    ],
  );
}

class _NameEditor extends StatefulWidget {
  const _NameEditor({required this.names});
  final List<String> names;
  @override
  State<_NameEditor> createState() => _NameEditorState();
}

class _NameEditorState extends State<_NameEditor> {
  late final _fields = widget.names
      .map((name) => TextEditingController(text: name))
      .toList();

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: _SetupSheet(
      title: context.l10n.playerNames,
      description: context.l10n.namesHelp,
      action: PrimaryAction(
        context.l10n.saveNames,
        () =>
            Navigator.pop(context, _fields.map((f) => f.text.trim()).toList()),
      ),
      content: Column(
        children: [
          for (var i = 0; i < _fields.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextField(
                controller: _fields[i],
                maxLength: 24,
                textInputAction: i + 1 == _fields.length
                    ? TextInputAction.done
                    : TextInputAction.next,
                decoration: InputDecoration(
                  labelText: context.l10n.playerNumber(i + 1),
                  counterText: '',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _TopicPicker extends StatefulWidget {
  const _TopicPicker({required this.initial});
  final Set<WordPack> initial;
  @override
  State<_TopicPicker> createState() => _TopicPickerState();
}

class _TopicPickerState extends State<_TopicPicker> {
  late final _choices = widget.initial.toSet();
  bool get _all => _choices.length == WordPack.topics.length;

  void _toggle(WordPack topic) => setState(() {
    if (_all) {
      _choices.clear();
    }
    if (!_choices.remove(topic)) _choices.add(topic);
  });

  @override
  Widget build(BuildContext context) => _SetupSheet(
    title: context.l10n.wordPacks,
    description: context.l10n.choosePacksHelp,
    action: PrimaryAction(
      context.l10n.savePacks(_wordCount(_choices)),
      _choices.isEmpty ? null : () => Navigator.pop(context, _choices),
    ),
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TopicTile(
          label: context.l10n.allTopics,
          icon: Icons.shuffle_rounded,
          selected: _all,
          onTap: () => setState(() => _choices.addAll(WordPack.topics)),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, bounds) {
            final columns =
                bounds.maxWidth >= 300 &&
                    MediaQuery.textScalerOf(context).scale(14) <= 22
                ? 2
                : 1;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final pack in WordPack.topics)
                  SizedBox(
                    width: (bounds.maxWidth - 8 * (columns - 1)) / columns,
                    child: _TopicTile(
                      label: pack.displayName(context),
                      icon: _packIcons[pack]!,
                      selected: !_all && _choices.contains(pack),
                      onTap: () => _toggle(pack),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: Chunky(
      face: selected ? mint : paper,
      edge: selected ? forest : rule,
      outline: selected ? forest : rule,
      minHeight: 60,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onPressed: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: selected ? forest : muted),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: heading(15))),
          if (selected) const Icon(Icons.check_circle, size: 18, color: forest),
        ],
      ),
    ),
  );
}

class _SetupSheet extends StatelessWidget {
  const _SetupSheet({
    required this.title,
    required this.description,
    required this.content,
    required this.action,
  });
  final String title;
  final String description;
  final Widget content;
  final Widget action;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: heading(23))),
              IconButton(
                tooltip: context.l10n.close,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(description, style: const TextStyle(color: muted)),
                  const SizedBox(height: 16),
                  content,
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          action,
        ],
      ),
    ),
  );
}
