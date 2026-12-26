import 'package:flutter/material.dart';

import 'game.dart';
import 'l10n/app_localizations.dart';
import 'table_style.dart';

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension PackLabel on WordPack {
  String displayName(BuildContext context) => switch (this) {
    WordPack.mixed => context.l10n.allTopics,
    WordPack.food => context.l10n.packFood,
    WordPack.places => context.l10n.packPlaces,
    WordPack.objects => context.l10n.packObjects,
    WordPack.animals => context.l10n.packAnimals,
    WordPack.nature => context.l10n.packNature,
    WordPack.jobs => context.l10n.packJobs,
    WordPack.play => context.l10n.packPlay,
    WordPack.transport => context.l10n.packTransport,
    WordPack.culture => context.l10n.packCulture,
    WordPack.bible => context.l10n.packBible,
  };
}

class LanguageScope extends InheritedWidget {
  const LanguageScope({super.key, required this.change, required super.child});
  final ValueChanged<Locale> change;

  @override
  bool updateShouldNotify(LanguageScope oldWidget) =>
      change != oldWidget.change;
}

class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final english = Localizations.localeOf(context).languageCode == 'en';
    final scope = context.dependOnInheritedWidgetOfExactType<LanguageScope>()!;
    Widget option(String label, bool selected) => AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 36,
      constraints: const BoxConstraints(minWidth: 42),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: selected ? gold : gold.withValues(alpha: 0),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        label,
        textScaler: TextScaler.noScaling,
        style: heading(14, color: selected ? ink : muted),
      ),
    );
    return Tooltip(
      message: context.l10n.changeLanguage,
      child: Semantics(
        button: true,
        child: Material(
          color: paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: rule, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => scope.change(Locale(english ? 'am' : 'en')),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [option('አማ', !english), option('EN', english)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
