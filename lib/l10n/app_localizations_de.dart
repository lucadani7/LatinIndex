// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Kulturatlas & Rhythmuslabor';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navRhythmLab => 'Rhythmuslabor';

  @override
  String get navCompare => 'Vergleich';

  @override
  String get navArtists => 'Künstler';

  @override
  String get filterRegion => 'Region';

  @override
  String get filterAllRegions => 'Alle Regionen';

  @override
  String get regionCaribbean => 'Karibik';

  @override
  String get regionColombia => 'Kolumbien';

  @override
  String get regionBrazil => 'Brasilien';

  @override
  String get regionMexico => 'Mexiko';

  @override
  String get regionRioDeLaPlata => 'Río de la Plata';

  @override
  String get regionSpain => 'Spanien';

  @override
  String get filterDecade => 'Epoche bis';

  @override
  String get allDecades => 'Alle Epochen (1930er–2020er)';

  @override
  String get noSubgenresMatch =>
      'Keine archivierten Subgenres entsprechen dem aktuellen Regions- und Epochenfilter.';

  @override
  String get resetFilters => 'Filter zurücksetzen';

  @override
  String get culturalContextLabel => 'Kultureller Kontext';

  @override
  String get featuredArtistsLabel => 'Prägende Künstler';

  @override
  String get openInRhythmLab => 'Im Rhythmuslabor öffnen';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Taktart';

  @override
  String get rhythmicDnaLabel => 'Rhythmische DNA';

  @override
  String get beatCounterLabel => 'Taktzähler';

  @override
  String get startPulse => 'Puls starten';

  @override
  String get stopPulse => 'Puls stoppen';

  @override
  String get coreInstrumentsLabel => 'Kerninstrumente';

  @override
  String get instrumentToggleHint =>
      'Tippe auf Instrumente, um Ebenen im Mix-Diagramm zu isolieren oder stummzuschalten.';

  @override
  String get coreLayer => 'Kern';

  @override
  String get supportingLayer => 'Ebene';

  @override
  String get activeLayer => 'Aktiv';

  @override
  String get mutedLayer => 'Stumm';

  @override
  String get listenFullTrack => 'Ganzen Titel anhören';

  @override
  String get preview30s => '30s-Vorschau';

  @override
  String get stopPreview => 'Stopp';

  @override
  String get loadingPreview => 'Vorschau wird geladen...';

  @override
  String get previewUnavailable => 'Vorschau nicht verfügbar';

  @override
  String get openInSonglink => 'Songlink (Universal)';

  @override
  String get openInAppleMusic => 'Apple Music-Suche';

  @override
  String get openInYouTube => 'YouTube-Suche';

  @override
  String get compareSubgenreA => 'Subgenre A';

  @override
  String get compareSubgenreB => 'Subgenre B';

  @override
  String get originLabel => 'Herkunft';

  @override
  String get eraLabel => 'Epoche';

  @override
  String get rhythmicFeelLabel => 'Rhythmusgefühl';

  @override
  String get essentialTracksLabel => 'Essenzielle Titel';

  @override
  String get editorialProfileLabel => 'Redaktionelles Profil';

  @override
  String get selectSubgenrePrompt =>
      'Wähle ein Subgenre aus, um kulturelle Koordinaten und rhythmische Anatomie zu erkunden.';

  @override
  String get selectArtistPrompt =>
      'Wähle einen Künstler aus, um das Dossier zu lesen und essenzielle Titel anzuhören.';

  @override
  String get languageLabel => 'Sprache';

  @override
  String get toggleThemeTooltip => 'Archivpapier / Warmes Anthrazit wechseln';

  @override
  String get testBothRhythms => 'Beide Rhythmen testen';

  @override
  String get stopRhythm => 'Rhythmus stoppen';

  @override
  String get artistsYearsNote =>
      'Die Jahreszahlen geben das musikalische Debüt (und ggf. das Todesjahr) an, nicht das Geburtsjahr.';
}
