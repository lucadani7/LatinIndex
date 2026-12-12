import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/artist.dart';
import '../models/subgenre.dart';
import '../services/catalog_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/foldable_split_view.dart';
import '../widgets/latin_atlas_map_card.dart';

/// Cultural Atlas screen: filters Latin music subgenres by region/country
/// and origin decade (1930s – 2020s).
class AtlasScreen extends StatefulWidget {
  const AtlasScreen({
    super.key,
    required this.catalog,
    required this.selectedSubgenreId,
    required this.onSelectSubgenre,
    required this.onOpenInRhythmLab,
    required this.onOpenArtist,
  });

  final CatalogData catalog;
  final String selectedSubgenreId;
  final ValueChanged<String> onSelectSubgenre;
  final ValueChanged<String> onOpenInRhythmLab;
  final ValueChanged<String> onOpenArtist;

  @override
  State<AtlasScreen> createState() => _AtlasScreenState();
}

class _AtlasScreenState extends State<AtlasScreen> {
  static const List<String> _regionKeys = [
    'all',
    'caribbean',
    'colombia',
    'brazil',
    'mexico',
    'rio_de_la_plata',
    'spain',
  ];

  String _selectedRegion = 'all';
  int _maxDecade = 2020;

  List<Subgenre> get _filteredSubgenres {
    return widget.catalog.subgenres.where((s) {
      final regionMatches =
          _selectedRegion == 'all' || s.region == _selectedRegion;
      final decadeMatches = s.originDecade <= _maxDecade;
      return regionMatches && decadeMatches;
    }).toList();
  }

  String _regionLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'caribbean':
        return l10n.regionCaribbean;
      case 'colombia':
        return l10n.regionColombia;
      case 'brazil':
        return l10n.regionBrazil;
      case 'mexico':
        return l10n.regionMexico;
      case 'rio_de_la_plata':
        return l10n.regionRioDeLaPlata;
      case 'spain':
        return l10n.regionSpain;
      case 'all':
      default:
        return l10n.filterAllRegions;
    }
  }

  void _resetFilters() {
    setState(() {
      _selectedRegion = 'all';
      _maxDecade = 2020;
    });
  }

  void _openDetailSheet(Subgenre subgenre) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.45,
        maxChildSize: 0.94,
        builder: (_, controller) => SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Theme.of(ctx).dividerTheme.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              _SubgenreEditorialDetail(
                subgenre: subgenre,
                allSubgenres: widget.catalog.subgenres,
                artists: widget.catalog.artistsForSubgenre(subgenre.id),
                onSelectSubgenre: (id) {
                  Navigator.of(ctx).pop();
                  widget.onSelectSubgenre(id);
                },
                onOpenInRhythmLab: () {
                  Navigator.of(ctx).pop();
                  widget.onOpenInRhythmLab(subgenre.id);
                },
                onOpenArtist: (artistId) {
                  Navigator.of(ctx).pop();
                  widget.onOpenArtist(artistId);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final filtered = _filteredSubgenres;
    final selected = widget.catalog.subgenreById(widget.selectedSubgenreId) ??
        (filtered.isNotEmpty ? filtered.first : null);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;

        final masterPane = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AtlasFilterHeader(
              regionKeys: _regionKeys,
              selectedRegion: _selectedRegion,
              maxDecade: _maxDecade,
              regionLabelBuilder: (k) => _regionLabel(l10n, k),
              onRegionSelected: (k) => setState(() => _selectedRegion = k),
              onDecadeChanged: (v) => setState(() => _maxDecade = v),
            ),
            const Divider(height: 1),
            Expanded(
              child: filtered.isEmpty
                  ? _EmptyAtlasState(
                      message: l10n.noSubgenresMatch,
                      resetLabel: l10n.resetFilters,
                      onReset: _resetFilters,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        final isSelected = !isCompact && selected?.id == item.id;
                        return _AtlasSubgenreCard(
                          subgenre: item,
                          languageCode: lang,
                          isSelected: isSelected,
                          onTap: () {
                            widget.onSelectSubgenre(item.id);
                            if (isCompact) {
                              _openDetailSheet(item);
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        );

        if (isCompact) {
          return masterPane;
        }

        final detailPane = selected == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.selectSubgenrePrompt,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _SubgenreEditorialDetail(
                  subgenre: selected,
                  allSubgenres: widget.catalog.subgenres,
                  artists: widget.catalog.artistsForSubgenre(selected.id),
                  onSelectSubgenre: widget.onSelectSubgenre,
                  onOpenInRhythmLab: () => widget.onOpenInRhythmLab(selected.id),
                  onOpenArtist: widget.onOpenArtist,
                ),
              );

        return FoldableSplitView(
          master: masterPane,
          detail: detailPane,
          masterFlex: 5,
          detailFlex: 7,
        );
      },
    );
  }
}

class _AtlasFilterHeader extends StatefulWidget {
  const _AtlasFilterHeader({
    required this.regionKeys,
    required this.selectedRegion,
    required this.maxDecade,
    required this.regionLabelBuilder,
    required this.onRegionSelected,
    required this.onDecadeChanged,
  });

  final List<String> regionKeys;
  final String selectedRegion;
  final int maxDecade;
  final String Function(String key) regionLabelBuilder;
  final ValueChanged<String> onRegionSelected;
  final ValueChanged<int> onDecadeChanged;

  @override
  State<_AtlasFilterHeader> createState() => _AtlasFilterHeaderState();
}

class _AtlasFilterHeaderState extends State<_AtlasFilterHeader> {
  final ScrollController _chipScrollController = ScrollController();

  @override
  void dispose() {
    _chipScrollController.dispose();
    super.dispose();
  }

  void _scrollBy(double delta) {
    if (!_chipScrollController.hasClients) return;
    final target = (_chipScrollController.offset + delta).clamp(
      0.0,
      _chipScrollController.position.maxScrollExtent,
    );
    _chipScrollController.animateTo(
      target,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.filterRegion.toUpperCase(),
            style: LatinIndexTheme.monoData(
              context,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 28,
                height: 34,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  tooltip: 'Scroll left',
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _scrollBy(-140),
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      controller: _chipScrollController,
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        children: widget.regionKeys.map((key) {
                          final selected = key == widget.selectedRegion;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(widget.regionLabelBuilder(key)),
                              selected: selected,
                              onSelected: (_) => widget.onRegionSelected(key),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 14,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [surface, surface.withValues(alpha: 0)],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      bottom: 0,
                      width: 22,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerRight,
                              end: Alignment.centerLeft,
                              colors: [surface, surface.withValues(alpha: 0)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 28,
                height: 34,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  tooltip: 'Scroll right',
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _scrollBy(140),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${l10n.filterDecade}: ',
                style: theme.textTheme.labelMedium,
              ),
              Flexible(
                child: Text(
                  widget.maxDecade >= 2020
                      ? l10n.allDecades
                      : '${widget.maxDecade}s',
                  overflow: TextOverflow.ellipsis,
                  style: LatinIndexTheme.monoData(
                    context,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            min: 1880,
            max: 2020,
            divisions: 14,
            value: widget.maxDecade.clamp(1880, 2020).toDouble(),
            label: '${widget.maxDecade}s',
            activeColor: LatinIndexTheme.terracotta,
            onChanged: (val) =>
                widget.onDecadeChanged((val / 10).round() * 10),
          ),
        ],
      ),
    );
  }
}

class _AtlasSubgenreCard extends StatelessWidget {
  const _AtlasSubgenreCard({
    required this.subgenre,
    required this.languageCode,
    required this.isSelected,
    required this.onTap,
  });

  final Subgenre subgenre;
  final String languageCode;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.10)
              : theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : (theme.dividerTheme.color ?? Colors.grey),
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    subgenre.name.resolve(languageCode),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: LatinIndexTheme.warmOchre.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${subgenre.originDecade}s',
                    style: LatinIndexTheme.monoData(
                      context,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${subgenre.originCountry.resolve(languageCode)} • ${subgenre.originCity}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.explore_outlined,
                  size: 14,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  subgenre.coordinates.formatMonospace(),
                  style: LatinIndexTheme.monoData(context, fontSize: 11),
                ),
                const Spacer(),
                Text(
                  '${subgenre.bpmDefault} BPM • ${subgenre.timeSignature}',
                  style: LatinIndexTheme.monoData(
                    context,
                    fontSize: 11,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubgenreEditorialDetail extends StatelessWidget {
  const _SubgenreEditorialDetail({
    required this.subgenre,
    required this.allSubgenres,
    required this.artists,
    required this.onSelectSubgenre,
    required this.onOpenInRhythmLab,
    required this.onOpenArtist,
  });

  final Subgenre subgenre;
  final List<Subgenre> allSubgenres;
  final List<Artist> artists;
  final ValueChanged<String> onSelectSubgenre;
  final VoidCallback onOpenInRhythmLab;
  final ValueChanged<String> onOpenArtist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _MonoBadge(label: subgenre.regionLabel.resolve(lang).toUpperCase()),
            _MonoBadge(label: subgenre.eraSpan),
            _MonoBadge(label: subgenre.coordinates.formatMonospace()),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          subgenre.name.resolve(lang),
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          '${subgenre.originCountry.resolve(lang)} — ${subgenre.originCity}',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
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
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${subgenre.bpmMin}–${subgenre.bpmMax} ${l10n.bpmLabel}  •  '
                '${l10n.timeSignatureLabel}: ${subgenre.timeSignature}',
                style: LatinIndexTheme.monoData(context, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        LatinAtlasMapCard(
          subgenres: allSubgenres,
          selectedSubgenre: subgenre,
          languageCode: lang,
          onSelectSubgenre: onSelectSubgenre,
        ),
        const SizedBox(height: 18),
        Text(
          l10n.culturalContextLabel,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          subgenre.culturalContext.resolve(lang),
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.rhythmicFeelLabel,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          subgenre.rhythmicFeel.resolve(lang),
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onOpenInRhythmLab,
          icon: const Icon(Icons.graphic_eq),
          label: Text(l10n.openInRhythmLab),
        ),
        if (artists.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            l10n.featuredArtistsLabel,
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: artists.map((artist) {
              return ActionChip(
                avatar: const Icon(Icons.person_outline, size: 18),
                label: Text(artist.name),
                onPressed: () => onOpenArtist(artist.id),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

class _MonoBadge extends StatelessWidget {
  const _MonoBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: Theme.of(context).dividerTheme.color ?? Colors.grey,
        ),
      ),
      child: Text(
        label,
        style: LatinIndexTheme.monoData(context, fontSize: 11),
      ),
    );
  }
}

class _EmptyAtlasState extends StatelessWidget {
  const _EmptyAtlasState({
    required this.message,
    required this.resetLabel,
    required this.onReset,
  });

  final String message;
  final String resetLabel;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.map_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onReset,
              child: Text(resetLabel),
            ),
          ],
        ),
      ),
    );
  }
}
