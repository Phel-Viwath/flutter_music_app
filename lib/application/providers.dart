import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../data/datasources/device_music_data_source.dart';
import '../data/local/app_database.dart';
import '../data/repositories/device_music_repository.dart';
import '../data/repositories/drift_playlist_repository.dart';
import '../domain/repositories/music_repository.dart';
import '../domain/repositories/playlist_repository.dart';
import '../domain/usecases/add_song_to_playlist.dart';
import '../domain/usecases/create_playlist.dart';
import '../domain/usecases/load_music_library.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final deviceMusicDataSourceProvider = Provider<DeviceMusicDataSource>(
  (ref) => DeviceMusicDataSource(),
);

final musicRepositoryProvider = Provider<MusicRepository>(
  (ref) => DeviceMusicRepository(ref.watch(deviceMusicDataSourceProvider)),
);

final loadMusicLibraryProvider = Provider<LoadMusicLibrary>(
  (ref) => LoadMusicLibrary(ref.watch(musicRepositoryProvider)),
);

final playlistRepositoryProvider = Provider<PlaylistRepository>(
  (ref) => DriftPlaylistRepository(ref.watch(appDatabaseProvider)),
);

final playlistsProvider = StreamProvider((ref) {
  return ref.watch(playlistRepositoryProvider).watchPlaylists();
});

final createPlaylistProvider = Provider<CreatePlaylist>(
  (ref) => CreatePlaylist(ref.watch(playlistRepositoryProvider)),
);

final addSongToPlaylistProvider = Provider<AddSongToPlaylist>(
  (ref) => AddSongToPlaylist(ref.watch(playlistRepositoryProvider)),
);

final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});
