// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Kulturatlas & Rytmelaboratorium';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navRhythmLab => 'Rytmelab';

  @override
  String get navCompare => 'Sammenlign';

  @override
  String get navArtists => 'Artister';

  @override
  String get filterRegion => 'Region';

  @override
  String get filterAllRegions => 'Alle regioner';

  @override
  String get regionCaribbean => 'Karibia';

  @override
  String get regionColombia => 'Colombia';

  @override
  String get regionBrazil => 'Brasil';

  @override
  String get regionMexico => 'Mexico';

  @override
  String get regionRioDeLaPlata => 'Río de la Plata';

  @override
  String get regionSpain => 'Spania';

  @override
  String get filterDecade => 'Epoke frem til';

  @override
  String get allDecades => 'Alle epoker (1930–2020-tallet)';

  @override
  String get noSubgenresMatch =>
      'Ingen arkiverte undersjangre samsvarer med gjeldende region- og epokefilter.';

  @override
  String get resetFilters => 'Tilbakestill filtre';

  @override
  String get culturalContextLabel => 'Kulturell kontekst';

  @override
  String get featuredArtistsLabel => 'Sentrale artister';

  @override
  String get openInRhythmLab => 'Åpne i Rytmelab';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Taktart';

  @override
  String get rhythmicDnaLabel => 'Rytmisk DNA';

  @override
  String get beatCounterLabel => 'Slagteller';

  @override
  String get startPulse => 'Start puls';

  @override
  String get stopPulse => 'Stopp puls';

  @override
  String get coreInstrumentsLabel => 'Kjerneinstrumenter';

  @override
  String get instrumentToggleHint =>
      'Trykk på instrumenter for å isolere eller dempe lag i miksediagrammet.';

  @override
  String get coreLayer => 'Kjerne';

  @override
  String get supportingLayer => 'Lag';

  @override
  String get activeLayer => 'Aktiv';

  @override
  String get mutedLayer => 'Dempet';

  @override
  String get listenFullTrack => 'Lytt til hele sporet';

  @override
  String get preview30s => '30s forhåndsvisning';

  @override
  String get stopPreview => 'Stopp';

  @override
  String get loadingPreview => 'Henter forhåndsvisning...';

  @override
  String get previewUnavailable => 'Forhåndsvisning utilgjengelig';

  @override
  String get openInSonglink => 'Songlink (Universell)';

  @override
  String get openInAppleMusic => 'Søk i Apple Music';

  @override
  String get openInYouTube => 'Søk på YouTube';

  @override
  String get compareSubgenreA => 'Undersjanger A';

  @override
  String get compareSubgenreB => 'Undersjanger B';

  @override
  String get originLabel => 'Opprinnelse';

  @override
  String get eraLabel => 'Epoke';

  @override
  String get rhythmicFeelLabel => 'Rytmisk følelse';

  @override
  String get essentialTracksLabel => 'Viktige spor';

  @override
  String get editorialProfileLabel => 'Redaksjonell profil';

  @override
  String get selectSubgenrePrompt =>
      'Velg en undersjanger for å utforske dens kulturelle koordinater og rytmiske anatomi.';

  @override
  String get selectArtistPrompt =>
      'Velg en artist for å lese den redaksjonelle profilen og lytte til viktige spor.';

  @override
  String get languageLabel => 'Språk';

  @override
  String get toggleThemeTooltip => 'Bytt mellom Arkivpapir / Varmt kull';

  @override
  String get testBothRhythms => 'Test begge rytmene';

  @override
  String get stopRhythm => 'Stopp rytme';

  @override
  String get artistsYearsNote =>
      'Årstallene angir musikalsk debut (og eventuelt dødsår), ikke fødselsår.';
}
