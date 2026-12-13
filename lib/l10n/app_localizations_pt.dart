// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Atlas Cultural e Laboratório Rítmico';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navRhythmLab => 'Laboratório';

  @override
  String get navCompare => 'Comparar';

  @override
  String get navArtists => 'Artistas';

  @override
  String get filterRegion => 'Região';

  @override
  String get filterAllRegions => 'Todas as regiões';

  @override
  String get regionCaribbean => 'Caribe';

  @override
  String get regionColombia => 'Colômbia';

  @override
  String get regionBrazil => 'Brasil';

  @override
  String get regionMexico => 'México';

  @override
  String get regionRioDeLaPlata => 'Rio da Prata';

  @override
  String get regionSpain => 'Espanha';

  @override
  String get filterDecade => 'Época até';

  @override
  String get allDecades => 'Todas as épocas (1930–2020)';

  @override
  String get noSubgenresMatch =>
      'Nenhum subgênero arquivado corresponde aos filtros de região e década.';

  @override
  String get resetFilters => 'Redefinir filtros';

  @override
  String get culturalContextLabel => 'Contexto Cultural';

  @override
  String get featuredArtistsLabel => 'Artistas em Destaque';

  @override
  String get openInRhythmLab => 'Abrir no Laboratório';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Compasso';

  @override
  String get rhythmicDnaLabel => 'DNA Rítmico';

  @override
  String get beatCounterLabel => 'Contador de Tempos';

  @override
  String get startPulse => 'Iniciar Pulso';

  @override
  String get stopPulse => 'Parar Pulso';

  @override
  String get coreInstrumentsLabel => 'Instrumentos-Chave';

  @override
  String get instrumentToggleHint =>
      'Toque nos instrumentos para ativar ou silenciar camadas rítmicas.';

  @override
  String get coreLayer => 'Base';

  @override
  String get supportingLayer => 'Camada';

  @override
  String get activeLayer => 'Ativo';

  @override
  String get mutedLayer => 'Silenciado';

  @override
  String get listenFullTrack => 'Ouvir Faixa Completa';

  @override
  String get preview30s => 'Prévia 30s';

  @override
  String get stopPreview => 'Parar';

  @override
  String get loadingPreview => 'Buscando prévia...';

  @override
  String get previewUnavailable => 'Prévia indisponível';

  @override
  String get openInSonglink => 'Songlink (Universal)';

  @override
  String get openInAppleMusic => 'Buscar no Apple Music';

  @override
  String get openInYouTube => 'Buscar no YouTube';

  @override
  String get compareSubgenreA => 'Subgênero A';

  @override
  String get compareSubgenreB => 'Subgênero B';

  @override
  String get originLabel => 'Origem';

  @override
  String get eraLabel => 'Época';

  @override
  String get rhythmicFeelLabel => 'Sensação Rítmica';

  @override
  String get essentialTracksLabel => 'Faixas Essenciais';

  @override
  String get editorialProfileLabel => 'Perfil Editorial';

  @override
  String get selectSubgenrePrompt =>
      'Selecione um subgênero para explorar suas coordenadas culturais e anatomia rítmica.';

  @override
  String get selectArtistPrompt =>
      'Selecione um artista para ler o dossiê editorial e ouvir faixas essenciais.';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get toggleThemeTooltip => 'Alternar Papel de Arquivo / Carvão Quente';

  @override
  String get testBothRhythms => 'Testar Ambos os Ritmos';

  @override
  String get stopRhythm => 'Parar Ritmo';

  @override
  String get artistsYearsNote =>
      'Os anos indicam a estreia musical (e o ano de falecimento, quando aplicável), não o nascimento.';
}
