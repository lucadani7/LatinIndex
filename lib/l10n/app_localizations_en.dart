// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Cultural Atlas & Rhythm Laboratory';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navRhythmLab => 'Rhythm Lab';

  @override
  String get navCompare => 'Compare';

  @override
  String get navArtists => 'Artists';

  @override
  String get filterRegion => 'Region';

  @override
  String get filterAllRegions => 'All Regions';

  @override
  String get regionCaribbean => 'Caribbean';

  @override
  String get regionColombia => 'Colombia';

  @override
  String get regionBrazil => 'Brazil';

  @override
  String get regionMexico => 'Mexico';

  @override
  String get regionRioDeLaPlata => 'Río de la Plata';

  @override
  String get regionSpain => 'Spain';

  @override
  String get filterDecade => 'Era up to';

  @override
  String get allDecades => 'All Eras (1930s–2020s)';

  @override
  String get noSubgenresMatch =>
      'No archived subgenres match the current region and decade filter.';

  @override
  String get resetFilters => 'Reset Filters';

  @override
  String get culturalContextLabel => 'Cultural Context';

  @override
  String get featuredArtistsLabel => 'Featured Artists';

  @override
  String get openInRhythmLab => 'Open in Rhythm Lab';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Time Signature';

  @override
  String get rhythmicDnaLabel => 'Rhythmic DNA';

  @override
  String get beatCounterLabel => 'Beat Counter';

  @override
  String get startPulse => 'Start Pulse';

  @override
  String get stopPulse => 'Stop Pulse';

  @override
  String get coreInstrumentsLabel => 'Core Instruments';

  @override
  String get instrumentToggleHint =>
      'Tap instruments to isolate or mute layers in the mix diagram.';

  @override
  String get coreLayer => 'Core';

  @override
  String get supportingLayer => 'Layer';

  @override
  String get activeLayer => 'Active';

  @override
  String get mutedLayer => 'Muted';

  @override
  String get listenFullTrack => 'Listen Full Track';

  @override
  String get preview30s => '30s Preview';

  @override
  String get stopPreview => 'Stop';

  @override
  String get loadingPreview => 'Fetching preview...';

  @override
  String get previewUnavailable => 'Preview unavailable';

  @override
  String get openInSonglink => 'Songlink (Universal)';

  @override
  String get openInAppleMusic => 'Apple Music Search';

  @override
  String get openInYouTube => 'YouTube Search';

  @override
  String get compareSubgenreA => 'Subgenre A';

  @override
  String get compareSubgenreB => 'Subgenre B';

  @override
  String get originLabel => 'Origin';

  @override
  String get eraLabel => 'Era';

  @override
  String get rhythmicFeelLabel => 'Rhythmic Feel';

  @override
  String get essentialTracksLabel => 'Essential Tracks';

  @override
  String get editorialProfileLabel => 'Editorial Profile';

  @override
  String get selectSubgenrePrompt =>
      'Select a subgenre to inspect its cultural coordinates and rhythmic anatomy.';

  @override
  String get selectArtistPrompt =>
      'Select an artist to read their editorial dossier and listen to essential tracks.';

  @override
  String get languageLabel => 'Language';

  @override
  String get toggleThemeTooltip => 'Switch Archival Paper / Warm Charcoal';

  @override
  String get testBothRhythms => 'Test Both Rhythms';

  @override
  String get stopRhythm => 'Stop Rhythm';

  @override
  String get artistsYearsNote =>
      'Years indicate career debut (and year of passing, where applicable), not birth year.';
}
