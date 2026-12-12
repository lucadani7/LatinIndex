import 'dart:async';

import 'package:material_ui/material_ui.dart';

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

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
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
            onLocaleChanged: (newLocale) => setState(() => _locale = newLocale),
            themeMode: _themeMode,
            onToggleTheme: _toggleTheme,
          );
        },
      ),
    );
  }
}
