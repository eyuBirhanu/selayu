import 'package:flutter/material.dart';

import 'about.dart';
import 'game_setup.dart';
import 'table_style.dart';
import 'language.dart';

class Lobby extends StatefulWidget {
  const Lobby({super.key});

  @override
  State<Lobby> createState() => _LobbyState();
}

class _LobbyState extends State<Lobby> {
  final _setupKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final form = GameSetup(key: _setupKey);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: LayoutBuilder(
                builder: (context, bounds) {
                  final wide = bounds.maxWidth >= 800;
                  return Padding(
                    padding: EdgeInsets.fromLTRB(
                      wide ? 40 : 18,
                      wide ? 38 : 14,
                      wide ? 40 : 18,
                      28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const JebenaMark(),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.appName,
                                    style: heading(22),
                                  ),
                                  Text(
                                    context.l10n.edition,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const LanguageSwitch(),
                            if (bounds.maxWidth < 480)
                              IconButton(
                                tooltip: context.l10n.rules,
                                icon: const Icon(Icons.menu_book_rounded),
                                onPressed: () => showRules(context),
                              )
                            else
                              TextButton.icon(
                                onPressed: () => showRules(context),
                                icon: const Icon(
                                  Icons.menu_book_rounded,
                                  size: 19,
                                ),
                                label: Text(context.l10n.rules),
                              ),
                          ],
                        ),
                        SizedBox(height: wide ? 28 : 16),
                        const Divider(height: 1, color: rule),
                        SizedBox(height: wide ? 36 : 18),
                        if (wide)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Expanded(
                                flex: 5,
                                child: _Poster(tall: true),
                              ),
                              const SizedBox(width: 30),
                              Expanded(flex: 5, child: form),
                            ],
                          )
                        else ...[
                          const _Poster(tall: false),
                          const SizedBox(height: 20),
                          form,
                        ],
                        const SizedBox(height: 12),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: TextButton.icon(
                            onPressed: () => showSelayuAbout(context),
                            icon: const Icon(Icons.info_outline, size: 18),
                            label: Text(context.l10n.aboutTitle),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Poster extends StatelessWidget {
  const _Poster({required this.tall});
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.posterTitle,
          style: heading(tall ? 57 : 29, color: cream).copyWith(height: 1.12),
        ),
        if (tall) ...[
          const SizedBox(height: 12),
          Text(
            context.l10n.posterCopy,
            style: const TextStyle(
              color: Color(0xFFE0EBDC),
              fontSize: 15,
              height: 1.6,
            ),
          ),
        ],
      ],
    );
    const art = ExcludeSemantics(
      child: CustomPaint(painter: DeckArt(), size: Size.infinite),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: forest,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tall ? 30 : 18,
          vertical: tall ? 30 : 10,
        ),
        child: tall
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 200, child: art),
                  const SizedBox(height: 25),
                  copy,
                ],
              )
            : Row(
                children: [
                  Expanded(flex: 6, child: copy),
                  const Expanded(
                    flex: 5,
                    child: SizedBox(height: 100, child: art),
                  ),
                ],
              ),
      ),
    );
  }
}

void showRules(BuildContext context) {
  final steps = [
    (context.l10n.ruleSetup, context.l10n.ruleSetupBody),
    (context.l10n.ruleCards, context.l10n.ruleCardsBody),
    (context.l10n.ruleClues, context.l10n.ruleCluesBody),
    (context.l10n.ruleVote, context.l10n.ruleVoteBody),
  ];
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: paper,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.l10n.rules, style: heading(26)),
            for (final (i, step) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(top: 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFFE4EDDD),
                      child: Text('${i + 1}', style: heading(14)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(step.$1, style: heading(16)),
                          Text(
                            step.$2,
                            style: const TextStyle(color: muted, height: 1.6),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 22),
            PrimaryAction(
              context.l10n.gotIt,
              Icons.check_rounded,
              () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    ),
  );
}
