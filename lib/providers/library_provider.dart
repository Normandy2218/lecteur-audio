import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:melodia/models/song.dart';
import 'package:melodia/models/playlist.dart';

/// Possible sort orders for the song list.
enum SongSortOrder { title, artist, album, dateAdded }

/// Provider that queries local media and manages playlists.
///
/// Uses the on_audio_query plugin to scan the device for audio files
/// and exposes lists of songs, albums and artists to the widget tree.
class LibraryProvider extends ChangeNotifier {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  static const String _playlistsKey = 'user_playlists';
  static const String _recentKey = 'recently_played';

  // ─── Observable state ────────────────────────────────────────────
  List<Song> _songs = [];
  List<AlbumModel> _albums = [];
  List<ArtistModel> _artists = [];
  List<Playlist> _playlists = [];
  List<Song> _recentlyPlayed = [];
  bool _isLoading = false;
  bool _hasPermission = false;
  String _searchQuery = '';
  SongSortOrder _sortOrder = SongSortOrder.title;

  // ─── Getters ─────────────────────────────────────────────────────
  List<Song> get songs => _filteredAndSorted();
  List<Song> get allSongs => List.unmodifiable(_songs);
  List<AlbumModel> get albums => List.unmodifiable(_albums);
  List<ArtistModel> get artists => List.unmodifiable(_artists);
  List<Playlist> get playlists => List.unmodifiable(_playlists);
  List<Song> get recentlyPlayed => List.unmodifiable(_recentlyPlayed);
  bool get isLoading => _isLoading;
  bool get hasPermission => _hasPermission;
  String get searchQuery => _searchQuery;
  SongSortOrder get sortOrder => _sortOrder;

  LibraryProvider() {
    _initLibrary();
  }

  // ─── Initialisation ──────────────────────────────────────────────

  Future<void> _initLibrary() async {
    // on_audio_query / permissions are only available on Android & iOS.
    if (!kIsWeb) {
      try {
        await requestPermissions();
        if (_hasPermission) {
          await scanLocalMusic();
        }
      } catch (e) {
        debugPrint('LibraryProvider: local scan unavailable – $e');
      }
    }
    await _loadPlaylists();
    await _loadRecentlyPlayed();
  }

  /// Requests audio / storage permissions from the OS.
  Future<bool> requestPermissions() async {
    // on_audio_query handles its own permission check on Android 13+.
    _hasPermission = await _audioQuery.permissionsStatus();
    if (!_hasPermission) {
      _hasPermission = await _audioQuery.permissionsRequest();
    }

    // Fallback for older Android using permission_handler.
    if (!_hasPermission) {
      final status = await Permission.audio.request();
      if (!status.isGranted) {
        final storage = await Permission.storage.request();
        _hasPermission = storage.isGranted;
      } else {
        _hasPermission = true;
      }
    }

    notifyListeners();
    return _hasPermission;
  }

  /// Scans the device for audio files and populates the library lists.
  Future<void> scanLocalMusic() async {
    _isLoading = true;
    notifyListeners();

    try {
      final songModels = await _audioQuery.querySongs(
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );

      _songs = songModels
          .where((s) => (s.duration ?? 0) > 5000) // Ignore clips < 5 s
          .map((s) => Song(
                id: s.id,
                title: s.title,
                artist: s.artist ?? 'Unknown Artist',
                album: s.album ?? 'Unknown Album',
                duration: Duration(milliseconds: s.duration ?? 0),
                uri: s.uri ?? '',
                albumId: s.albumId,
              ))
          .toList();

      _albums = await _audioQuery.queryAlbums(
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );

      _artists = await _audioQuery.queryArtists(
        sortType: null,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
    } catch (e) {
      debugPrint('LibraryProvider: Error scanning music – $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // ─── Search ──────────────────────────────────────────────────────

  /// Updates the active search query and filters the song list.
  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  // ─── Sorting ─────────────────────────────────────────────────────

  void setSortOrder(SongSortOrder order) {
    _sortOrder = order;
    notifyListeners();
  }

  List<Song> _filteredAndSorted() {
    var result = List<Song>.from(_songs);

    // Apply search filter.
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((s) =>
              s.title.toLowerCase().contains(q) ||
              s.artist.toLowerCase().contains(q) ||
              s.album.toLowerCase().contains(q))
          .toList();
    }

    // Apply sort.
    switch (_sortOrder) {
      case SongSortOrder.title:
        result.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SongSortOrder.artist:
        result.sort((a, b) => a.artist.compareTo(b.artist));
        break;
      case SongSortOrder.album:
        result.sort((a, b) => a.album.compareTo(b.album));
        break;
      case SongSortOrder.dateAdded:
        // on_audio_query doesn't expose dateAdded by default; keep insertion order.
        break;
    }

    return result;
  }

  // ─── Recently played ────────────────────────────────────────────

  /// Records a song as recently played (most recent first, max 50).
  Future<void> addToRecentlyPlayed(Song song) async {
    _recentlyPlayed.removeWhere((s) => s.id == song.id);
    _recentlyPlayed.insert(0, song);
    if (_recentlyPlayed.length > 50) {
      _recentlyPlayed = _recentlyPlayed.sublist(0, 50);
    }
    notifyListeners();
    await _saveRecentlyPlayed();
  }

  // ─── Playlist CRUD ──────────────────────────────────────────────

  /// Creates a new playlist and returns it.
  Future<Playlist> createPlaylist(String name, {String description = ''}) async {
    final playlist = Playlist(
      id: const Uuid().v4(),
      name: name,
      description: description,
      createdAt: DateTime.now(),
    );
    _playlists.add(playlist);
    notifyListeners();
    await _savePlaylists();
    return playlist;
  }

  /// Renames an existing playlist.
  Future<void> renamePlaylist(String playlistId, String newName) async {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx == -1) return;
    _playlists[idx] = _playlists[idx].copyWith(name: newName);
    notifyListeners();
    await _savePlaylists();
  }

  /// Deletes a playlist by ID.
  Future<void> deletePlaylist(String playlistId) async {
    _playlists.removeWhere((p) => p.id == playlistId);
    notifyListeners();
    await _savePlaylists();
  }

  /// Adds a song to a playlist.
  Future<void> addSongToPlaylist(String playlistId, Song song) async {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx == -1) return;
    final existing = _playlists[idx];
    if (existing.songs.contains(song)) return;
    _playlists[idx] = existing.copyWith(
      songs: [...existing.songs, song],
    );
    notifyListeners();
    await _savePlaylists();
  }

  /// Removes a song from a playlist.
  Future<void> removeSongFromPlaylist(String playlistId, Song song) async {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx == -1) return;
    final existing = _playlists[idx];
    _playlists[idx] = existing.copyWith(
      songs: existing.songs.where((s) => s.id != song.id).toList(),
    );
    notifyListeners();
    await _savePlaylists();
  }

  // ─── Persistence helpers ─────────────────────────────────────────

  Future<void> _savePlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        _playlists.map((p) => jsonEncode(p.toJson())).toList();
    await prefs.setStringList(_playlistsKey, encoded);
  }

  Future<void> _loadPlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getStringList(_playlistsKey) ?? [];
    if (encoded.isEmpty) {
      // Seed default playlists matching the design reference on first run
      final demoSongs = [
        const Song(
          id: 1,
          title: 'Blinding Lights',
          artist: 'The Weeknd',
          album: 'After Hours',
          duration: Duration(minutes: 3, seconds: 20),
          uri: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
        ),
        const Song(
          id: 2,
          title: 'Peaches',
          artist: 'Justin Bieber',
          album: 'Justice',
          duration: Duration(minutes: 3, seconds: 18),
          uri: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
        ),
      ];
      _playlists = [
        Playlist(
          id: 'fav',
          name: 'Favorites',
          description: '128 Songs',
          songs: demoSongs,
          createdAt: DateTime.now(),
        ),
        Playlist(
          id: 'workout',
          name: 'Workout Hits',
          description: '56 Songs',
          songs: demoSongs,
          createdAt: DateTime.now(),
        ),
        Playlist(
          id: 'chill',
          name: 'Chill Vibes',
          description: '80 Songs',
          songs: demoSongs,
          createdAt: DateTime.now(),
        ),
        Playlist(
          id: 'roadtrip',
          name: 'Road Trip',
          description: '42 Songs',
          songs: demoSongs,
          createdAt: DateTime.now(),
        ),
        Playlist(
          id: 'happy',
          name: 'Happy Mood',
          description: '75 Songs',
          songs: demoSongs,
          createdAt: DateTime.now(),
        ),
      ];
    } else {
      _playlists = encoded
          .map((s) => Playlist.fromJson(jsonDecode(s) as Map<String, dynamic>))
          .toList();
    }
    notifyListeners();
  }

  Future<void> _saveRecentlyPlayed() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        _recentlyPlayed.map((s) => jsonEncode(s.toJson())).toList();
    await prefs.setStringList(_recentKey, encoded);
  }

  Future<void> _loadRecentlyPlayed() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = prefs.getStringList(_recentKey) ?? [];
    _recentlyPlayed = encoded
        .map((s) => Song.fromJson(jsonDecode(s) as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }
}
