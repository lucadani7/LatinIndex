// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Atlas Culturel & Laboratoire Rythmique';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navRhythmLab => 'Labo Rythme';

  @override
  String get navCompare => 'Comparer';

  @override
  String get navArtists => 'Artistes';

  @override
  String get filterRegion => 'Région';

  @override
  String get filterAllRegions => 'Toutes les régions';

  @override
  String get regionCaribbean => 'Caraïbes';

  @override
  String get regionColombia => 'Colombie';

  @override
  String get regionBrazil => 'Brésil';

  @override
  String get regionMexico => 'Mexique';

  @override
  String get regionRioDeLaPlata => 'Río de la Plata';

  @override
  String get regionSpain => 'Espagne';

  @override
  String get filterDecade => 'Époque jusqu\'à';

  @override
  String get allDecades => 'Toutes les époques (1930–2020)';

  @override
  String get noSubgenresMatch =>
      'Aucun sous-genre archivé ne correspond aux filtres de région et d\'époque.';

  @override
  String get resetFilters => 'Réinitialiser les filtres';

  @override
  String get culturalContextLabel => 'Contexte Culturel';

  @override
  String get featuredArtistsLabel => 'Artistes Phares';

  @override
  String get openInRhythmLab => 'Ouvrir dans le Labo Rythme';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Signature Rythmique';

  @override
  String get rhythmicDnaLabel => 'ADN Rythmique';

  @override
  String get beatCounterLabel => 'Compteur de Temps';

  @override
  String get startPulse => 'Démarrer le Pouls';

  @override
  String get stopPulse => 'Arrêter le Pouls';

  @override
  String get coreInstrumentsLabel => 'Instruments Clés';

  @override
  String get instrumentToggleHint =>
      'Appuyez sur les instruments pour isoler ou couper des pistes dans le diagramme.';

  @override
  String get coreLayer => 'Base';

  @override
  String get supportingLayer => 'Couche';

  @override
  String get activeLayer => 'Actif';

  @override
  String get mutedLayer => 'Muet';

  @override
  String get listenFullTrack => 'Écouter le titre complet';

  @override
  String get preview30s => 'Extrait 30s';

  @override
  String get stopPreview => 'Arrêter';

  @override
  String get loadingPreview => 'Chargement de l\'extrait...';

  @override
  String get previewUnavailable => 'Extrait indisponible';

  @override
  String get openInSonglink => 'Songlink (Universel)';

  @override
  String get openInAppleMusic => 'Recherche Apple Music';

  @override
  String get openInYouTube => 'Recherche YouTube';

  @override
  String get compareSubgenreA => 'Sous-genre A';

  @override
  String get compareSubgenreB => 'Sous-genre B';

  @override
  String get originLabel => 'Origine';

  @override
  String get eraLabel => 'Époque';

  @override
  String get rhythmicFeelLabel => 'Sensation Rythmique';

  @override
  String get essentialTracksLabel => 'Titres Essentiels';

  @override
  String get editorialProfileLabel => 'Profil Éditorial';

  @override
  String get selectSubgenrePrompt =>
      'Sélectionnez un sous-genre pour explorer ses coordonnées culturelles et son anatomie rythmique.';

  @override
  String get selectArtistPrompt =>
      'Sélectionnez un artiste pour lire son dossier éditorial et écouter ses titres essentiels.';

  @override
  String get languageLabel => 'Langue';

  @override
  String get toggleThemeTooltip => 'Basculer Papier d\'Archive / Charbon Chaud';

  @override
  String get testBothRhythms => 'Tester les Deux Rythmes';

  @override
  String get stopRhythm => 'Arrêter le Rythme';

  @override
  String get artistsYearsNote =>
      'Les années indiquent les débuts musicaux (et l\'année de décès, le cas échéant), pas la naissance.';
}
