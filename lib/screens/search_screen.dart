import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../models/track.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  List<Track> _results = [];
  List<RadioStation> _stations = [];
  bool _loading = false;

  Future<void> _search() async {
    final q = _controller.text.trim();
    if (q.isEmpty) return;
    final audiusTracks = await ref.read(audiusServiceProvider).searchTracks(q);
final stations = await ref.read(radioServiceProvider).searchStations(q);

List<Track> yandexTracks = [];
if (ref.read(yandexAuthorizedProvider)) {
  yandexTracks = await ref.read(yandexServiceProvider).searchTracks(q);
}

final tracks = [...yandexTracks, ...audiusTracks];
    if (!mounted) return;
    setState(() { _results = tracks; _stations = stations; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(audioPlayerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Поиск')),
      body: Column(
        children: [
          Padding(padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Трек, артист или радио',
                suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: _search),
              ),
              onSubmitted: (_) => _search(),
            )),
          if (_loading) const LinearProgressIndicator(),
          Expanded(child: ListView(children: [
            if (_results.isNotEmpty) const Padding(padding: EdgeInsets.all(8.0),
              child: Text('Треки Audius', style: TextStyle(fontWeight: FontWeight.bold))),
            ..._results.map((t) => ListTile(
              title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(t.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => playTrack(player, t))),
            if (_stations.isNotEmpty) const Padding(padding: EdgeInsets.all(8.0),
              child: Text('Радиостанции', style: TextStyle(fontWeight: FontWeight.bold))),
            ..._stations.map((s) => ListTile(
              title: Text(s.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(s.tags ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
              onTap: () => playTrack(player, Track(
                id: s.id, source: 'radio', title: s.name,
                artist: 'Radio', audioUrl: s.url)))),
          ])),
        ],
      ),
    );
  }
}
