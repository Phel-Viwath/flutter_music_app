import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/album.dart';
import '../domain/entities/song.dart';
import 'providers.dart';

class LibraryState {
  const LibraryState({
    required this.songs,
    required this.filteredSongs,
    required this.albums,
    required this.permissionGranted,
  });

  final List<Song> songs;
  final List<Song> filteredSongs;
  final List<Album> albums;
  final bool permissionGranted;

  LibraryState sortBy(String field) {
    final sorted = List<Song>.of(songs);
    sorted.sort((a, b) {
      if (field == 'Artist') {
        return (a.artist ?? '').compareTo(b.artist ?? '');
      }
      if (field == 'Album') {
        return (a.album ?? '').compareTo(b.album ?? '');
      }
      return a.title.compareTo(b.title);
    });
    return LibraryState(
      songs: songs,
      filteredSongs: sorted,
      albums: albums,
      permissionGranted: permissionGranted,
    );
  }
}

final libraryControllerProvider =
    AsyncNotifierProvider<LibraryController, LibraryState>(
      LibraryController.new,
    );

class LibraryController extends AsyncNotifier<LibraryState> {
  @override
  Future<LibraryState> build() async {
    final library = await ref.read(loadMusicLibraryProvider)();
    if (library == null) {
      return const LibraryState(
        songs: [],
        filteredSongs: [],
        albums: [],
        permissionGranted: false,
      );
    }
    return LibraryState(
      songs: library.songs,
      filteredSongs: library.songs,
      albums: library.albums,
      permissionGranted: true,
    );
  }

  void sortBy(String field) {
    final current = state.asData?.value;
    if (current != null) state = AsyncData(current.sortBy(field));
  }
}
