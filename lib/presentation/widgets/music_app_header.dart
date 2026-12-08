import 'package:material_ui/material_ui.dart';

/// Displays the app title, library sorting action, and song search action.
class MusicAppHeader extends StatelessWidget {
  const MusicAppHeader({
    super.key,
    required this.selectedTab,
    required this.onSearch,
    required this.onSort,
  });

  final int selectedTab;
  final VoidCallback onSearch;
  final ValueChanged<String> onSort;

  @override
  Widget build(BuildContext context) {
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
          if (selectedTab == 0)
            PopupMenuButton<String>(
              icon: const Icon(Icons.sort_rounded, color: Colors.white),
              color: const Color(0xFF282044),
              onSelected: onSort,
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
            onPressed: onSearch,
            icon: const Icon(Icons.search_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
