import 'package:yandex_music/yandex_music.dart';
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
      final result = await _ym!.search.search(query);
      final tracks = result.tracks?.results ?? [];
      final out = <Track>[];
      for (final t in tracks.take(limit)) {
        final downloadInfo = await _ym!.tracks.getDownloadInfo(t.id as int);
        final url = downloadInfo?.downloadInfo?.first?.directLink;
        if (url == null || url.isEmpty) continue;
        out.add(Track(
          id: '${t.id}',
          source: 'yandex',
          title: t.title ?? 'Unknown',
          artist: (t.artists?.map((a) => a.name).whereType<String>().join(', ')) ?? 'Unknown',
          artworkUrl: t.coverUri != null ? 'https://${t.coverUri}600x600' : null,
          audioUrl: url,
          durationMs: (t.durationMs ?? 0),
          license: 'Yandex Music',
        ));
      }
      return out;
    } catch (_) {
      return [];
    }
  }
}
