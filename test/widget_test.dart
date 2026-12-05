import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:music_app/application/library_controller.dart';
import 'package:music_app/application/providers.dart';
import 'package:music_app/main.dart';
import 'package:music_app/domain/entities/album.dart';
import 'package:music_app/domain/entities/playlist.dart';
import 'package:music_app/domain/entities/song.dart';
import 'package:music_app/domain/repositories/playlist_repository.dart';

void main() {
  testWidgets('Music app builds', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          libraryControllerProvider.overrideWith(_TestLibraryController.new),
          playlistRepositoryProvider.overrideWith(
            (ref) => _EmptyPlaylistRepository(),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('V-Music'), findsOneWidget);
  });
}

class _TestLibraryController extends LibraryController {
  @override
  Future<LibraryState> build() async => const LibraryState(
    songs: <Song>[],
    filteredSongs: <Song>[],
    albums: <Album>[],
    permissionGranted: true,
  );
}

class _EmptyPlaylistRepository implements PlaylistRepository {
  @override
  Future<void> addSong(int playlistId, Song song) async {}

  @override
  Future<void> createPlaylist(String name) async {}

  @override
  Stream<List<Playlist>> watchPlaylists() => Stream.value(const []);
}
