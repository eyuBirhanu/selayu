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
      backgroundColor: paper,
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
      backgroundColor: paper,
      builder: (_) => _TopicPicker(initial: _packs),
    );
    if (mounted && packs != null) setState(() => _packs = packs);
  }

  void _play() {
    final names = List<String>.unmodifiable(_names.take(_players));
    final packs = Set<WordPack>.unmodifiable(_packs);
    final spies = _spies;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RoundTable(
          names: names,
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
    return Material(
      color: const Color(0xFFFFFDF6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: rule),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.setup, style: heading(25)),
            const SizedBox(height: 20),
            Text(context.l10n.groupSizeQuestion, style: heading(17)),
            const SizedBox(height: 4),
            Text(
              context.l10n.playerRange(minPlayers, maxPlayers),
              style: const TextStyle(color: muted, fontSize: 13),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: paper,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: rule),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: context.l10n.removePlayer,
                        onPressed: _players == minPlayers
                            ? null
                            : () => _setPlayers(_players - 1),
                        icon: const Icon(Icons.remove_rounded, size: 19),
                      ),
                      const SizedBox(
                        height: 20,
                        child: VerticalDivider(width: 1, color: rule),
                      ),
                      Tooltip(
                        message: context.l10n.chooseSize,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<int>(
                              value: _players,
                              menuMaxHeight: 320,
                              borderRadius: BorderRadius.circular(12),
                              style: heading(
                                18,
                              ).copyWith(fontFamily: 'Noto Sans Ethiopic'),
                              items: [
                                for (var i = minPlayers; i <= maxPlayers; i++)
                                  DropdownMenuItem(value: i, child: Text('$i')),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  _setPlayers(value);
                                }
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _players < maxPlayers
                      ? () => _setPlayers(_players + 1)
                      : null,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    side: const BorderSide(color: rule),
                    backgroundColor: const Color(0xFFE8F0E3),
                  ),
                  icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                  label: Text(context.l10n.addPlayer),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.badge_outlined, color: forest),
              title: Text(context.l10n.playerNames),
              subtitle: Text(
                named.isEmpty
                    ? context.l10n.optionalNames
                    : named.join(context.l10n.listSeparator),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.edit_outlined, size: 18),
              onTap: _editNames,
            ),
            const Divider(color: rule, height: 22),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.l10n.spyCountLabel, style: heading(17)),
                      Text(
                        context.l10n.spyCountHelp,
                        style: const TextStyle(color: muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: context.l10n.fewerSpies,
                  icon: const Icon(Icons.remove_rounded),
                  onPressed: _spies > 1 ? () => setState(() => _spies--) : null,
                ),
                Semantics(
                  liveRegion: true,
                  child: Text('$_spies', style: heading(19)),
                ),
                IconButton(
                  tooltip: context.l10n.moreSpies,
                  icon: const Icon(Icons.add_rounded),
                  onPressed: _spies < maxSpiesFor(_players)
                      ? () => setState(() => _spies++)
                      : null,
                ),
              ],
            ),
            const Divider(color: rule, height: 22),
            Row(
              children: [
                Expanded(
                  child: Text(context.l10n.wordPacks, style: heading(17)),
                ),
                TextButton(
                  onPressed: _chooseTopics,
                  child: Text(context.l10n.choosePacks),
                ),
              ],
            ),
            Material(
              color: const Color(0xFFF6EFDB),
              borderRadius: BorderRadius.circular(14),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                onTap: _chooseTopics,
                leading: CircleAvatar(
                  backgroundColor: cream,
                  foregroundColor: ink,
                  child: Icon(
                    _packs.length == 1
                        ? _packIcons[_packs.single]
                        : Icons.style_outlined,
                  ),
                ),
                title: Text(
                  topicName,
                  style: heading(15),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  context.l10n.packSummary(_packs.length, _wordCount(_packs)),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
            const SizedBox(height: 22),
            PrimaryAction(
              context.l10n.startGame,
              Icons.play_arrow_rounded,
              _play,
            ),
          ],
        ),
      ),
    );
  }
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
        Icons.check_rounded,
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
                    borderRadius: BorderRadius.circular(12),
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
      Icons.check_rounded,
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
    child: OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: selected ? const Color(0xFFE4EDDD) : Colors.white,
        side: BorderSide(color: selected ? forest : rule),
        foregroundColor: ink,
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: onTap,
      child: Row(
        children: [
          Icon(icon, size: 19),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          if (selected) const Icon(Icons.check_circle, size: 16),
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
