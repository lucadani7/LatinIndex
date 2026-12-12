import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/subgenre.dart';
import '../services/catalog_repository.dart';
import '../services/rhythm_engine_controller.dart';
import '../theme/app_theme.dart';

/// Subgenre Comparator screen: side-by-side comparison (Subgenre A vs B)
/// contrasting Origin & Era, BPM Range, Time Signature, Core Instruments,
/// Rhythmic DNA formula, and a "Test Both Rhythms" quick-switch bar.
class CompareScreen extends StatefulWidget {
  const CompareScreen({
    super.key,
    required this.catalog,
    required this.rhythmEngine,
    required this.onOpenInRhythmLab,
  });

  final CatalogData catalog;
  final RhythmEngineController rhythmEngine;
  final ValueChanged<String> onOpenInRhythmLab;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  late String _subgenreAId;
  late String _subgenreBId;
  String? _testingSubgenreId;

  @override
  void initState() {
    super.initState();
    final items = widget.catalog.subgenres;
    _subgenreAId = items.isNotEmpty ? items.first.id : '';
    _subgenreBId = items.length > 1 ? items[1].id : _subgenreAId;
  }

  Future<void> _testRhythm(Subgenre subgenre) async {
    final engine = widget.rhythmEngine;
    if (engine.isPlaying && _testingSubgenreId == subgenre.id) {
      await engine.stop();
      if (mounted) setState(() => _testingSubgenreId = null);
      return;
    }
    setState(() => _testingSubgenreId = subgenre.id);
    engine.bindSubgenre(subgenre);
    await engine.start(subgenre);
  }

  Future<void> _stopTesting() async {
    await widget.rhythmEngine.stop();
    if (mounted) setState(() => _testingSubgenreId = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final subA = widget.catalog.subgenreById(_subgenreAId);
    final subB = widget.catalog.subgenreById(_subgenreBId);

    if (subA == null || subB == null) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: _SubgenreSelector(
                  label: l10n.compareSubgenreA,
                  selectedId: _subgenreAId,
                  subgenres: widget.catalog.subgenres,
                  languageCode: lang,
                  accentColor: LatinIndexTheme.terracotta,
                  onChanged: (id) => setState(() => _subgenreAId = id),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SubgenreSelector(
                  label: l10n.compareSubgenreB,
                  selectedId: _subgenreBId,
                  subgenres: widget.catalog.subgenres,
                  languageCode: lang,
                  accentColor: LatinIndexTheme.warmOchre,
                  onChanged: (id) => setState(() => _subgenreBId = id),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // "Test Both Rhythms" quick-switch bar
          ListenableBuilder(
            listenable: widget.rhythmEngine,
            builder: (context, _) {
              final enginePlaying = widget.rhythmEngine.isPlaying;
              final playingA = enginePlaying && _testingSubgenreId == subA.id;
              final playingB = enginePlaying && _testingSubgenreId == subB.id;
              final theme = Theme.of(context);

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: enginePlaying
                        ? LatinIndexTheme.terracotta
                        : (theme.dividerTheme.color ?? Colors.grey),
                  ),
                ),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.graphic_eq,
                          size: 18,
                          color: LatinIndexTheme.terracotta,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.testBothRhythms,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _testRhythm(subA),
                      icon: Icon(playingA ? Icons.stop : Icons.play_arrow),
                      label: Text('A: ${subA.name.resolve(lang)}'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => _testRhythm(subB),
                      icon: Icon(playingB ? Icons.stop : Icons.play_arrow),
                      label: Text('B: ${subB.name.resolve(lang)}'),
                    ),
                    if (enginePlaying)
                      OutlinedButton.icon(
                        onPressed: _stopTesting,
                        icon: const Icon(Icons.stop_circle_outlined, size: 18),
                        label: Text(l10n.stopRhythm),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 18),

          // Origin & Era
          _ComparisonRowCard(
            title: '${l10n.originLabel} & ${l10n.eraLabel}',
            left: _OriginComparisonCell(subgenre: subA, languageCode: lang),
            right: _OriginComparisonCell(subgenre: subB, languageCode: lang),
          ),
          const SizedBox(height: 14),

          // BPM Range
          _ComparisonRowCard(
            title: l10n.bpmLabel,
            left: _BpmComparisonCell(
              subgenre: subA,
              accentColor: LatinIndexTheme.terracotta,
            ),
            right: _BpmComparisonCell(
              subgenre: subB,
              accentColor: LatinIndexTheme.warmOchre,
            ),
          ),
          const SizedBox(height: 14),

          // Time Signature & Beat Pattern
          _ComparisonRowCard(
            title: l10n.timeSignatureLabel,
            left: _TimeSignatureCell(
              subgenre: subA,
              accentColor: LatinIndexTheme.terracotta,
            ),
            right: _TimeSignatureCell(
              subgenre: subB,
              accentColor: LatinIndexTheme.warmOchre,
            ),
          ),
          const SizedBox(height: 14),

          // Core Instruments
          _ComparisonRowCard(
            title: l10n.coreInstrumentsLabel,
            left: _InstrumentsComparisonCell(
              subgenre: subA,
              languageCode: lang,
            ),
            right: _InstrumentsComparisonCell(
              subgenre: subB,
              languageCode: lang,
            ),
          ),
          const SizedBox(height: 14),

          // Rhythmic DNA Formula & Feel
          _ComparisonRowCard(
            title: l10n.rhythmicDnaLabel,
            left: _RhythmicDnaCell(
              subgenre: subA,
              languageCode: lang,
              onOpenLab: () => widget.onOpenInRhythmLab(subA.id),
            ),
            right: _RhythmicDnaCell(
              subgenre: subB,
              languageCode: lang,
              onOpenLab: () => widget.onOpenInRhythmLab(subB.id),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubgenreSelector extends StatelessWidget {
  const _SubgenreSelector({
    required this.label,
    required this.selectedId,
    required this.subgenres,
    required this.languageCode,
    required this.accentColor,
    required this.onChanged,
  });

  final String label;
  final String selectedId;
  final List<Subgenre> subgenres;
  final String languageCode;
  final Color accentColor;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: LatinIndexTheme.monoData(
              context,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              isExpanded: true,
              value: selectedId,
              items: subgenres.map((s) {
                return DropdownMenuItem<String>(
                  value: s.id,
                  child: Text(
                    s.name.resolve(languageCode),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) onChanged(val);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonRowCard extends StatelessWidget {
  const _ComparisonRowCard({
    required this.title,
    required this.left,
    required this.right,
  });

  final String title;
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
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
            title.toUpperCase(),
            style: LatinIndexTheme.monoData(
              context,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: left),
                VerticalDivider(
                  width: 24,
                  thickness: 1,
                  color: theme.dividerTheme.color,
                ),
                Expanded(child: right),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BpmComparisonCell extends StatelessWidget {
  const _BpmComparisonCell({
    required this.subgenre,
    required this.accentColor,
  });

  final Subgenre subgenre;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final normalized = ((subgenre.bpmDefault - 70) / 150).clamp(0.1, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${subgenre.bpmDefault} BPM',
          style: LatinIndexTheme.monoData(
            context,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: accentColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${subgenre.bpmMin}–${subgenre.bpmMax} BPM',
          style: LatinIndexTheme.monoData(context, fontSize: 11),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: normalized,
            minHeight: 7,
            color: accentColor,
            backgroundColor: accentColor.withValues(alpha: 0.16),
          ),
        ),
      ],
    );
  }
}

class _TimeSignatureCell extends StatelessWidget {
  const _TimeSignatureCell({
    required this.subgenre,
    required this.accentColor,
  });

  final Subgenre subgenre;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subgenre.timeSignature,
          style: LatinIndexTheme.monoData(
            context,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: accentColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subgenre.beatPattern.label,
          style: LatinIndexTheme.monoData(context, fontSize: 11),
        ),
      ],
    );
  }
}

class _OriginComparisonCell extends StatelessWidget {
  const _OriginComparisonCell({
    required this.subgenre,
    required this.languageCode,
  });

  final Subgenre subgenre;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subgenre.originCountry.resolve(languageCode),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          subgenre.originCity,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 6),
        Text(
          '${subgenre.eraSpan}\n${subgenre.coordinates.formatMonospace()}',
          style: LatinIndexTheme.monoData(context, fontSize: 11),
        ),
      ],
    );
  }
}

class _InstrumentsComparisonCell extends StatelessWidget {
  const _InstrumentsComparisonCell({
    required this.subgenre,
    required this.languageCode,
  });

  final Subgenre subgenre;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: subgenre.instruments.map((inst) {
        return Chip(
          label: Text(
            inst.name.resolve(languageCode),
            style: const TextStyle(fontSize: 12),
          ),
          visualDensity: VisualDensity.compact,
        );
      }).toList(),
    );
  }
}

class _RhythmicDnaCell extends StatelessWidget {
  const _RhythmicDnaCell({
    required this.subgenre,
    required this.languageCode,
    required this.onOpenLab,
  });

  final Subgenre subgenre;
  final String languageCode;
  final VoidCallback onOpenLab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          subgenre.rhythmicDna.formula.resolve(languageCode),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          subgenre.rhythmicFeel.resolve(languageCode),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: onOpenLab,
          icon: const Icon(Icons.graphic_eq, size: 16),
          label: Text(l10n.openInRhythmLab),
        ),
      ],
    );
  }
}
