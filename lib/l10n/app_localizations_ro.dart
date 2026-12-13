// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Atlas Cultural și Laborator de Ritm';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navRhythmLab => 'Laborator Ritm';

  @override
  String get navCompare => 'Compară';

  @override
  String get navArtists => 'Artiști';

  @override
  String get filterRegion => 'Regiune';

  @override
  String get filterAllRegions => 'Toate regiunile';

  @override
  String get regionCaribbean => 'Caraibe';

  @override
  String get regionColombia => 'Columbia';

  @override
  String get regionBrazil => 'Brazilia';

  @override
  String get regionMexico => 'Mexic';

  @override
  String get regionRioDeLaPlata => 'Río de la Plata';

  @override
  String get regionSpain => 'Spania';

  @override
  String get filterDecade => 'Epocă până în';

  @override
  String get allDecades => 'Toate epocile (1930–2020)';

  @override
  String get noSubgenresMatch =>
      'Niciun subgen arhivat nu corespunde filtrelor curente de regiune și deceniu.';

  @override
  String get resetFilters => 'Resetează filtrele';

  @override
  String get culturalContextLabel => 'Context Cultural';

  @override
  String get featuredArtistsLabel => 'Artiști Reprezentativi';

  @override
  String get openInRhythmLab => 'Deschide în Laborator';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Măsură';

  @override
  String get rhythmicDnaLabel => 'ADN Ritmic';

  @override
  String get beatCounterLabel => 'Contor Timpi';

  @override
  String get startPulse => 'Pornește Pulsul';

  @override
  String get stopPulse => 'Oprește Pulsul';

  @override
  String get coreInstrumentsLabel => 'Instrumente de Bază';

  @override
  String get instrumentToggleHint =>
      'Atinge instrumentele pentru a activa sau dezactiva straturile ritmice.';

  @override
  String get coreLayer => 'Esențial';

  @override
  String get supportingLayer => 'Strat';

  @override
  String get activeLayer => 'Activ';

  @override
  String get mutedLayer => 'Oprit';

  @override
  String get listenFullTrack => 'Ascultă Piesa Completă';

  @override
  String get preview30s => 'Previzualizare 30s';

  @override
  String get stopPreview => 'Oprește';

  @override
  String get loadingPreview => 'Se încarcă...';

  @override
  String get previewUnavailable => 'Previzualizare indisponibilă';

  @override
  String get openInSonglink => 'Songlink (Universal)';

  @override
  String get openInAppleMusic => 'Caută pe Apple Music';

  @override
  String get openInYouTube => 'Caută pe YouTube';

  @override
  String get compareSubgenreA => 'Subgen A';

  @override
  String get compareSubgenreB => 'Subgen B';

  @override
  String get originLabel => 'Origine';

  @override
  String get eraLabel => 'Epocă';

  @override
  String get rhythmicFeelLabel => 'Simț Ritmic';

  @override
  String get essentialTracksLabel => 'Piese Esențiale';

  @override
  String get editorialProfileLabel => 'Profil Editorial';

  @override
  String get selectSubgenrePrompt =>
      'Selectează un subgen pentru a explora coordonatele culturale și anatomia ritmică.';

  @override
  String get selectArtistPrompt =>
      'Selectează un artist pentru a citi dosarul editorial și a asculta piesele esențiale.';

  @override
  String get languageLabel => 'Limbă';

  @override
  String get toggleThemeTooltip => 'Comută Hârtie de Arhivă / Cărbune Cald';

  @override
  String get testBothRhythms => 'Testează Ambele Ritmuri';

  @override
  String get stopRhythm => 'Oprește Ritmul';

  @override
  String get artistsYearsNote =>
      'Anii indică debutul muzical (și anul decesului, unde este cazul), nu anul nașterii.';
}
