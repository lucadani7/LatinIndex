import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/audio_preview_controller.dart';
import '../services/itunes_search_service.dart';
import '../theme/app_theme.dart';

/// Persistent bottom Mini-Player bar that stays alive across all tabs.
class PersistentMiniPlayer extends StatelessWidget {
  const PersistentMiniPlayer({
    super.key,
    required this.controller,
  });

  final AudioPreviewController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final track = controller.currentTrack;
        if (track == null) return const SizedBox.shrink();

        final l10n = AppLocalizations.of(context);
        final theme = Theme.of(context);
        final match = controller.currentMatch;
        final artworkUrl = match?.artworkUrl;
        final totalMs = controller.duration.inMilliseconds.clamp(1, 30000);
        final progress =
            (controller.position.inMilliseconds / totalMs).clamp(0.0, 1.0);

        return Material(
          color: theme.colorScheme.surfaceContainerHigh,
          elevation: 4,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: controller.isLoading ? null : progress,
                minHeight: 2.5,
                color: LatinIndexTheme.terracotta,
                backgroundColor: theme.dividerTheme.color,
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: artworkUrl != null
                          ? Image.network(
                              artworkUrl,
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const _ArtworkFallback(),
                            )
                          : const _ArtworkFallback(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            track.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            controller.hasError
                                ? l10n.previewUnavailable
                                : '${controller.currentArtistName ?? ''} • ${l10n.preview30s}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.listenFullTrack,
                      icon: const Icon(Icons.open_in_new, size: 20),
                      onPressed: () {
                        final uri = ItunesSearchService.buildSonglinkOrSearchUri(
                          externalQuery: track.externalQuery,
                          appleMusicTrackUrl: match?.trackViewUrl,
                        );
                        controller.launchExternalTrack(uri);
                      },
                    ),
                    if (controller.isLoading)
                      const Padding(
                        padding: EdgeInsets.all(10),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else
                      IconButton(
                        tooltip: controller.isPlaying
                            ? l10n.stopPreview
                            : l10n.preview30s,
                        icon: Icon(
                          controller.isPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          size: 32,
                          color: LatinIndexTheme.terracotta,
                        ),
                        onPressed: controller.hasError
                            ? null
                            : controller.togglePlayPause,
                      ),
                    IconButton(
                      tooltip: l10n.stopPreview,
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: controller.stop,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ArtworkFallback extends StatelessWidget {
  const _ArtworkFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      color: LatinIndexTheme.warmCharcoal,
      alignment: Alignment.center,
      child: const Icon(
        Icons.album_outlined,
        color: LatinIndexTheme.warmOchre,
        size: 24,
      ),
    );
  }
}
