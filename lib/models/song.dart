/// Data model representing a single audio track.
///
/// Holds metadata such as title, artist, album, duration and the content URI
/// needed by the audio player to locate the file on disk.
class Song {
  final int id;
  final String title;
  final String artist;
  final String album;
  final Duration duration;
  final String uri;
  final String? albumArtUri;
  final int? albumId;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.uri,
    this.albumArtUri,
    this.albumId,
  });

  /// Creates a [Song] from an on_audio_query [SongModel]-style map.
  factory Song.fromMediaItem(Map<String, dynamic> map) {
    return Song(
      id: map['_id'] as int? ?? 0,
      title: map['title'] as String? ?? 'Unknown Title',
      artist: map['artist'] as String? ?? 'Unknown Artist',
      album: map['album'] as String? ?? 'Unknown Album',
      duration: Duration(milliseconds: map['duration'] as int? ?? 0),
      uri: map['_uri'] as String? ?? '',
      albumArtUri: map['album_art'] as String?,
      albumId: map['album_id'] as int?,
    );
  }

  /// Serialises the song to a JSON-compatible map for persistence.
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'duration': duration.inMilliseconds,
      '_uri': uri,
      'album_art': albumArtUri,
      'album_id': albumId,
    };
  }

  /// Deserialises from a JSON-compatible map.
  factory Song.fromJson(Map<String, dynamic> json) {
    return Song(
      id: json['_id'] as int? ?? 0,
      title: json['title'] as String? ?? 'Unknown Title',
      artist: json['artist'] as String? ?? 'Unknown Artist',
      album: json['album'] as String? ?? 'Unknown Album',
      duration: Duration(milliseconds: json['duration'] as int? ?? 0),
      uri: json['_uri'] as String? ?? '',
      albumArtUri: json['album_art'] as String?,
      albumId: json['album_id'] as int?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Song && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Song(id: $id, title: $title, artist: $artist)';
}
