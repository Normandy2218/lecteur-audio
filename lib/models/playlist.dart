import 'package:melodia/models/song.dart';

/// A user-created or system-generated playlist containing an ordered list of
/// [Song] objects.
class Playlist {
  final String id;
  final String name;
  final String description;
  final List<Song> songs;
  final String? coverArtUri;
  final DateTime createdAt;

  const Playlist({
    required this.id,
    required this.name,
    this.description = '',
    this.songs = const [],
    this.coverArtUri,
    required this.createdAt,
  });

  /// Convenience getter for the number of tracks in this playlist.
  int get songCount => songs.length;

  /// Total duration of all songs in the playlist.
  Duration get totalDuration =>
      songs.fold(Duration.zero, (sum, s) => sum + s.duration);

  /// Serialises to JSON for local storage.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'songs': songs.map((s) => s.toJson()).toList(),
      'coverArtUri': coverArtUri,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Deserialises from JSON stored in SharedPreferences.
  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'] as String,
      name: json['name'] as String? ?? 'Untitled',
      description: json['description'] as String? ?? '',
      songs: (json['songs'] as List<dynamic>?)
              ?.map((s) => Song.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
      coverArtUri: json['coverArtUri'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  /// Returns a copy of this playlist with the given fields replaced.
  Playlist copyWith({
    String? id,
    String? name,
    String? description,
    List<Song>? songs,
    String? coverArtUri,
    DateTime? createdAt,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      songs: songs ?? this.songs,
      coverArtUri: coverArtUri ?? this.coverArtUri,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Playlist && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Playlist(id: $id, name: $name, songs: $songCount)';
}
