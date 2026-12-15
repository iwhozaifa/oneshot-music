import 'package:flutter_test/flutter_test.dart';
import 'package:one_track_player/main.dart';

void main() {
  test('trackTitle strips our prefix and the extension', () {
    expect(trackTitle(null), 'No track yet');
    expect(trackTitle('/data/track-1734-My Song.mp3'), 'My Song');
    expect(trackTitle('/data/track-1734-.mp3'), 'Your track');
    expect(trackTitle('/data/track-1734-a.b.flac'), 'a.b');
  });
}
