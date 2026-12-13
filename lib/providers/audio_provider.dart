import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:melodia/models/song.dart';
import 'package:melodia/services/audio_player_service.dart';

/// Provider that bridges [AudioPlayerService] streams to the widget tree.
///
/// Also manages the user's favourite songs set, persisted in SharedPreferences.
class AudioProvider extends ChangeNotifier {
  final AudioPlayerService _service = AudioPlayerService.instance;

  // ─── Observable state ────────────────────────────────────────────
  Song? _currentSong;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Duration _bufferedPosition = Duration.zero;
  bool _isBuffering = false;
  String? _currentPlaylistName;

  // ─── Favourites ──────────────────────────────────────────────────
  final Set<int> _favouriteSongIds = {};
  static const String _favouritesKey = 'favourite_song_ids';

  // ─── Stream subscriptions ────────────────────────────────────────
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  // ─── Getters ─────────────────────────────────────────────────────
  Song? get currentSong => _currentSong;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  Duration get bufferedPosition => _bufferedPosition;
  bool get isBuffering => _isBuffering;
  bool get isShuffling => _service.isShuffling;

  /// Alias for [isShuffling] used by Now Playing screen.
  bool get isShuffleEnabled => _service.isShuffling;

  MelodiaRepeatMode get repeatMode => _service.repeatMode;
  List<Song> get queue => _service.queue;
  Set<int> get favouriteSongIds => Set.unmodifiable(_favouriteSongIds);

  /// Name of the currently active playlist (null = "All Songs").
  String? get currentPlaylistName => _currentPlaylistName;

  AudioProvider() {
    _init();
  }

  Future<void> _init() async {
    await _service.init();
    await _loadFavourites();

    _subscriptions.addAll([
      _service.currentSongStream.listen((song) {
        _currentSong = song;
        notifyListeners();
      }),
      _service.playingStream.listen((playing) {
        _isPlaying = playing;
        notifyListeners();
      }),
      _service.positionStream.listen((pos) {
        _position = pos;
        notifyListeners();
      }),
      _service.durationStream.listen((dur) {
        _duration = dur ?? Duration.zero;
        notifyListeners();
      }),
      _service.bufferingStream.listen((buffering) {
        _isBuffering = buffering;
        notifyListeners();
      }),
      // Buffered position for the progress bar
      _service.player.bufferedPositionStream.listen((pos) {
        _bufferedPosition = pos;
        notifyListeners();
      }),
    ]);
  }

  // ─── Transport controls ──────────────────────────────────────────

  Future<void> play({Song? song}) async => _service.play(song: song);

  Future<void> pause() async => _service.pause();

  /// Toggle play/pause — used by mini player and Now Playing.
  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  /// Alias for [togglePlayPause] used by Now Playing screen.
  Future<void> playPause() => togglePlayPause();

  Future<void> next() async => _service.next();
  Future<void> previous() async => _service.previous();

  /// Aliases used by Now Playing screen.
  Future<void> playNext() => next();
  Future<void> playPrevious() => previous();

  Future<void> seek(Duration position) async => _service.seek(position);

  /// Sets the active playlist and optionally records its name.
  Future<void> setPlaylist(
    List<Song> songs, {
    int startIndex = 0,
    String? playlistName,
  }) async {
    _currentPlaylistName = playlistName;
    await _service.setPlaylist(songs, startIndex: startIndex);
  }

  void toggleShuffle() {
    _service.toggleShuffle();
    notifyListeners();
  }

  void cycleRepeatMode() {
    _service.cycleRepeatMode();
    notifyListeners();
  }

  // ─── Favourites management ───────────────────────────────────────

  /// Check by numeric song ID (used by mini player).
  bool isFavourite(int songId) => _favouriteSongIds.contains(songId);

  /// Check by Song object (used by Now Playing screen).
  bool isFavorite(Song? song) =>
      song != null && _favouriteSongIds.contains(song.id);

  /// Toggle by numeric ID (used by mini player).
  Future<void> toggleFavourite(int songId) async {
    if (_favouriteSongIds.contains(songId)) {
      _favouriteSongIds.remove(songId);
    } else {
      _favouriteSongIds.add(songId);
    }
    notifyListeners();
    await _saveFavourites();
  }

  /// Toggle by Song object (used by Now Playing screen).
  Future<void> toggleFavorite(Song? song) async {
    if (song == null) return;
    await toggleFavourite(song.id);
  }

  Future<void> _loadFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_favouritesKey) ?? [];
    _favouriteSongIds.addAll(ids.map((s) => int.tryParse(s) ?? 0));
    notifyListeners();
  }

  Future<void> _saveFavourites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _favouritesKey,
      _favouriteSongIds.map((id) => id.toString()).toList(),
    );
  }

  // ─── Cleanup ─────────────────────────────────────────────────────

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _service.dispose();
    super.dispose();
  }
}
