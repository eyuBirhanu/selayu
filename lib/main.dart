import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lobby.dart';
import 'language.dart';
import 'l10n/app_localizations.dart';
import 'onboarding.dart';
import 'table_style.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  const languageKey = 'interface_language';
  const onboardingKey = 'onboarding_seen';
  runApp(
    SelayuApp(
      loadStartup: () async {
        final language = await preferences.getString(languageKey);
        final seen = await preferences.getBool(onboardingKey);
        return (
          locale: Locale(language == 'en' ? 'en' : 'am'),
          showGuide: seen != true,
        );
      },
      saveLocale: (value) =>
          preferences.setString(languageKey, value.languageCode),
      saveGuideSeen: () => preferences.setBool(onboardingKey, true),
    ),
  );
}

class SelayuApp extends StatefulWidget {
  const SelayuApp({
    super.key,
    this.initialLocale = const Locale('am'),
    this.saveLocale,
    this.loadStartup,
    this.saveGuideSeen,
  });
  final Locale initialLocale;
  final Future<void> Function(Locale)? saveLocale;
  final Future<({Locale locale, bool showGuide})> Function()? loadStartup;
  final Future<void> Function()? saveGuideSeen;
  @override
  State<SelayuApp> createState() => _SelayuAppState();
}

class _SelayuAppState extends State<SelayuApp> {
  late Locale _locale = widget.initialLocale;
  late bool _loading = widget.loadStartup != null;
  bool _showGuide = false;
  Future<void> _saving = Future.value();

  @override
  void initState() {
    super.initState();
    final load = widget.loadStartup;
    if (load != null) _load(load);
  }

  Future<void> _load(
    Future<({Locale locale, bool showGuide})> Function() load,
  ) async {
    var startup = (locale: widget.initialLocale, showGuide: true);
    try {
      startup = await load().timeout(const Duration(seconds: 3));
    } catch (error) {
      debugPrint('Could not load startup settings: $error');
    }
    if (!mounted) return;
    setState(() {
      _locale = startup.locale;
      _showGuide = startup.showGuide;
      _loading = false;
    });
  }

  void _finishGuide() {
    setState(() => _showGuide = false);
    final save = widget.saveGuideSeen;
    if (save != null) _save(save);
  }

  void _change(Locale locale) {
    setState(() => _locale = locale);
    final save = widget.saveLocale;
    if (save != null) _save(() => save(locale));
  }

  void _save(Future<void> Function() save) {
    _saving = _saving.then((_) => save()).catchError((Object error) {
      debugPrint('Could not save preference: $error');
    });
  }

  @override
  Widget build(BuildContext context) => LanguageScope(
    change: _change,
    child: MaterialApp(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: darkStatusBar,
        child: child!,
      ),
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Noto Sans Ethiopic',
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(seedColor: forest).copyWith(
          primary: forest,
          onPrimary: Colors.white,
          surface: paper,
          onSurface: ink,
          surfaceTint: Colors.transparent,
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: paper,
          titleTextStyle: heading(
            22,
          ).copyWith(fontFamily: 'Noto Sans Ethiopic'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            textStyle: const TextStyle(
              fontFamily: 'Noto Sans Ethiopic',
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        dividerColor: rule,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          },
        ),
      ),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: _loading
            ? const StartupScreen()
            : _showGuide
            ? Onboarding(onFinish: _finishGuide)
            : const Lobby(),
      ),
    ),
  );
}
