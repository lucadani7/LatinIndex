// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Kültür Atlası ve Ritim Laboratuvarı';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navRhythmLab => 'Ritim Lab';

  @override
  String get navCompare => 'Karşılaştır';

  @override
  String get navArtists => 'Sanatçılar';

  @override
  String get filterRegion => 'Bölge';

  @override
  String get filterAllRegions => 'Tüm Bölgeler';

  @override
  String get regionCaribbean => 'Karayipler';

  @override
  String get regionColombia => 'Kolombiya';

  @override
  String get regionBrazil => 'Brezilya';

  @override
  String get regionMexico => 'Meksika';

  @override
  String get regionRioDeLaPlata => 'Río de la Plata';

  @override
  String get regionSpain => 'İspanya';

  @override
  String get filterDecade => 'Dönem sınırı';

  @override
  String get allDecades => 'Tüm Dönemler (1930\'lar–2020\'ler)';

  @override
  String get noSubgenresMatch =>
      'Mevcut bölge ve dönem filtresiyle eşleşen arşivlenmiş alt tür bulunamadı.';

  @override
  String get resetFilters => 'Filtreleri Sıfırla';

  @override
  String get culturalContextLabel => 'Kültürel Bağlam';

  @override
  String get featuredArtistsLabel => 'Öne Çıkan Sanatçılar';

  @override
  String get openInRhythmLab => 'Ritim Lab\'da Aç';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Ölçü Birimi';

  @override
  String get rhythmicDnaLabel => 'Ritmik DNA';

  @override
  String get beatCounterLabel => 'Vuruş Sayacı';

  @override
  String get startPulse => 'Nabzı Başlat';

  @override
  String get stopPulse => 'Nabzı Durdur';

  @override
  String get coreInstrumentsLabel => 'Temel Enstrümanlar';

  @override
  String get instrumentToggleHint =>
      'Miks diyagramında katmanları izole etmek veya susturmak için enstrümanlara dokunun.';

  @override
  String get coreLayer => 'Temel';

  @override
  String get supportingLayer => 'Katman';

  @override
  String get activeLayer => 'Aktif';

  @override
  String get mutedLayer => 'Sessiz';

  @override
  String get listenFullTrack => 'Tam Parçayı Dinle';

  @override
  String get preview30s => '30sn Önizleme';

  @override
  String get stopPreview => 'Durdur';

  @override
  String get loadingPreview => 'Önizleme yükleniyor...';

  @override
  String get previewUnavailable => 'Önizleme kullanılamıyor';

  @override
  String get openInSonglink => 'Songlink (Evrensel)';

  @override
  String get openInAppleMusic => 'Apple Music\'te Ara';

  @override
  String get openInYouTube => 'YouTube\'da Ara';

  @override
  String get compareSubgenreA => 'Alt Tür A';

  @override
  String get compareSubgenreB => 'Alt Tür B';

  @override
  String get originLabel => 'Köken';

  @override
  String get eraLabel => 'Dönem';

  @override
  String get rhythmicFeelLabel => 'Ritmik Doku';

  @override
  String get essentialTracksLabel => 'Temel Parçalar';

  @override
  String get editorialProfileLabel => 'Editoryal Profil';

  @override
  String get selectSubgenrePrompt =>
      'Kültürel koordinatlarını ve ritmik anatomisini incelemek için bir alt tür seçin.';

  @override
  String get selectArtistPrompt =>
      'Editoryal dosyasını okumak ve temel parçalarını dinlemek için bir sanatçı seçin.';

  @override
  String get languageLabel => 'Dil';

  @override
  String get toggleThemeTooltip => 'Arşiv Kağıdı / Sıcak Kömür Değiştir';

  @override
  String get testBothRhythms => 'İki Ritmi de Test Et';

  @override
  String get stopRhythm => 'Ritmi Durdur';

  @override
  String get artistsYearsNote =>
      'Yıllar doğum yılını değil, müziğe başlangıç yılını (ve varsa vefat yılını) gösterir.';
}
