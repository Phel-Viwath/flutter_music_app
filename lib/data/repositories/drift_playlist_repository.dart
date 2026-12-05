import 'package:drift/drift.dart';

import '../../domain/entities/playlist.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/playlist_repository.dart';
import '../local/app_database.dart' hide Playlist;

class DriftPlaylistRepository implements PlaylistRepository {
  DriftPlaylistRepository(this._database);

  final AppDatabase _database;

  @override
  Stream<List<Playlist>> watchPlaylists() {
    final query = _database.customSelect(
      '''
      SELECT p.id AS playlist_id, p.name AS playlist_name,
             s.song_id, s.title, s.artist, s.album, s.album_id,
             s.uri, s.duration_ms
      FROM playlists p
      LEFT JOIN playlist_songs s ON s.playlist_id = p.id
      ORDER BY p.id, s.title
      ''',
      readsFrom: {_database.playlists, _database.playlistSongs},
    );

    return query.watch().map((rows) {
      final playlists = <int, ({String name, List<Song> songs})>{};
      for (final row in rows) {
        final id = row.read<int>('playlist_id');
        final playlist = playlists.putIfAbsent(
          id,
          () => (name: row.read<String>('playlist_name'), songs: <Song>[]),
        );
        final songId = row.readNullable<int>('song_id');
        if (songId != null) {
          playlist.songs.add(
            Song(
              id: songId,
              title: row.read<String>('title'),
              artist: row.readNullable<String>('artist'),
              album: row.readNullable<String>('album'),
              albumId: row.readNullable<int>('album_id'),
              uri: row.readNullable<String>('uri'),
              durationMs: row.readNullable<int>('duration_ms'),
            ),
          );
        }
      }
      return playlists.entries
          .map(
            (entry) => Playlist(
              id: entry.key,
              name: entry.value.name,
              songs: List.unmodifiable(entry.value.songs),
            ),
          )
          .toList(growable: false);
    });
  }

  @override
  Future<void> createPlaylist(String name) async {
    await _database
        .into(_database.playlists)
        .insert(PlaylistsCompanion.insert(name: name));
  }

  @override
  Future<void> addSong(int playlistId, Song song) async {
    await _database
        .into(_database.playlistSongs)
        .insert(
          PlaylistSongsCompanion.insert(
            playlistId: playlistId,
            songId: song.id,
            title: song.title,
            artist: Value(song.artist),
            album: Value(song.album),
            albumId: Value(song.albumId),
            uri: Value(song.uri),
            durationMs: Value(song.durationMs),
          ),
          onConflict: DoNothing(),
        );
  }
}
