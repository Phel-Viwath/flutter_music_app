import 'package:material_ui/material_ui.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../domain/entities/song.dart';
import 'empty_state.dart';

/// Provides an in-app song search sheet and starts a selected result.
class SearchSheet extends StatefulWidget {
  const SearchSheet({super.key, required this.songs, required this.onPlay});

  final List<Song> songs;
  final ValueChanged<Song> onPlay;

  @override
  State<SearchSheet> createState() => _SearchSheetState();
}

/// Holds and applies the current search query for [SearchSheet].
class _SearchSheetState extends State<SearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final results = _query.isEmpty
        ? widget.songs
        : widget.songs.where((song) {
            final value =
                '${song.title} ${song.artist ?? ''} ${song.album ?? ''}'
                    .toLowerCase();
            return value.contains(_query.toLowerCase());
          }).toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: TextField(
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                  hintText: 'Search songs',
                  filled: true,
                  fillColor: const Color(0xFF1A0B3D),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No results found',
                      subtitle: '',
                    )
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final song = results[index];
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
                            widget.onPlay(song);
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
