import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../domain/entities/song.dart';

/// Shows compact playback controls and progress for the current song.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    super.key,
    required this.song,
    required this.player,
    required this.onTap,
    required this.onToggle,
    required this.onNext,
  });

  final Song song;
  final AudioPlayer player;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: player.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final duration = player.duration ?? Duration.zero;
        final progress = duration.inMilliseconds == 0
            ? 0.0
            : position.inMilliseconds / duration.inMilliseconds;
        return Material(
          color: const Color(0xFF24143F),
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 70,
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: QueryArtworkWidget(
                              id: song.id,
                              type: ArtworkType.AUDIO,
                              size: 300,
                              artworkWidth: 52,
                              artworkHeight: 52,
                              artworkFit: BoxFit.cover,
                              nullArtworkWidget: Container(
                                width: 52,
                                height: 52,
                                color: const Color(0xFF332A58),
                                child: const Icon(Icons.music_note_rounded),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  song.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  song.artist ?? 'Unknown artist',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: onToggle,
                            icon: Icon(
                              player.playing
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: const Color(0xFFB9A7FF),
                              size: 28,
                            ),
                          ),
                          IconButton(
                            onPressed: onNext,
                            icon: const Icon(
                              Icons.skip_next_rounded,
                              color: Color(0xFFB9A7FF),
                              size: 28,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    minHeight: 3,
                    backgroundColor: Colors.transparent,
                    color: const Color(0xFF8B5CF6),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
