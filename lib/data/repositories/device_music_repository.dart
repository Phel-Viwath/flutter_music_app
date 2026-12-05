import '../../domain/repositories/music_repository.dart';
import '../datasources/device_music_data_source.dart';

class DeviceMusicRepository implements MusicRepository {
  DeviceMusicRepository(this._dataSource);

  final DeviceMusicDataSource _dataSource;

  @override
  Future<MusicLibrary> getLibrary() => _dataSource.loadLibrary();

  @override
  Future<bool> requestLibraryPermission() => _dataSource.requestPermission();
}
