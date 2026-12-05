import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../domain/entities/album.dart';
import '../../domain/entities/song.dart';
import '../../domain/repositories/music_repository.dart';

class DeviceMusicDataSource {
  DeviceMusicDataSource({OnAudioQuery? audioQuery})
    : _audioQuery = audioQuery ?? OnAudioQuery();

  final OnAudioQuery _audioQuery;

  Future<bool> requestPermission() async {
    var granted = await _audioQuery.permissionsStatus();
    if (!granted) granted = await _audioQuery.permissionsRequest();
    if (!granted) granted = await Permission.audio.request().isGranted;
    return granted;
  }

  Future<MusicLibrary> loadLibrary() async {
    final songs = await _audioQuery.querySongs(
      sortType: SongSortType.TITLE,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );
    final albums = await _audioQuery.queryAlbums(
      sortType: AlbumSortType.ALBUM,
      orderType: OrderType.ASC_OR_SMALLER,
      uriType: UriType.EXTERNAL,
      ignoreCase: true,
    );

    return MusicLibrary(
      songs: songs
          .map(
            (song) => Song(
              id: song.id,
              title: song.title,
              albumId: song.albumId,
              album: song.album,
              uri: song.uri,
              artist: song.artist,
              durationMs: song.duration,
            ),
          )
          .toList(growable: false),
      albums: albums
          .map(
            (album) => Album(
              id: album.id,
              name: album.album,
              songCount: album.numOfSongs,
            ),
          )
          .toList(growable: false),
    );
  }
}
