import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Библиотека')),
      body: FutureBuilder(
        future: db.getAllTracks(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final tracks = snapshot.data!;
          if (tracks.isEmpty) {
            return const Center(child: Padding(padding: EdgeInsets.all(24),
              child: Text('Пока нет сохранённых треков.', textAlign: TextAlign.center)));
          }
          return ListView.builder(
            itemCount: tracks.length,
            itemBuilder: (_, i) => ListTile(
              title: Text(tracks[i].title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(tracks[i].artist, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          );
        },
      ),
    );
  }
}