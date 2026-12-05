class Song {
  const Song({
    required this.id,
    required this.title,
    required this.albumId,
    required this.album,
    required this.uri,
    this.artist,
    this.durationMs,
  });

  final int id;
  final String title;
  final int? albumId;
  final String? album;
  final String? uri;
  final String? artist;
  final int? durationMs;
}
