import 'package:yandex_music/yandex_music.dart' hide Track;
import '../models/track.dart';

class YandexMusicService {
  YandexMusic? _ym;

  bool get isAuthorized => _ym != null;

  Future<void> init(String token) async {
    final ym = YandexMusic(token: token);
    await ym.init();
    _ym = ym;
  }

  Future<List<Track>> searchTracks(String query, {int limit = 20}) async {
    if (_ym == null) return [];
    try {
      final searchResult = await _ym!.search.search(query);
      final tracks = searchResult.tracks ?? [];

      final out = <Track>[];
      for (final t in tracks.take(limit)) {
        // В версии 1.2.2 прямые ссылки скрыты, но аудио можно получить
        // через метод tracks.download(), который возвращает байты.
        // Для потокового воспроизведения потребуется отдельная реализация.
        out.add(Track(
          id: '${t.id}',
          source: 'yandex',
          title: t.title ?? 'Unknown',
          artist: t.artists?.map((a) => a.name).whereType<String>().join(', ') ?? 'Unknown',
          artworkUrl: t.coverUri != null ? 'https://${t.coverUri}600x600' : null,
          // Временная заглушка: потоковый URL недоступен напрямую.
          // Приложение сможет отобразить трек, но не воспроизвести его.
          audioUrl: '',
          durationMs: t.durationMs ?? 0,
          license: 'Yandex Music',
        ));
      }
      return out;
    } catch (_) {
      return [];
    }
  }
}
