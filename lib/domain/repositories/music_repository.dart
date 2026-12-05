import '../entities/album.dart';
import '../entities/song.dart';

class MusicLibrary {
  const MusicLibrary({required this.songs, required this.albums});

  final List<Song> songs;
  final List<Album> albums;
}

abstract interface class MusicRepository {
  Future<bool> requestLibraryPermission();
  Future<MusicLibrary> getLibrary();
}
