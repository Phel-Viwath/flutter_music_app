import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/library_controller.dart';
import '../../application/playback_controller.dart';
import '../../domain/entities/playlist.dart';
import '../../domain/entities/song.dart';
import '../widgets/empty_state.dart';
import '../widgets/song_tile.dart';

/// Displays the searchable, sorted song library and its playback state.
class MusicTab extends StatelessWidget {
  const MusicTab({
    super.key,
    required this.library,
    required this.songs,
    required this.playback,
    required this.playlists,
    required this.onPlay,
    required this.onSongMenu,
  });

  final AsyncValue<LibraryState> library;
  final List<Song> songs;
  final PlaybackState playback;
  final List<Playlist> playlists;
  final ValueChanged<Song> onPlay;
  final ValueChanged<Song> onSongMenu;

  @override
  Widget build(BuildContext context) {
    if (library.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (library.hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Unable to load music',
        subtitle: library.error.toString(),
      );
    }
    if (songs.isEmpty) {
      return const EmptyState(
        icon: Icons.library_music_outlined,
        title: 'No music found',
        subtitle: 'Add audio files to this device',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      itemCount: songs.length,
      itemBuilder: (context, index) {
        final song = songs[index];
        final isCurrent = playback.currentSong?.id == song.id;
        return SongTile(
          song: song,
          active: isCurrent,
          playing: isCurrent && playback.playing,
          onTap: () => onPlay(song),
          onMenu: () => onSongMenu(song),
        );
      },
    );
  }
}
