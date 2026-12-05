import '../repositories/playlist_repository.dart';

class CreatePlaylist {
  const CreatePlaylist(this._repository);

  final PlaylistRepository _repository;

  Future<void> call(String name) => _repository.createPlaylist(name);
}
