import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../domain/entities/song.dart';
import 'library_controller.dart';
import 'providers.dart';

class PlaybackState {
  const PlaybackState({this.currentSong, this.playing = false});

  final Song? currentSong;
  final bool playing;
}

final playbackControllerProvider =
    NotifierProvider<PlaybackController, PlaybackState>(PlaybackController.new);

class PlaybackController extends Notifier<PlaybackState> {
  AudioPlayer get _player => ref.read(audioPlayerProvider);

  @override
  PlaybackState build() {
    final subscription = _player.playingStream.listen((playing) {
      state = PlaybackState(currentSong: state.currentSong, playing: playing);
    });
    ref.onDispose(subscription.cancel);
    return const PlaybackState();
  }

  Future<void> play(Song song) async {
    state = PlaybackState(currentSong: song, playing: state.playing);
    final uri = song.uri;
    if (uri == null) return;
    await _player.setAudioSource(AudioSource.uri(Uri.parse(uri), tag: song));
    await _player.play();
  }

  Future<void> toggle() async {
    if (_player.playing) {
      await _player.pause();
    } else if (state.currentSong != null) {
      await _player.play();
    }
  }

  Future<void> skipNext() => _skip(1);

  Future<void> skipPrevious() => _skip(-1);

  Future<void> _skip(int offset) async {
    final library = ref.read(libraryControllerProvider).asData?.value;
    final songs = library?.songs ?? const <Song>[];
    final current = state.currentSong;
    if (songs.isEmpty || current == null) return;
    final index = songs.indexWhere((song) => song.id == current.id);
    final nextIndex = (index + offset + songs.length) % songs.length;
    await play(songs[nextIndex]);
  }
}
