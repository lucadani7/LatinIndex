// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Atlante Culturale e Laboratorio Ritmico';

  @override
  String get navAtlas => 'Atlante';

  @override
  String get navRhythmLab => 'Lab Ritmico';

  @override
  String get navCompare => 'Confronta';

  @override
  String get navArtists => 'Artisti';

  @override
  String get filterRegion => 'Regione';

  @override
  String get filterAllRegions => 'Tutte le regioni';

  @override
  String get regionCaribbean => 'Caraibi';

  @override
  String get regionColombia => 'Colombia';

  @override
  String get regionBrazil => 'Brasile';

  @override
  String get regionMexico => 'Messico';

  @override
  String get regionRioDeLaPlata => 'Río de la Plata';

  @override
  String get regionSpain => 'Spagna';

  @override
  String get filterDecade => 'Epoca fino al';

  @override
  String get allDecades => 'Tutte le epoche (1930–2020)';

  @override
  String get noSubgenresMatch =>
      'Nessun sottogenere archiviato corrisponde ai filtri di regione ed epoca selezionati.';

  @override
  String get resetFilters => 'Reimposta filtri';

  @override
  String get culturalContextLabel => 'Contesto Culturale';

  @override
  String get featuredArtistsLabel => 'Artisti Rappresentativi';

  @override
  String get openInRhythmLab => 'Apri nel Lab Ritmico';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Indicazione di Tempo';

  @override
  String get rhythmicDnaLabel => 'DNA Ritmico';

  @override
  String get beatCounterLabel => 'Contatore Battiti';

  @override
  String get startPulse => 'Avvia Pulsazione';

  @override
  String get stopPulse => 'Ferma Pulsazione';

  @override
  String get coreInstrumentsLabel => 'Strumenti Principali';

  @override
  String get instrumentToggleHint =>
      'Tocca gli strumenti per isolare o silenziare i livelli nello schema del mix.';

  @override
  String get coreLayer => 'Base';

  @override
  String get supportingLayer => 'Livello';

  @override
  String get activeLayer => 'Attivo';

  @override
  String get mutedLayer => 'Muto';

  @override
  String get listenFullTrack => 'Ascolta brano completo';

  @override
  String get preview30s => 'Anteprima 30s';

  @override
  String get stopPreview => 'Stop';

  @override
  String get loadingPreview => 'Caricamento anteprima...';

  @override
  String get previewUnavailable => 'Anteprima non disponibile';

  @override
  String get openInSonglink => 'Songlink (Universale)';

  @override
  String get openInAppleMusic => 'Cerca su Apple Music';

  @override
  String get openInYouTube => 'Cerca su YouTube';

  @override
  String get compareSubgenreA => 'Sottogenere A';

  @override
  String get compareSubgenreB => 'Sottogenere B';

  @override
  String get originLabel => 'Origine';

  @override
  String get eraLabel => 'Epoca';

  @override
  String get rhythmicFeelLabel => 'Sensazione Ritmica';

  @override
  String get essentialTracksLabel => 'Brani Essenziali';

  @override
  String get editorialProfileLabel => 'Profilo Editoriale';

  @override
  String get selectSubgenrePrompt =>
      'Seleziona un sottogenere per esplorarne le coordinate culturali e l\'anatomia ritmica.';

  @override
  String get selectArtistPrompt =>
      'Seleziona un artista per leggere la scheda editoriale e ascoltare i brani essenziali.';

  @override
  String get languageLabel => 'Lingua';

  @override
  String get toggleThemeTooltip => 'Cambia Carta d\'Archivio / Antracite Caldo';

  @override
  String get testBothRhythms => 'Prova Entrambi i Ritmi';

  @override
  String get stopRhythm => 'Ferma Ritmo';

  @override
  String get artistsYearsNote =>
      'Gli anni indicano il debutto musicale (e l\'anno di scomparsa, ove applicabile), non la nascita.';
}
