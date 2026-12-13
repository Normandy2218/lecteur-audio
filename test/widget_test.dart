import 'package:flutter_test/flutter_test.dart';
import 'package:melodia/models/song.dart';

void main() {
  test('Song JSON round-trip keeps its data', () {
    const song = Song(
      id: 1,
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      album: 'After Hours',
      duration: Duration(minutes: 3, seconds: 20),
      uri: 'https://example.com/song.mp3',
    );
    final copy = Song.fromJson(song.toJson());
    expect(copy, song);
    expect(copy.title, 'Blinding Lights');
    expect(copy.duration, song.duration);
  });
}
