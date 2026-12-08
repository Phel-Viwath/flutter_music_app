import 'package:material_ui/material_ui.dart';

/// Renders the app's primary Music, Album, and PlayList navigation tabs.
class MusicAppTabBar extends StatelessWidget {
  const MusicAppTabBar({super.key, required this.controller});

  final TabController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TabBar(
          controller: controller,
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
}
