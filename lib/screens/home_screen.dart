import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'yandex_login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import 'search_screen.dart';
import 'library_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trending = ref.watch(trendingProvider);
    final player = ref.watch(audioPlayerProvider);
    return Scaffold(
      appBar: AppBar(
  title: const Text('Anonymous Music'),
  actions: [
    Consumer(
      builder: (context, ref, _) {
        final authorized = ref.watch(yandexAuthorizedProvider);
        return IconButton(
          icon: Icon(
            authorized ? Icons.cloud_done : Icons.cloud_off,
            color: authorized ? Colors.green : null,
          ),
          tooltip: authorized ? 'Яндекс Музыка подключена' : 'Войти в Яндекс Музыку',
          onPressed: authorized
              ? null
              : () async {
                  final token = await Navigator.push<String>(
                    context,
                    MaterialPageRoute(builder: (_) => const YandexLoginScreen()),
                  );
                  if (token != null) {
                    const storage = FlutterSecureStorage();
                    await storage.write(key: 'yandex_token', value: token);
                    try {
                      await ref.read(yandexServiceProvider).init(token);
                      ref.read(yandexAuthorizedProvider.notifier).state = true;
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Яндекс Музыка подключена')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Ошибка: $e')),
                        );
                      }
                    }
                  }
                },
        );
      },
    ),
  ],
),
      body: trending.when(
        data: (tracks) {
          if (tracks.isEmpty) {
            return const Center(child: Padding(padding: EdgeInsets.all(24),
              child: Text('Нет треков. Проверьте интернет.', textAlign: TextAlign.center)));
          }
          return ListView.builder(
            itemCount: tracks.length,
            itemBuilder: (_, i) {
              final t = tracks[i];
              return ListTile(
                leading: t.artworkUrl != null
                  ? Image.network(t.artworkUrl!, width: 50, height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.music_note))
                  : const Icon(Icons.music_note),
                title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(t.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
                onTap: () => playTrack(player, t),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Главная'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Поиск'),
          NavigationDestination(icon: Icon(Icons.library_music), label: 'Библиотека'),
        ],
        onDestinationSelected: (i) {
          if (i == 1) Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen()));
          else if (i == 2) Navigator.push(context, MaterialPageRoute(builder: (_) => const LibraryScreen()));
        },
      ),
    );
  }
}
