import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:rxdart/rxdart.dart';
import 'package:melodia/models/song.dart';

/// Possible repeat modes for the player queue.
enum MelodiaRepeatMode { off, one, all }

/// Singleton service that wraps [AudioPlayer] from the just_audio package.
///
/// Exposes reactive streams for position, duration, playback state and
/// provides imperative methods for transport controls (play, pause, seek …).
class AudioPlayerService {
  AudioPlayerService._internal();
  static final AudioPlayerService _instance = AudioPlayerService._internal();
  static AudioPlayerService get instance => _instance;

  final AudioPlayer _player = AudioPlayer();

  // ─── Internal playlist state ─────────────────────────────────────
  List<Song> _queue = [];
  int _currentIndex = -1;
  bool _isShuffling = false;
  MelodiaRepeatMode _repeatMode = MelodiaRepeatMode.off;

  // ─── Behaviour subjects for current song ─────────────────────────
  final BehaviorSubject<Song?> _currentSongSubject =
      BehaviorSubject.seeded(null);

  // ─── Public streams ──────────────────────────────────────────────
  Stream<Duration> get positionStream => _player.positionStream;

  Stream<Duration?> get durationStream => _player.durationStream;

  Stream<bool> get playingStream => _player.playingStream;

  Stream<Song?> get currentSongStream => _currentSongSubject.stream;

  Stream<bool> get bufferingStream =>
      _player.processingStateStream.map((s) => s == ProcessingState.buffering);

  Song? get currentSong => _currentSongSubject.valueOrNull;
  List<Song> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  bool get isShuffling => _isShuffling;
  MelodiaRepeatMode get repeatMode => _repeatMode;
  AudioPlayer get player => _player;

  /// A combined stream that merges position, duration and buffered position
  /// for convenient UI consumption (e.g. the progress bar).
  Stream<PositionData> get positionDataStream =>
      Rx.combineLatest3<Duration, Duration?, Duration, PositionData>(
        _player.positionStream,
        _player.durationStream,
        _player.bufferedPositionStream,
        (position, duration, buffered) => PositionData(
          position: position,
          duration: duration ?? Duration.zero,
          bufferedPosition: buffered,
        ),
      );

  // ─── Initialisation ──────────────────────────────────────────────
  /// Call once during app startup to wire internal listeners.
  Future<void> init() async {
    // Auto-advance to the next song when the current one finishes.
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        _handleCompletion();
      }
    });
  }

  // ─── Transport controls ──────────────────────────────────────────

  /// Start or resume playback. If [song] is given it will be loaded first.
  Future<void> play({Song? song}) async {
    if (song != null) {
      final idx = _queue.indexWhere((s) => s.id == song.id);
      if (idx != -1) {
        _currentIndex = idx;
      } else {
        // Song not in queue – add it as a one-off.
        _queue = [song];
        _currentIndex = 0;
      }
      await _loadAndPlay(song);
    } else {
      await _player.play();
    }
  }

  Future<void> pause() async => _player.pause();

  Future<void> stop() async {
    await _player.stop();
    _currentSongSubject.add(null);
  }

  Future<void> seek(Duration position) async => _player.seek(position);

  /// Skip to the next song in the queue.
  Future<void> next() async {
    if (_queue.isEmpty) return;
    if (_isShuffling) {
      _currentIndex =
          (_queue.length > 1) ? _randomIndex() : 0;
    } else {
      _currentIndex = (_currentIndex + 1) % _queue.length;
    }
    await _loadAndPlay(_queue[_currentIndex]);
  }

  /// Skip to the previous song (or restart if past 3 s).
  Future<void> previous() async {
    if (_queue.isEmpty) return;
    // If more than 3 seconds in, restart the current track.
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    if (_isShuffling) {
      _currentIndex =
          (_queue.length > 1) ? _randomIndex() : 0;
    } else {
      _currentIndex =
          (_currentIndex - 1 + _queue.length) % _queue.length;
    }
    await _loadAndPlay(_queue[_currentIndex]);
  }

  // ─── Queue management ────────────────────────────────────────────

  /// Replace the current queue and begin playback from [startIndex].
  Future<void> setPlaylist(List<Song> songs, {int startIndex = 0}) async {
    if (songs.isEmpty) return;
    _queue = List.from(songs);
    _currentIndex = startIndex.clamp(0, songs.length - 1);
    await _loadAndPlay(_queue[_currentIndex]);
  }

  /// Toggle shuffle mode on/off.
  void toggleShuffle() {
    _isShuffling = !_isShuffling;
  }

  /// Cycle through the three repeat modes: off → all → one → off.
  void cycleRepeatMode() {
    switch (_repeatMode) {
      case MelodiaRepeatMode.off:
        _repeatMode = MelodiaRepeatMode.all;
        break;
      case MelodiaRepeatMode.all:
        _repeatMode = MelodiaRepeatMode.one;
        _player.setLoopMode(LoopMode.one);
        break;
      case MelodiaRepeatMode.one:
        _repeatMode = MelodiaRepeatMode.off;
        _player.setLoopMode(LoopMode.off);
        break;
    }
  }

  // ─── Private helpers ─────────────────────────────────────────────

  Future<void> _loadAndPlay(Song song) async {
    try {
      _currentSongSubject.add(song);
      await _player.setAudioSource(AudioSource.uri(Uri.parse(song.uri)));
      await _player.play();
    } catch (e) {
      debugPrint('AudioPlayerService: Error loading ${song.uri} – $e');
    }
  }

  void _handleCompletion() {
    switch (_repeatMode) {
      case MelodiaRepeatMode.one:
        // LoopMode.one is handled by just_audio, but as a fallback:
        _player.seek(Duration.zero);
        _player.play();
        break;
      case MelodiaRepeatMode.all:
        next();
        break;
      case MelodiaRepeatMode.off:
        if (_currentIndex < _queue.length - 1) {
          next();
        } else {
          stop();
        }
        break;
    }
  }

  int _randomIndex() {
    int idx;
    do {
      idx = DateTime.now().microsecond % _queue.length;
    } while (idx == _currentIndex && _queue.length > 1);
    return idx;
  }

  /// Release resources when the app shuts down.
  Future<void> dispose() async {
    await _player.dispose();
    await _currentSongSubject.close();
  }
}

/// Value class bundling position, duration and buffered position.
class PositionData {
  final Duration position;
  final Duration duration;
  final Duration bufferedPosition;

  const PositionData({
    required this.position,
    required this.duration,
    required this.bufferedPosition,
  });
}
