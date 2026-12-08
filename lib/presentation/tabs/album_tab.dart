import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/library_controller.dart';
import '../../domain/entities/album.dart';
import '../widgets/album_tile.dart';
import '../widgets/empty_state.dart';

/// Displays album artwork cards and reports the selected album to its owner.
class AlbumTab extends StatelessWidget {
  const AlbumTab({
    super.key,
    required this.library,
    required this.albums,
    required this.onAlbumTap,
  });

  final AsyncValue<LibraryState> library;
  final List<Album> albums;
  final ValueChanged<Album> onAlbumTap;

  @override
  Widget build(BuildContext context) {
    if (library.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (library.hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Unable to load albums',
        subtitle: library.error.toString(),
      );
    }
    if (albums.isEmpty) {
      return const EmptyState(
        icon: Icons.album_outlined,
        title: 'No albums found',
        subtitle: 'Albums from your local audio files',
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 12,
        childAspectRatio: 0.82,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) {
        final album = albums[index];
        return AlbumTile(album: album, onTap: () => onAlbumTap(album));
      },
    );
  }
}
