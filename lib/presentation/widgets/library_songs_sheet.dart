import 'package:material_ui/material_ui.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../domain/entities/song.dart';
import 'empty_state.dart';

/// Lists songs in an album or playlist and optionally exposes an add action.
class LibrarySongsSheet extends StatelessWidget {
  const LibrarySongsSheet({
    super.key,
    required this.title,
    required this.songs,
    required this.onPlay,
    this.onAdd,
  });

  final String title;
  final List<Song> songs;
  final ValueChanged<Song> onPlay;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.82,
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white38,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (onAdd != null)
                    IconButton(
                      onPressed: onAdd,
                      icon: const Icon(Icons.add_rounded),
                    ),
                ],
              ),
            ),
            Expanded(
              child: songs.isEmpty
                  ? const EmptyState(
                      icon: Icons.music_note_outlined,
                      title: 'No songs',
                      subtitle: '',
                    )
                  : ListView.builder(
                      itemCount: songs.length,
                      itemBuilder: (context, index) {
                        final song = songs[index];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: QueryArtworkWidget(
                              id: song.id,
                              type: ArtworkType.AUDIO,
                              size: 300,
                              artworkWidth: 48,
                              artworkHeight: 48,
                              nullArtworkWidget: const SizedBox(
                                width: 48,
                                height: 48,
                                child: Icon(Icons.music_note_rounded),
                              ),
                            ),
                          ),
                          title: Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(song.artist ?? 'Unknown artist'),
                          onTap: () {
                            Navigator.pop(context);
                            onPlay(song);
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
