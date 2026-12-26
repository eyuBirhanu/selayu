import 'package:flutter/material.dart';

import 'about.dart';
import 'game_setup.dart';
import 'language.dart';
import 'table_style.dart';

class Lobby extends StatefulWidget {
  const Lobby({super.key});

  @override
  State<Lobby> createState() => _LobbyState();
}

class _LobbyState extends State<Lobby> {
  // Keeps the chosen settings when the layout changes on rotation.
  final _setupKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final form = GameSetup(key: _setupKey);
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 800;
    final hero = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Mascot(size: wide ? 300 : (size.height * .22).clamp(110.0, 180.0)),
        const SizedBox(height: 8),
        Text(
          context.l10n.posterTitle,
          textAlign: TextAlign.center,
          style: heading(wide ? 44 : 31),
        ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: wide ? 960 : 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(context.l10n.appName, style: heading(25)),
                      ),
                      IconButton(
                        tooltip: context.l10n.rules,
                        icon: const Icon(Icons.help_outline_rounded, size: 27),
                        color: muted,
                        onPressed: () => showRules(context),
                      ),
                      const SizedBox(width: 4),
                      const LanguageSwitch(),
                    ],
                  ),
                  SizedBox(height: wide ? 40 : 4),
                  if (wide)
                    Row(
                      children: [
                        Expanded(child: hero),
                        const SizedBox(width: 40),
                        Expanded(child: form),
                      ],
                    )
                  else ...[
                    hero,
                    const SizedBox(height: 16),
                    form,
                  ],
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      style: TextButton.styleFrom(foregroundColor: muted),
                      onPressed: () => showSelayuAbout(context),
                      child: Text(context.l10n.aboutTitle),
                    ),
                  ),
                ],
              ),
            ),
          ),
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
                    SeatBadge(i),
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
            PrimaryAction(context.l10n.gotIt, () => Navigator.pop(ctx)),
          ],
        ),
      ),
    ),
  );
}
