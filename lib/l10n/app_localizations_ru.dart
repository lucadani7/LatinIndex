// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Культурный атлас и лаборатория ритма';

  @override
  String get navAtlas => 'Атлас';

  @override
  String get navRhythmLab => 'Ритм-лаб';

  @override
  String get navCompare => 'Сравнение';

  @override
  String get navArtists => 'Артисты';

  @override
  String get filterRegion => 'Регион';

  @override
  String get filterAllRegions => 'Все регионы';

  @override
  String get regionCaribbean => 'Карибы';

  @override
  String get regionColombia => 'Колумбия';

  @override
  String get regionBrazil => 'Бразилия';

  @override
  String get regionMexico => 'Мексика';

  @override
  String get regionRioDeLaPlata => 'Рио-де-ла-Плата';

  @override
  String get regionSpain => 'Испания';

  @override
  String get filterDecade => 'Эпоха до';

  @override
  String get allDecades => 'Все эпохи (1930-е–2020-е)';

  @override
  String get noSubgenresMatch =>
      'Архивные поджанры не соответствуют выбранному региону и эпохе.';

  @override
  String get resetFilters => 'Сбросить фильтры';

  @override
  String get culturalContextLabel => 'Культурный контекст';

  @override
  String get featuredArtistsLabel => 'Ключевые артисты';

  @override
  String get openInRhythmLab => 'Открыть в Ритм-лабе';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Размер такта';

  @override
  String get rhythmicDnaLabel => 'Ритмическая ДНК';

  @override
  String get beatCounterLabel => 'Счётчик долей';

  @override
  String get startPulse => 'Запустить пульс';

  @override
  String get stopPulse => 'Остановить пульс';

  @override
  String get coreInstrumentsLabel => 'Основные инструменты';

  @override
  String get instrumentToggleHint =>
      'Нажимайте на инструменты, чтобы изолировать или отключать дорожки в схеме микса.';

  @override
  String get coreLayer => 'Основа';

  @override
  String get supportingLayer => 'Слой';

  @override
  String get activeLayer => 'Активен';

  @override
  String get mutedLayer => 'Без звука';

  @override
  String get listenFullTrack => 'Слушать полный трек';

  @override
  String get preview30s => 'Превью 30с';

  @override
  String get stopPreview => 'Стоп';

  @override
  String get loadingPreview => 'Загрузка превью...';

  @override
  String get previewUnavailable => 'Превью недоступно';

  @override
  String get openInSonglink => 'Songlink (Универсальный)';

  @override
  String get openInAppleMusic => 'Поиск в Apple Music';

  @override
  String get openInYouTube => 'Поиск на YouTube';

  @override
  String get compareSubgenreA => 'Поджанр А';

  @override
  String get compareSubgenreB => 'Поджанр Б';

  @override
  String get originLabel => 'Происхождение';

  @override
  String get eraLabel => 'Эпоха';

  @override
  String get rhythmicFeelLabel => 'Ритмический рисунок';

  @override
  String get essentialTracksLabel => 'Знаковые треки';

  @override
  String get editorialProfileLabel => 'Редакционный профиль';

  @override
  String get selectSubgenrePrompt =>
      'Выберите поджанр, чтобы изучить его культурные координаты и ритмическую анатомию.';

  @override
  String get selectArtistPrompt =>
      'Выберите артиста, чтобы прочитать досье и послушать знаковые треки.';

  @override
  String get languageLabel => 'Язык';

  @override
  String get toggleThemeTooltip =>
      'Переключить Архивная бумага / Тёплый графит';

  @override
  String get testBothRhythms => 'Прослушать оба ритма';

  @override
  String get stopRhythm => 'Остановить ритм';

  @override
  String get artistsYearsNote =>
      'Годы указывают на начало музыкальной карьеры (и год смерти, если применимо), а не на год рождения.';
}
