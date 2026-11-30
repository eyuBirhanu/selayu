import 'package:flutter/material.dart';

import 'game.dart';
import 'l10n/app_localizations.dart';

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
  const LanguageSwitch({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final english = Localizations.localeOf(context).languageCode == 'en';
    final scope = context.dependOnInheritedWidgetOfExactType<LanguageScope>()!;
    void toggle() => scope.change(Locale(english ? 'am' : 'en'));
    const icon = Icon(Icons.translate_rounded, size: 19);
    return compact
        ? IconButton(
            tooltip: context.l10n.changeLanguage,
            icon: icon,
            onPressed: toggle,
          )
        : TextButton.icon(
            onPressed: toggle,
            icon: icon,
            label: Text(english ? 'አማርኛ' : 'English'),
          );
  }
}
