import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/artist.dart';
import '../services/audio_preview_controller.dart';
import '../services/catalog_repository.dart';
import '../services/itunes_search_service.dart';
import '../theme/app_theme.dart';
import '../widgets/foldable_split_view.dart';

/// Artists directory screen that adapts between mobile bottom-sheet details
/// and foldable/desktop master-detail split view.
class ArtistsScreen extends StatelessWidget {
  const ArtistsScreen({
    super.key,
    required this.catalog,
    required this.selectedArtistId,
    required this.audioController,
    required this.onSelectArtist,
    required this.onJumpToSubgenreLab,
  });

  final CatalogData catalog;
  final String selectedArtistId;
  final AudioPreviewController audioController;
  final ValueChanged<String> onSelectArtist;
  final ValueChanged<String> onJumpToSubgenreLab;

  void _openMobileArtistSheet(BuildContext context, Artist artist) {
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
        initialChildSize: 0.82,
        minChildSize: 0.45,
        maxChildSize: 0.95,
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
              ArtistDetailView(
                artist: artist,
                catalog: catalog,
                audioController: audioController,
                onJumpToSubgenreLab: (subgenreId) {
                  Navigator.of(ctx).pop();
                  onJumpToSubgenreLab(subgenreId);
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
    final selectedArtist = catalog.artistById(selectedArtistId) ??
        (catalog.artists.isNotEmpty ? catalog.artists.first : null);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 600;

        final masterList = ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: catalog.artists.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              final theme = Theme.of(context);
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (theme.dividerTheme.color ?? Colors.grey).withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.artistsYearsNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }
            final artist = catalog.artists[index - 1];
            final isSelected = !isCompact && selectedArtist?.id == artist.id;
            return _ArtistListTileCard(
              artist: artist,
              catalog: catalog,
              languageCode: lang,
              isSelected: isSelected,
              onTap: () {
                onSelectArtist(artist.id);
                if (isCompact) {
                  _openMobileArtistSheet(context, artist);
                }
              },
            );
          },
        );

        if (isCompact) {
          return masterList;
        }

        final detailPane = selectedArtist == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.selectArtistPrompt,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ArtistDetailView(
                  artist: selectedArtist,
                  catalog: catalog,
                  audioController: audioController,
                  onJumpToSubgenreLab: onJumpToSubgenreLab,
                ),
              );

        return FoldableSplitView(
          master: masterList,
          detail: detailPane,
          masterFlex: 5,
          detailFlex: 7,
        );
      },
    );
  }
}

class _ArtistListTileCard extends StatelessWidget {
  const _ArtistListTileCard({
    required this.artist,
    required this.catalog,
    required this.languageCode,
    required this.isSelected,
    required this.onTap,
  });

  final Artist artist;
  final CatalogData catalog;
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
                    artist.name,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Text(
                  artist.activeYears,
                  style: LatinIndexTheme.monoData(
                    context,
                    fontSize: 11,
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${artist.originCountry.resolve(languageCode)} • ${artist.originCity}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: artist.subgenreIds.map((id) {
                final sub = catalog.subgenreById(id);
                return Chip(
                  label: Text(sub?.name.resolve(languageCode) ?? id),
                  visualDensity: VisualDensity.compact,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Curated Artist Card detail view: compact 3-sentence editorial summary,
/// clickable subgenre tags jumping to Rhythm Lab, and 2-3 essential tracks
/// with 30s iTunes preview + universal external links.
class ArtistDetailView extends StatelessWidget {
  const ArtistDetailView({
    super.key,
    required this.artist,
    required this.catalog,
    required this.audioController,
    required this.onJumpToSubgenreLab,
  });

  final Artist artist;
  final CatalogData catalog;
  final AudioPreviewController audioController;
  final ValueChanged<String> onJumpToSubgenreLab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          artist.activeYears,
          style: LatinIndexTheme.monoData(
            context,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.secondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          artist.name,
          style: theme.textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(
          '${artist.originCountry.resolve(lang)} — ${artist.originCity}',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),

        // Clickable subgenre tags jumping to Rhythm Lab
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: artist.subgenreIds.map((subgenreId) {
            final sub = catalog.subgenreById(subgenreId);
            final label = sub?.name.resolve(lang) ?? subgenreId;
            return ActionChip(
              avatar: const Icon(Icons.graphic_eq, size: 16),
              label: Text(label),
              onPressed: () => onJumpToSubgenreLab(subgenreId),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),

        // Compact 3-sentence editorial summary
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
                l10n.editorialProfileLabel.toUpperCase(),
                style: LatinIndexTheme.monoData(
                  context,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                artist.editorialSummary.resolve(lang),
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Essential Tracks (2-3 curated tracks)
        Text(
          l10n.essentialTracksLabel,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: audioController,
          builder: (context, _) {
            return Column(
              children: artist.essentialTracks.map((track) {
                final isCurrent = audioController.isTrackActive(track);
                final isLoading = isCurrent && audioController.isLoading;
                final isPlaying = isCurrent && audioController.isPlaying;
                final hasError = isCurrent && audioController.hasError;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _EssentialTrackCard(
                    track: track,
                    artistName: artist.name,
                    languageCode: lang,
                    isCurrent: isCurrent,
                    isLoading: isLoading,
                    isPlaying: isPlaying,
                    hasError: hasError,
                    matchedAppleUrl:
                        isCurrent ? audioController.currentMatch?.trackViewUrl : null,
                    onTogglePreview: () =>
                        audioController.playOrToggleTrack(track, artist.name),
                    onLaunchExternal: (uri) =>
                        audioController.launchExternalTrack(uri),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _EssentialTrackCard extends StatelessWidget {
  const _EssentialTrackCard({
    required this.track,
    required this.artistName,
    required this.languageCode,
    required this.isCurrent,
    required this.isLoading,
    required this.isPlaying,
    required this.hasError,
    required this.matchedAppleUrl,
    required this.onTogglePreview,
    required this.onLaunchExternal,
  });

  final EssentialTrack track;
  final String artistName;
  final String languageCode;
  final bool isCurrent;
  final bool isLoading;
  final bool isPlaying;
  final bool hasError;
  final String? matchedAppleUrl;
  final VoidCallback onTogglePreview;
  final ValueChanged<Uri> onLaunchExternal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCurrent
              ? LatinIndexTheme.terracotta
              : (theme.dividerTheme.color ?? Colors.grey),
          width: isCurrent ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  track.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                '${track.year}',
                style: LatinIndexTheme.monoData(
                  context,
                  fontSize: 12,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            track.note.resolve(languageCode),
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: isLoading ? null : onTogglePreview,
                icon: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                label: Text(
                  isLoading
                      ? l10n.loadingPreview
                      : (hasError
                          ? l10n.previewUnavailable
                          : (isPlaying ? l10n.stopPreview : l10n.preview30s)),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: l10n.listenFullTrack,
                onSelected: (choice) {
                  final Uri uri;
                  switch (choice) {
                    case 'songlink':
                      uri = ItunesSearchService.buildSonglinkOrSearchUri(
                        externalQuery: track.externalQuery,
                        appleMusicTrackUrl: matchedAppleUrl,
                      );
                    case 'youtube':
                      uri = ItunesSearchService.buildYouTubeSearchUri(
                        track.externalQuery,
                      );
                    case 'apple':
                    default:
                      uri = ItunesSearchService.buildAppleMusicSearchUri(
                        track.externalQuery,
                      );
                  }
                  onLaunchExternal(uri);
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'songlink',
                    child: Text(l10n.openInSonglink),
                  ),
                  PopupMenuItem(
                    value: 'apple',
                    child: Text(l10n.openInAppleMusic),
                  ),
                  PopupMenuItem(
                    value: 'youtube',
                    child: Text(l10n.openInYouTube),
                  ),
                ],
                child: IgnorePointer(
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(l10n.listenFullTrack),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
