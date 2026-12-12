import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/subgenre.dart';
import '../services/catalog_repository.dart';
import '../services/rhythm_engine_controller.dart';
import '../theme/app_theme.dart';

/// Rhythm Laboratory screen: displays BPM, time signature, rhythmic DNA formula,
/// live audio-synced visual beat counter, and Mute/Solo instrument cards.
class RhythmLabScreen extends StatefulWidget {
  const RhythmLabScreen({
    super.key,
    required this.catalog,
    required this.selectedSubgenreId,
    required this.rhythmEngine,
    required this.onSelectSubgenre,
  });

  final CatalogData catalog;
  final String selectedSubgenreId;
  final RhythmEngineController rhythmEngine;
  final ValueChanged<String> onSelectSubgenre;

  @override
  State<RhythmLabScreen> createState() => _RhythmLabScreenState();
}

class _RhythmLabScreenState extends State<RhythmLabScreen> {
  Subgenre get _subgenre {
    return widget.catalog.subgenreById(widget.selectedSubgenreId) ??
        widget.catalog.subgenres.first;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.rhythmEngine.bindSubgenre(_subgenre);
      }
    });
  }

  @override
  void didUpdateWidget(covariant RhythmLabScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedSubgenreId != widget.selectedSubgenreId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.rhythmEngine.bindSubgenre(_subgenre);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final subgenre = _subgenre;
    final engine = widget.rhythmEngine;

    return ListenableBuilder(
      listenable: engine,
      builder: (context, _) {
        final currentBpm =
            engine.bpm.clamp(subgenre.bpmMin, subgenre.bpmMax);
        final isPlaying = engine.isPlaying;
        final activeStep = engine.activeStep;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Subgenre selector strip
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: widget.catalog.subgenres.map((item) {
                    final selected = item.id == subgenre.id;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(item.name.resolve(lang)),
                        selected: selected,
                        onSelected: (_) => widget.onSelectSubgenre(item.id),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),

              // Header + Monospace telemetry
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    subgenre.name.resolve(lang),
                    style: theme.textTheme.headlineMedium,
                  ),
                  _TelemetryChip(
                    label: l10n.bpmLabel,
                    value: '$currentBpm',
                    accentColor: LatinIndexTheme.terracotta,
                  ),
                  _TelemetryChip(
                    label: l10n.timeSignatureLabel,
                    value: subgenre.timeSignature,
                    accentColor: LatinIndexTheme.warmOchre,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Rhythmic DNA Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.dividerTheme.color ?? Colors.grey,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.rhythmicDnaLabel.toUpperCase(),
                      style: LatinIndexTheme.monoData(
                        context,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subgenre.rhythmicDna.formula.resolve(lang),
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: subgenre.rhythmicDna.ingredients.map((ing) {
                        return Chip(
                          label: Text(ing.resolve(lang)),
                          visualDensity: VisualDensity.compact,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      subgenre.rhythmicFeel.resolve(lang),
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Visual Beat Counter & Transport Control
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isPlaying
                        ? LatinIndexTheme.terracotta
                        : (theme.dividerTheme.color ?? Colors.grey),
                    width: isPlaying ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.beatCounterLabel.toUpperCase(),
                                style: LatinIndexTheme.monoData(
                                  context,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                subgenre.beatPattern.label,
                                style: LatinIndexTheme.monoData(
                                  context,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () => engine.togglePlay(subgenre),
                          icon: Icon(
                            isPlaying ? Icons.stop : Icons.play_arrow,
                          ),
                          label: Text(
                            isPlaying ? l10n.stopPulse : l10n.startPulse,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(subgenre.beatPattern.steps, (idx) {
                        final beatNum = idx + 1;
                        final isPause =
                            subgenre.beatPattern.pauseBeats.contains(beatNum);
                        final isAccent =
                            subgenre.beatPattern.accents.contains(beatNum);
                        final isNow = activeStep == beatNum;

                        return AnimatedScale(
                          scale: isNow ? 1.08 : 1.0,
                          duration: const Duration(milliseconds: 90),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 90),
                            width: 44,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isNow
                                  ? LatinIndexTheme.terracotta
                                  : isPause
                                      ? theme.colorScheme.surface
                                      : (isAccent
                                          ? LatinIndexTheme.warmOchre
                                              .withValues(alpha: 0.22)
                                          : theme.colorScheme.surface),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isNow
                                    ? LatinIndexTheme.terracotta
                                    : (isPause
                                        ? (theme.dividerTheme.color ??
                                            Colors.grey)
                                        : LatinIndexTheme.warmOchre),
                                width: isNow ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              isPause ? '[$beatNum]' : '$beatNum',
                              style: LatinIndexTheme.monoData(
                                context,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isNow
                                    ? LatinIndexTheme.archivalPaper
                                    : (isPause
                                        ? theme.textTheme.bodySmall?.color
                                        : theme.colorScheme.onSurface),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          '${subgenre.bpmMin} ${l10n.bpmLabel}',
                          style: LatinIndexTheme.monoData(context, fontSize: 11),
                        ),
                        Expanded(
                          child: Slider(
                            min: subgenre.bpmMin.toDouble(),
                            max: subgenre.bpmMax.toDouble(),
                            value: currentBpm.toDouble(),
                            activeColor: LatinIndexTheme.terracotta,
                            onChanged: (v) =>
                                engine.updateBpm(subgenre, v.round()),
                          ),
                        ),
                        Text(
                          '${subgenre.bpmMax} ${l10n.bpmLabel}',
                          style: LatinIndexTheme.monoData(context, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Interactive Instrument Cards (Mute / Solo)
              Text(
                l10n.coreInstrumentsLabel,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.instrumentToggleHint,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 760 ? 2 : 1;
                  const spacing = 12.0;
                  final cardWidth = columns == 1
                      ? constraints.maxWidth
                      : (constraints.maxWidth - spacing) / 2;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: subgenre.instruments.map((inst) {
                      final isActive = engine.isInstrumentActive(inst.id);
                      final isSoloed = engine.isInstrumentSoloed(inst.id);
                      return SizedBox(
                        width: cardWidth,
                        child: _InstrumentCard(
                          instrument: inst,
                          languageCode: lang,
                          isActive: isActive,
                          isSoloed: isSoloed,
                          onToggleMute: () =>
                              engine.toggleMute(subgenre, inst.id),
                          onToggleSolo: () =>
                              engine.toggleSolo(subgenre, inst.id),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TelemetryChip extends StatelessWidget {
  const _TelemetryChip({
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accentColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: LatinIndexTheme.monoData(context, fontSize: 12),
          ),
          Text(
            value,
            style: LatinIndexTheme.monoData(
              context,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _InstrumentCard extends StatelessWidget {
  const _InstrumentCard({
    required this.instrument,
    required this.languageCode,
    required this.isActive,
    required this.isSoloed,
    required this.onToggleMute,
    required this.onToggleSolo,
  });

  final SubgenreInstrument instrument;
  final String languageCode;
  final bool isActive;
  final bool isSoloed;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleSolo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onToggleMute,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 160),
        opacity: isActive ? 1.0 : 0.52,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isActive
                ? theme.colorScheme.surfaceContainerHighest
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSoloed
                  ? LatinIndexTheme.warmOchre
                  : (isActive
                      ? LatinIndexTheme.terracotta
                      : (theme.dividerTheme.color ?? Colors.grey)),
              width: (isActive || isSoloed) ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isActive ? Icons.volume_up : Icons.volume_off,
                    size: 18,
                    color: isActive
                        ? LatinIndexTheme.terracotta
                        : theme.iconTheme.color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      instrument.name.resolve(languageCode),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  FilterChip(
                    label: Text(
                      'SOLO',
                      style: LatinIndexTheme.monoData(
                        context,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    selected: isSoloed,
                    selectedColor:
                        LatinIndexTheme.warmOchre.withValues(alpha: 0.28),
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => onToggleSolo(),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isActive
                          ? LatinIndexTheme.terracotta.withValues(alpha: 0.16)
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      isActive ? l10n.activeLayer : l10n.mutedLayer,
                      style: LatinIndexTheme.monoData(
                        context,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                instrument.role.resolve(languageCode),
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
