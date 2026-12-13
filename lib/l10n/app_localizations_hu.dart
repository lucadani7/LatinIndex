// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Kulturális Atlasz és Ritmuslabor';

  @override
  String get navAtlas => 'Atlasz';

  @override
  String get navRhythmLab => 'Ritmuslabor';

  @override
  String get navCompare => 'Összehasonlítás';

  @override
  String get navArtists => 'Előadók';

  @override
  String get filterRegion => 'Régió';

  @override
  String get filterAllRegions => 'Minden régió';

  @override
  String get regionCaribbean => 'Karib-térség';

  @override
  String get regionColombia => 'Kolumbia';

  @override
  String get regionBrazil => 'Brazília';

  @override
  String get regionMexico => 'Mexikó';

  @override
  String get regionRioDeLaPlata => 'Río de la Plata';

  @override
  String get regionSpain => 'Spanyolország';

  @override
  String get filterDecade => 'Korszak eddig';

  @override
  String get allDecades => 'Minden korszak (1930-as–2020-as évek)';

  @override
  String get noSubgenresMatch =>
      'Egyetlen archivált alműfaj sem felel meg a jelenlegi régió- és korszak-szűrőnek.';

  @override
  String get resetFilters => 'Szűrők alaphelyzetbe';

  @override
  String get culturalContextLabel => 'Kulturális kontextus';

  @override
  String get featuredArtistsLabel => 'Kiemelt előadók';

  @override
  String get openInRhythmLab => 'Megnyitás a Ritmuslaborban';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Ütemmutató';

  @override
  String get rhythmicDnaLabel => 'Ritmikai DNS';

  @override
  String get beatCounterLabel => 'Ütésszámláló';

  @override
  String get startPulse => 'Lüktetés indítása';

  @override
  String get stopPulse => 'Lüktetés leállítása';

  @override
  String get coreInstrumentsLabel => 'Alaphangszerek';

  @override
  String get instrumentToggleHint =>
      'Érintsd meg a hangszereket a sávok elkülönítéséhez vagy némításához a keverési ábrán.';

  @override
  String get coreLayer => 'Alap';

  @override
  String get supportingLayer => 'Sáv';

  @override
  String get activeLayer => 'Aktív';

  @override
  String get mutedLayer => 'Némítva';

  @override
  String get listenFullTrack => 'Teljes szám meghallgatása';

  @override
  String get preview30s => '30 mp-es előnézet';

  @override
  String get stopPreview => 'Leállítás';

  @override
  String get loadingPreview => 'Előnézet betöltése...';

  @override
  String get previewUnavailable => 'Előnézet nem érhető el';

  @override
  String get openInSonglink => 'Songlink (Univerzális)';

  @override
  String get openInAppleMusic => 'Keresés az Apple Musicon';

  @override
  String get openInYouTube => 'Keresés a YouTube-on';

  @override
  String get compareSubgenreA => 'A alműfaj';

  @override
  String get compareSubgenreB => 'B alműfaj';

  @override
  String get originLabel => 'Eredet';

  @override
  String get eraLabel => 'Korszak';

  @override
  String get rhythmicFeelLabel => 'Ritmikai lüktetés';

  @override
  String get essentialTracksLabel => 'Meghatározó dalok';

  @override
  String get editorialProfileLabel => 'Szerkesztőségi profil';

  @override
  String get selectSubgenrePrompt =>
      'Válassz egy alműfajt a kulturális koordináták és a ritmikai anatómia megtekintéséhez.';

  @override
  String get selectArtistPrompt =>
      'Válassz egy előadót a szerkesztőségi adatlap elolvasásához és a meghatározó dalok meghallgatásához.';

  @override
  String get languageLabel => 'Nyelv';

  @override
  String get toggleThemeTooltip => 'Archív papír / Meleg antracit váltása';

  @override
  String get testBothRhythms => 'Mindkét ritmus tesztelése';

  @override
  String get stopRhythm => 'Ritmus leállítása';

  @override
  String get artistsYearsNote =>
      'Az évszámok a zenei pályakezdést (és adott esetben a halálozás évét) jelölik, nem a születési évet.';
}
