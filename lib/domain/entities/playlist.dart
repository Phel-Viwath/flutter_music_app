import 'song.dart';

class Playlist {
  const Playlist({required this.id, required this.name, required this.songs});

  final int id;
  final String name;
  final List<Song> songs;
}
