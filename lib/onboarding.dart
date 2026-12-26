import 'package:flutter/material.dart';

import 'language.dart';
import 'table_style.dart';

class StartupScreen extends StatelessWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Mascot(size: 170),
            const SizedBox(height: 18),
            Text(context.l10n.appName, style: heading(25)),
            const SizedBox(height: 20),
            SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                semanticsLabel: context.l10n.loadingApp,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class Onboarding extends StatefulWidget {
  const Onboarding({super.key, required this.onFinish});
  final VoidCallback onFinish;

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = [
      (l10n.guideWelcome, l10n.guideWelcomeBody),
      (l10n.ruleCards, l10n.ruleCardsBody),
      (l10n.guideVote, l10n.guideVoteBody),
    ];
    final (title, description) = steps[_step];
    final last = _step == steps.length - 1;
    final height = MediaQuery.sizeOf(context).height;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (_step > 0)
                        IconButton(
                          tooltip: l10n.guideBack,
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: () => setState(() => _step--),
                        ),
                      Expanded(
                        child: AnimatedProgress((_step + 1) / steps.length),
                      ),
                      const SizedBox(width: 14),
                      const LanguageSwitch(),
                    ],
                  ),
                  Expanded(
                    child: CenteredScroll(
                      key: ValueKey(_step),
                      child: Column(
                        children: [
                          Mascot(
                            size: (height * .27).clamp(110.0, 230.0),
                            tilt: const [0.0, -.1, .1][_step],
                          ),
                          const SizedBox(height: 14),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              l10n.guideProgress(_step + 1, steps.length),
                              style: heading(14, color: muted),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: heading(29),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 17,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  PrimaryAction(
                    last ? l10n.finishGuide : l10n.nextGuideStep,
                    last ? widget.onFinish : () => setState(() => _step++),
                    warm: last,
                  ),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: muted),
                    onPressed: widget.onFinish,
                    child: Text(l10n.skipGuide),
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
