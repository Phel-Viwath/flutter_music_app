import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:music_app/data/local/app_database.dart';
import 'package:music_app/data/repositories/drift_playlist_repository.dart';
import 'package:music_app/domain/entities/song.dart';

void main() {
  test('playlists and song metadata persist in Drift', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = DriftPlaylistRepository(database);

    await repository.createPlaylist('Favorites');
    final playlist = (await repository.watchPlaylists().first).single;
    const song = Song(
      id: 7,
      title: 'Test song',
      albumId: null,
      album: null,
      uri: 'file:///test.mp3',
      artist: 'Test artist',
      durationMs: 120000,
    );

    await repository.addSong(playlist.id, song);
    await repository.addSong(playlist.id, song);

    final savedPlaylist = (await repository.watchPlaylists().first).single;
    expect(savedPlaylist.name, 'Favorites');
    expect(savedPlaylist.songs, hasLength(1));
    expect(savedPlaylist.songs.single.title, song.title);
    expect(savedPlaylist.songs.single.uri, song.uri);
  });
}
