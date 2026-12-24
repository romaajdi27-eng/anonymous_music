import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import '../data/database.dart';
import '../services/audius_service.dart';
import '../services/radio_service.dart';
import '../models/track.dart';
import '../services/yandex_music_service.dart';

final databaseProvider = Provider<AppDatabase>((ref) => AppDatabase());

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final audiusServiceProvider = Provider<AudiusService>(
  (ref) => AudiusService(ref.watch(httpClientProvider)));
final radioServiceProvider = Provider<RadioService>(
  (ref) => RadioService(ref.watch(httpClientProvider)));

final audioPlayerProvider = Provider<AudioPlayer>((ref) {
  final player = AudioPlayer();
  ref.onDispose(() => player.dispose());
  return player;
});

Future<void> playTrack(AudioPlayer player, Track t) async {
  await player.setAudioSource(AudioSource.uri(
    Uri.parse(t.audioUrl),
    tag: MediaItem(
      id: t.id, title: t.title, artist: t.artist,
      artUri: t.artworkUrl != null ? Uri.parse(t.artworkUrl!) : null,
    ),
  ));
  await player.play();
}

final deviceIdProvider = FutureProvider<String>((ref) async {
  const storage = FlutterSecureStorage();
  const key = 'anonymous_device_id';
  var id = await storage.read(key: key);
  if (id == null) {
    id = const Uuid().v4();
    await storage.write(key: key, value: id);
  }
  return id;
});

final trendingProvider = FutureProvider<List<Track>>((ref) async {
  return ref.watch(audiusServiceProvider).getTrending(limit: 30);
});

// --- Яндекс Музыка ---
final yandexServiceProvider = Provider<YandexMusicService>(
  (ref) => YandexMusicService(),
);

final yandexAuthorizedProvider = StateProvider<bool>((ref) => false);

final yandexSearchProvider = FutureProvider.family<List<Track>, String>(
  (ref, query) async {
    final svc = ref.watch(yandexServiceProvider);
    return svc.searchTracks(query);
  },
);
