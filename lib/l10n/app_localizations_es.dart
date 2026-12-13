// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'LatinIndex';

  @override
  String get appSubtitle => 'Atlas Cultural y Laboratorio Rítmico';

  @override
  String get navAtlas => 'Atlas';

  @override
  String get navRhythmLab => 'Laboratorio';

  @override
  String get navCompare => 'Comparar';

  @override
  String get navArtists => 'Artistas';

  @override
  String get filterRegion => 'Región';

  @override
  String get filterAllRegions => 'Todas las regiones';

  @override
  String get regionCaribbean => 'Caribe';

  @override
  String get regionColombia => 'Colombia';

  @override
  String get regionBrazil => 'Brasil';

  @override
  String get regionMexico => 'México';

  @override
  String get regionRioDeLaPlata => 'Río de la Plata';

  @override
  String get regionSpain => 'España';

  @override
  String get filterDecade => 'Época hasta';

  @override
  String get allDecades => 'Todas las épocas (1930–2020)';

  @override
  String get noSubgenresMatch =>
      'Ningún subgénero archivado coincide con los filtros de región y década.';

  @override
  String get resetFilters => 'Restablecer filtros';

  @override
  String get culturalContextLabel => 'Contexto Cultural';

  @override
  String get featuredArtistsLabel => 'Artistas Destacados';

  @override
  String get openInRhythmLab => 'Abrir en Laboratorio';

  @override
  String get bpmLabel => 'BPM';

  @override
  String get timeSignatureLabel => 'Compás';

  @override
  String get rhythmicDnaLabel => 'ADN Rítmico';

  @override
  String get beatCounterLabel => 'Contador de Pulsos';

  @override
  String get startPulse => 'Iniciar Pulso';

  @override
  String get stopPulse => 'Detener Pulso';

  @override
  String get coreInstrumentsLabel => 'Instrumentos Clave';

  @override
  String get instrumentToggleHint =>
      'Toca los instrumentos para activar o silenciar capas en el diagrama.';

  @override
  String get coreLayer => 'Base';

  @override
  String get supportingLayer => 'Capa';

  @override
  String get activeLayer => 'Activo';

  @override
  String get mutedLayer => 'Silenciado';

  @override
  String get listenFullTrack => 'Escuchar Tema Completo';

  @override
  String get preview30s => 'Vista previa 30s';

  @override
  String get stopPreview => 'Detener';

  @override
  String get loadingPreview => 'Buscando vista previa...';

  @override
  String get previewUnavailable => 'Vista previa no disponible';

  @override
  String get openInSonglink => 'Songlink (Universal)';

  @override
  String get openInAppleMusic => 'Buscar en Apple Music';

  @override
  String get openInYouTube => 'Buscar en YouTube';

  @override
  String get compareSubgenreA => 'Subgénero A';

  @override
  String get compareSubgenreB => 'Subgénero B';

  @override
  String get originLabel => 'Origen';

  @override
  String get eraLabel => 'Época';

  @override
  String get rhythmicFeelLabel => 'Sensación Rítmica';

  @override
  String get essentialTracksLabel => 'Temas Esenciales';

  @override
  String get editorialProfileLabel => 'Perfil Editorial';

  @override
  String get selectSubgenrePrompt =>
      'Selecciona un subgénero para explorar sus coordenadas culturales y anatomía rítmica.';

  @override
  String get selectArtistPrompt =>
      'Selecciona un artista para leer su perfil editorial y escuchar temas esenciales.';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get toggleThemeTooltip => 'Cambiar Papel de Archivo / Carbón Cálido';

  @override
  String get testBothRhythms => 'Probar Ambos Ritmos';

  @override
  String get stopRhythm => 'Detener Ritmo';

  @override
  String get artistsYearsNote =>
      'Los años indican el debut musical (y el año de fallecimiento, si corresponde), no el nacimiento.';
}
