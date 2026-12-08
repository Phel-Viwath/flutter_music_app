import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/library_controller.dart';
import '../application/playback_controller.dart';
import '../application/providers.dart';
import '../domain/entities/album.dart';
import '../domain/entities/playlist.dart';
import '../domain/entities/song.dart';
import 'tabs/album_tab.dart';
import 'tabs/music_tab.dart';
import 'tabs/playlist_tab.dart';
import 'widgets/library_songs_sheet.dart';
import 'widgets/mini_player.dart';
import 'widgets/musical_background.dart';
import 'widgets/music_app_header.dart';
import 'widgets/music_app_tab_bar.dart';
import 'widgets/player_sheet.dart';
import 'widgets/search_sheet.dart';

/// Coordinates music library views, playback, and playlist interactions.
class MusicApp extends ConsumerStatefulWidget {
  const MusicApp({super.key});

  @override
  ConsumerState<MusicApp> createState() => _MusicAppState();
}

/// Owns the screen's tab state and connects presentation actions to providers.
class _MusicAppState extends ConsumerState<MusicApp>
    with TickerProviderStateMixin {
  late final TabController _tabController;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) {
        setState(() => _selectedTab = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _playSong(Song song) async {
    try {
      await ref.read(playbackControllerProvider.notifier).play(song);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to play this audio file: $error')),
      );
    }
  }

  Future<void> _createPlaylist() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF282044),
        title: const Text('New Playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    try {
      await ref.read(createPlaylistProvider).call(name);
    } catch (error) {
      _showError('Unable to create playlist: $error');
    }
  }

  void _openSearch(List<Song> songs) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF100820),
      builder: (_) => SearchSheet(songs: songs, onPlay: _playSong),
    );
  }

  void _openAlbum(Album album, List<Song> songs) {
    final albumSongs = songs.where((song) => song.albumId == album.id).toList()
      ..sort((a, b) => a.title.compareTo(b.title));
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A0B3D),
      builder: (_) => LibrarySongsSheet(
        title: album.name,
        songs: albumSongs,
        onPlay: _playSong,
      ),
    );
  }

  void _openPlaylist(Playlist playlist, List<Song> allSongs) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A0B3D),
      builder: (sheetContext) {
        var songs = List<Song>.of(playlist.songs);
        return StatefulBuilder(
          builder: (context, setSheetState) => LibrarySongsSheet(
            title: playlist.name,
            songs: songs,
            onPlay: _playSong,
            onAdd: songs.length < allSongs.length
                ? () async {
                    final selected = await showDialog<Song>(
                      context: context,
                      builder: (_) => SimpleDialog(
                        backgroundColor: const Color(0xFF282044),
                        title: const Text('Add to playlist'),
                        children: allSongs
                            .where(
                              (song) => !songs.any(
                                (existing) => existing.id == song.id,
                              ),
                            )
                            .map(
                              (song) => SimpleDialogOption(
                                onPressed: () => Navigator.pop(context, song),
                                child: Text(song.title),
                              ),
                            )
                            .toList(),
                      ),
                    );
                    if (selected == null) return;
                    try {
                      await ref
                          .read(addSongToPlaylistProvider)
                          .call(playlist.id, selected);
                      setSheetState(() => songs = [...songs, selected]);
                    } catch (error) {
                      _showError('Unable to add song: $error');
                    }
                  }
                : null,
          ),
        );
      },
    );
  }

  void _showSongMenu(Song song, List<Playlist> playlists) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF282044),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.play_arrow_rounded),
              title: const Text('Play'),
              onTap: () {
                Navigator.pop(context);
                _playSong(song);
              },
            ),
            if (playlists.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.playlist_add_rounded),
                title: const Text('Add to playlist'),
                onTap: () {
                  Navigator.pop(context);
                  _showPlaylistPicker(song, playlists);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPlaylistPicker(Song song, List<Playlist> playlists) async {
    final playlist = await showDialog<Playlist>(
      context: context,
      builder: (_) => SimpleDialog(
        backgroundColor: const Color(0xFF282044),
        title: const Text('Choose playlist'),
        children: playlists
            .map(
              (item) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, item),
                child: Text(item.name),
              ),
            )
            .toList(),
      ),
    );
    if (playlist == null ||
        playlist.songs.any((existing) => existing.id == song.id)) {
      return;
    }
    try {
      await ref.read(addSongToPlaylistProvider).call(playlist.id, song);
    } catch (error) {
      _showError('Unable to add song: $error');
    }
  }

  void _openFullPlayer(Song song) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: false,
      barrierColor: Colors.black54,
      backgroundColor: const Color(0xFF1A0B3D),
      shape: const RoundedRectangleBorder(),
      builder: (_) => PlayerSheet(
        song: song,
        player: ref.read(audioPlayerProvider),
        onPrevious: () =>
            ref.read(playbackControllerProvider.notifier).skipPrevious(),
        onNext: () => ref.read(playbackControllerProvider.notifier).skipNext(),
        onToggle: () => ref.read(playbackControllerProvider.notifier).toggle(),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final libraryAsync = ref.watch(libraryControllerProvider);
    final library = libraryAsync.asData?.value;
    final songs = library?.songs ?? const <Song>[];
    final albums = library?.albums ?? const <Album>[];
    final filteredSongs = library?.filteredSongs ?? const <Song>[];
    final playback = ref.watch(playbackControllerProvider);
    final playlistsAsync = ref.watch(playlistsProvider);
    final playlists = playlistsAsync.asData?.value ?? const <Playlist>[];
    final player = ref.watch(audioPlayerProvider);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const MusicalBackground(),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                MusicAppHeader(
                  selectedTab: _selectedTab,
                  onSearch: () => _openSearch(songs),
                  onSort: (field) => ref
                      .read(libraryControllerProvider.notifier)
                      .sortBy(field),
                ),
                MusicAppTabBar(controller: _tabController),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      MusicTab(
                        library: libraryAsync,
                        songs: filteredSongs,
                        playback: playback,
                        playlists: playlists,
                        onPlay: _playSong,
                        onSongMenu: (song) => _showSongMenu(song, playlists),
                      ),
                      AlbumTab(
                        library: libraryAsync,
                        albums: albums,
                        onAlbumTap: (album) => _openAlbum(album, songs),
                      ),
                      PlaylistTab(
                        playlistsAsync: playlistsAsync,
                        playlists: playlists,
                        onCreatePlaylist: _createPlaylist,
                        onPlaylistTap: (playlist) =>
                            _openPlaylist(playlist, songs),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: playback.currentSong == null
          ? null
          : MiniPlayer(
              song: playback.currentSong!,
              player: player,
              onTap: () => _openFullPlayer(playback.currentSong!),
              onToggle: () =>
                  ref.read(playbackControllerProvider.notifier).toggle(),
              onNext: () =>
                  ref.read(playbackControllerProvider.notifier).skipNext(),
            ),
    );
  }
}
