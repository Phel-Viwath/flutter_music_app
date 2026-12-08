import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../../domain/entities/song.dart';

/// Presents expanded playback controls and track progress in a bottom sheet.
class PlayerSheet extends StatefulWidget {
  const PlayerSheet({
    super.key,
    required this.song,
    required this.player,
    required this.onPrevious,
    required this.onNext,
    required this.onToggle,
  });

  final Song song;
  final AudioPlayer player;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onToggle;

  @override
  State<PlayerSheet> createState() => _PlayerSheetState();
}

/// Manages loop-mode selection and playback details for [PlayerSheet].
class _PlayerSheetState extends State<PlayerSheet> {
  LoopMode _loopMode = LoopMode.off;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3A1C64), Color(0xFF1A0B3D)],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: QueryArtworkWidget(
                          id: widget.song.id,
                          type: ArtworkType.AUDIO,
                          size: 1000,
                          quality: 100,
                          artworkFit: BoxFit.cover,
                          nullArtworkWidget: Container(
                            color: const Color(0xFF332A58),
                            child: const Icon(
                              Icons.music_note_rounded,
                              size: 120,
                              color: Colors.white38,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      widget.song.title,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.song.artist ?? 'Unknown artist',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade300,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    StreamBuilder<Duration>(
                      stream: widget.player.positionStream,
                      builder: (context, positionSnapshot) {
                        final position = positionSnapshot.data ?? Duration.zero;
                        final duration =
                            widget.player.duration ?? Duration.zero;
                        final max = duration.inMilliseconds.toDouble().clamp(
                          1.0,
                          double.infinity,
                        );
                        return Column(
                          children: [
                            Slider(
                              value: position.inMilliseconds.toDouble().clamp(
                                0.0,
                                max,
                              ),
                              max: max,
                              activeColor: Colors.white,
                              inactiveColor: Colors.white24,
                              onChanged: (value) => widget.player.seek(
                                Duration(milliseconds: value.round()),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(position),
                                  style: const TextStyle(color: Colors.white70),
                                ),
                                Text(
                                  _formatDuration(duration),
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _loopMode = _loopMode == LoopMode.off
                                  ? LoopMode.all
                                  : _loopMode == LoopMode.all
                                  ? LoopMode.one
                                  : LoopMode.off;
                            });
                            widget.player.setLoopMode(_loopMode);
                          },
                          icon: Icon(
                            _loopMode == LoopMode.one
                                ? Icons.repeat_one_rounded
                                : Icons.repeat_rounded,
                            color: _loopMode == LoopMode.off
                                ? Colors.white70
                                : Colors.greenAccent,
                          ),
                        ),
                        IconButton(
                          onPressed: widget.onPrevious,
                          icon: const Icon(
                            Icons.skip_previous_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                        StreamBuilder<bool>(
                          stream: widget.player.playingStream,
                          builder: (context, snapshot) {
                            final playing =
                                snapshot.data ?? widget.player.playing;
                            return IconButton(
                              onPressed: widget.onToggle,
                              icon: Icon(
                                playing
                                    ? Icons.pause_circle_filled_rounded
                                    : Icons.play_circle_fill_rounded,
                                color: Colors.white,
                                size: 68,
                              ),
                            );
                          },
                        ),
                        IconButton(
                          onPressed: widget.onNext,
                          icon: const Icon(
                            Icons.skip_next_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                        const SizedBox(width: 48),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
