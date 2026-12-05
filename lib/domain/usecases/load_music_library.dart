import '../repositories/music_repository.dart';

class LoadMusicLibrary {
  const LoadMusicLibrary(this._repository);

  final MusicRepository _repository;

  Future<MusicLibrary?> call() async {
    if (!await _repository.requestLibraryPermission()) return null;
    return _repository.getLibrary();
  }
}
