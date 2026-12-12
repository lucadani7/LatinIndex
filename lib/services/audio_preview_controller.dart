import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/artist.dart';
import 'itunes_search_service.dart';

/// Persistent audio preview controller shared across all screens so the
/// bottom Mini-Player never stops during navigation.
class AudioPreviewController extends ChangeNotifier {
  AudioPreviewController({
    ItunesSearchService? searchService,
    AudioPlayer? player,
    this.onBeforeStartPlayback,
    bool enableAudio = true,
  }) : _searchService = searchService ?? ItunesSearchService() {
    if (enableAudio) {
      _initPlayer(player);
    }
  }

  /// Callback invoked right before starting or resuming a 30s preview so any
  /// Rhythm Lab beat playback is paused automatically.
  VoidCallback? onBeforeStartPlayback;

  final ItunesSearchService _searchService;
  AudioPlayer? _player;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  EssentialTrack? _currentTrack;
  String? _currentArtistName;
  ItunesTrackMatch? _currentMatch;
  bool _isLoading = false;
  bool _isPlaying = false;
  bool _hasError = false;
  Duration _position = Duration.zero;
  Duration _duration = const Duration(seconds: 30);

  EssentialTrack? get currentTrack => _currentTrack;
  String? get currentArtistName => _currentArtistName;
  ItunesTrackMatch? get currentMatch => _currentMatch;
  bool get isLoading => _isLoading;
  bool get isPlaying => _isPlaying;
  bool get hasError => _hasError;
  Duration get position => _position;
  Duration get duration => _duration;
  bool get hasActiveSession => _currentTrack != null;

  void _initPlayer(AudioPlayer? injected) {
    try {
      _player = injected ?? AudioPlayer();
      _subscriptions.add(
        _player!.playerStateStream.listen((state) {
          final completed = state.processingState == ProcessingState.completed;
          _isPlaying = state.playing && !completed;
          if (completed) {
            _position = Duration.zero;
            unawaited(_player?.pause());
            unawaited(_player?.seek(Duration.zero));
          }
          notifyListeners();
        }),
      );
      _subscriptions.add(
        _player!.positionStream.listen((pos) {
          _position = pos;
          notifyListeners();
        }),
      );
      _subscriptions.add(
        _player!.durationStream.listen((dur) {
          if (dur != null && dur > Duration.zero) {
            _duration = dur;
            notifyListeners();
          }
        }),
      );
    } catch (_) {
      // Allows headless widget tests to run cleanly if platform audio is absent.
      _player = null;
    }
  }

  bool isTrackActive(EssentialTrack track) {
    return _currentTrack?.title == track.title &&
        _currentTrack?.itunesSearchQuery == track.itunesSearchQuery;
  }

  Future<void> playOrToggleTrack(EssentialTrack track, String artistName) async {
    if (isTrackActive(track) && !_hasError && _currentMatch != null) {
      await togglePlayPause();
      return;
    }

    onBeforeStartPlayback?.call();
    _currentTrack = track;
    _currentArtistName = artistName;
    _currentMatch = null;
    _isLoading = true;
    _isPlaying = false;
    _hasError = false;
    _position = Duration.zero;
    _duration = const Duration(seconds: 30);
    notifyListeners();

    final match = await _searchService.fetchTrackPreview(track.itunesSearchQuery);
    if (!isTrackActive(track)) return;

    if (match == null) {
      _isLoading = false;
      _hasError = true;
      notifyListeners();
      return;
    }

    _currentMatch = match;
    try {
      final player = _player;
      if (player != null) {
        await player.setUrl(match.previewUrl);
        unawaited(player.play());
      }
      _isLoading = false;
      _isPlaying = player != null;
    } catch (_) {
      _isLoading = false;
      _hasError = true;
    }
    notifyListeners();
  }

  Future<void> togglePlayPause() async {
    final player = _player;
    if (player == null) return;
    if (_isPlaying) {
      await player.pause();
    } else {
      onBeforeStartPlayback?.call();
      await player.play();
    }
  }

  /// Pauses playback without clearing the Mini-Player bar (used when Rhythm
  /// Lab starts playing so audio never overlaps).
  Future<void> pauseIfPlaying() async {
    if (_isPlaying) {
      try {
        await _player?.pause();
      } catch (_) {}
      _isPlaying = false;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (_) {}
    _currentTrack = null;
    _currentArtistName = null;
    _currentMatch = null;
    _isLoading = false;
    _isPlaying = false;
    _hasError = false;
    _position = Duration.zero;
    notifyListeners();
  }

  Future<bool> launchExternalTrack(Uri uri) async {
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _player?.dispose();
    super.dispose();
  }
}
