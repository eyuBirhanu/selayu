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
            const JebenaMark(size: 84),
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
      (Icons.groups_outlined, l10n.guideWelcome, l10n.guideWelcomeBody),
      (Icons.style_outlined, l10n.ruleCards, l10n.ruleCardsBody),
      (Icons.how_to_vote_outlined, l10n.guideVote, l10n.guideVoteBody),
    ];
    final (icon, title, description) = steps[_step];
    final last = _step == steps.length - 1;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_step > 0)
                        IconButton(
                          tooltip: l10n.guideBack,
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: () => setState(() => _step--),
                        )
                      else
                        const JebenaMark(),
                      Expanded(
                        child: OverflowBar(
                          alignment: MainAxisAlignment.end,
                          overflowAlignment: OverflowBarAlignment.end,
                          children: [
                            const LanguageSwitch(),
                            TextButton(
                              onPressed: widget.onFinish,
                              child: Text(l10n.skipGuide),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.guideProgress(_step + 1, steps.length),
                      style: const TextStyle(
                        color: muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedProgress((_step + 1) / steps.length),
                  const SizedBox(height: 22),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0.06, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Column(
                      key: ValueKey(_step),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: forest,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Icon(icon, color: cream, size: 36),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Semantics(
                          header: true,
                          child: Text(title, style: heading(32)),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          description,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 17,
                            height: 1.65,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: paper,
          border: Border(top: BorderSide(color: rule)),
        ),
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                child: PrimaryAction(
                  last ? l10n.finishGuide : l10n.nextGuideStep,
                  last ? Icons.play_arrow_rounded : Icons.arrow_forward_rounded,
                  last ? widget.onFinish : () => setState(() => _step++),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
