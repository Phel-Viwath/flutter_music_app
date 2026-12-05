import '../entities/song.dart';
import '../repositories/playlist_repository.dart';

class AddSongToPlaylist {
  const AddSongToPlaylist(this._repository);

  final PlaylistRepository _repository;

  Future<void> call(int playlistId, Song song) =>
      _repository.addSong(playlistId, song);
}
