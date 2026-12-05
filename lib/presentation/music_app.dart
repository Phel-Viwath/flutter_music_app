import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:on_audio_query/on_audio_query.dart';

import '../application/library_controller.dart';
import '../application/playback_controller.dart';
import '../application/providers.dart';
import '../domain/entities/album.dart';
import '../domain/entities/playlist.dart';
import '../domain/entities/song.dart';

class MusicApp extends ConsumerStatefulWidget {
  const MusicApp({super.key});

  @override
  ConsumerState<MusicApp> createState() => _MusicAppState();
}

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
                _buildTopBar(songs),
                _buildTabs(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildMusicTab(
                        libraryAsync,
                        filteredSongs,
                        playback,
                        playlists,
                      ),
                      _buildAlbumTab(libraryAsync, albums, songs),
                      _buildPlaylistTab(playlistsAsync, playlists, songs),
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

  Widget _buildTopBar(List<Song> songs) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 8, 12, 4),
      child: Row(
        children: [
          const Icon(
            Icons.music_note_rounded,
            color: Color(0xFFB9A7FF),
            size: 28,
          ),
          const SizedBox(width: 8),
          const Text(
            'V-Music',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          if (_selectedTab == 0)
            PopupMenuButton<String>(
              icon: const Icon(Icons.sort_rounded, color: Colors.white),
              color: const Color(0xFF282044),
              onSelected: (value) =>
                  ref.read(libraryControllerProvider.notifier).sortBy(value),
              itemBuilder: (_) => ['Title', 'Artist', 'Album']
                  .map(
                    (value) => PopupMenuItem(
                      value: value,
                      child: Text(
                        value,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                  .toList(),
            ),
          IconButton(
            onPressed: () => _openSearch(songs),
            icon: const Icon(Icons.search_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TabBar(
          controller: _tabController,
          isScrollable: true,
          dividerColor: Colors.transparent,
          indicator: BoxDecoration(
            color: const Color(0xFF8B5CF6),
            borderRadius: BorderRadius.circular(20),
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          labelPadding: const EdgeInsets.symmetric(horizontal: 14),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey.shade400,
          tabs: const [
            Tab(text: '  Music  ', icon: Icon(Icons.music_note_rounded)),
            Tab(text: '  Album  ', icon: Icon(Icons.album_rounded)),
            Tab(text: '  PlayList  ', icon: Icon(Icons.queue_music_rounded)),
          ],
        ),
      ),
    );
  }

  Widget _buildMusicTab(
    AsyncValue<LibraryState> libraryAsync,
    List<Song> songs,
    PlaybackState playback,
    List<Playlist> playlists,
  ) {
    if (libraryAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (libraryAsync.hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Unable to load music',
        subtitle: libraryAsync.error.toString(),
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
          onTap: () => _playSong(song),
          onMenu: () => _showSongMenu(song, playlists),
        );
      },
    );
  }

  Widget _buildAlbumTab(
    AsyncValue<LibraryState> libraryAsync,
    List<Album> albums,
    List<Song> songs,
  ) {
    if (libraryAsync.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (libraryAsync.hasError) {
      return EmptyState(
        icon: Icons.error_outline,
        title: 'Unable to load albums',
        subtitle: libraryAsync.error.toString(),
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
        return AlbumTile(album: album, onTap: () => _openAlbum(album, songs));
      },
    );
  }

  Widget _buildPlaylistTab(
    AsyncValue<List<Playlist>> playlistsAsync,
    List<Playlist> playlists,
    List<Song> songs,
  ) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _createPlaylist,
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
                onTap: () => _openPlaylist(playlist, songs),
              ),
            ),
          ),
      ],
    );
  }
}

class MusicalBackground extends StatelessWidget {
  const MusicalBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A0B3D),
      child: const Stack(
        fit: StackFit.expand,
        children: [
          _Note(symbol: '♪', left: 0.08, top: 0.12, size: 92),
          _Note(symbol: '♫', right: 0.08, top: 0.09, size: 72),
          _Note(symbol: '♬', left: 0.05, top: 0.32, size: 62),
          _Note(symbol: '♭', right: 0.12, top: 0.30, size: 88),
          _Note(symbol: '♯', right: 0.04, top: 0.58, size: 58),
          _Note(symbol: '♩', left: 0.25, top: 0.64, size: 78),
          _Note(symbol: '𝄞', left: 0.02, bottom: 0.12, size: 64),
          _Note(symbol: '♮', right: 0.32, bottom: 0.14, size: 96),
          _Note(symbol: '♫', right: 0.02, bottom: 0.03, size: 52),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({
    required this.symbol,
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.size,
  });

  final String symbol;
  final double? left;
  final double? right;
  final double? top;
  final double? bottom;
  final double size;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    return Positioned(
      left: left == null ? null : width * left!,
      right: right == null ? null : width * right!,
      top: top == null ? null : height * top!,
      bottom: bottom == null ? null : height * bottom!,
      child: Transform.rotate(
        angle: size / 500,
        child: Text(
          symbol,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.055),
            fontSize: size,
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.white38),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }
}

class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.active,
    required this.playing,
    required this.onTap,
    required this.onMenu,
  });

  final Song song;
  final bool active;
  final bool playing;
  final VoidCallback onTap;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final textColor = active ? Colors.greenAccent : Colors.white;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: QueryArtworkWidget(
                    id: song.id,
                    type: ArtworkType.AUDIO,
                    size: 600,
                    quality: 100,
                    artworkWidth: 60,
                    artworkHeight: 60,
                    artworkFit: BoxFit.cover,
                    nullArtworkWidget: Container(
                      width: 60,
                      height: 60,
                      color: const Color(0xFF332A58),
                      child: const Icon(
                        Icons.music_note_rounded,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                ),
                if (active)
                  Positioned(
                    right: -3,
                    bottom: -3,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.greenAccent,
                      child: Icon(
                        playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 14,
                        color: Colors.black,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    song.artist ?? 'Unknown artist',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onMenu,
              icon: const Icon(Icons.more_vert_rounded, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class AlbumTile extends StatelessWidget {
  const AlbumTile({super.key, required this.album, required this.onTap});

  final Album album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.white10,
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: QueryArtworkWidget(
                  id: album.id,
                  type: ArtworkType.ALBUM,
                  size: 600,
                  quality: 100,
                  artworkFit: BoxFit.cover,
                  nullArtworkWidget: Container(
                    color: const Color(0xFF332A58),
                    child: const Icon(
                      Icons.album_rounded,
                      color: Colors.white54,
                      size: 48,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            album.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${album.songCount} ${album.songCount == 1 ? 'Song' : 'Songs'}',
            style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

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

class SearchSheet extends StatefulWidget {
  const SearchSheet({super.key, required this.songs, required this.onPlay});

  final List<Song> songs;
  final ValueChanged<Song> onPlay;

  @override
  State<SearchSheet> createState() => _SearchSheetState();
}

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
