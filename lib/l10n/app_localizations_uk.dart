// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Культурний атлас і лабораторія ритму';

  @override
  String get navAtlas => 'Атлас';

  @override
  String get navRhythmLab => 'Ритм-лаб';

  @override
  String get navCompare => 'Порівняння';

  @override
  String get navArtists => 'Артисти';

  @override
  String get filterRegion => 'Регіон';

  @override
  String get filterAllRegions => 'Усі регіони';

  @override
  String get regionCaribbean => 'Кариби';

  @override
  String get regionColombia => 'Колумбія';

  @override
  String get regionBrazil => 'Бразилія';

  @override
  String get regionMexico => 'Мексика';

  @override
  String get regionRioDeLaPlata => 'Ріо-де-ла-Плата';

  @override
  String get regionSpain => 'Іспанія';

  @override
  String get filterDecade => 'Епоха до';

  @override
  String get allDecades => 'Усі епохи (1930-ті–2020-ті)';

  @override
  String get noSubgenresMatch =>
      'Архівні піджанри не відповідають поточним фільтрам регіону та епохи.';

  @override
  String get resetFilters => 'Скинути фільтри';

  @override
  String get culturalContextLabel => 'Культурний контекст';

  @override
  String get featuredArtistsLabel => 'Ключові артисти';

  @override
  String get openInRhythmLab => 'Відкрити у Ритм-лабі';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Тактовий розмір';

  @override
  String get rhythmicDnaLabel => 'Ритмічна ДНК';

  @override
  String get beatCounterLabel => 'Лічильник часток';

  @override
  String get startPulse => 'Запустити пульс';

  @override
  String get stopPulse => 'Зупинити пульс';

  @override
  String get coreInstrumentsLabel => 'Основні інструменти';

  @override
  String get instrumentToggleHint =>
      'Натискайте на інструменти, щоб ізолювати або вимкнути шари на діаграмі міксу.';

  @override
  String get coreLayer => 'Основа';

  @override
  String get supportingLayer => 'Шар';

  @override
  String get activeLayer => 'Активний';

  @override
  String get mutedLayer => 'Вимкнено';

  @override
  String get listenFullTrack => 'Слухати повний трек';

  @override
  String get preview30s => 'Прев\'ю 30с';

  @override
  String get stopPreview => 'Стоп';

  @override
  String get loadingPreview => 'Завантаження прев\'ю...';

  @override
  String get previewUnavailable => 'Прев\'ю недоступне';

  @override
  String get openInSonglink => 'Songlink (Універсальний)';

  @override
  String get openInAppleMusic => 'Пошук в Apple Music';

  @override
  String get openInYouTube => 'Пошук на YouTube';

  @override
  String get compareSubgenreA => 'Піджанр А';

  @override
  String get compareSubgenreB => 'Піджанр Б';

  @override
  String get originLabel => 'Походження';

  @override
  String get eraLabel => 'Епоха';

  @override
  String get rhythmicFeelLabel => 'Ритмічне відчуття';

  @override
  String get essentialTracksLabel => 'Знакові треки';

  @override
  String get editorialProfileLabel => 'Редакційний профіль';

  @override
  String get selectSubgenrePrompt =>
      'Оберіть піджанр, щоб дослідити його культурні координати та ритмічну анатомію.';

  @override
  String get selectArtistPrompt =>
      'Оберіть артиста, щоб прочитати досьє та послухати знакові треки.';

  @override
  String get languageLabel => 'Мова';

  @override
  String get toggleThemeTooltip => 'Перемкнути Архівний папір / Теплий графіт';

  @override
  String get testBothRhythms => 'Прослухати обидва ритми';

  @override
  String get stopRhythm => 'Зупинити ритм';

  @override
  String get artistsYearsNote =>
      'Роки вказують на початок музичної кар\'єри (та рік смерті, якщо застосовно), а не на рік народження.';
}
