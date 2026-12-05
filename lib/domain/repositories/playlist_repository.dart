import '../entities/playlist.dart';
import '../entities/song.dart';

abstract interface class PlaylistRepository {
  Stream<List<Playlist>> watchPlaylists();
  Future<void> createPlaylist(String name);
  Future<void> addSong(int playlistId, Song song);
}
