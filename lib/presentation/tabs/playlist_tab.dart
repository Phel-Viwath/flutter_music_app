import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/playlist.dart';
import '../widgets/empty_state.dart';

/// Shows playlist creation, loading/error states, and the available playlists.
class PlaylistTab extends StatelessWidget {
  const PlaylistTab({
    super.key,
    required this.playlistsAsync,
    required this.playlists,
    required this.onCreatePlaylist,
    required this.onPlaylistTap,
  });

  final AsyncValue<List<Playlist>> playlistsAsync;
  final List<Playlist> playlists;
  final VoidCallback onCreatePlaylist;
  final ValueChanged<Playlist> onPlaylistTap;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onCreatePlaylist,
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.35),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text(
              'New Playlist',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        if (playlistsAsync.hasError)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: EmptyState(
              icon: Icons.error_outline,
              title: 'Unable to load playlists',
              subtitle: playlistsAsync.error.toString(),
            ),
          )
        else if (playlistsAsync.isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (playlists.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 80),
            child: EmptyState(
              icon: Icons.queue_music_outlined,
              title: 'No playlists yet',
              subtitle: 'Create a playlist to organize your music',
            ),
          )
        else
          ...playlists.map(
            (playlist) => Card(
              color: Colors.white.withValues(alpha: 0.06),
              margin: const EdgeInsets.only(top: 10),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF8B5CF6),
                  child: Icon(Icons.queue_music_rounded),
                ),
                title: Text(
                  playlist.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${playlist.songs.length} songs',
                  style: TextStyle(color: Colors.grey.shade400),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => onPlaylistTap(playlist),
              ),
            ),
          ),
      ],
    );
  }
}
