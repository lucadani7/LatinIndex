import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'services/audio_preview_controller.dart';
import 'services/catalog_repository.dart';
import 'services/rhythm_engine_controller.dart';
import 'theme/app_theme.dart';
import 'widgets/latin_index_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LatinIndexApp());
}

class LatinIndexApp extends StatefulWidget {
  const LatinIndexApp({
    super.key,
    this.repository,
    this.audioController,
    this.rhythmEngine,
  });

  final CatalogRepository? repository;
  final AudioPreviewController? audioController;
  final RhythmEngineController? rhythmEngine;

  @override
  State<LatinIndexApp> createState() => _LatinIndexAppState();
}

class _LatinIndexAppState extends State<LatinIndexApp> {
  static const _prefsLocaleKey = 'latinindex_locale';
  static const _prefsThemeKey = 'latinindex_theme_mode';

  late final CatalogRepository _repository;
  late final AudioPreviewController _audioController;
  late final RhythmEngineController _rhythmEngine;
  late final bool _ownsAudioController;
  late final bool _ownsRhythmEngine;
  late final Future<CatalogData> _catalogFuture;

  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? CatalogRepository();
    _ownsAudioController = widget.audioController == null;
    _ownsRhythmEngine = widget.rhythmEngine == null;
    _audioController = widget.audioController ?? AudioPreviewController();
    _rhythmEngine = widget.rhythmEngine ?? RhythmEngineController();

    // Mutual exclusion: never overlap Rhythm Lab beats with 30s track previews.
    _audioController.onBeforeStartPlayback = () {
      unawaited(_rhythmEngine.stop());
    };
    _rhythmEngine.onBeforeStartPlayback = () {
      unawaited(_audioController.pauseIfPlaying());
    };

    _catalogFuture = _repository.loadCatalog();
    unawaited(_restorePreferences());
  }

  Future<void> _restorePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedCode = prefs.getString(_prefsLocaleKey);
      final savedTheme = prefs.getString(_prefsThemeKey);

      Locale? nextLocale;
      if (savedCode != null &&
          AppLocalizations.supportedLocales
              .any((l) => l.languageCode == savedCode)) {
        nextLocale = Locale(savedCode);
      }

      ThemeMode? nextTheme;
      if (savedTheme == 'dark') {
        nextTheme = ThemeMode.dark;
      } else if (savedTheme == 'light') {
        nextTheme = ThemeMode.light;
      }

      if (!mounted) return;
      if (nextLocale != null || nextTheme != null) {
        setState(() {
          if (nextLocale != null) _locale = nextLocale;
          if (nextTheme != null) _themeMode = nextTheme;
        });
      }
    } catch (_) {
      // Fallback sigur la valorile implicite dacă stocarea nu este disponibilă.
    }
  }

  Future<void> _persistLocale(Locale locale) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsLocaleKey, locale.languageCode);
    } catch (_) {}
  }

  Future<void> _persistTheme(ThemeMode mode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsThemeKey,
        mode == ThemeMode.dark ? 'dark' : 'light',
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    if (_ownsAudioController) {
      _audioController.dispose();
    }
    if (_ownsRhythmEngine) {
      _rhythmEngine.dispose();
    }
    super.dispose();
  }

  void _handleLocaleChanged(Locale newLocale) {
    setState(() => _locale = newLocale);
    unawaited(_persistLocale(newLocale));
  }

  void _toggleTheme() {
    final next =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    setState(() => _themeMode = next);
    unawaited(_persistTheme(next));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LatinIndex',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: LatinIndexTheme.light(),
      darkTheme: LatinIndexTheme.dark(),
      themeMode: _themeMode,
      home: FutureBuilder<CatalogData>(
        future: _catalogFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Failed to load LatinIndex catalog: ${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }
          return LatinIndexShell(
            catalog: snapshot.data!,
            audioController: _audioController,
            rhythmEngine: _rhythmEngine,
            currentLocale: _locale,
            onLocaleChanged: _handleLocaleChanged,
            themeMode: _themeMode,
            onToggleTheme: _toggleTheme,
          );
        },
      ),
    );
  }
}
