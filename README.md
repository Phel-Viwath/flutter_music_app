# V-Music

A Flutter music application for Android and iOS.

## Architecture

The app is organized into Clean Architecture layers:

- `lib/domain`: entities, repository contracts, and use cases.
- `lib/data`: device-library integration and the Drift-backed playlist
  repository.
- `lib/application`: Riverpod providers and controllers for library and
  playback state.
- `lib/presentation`: the music library, playlist, search, and player UI.

Drift stores playlists and their song metadata locally. Device audio files
remain in the device media library and are discovered through `on_audio_query`.

After changing Drift tables, regenerate the database implementation with:

```shell
dart run build_runner build
```
