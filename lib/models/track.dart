class Track {
  final String id;
  final String source;
  final String title;
  final String artist;
  final String? artworkUrl;
  final String audioUrl;
  final int durationMs;
  final String? license;

  Track({
    required this.id,
    required this.source,
    required this.title,
    required this.artist,
    this.artworkUrl,
    required this.audioUrl,
    this.durationMs = 0,
    this.license,
  });

  factory Track.fromAudius(Map<String, dynamic> json) {
    return Track(
      id: json['id'].toString(),
      source: 'audius',
      title: json['title'] ?? 'Unknown',
      artist: json['user']?['name'] ?? 'Unknown artist',
      artworkUrl: json['artwork']?['480x480'],
      audioUrl: 'https://api.audius.co/v1/tracks/${json['id']}/stream?app_name=AnonymousMusic',
      durationMs: (json['duration'] ?? 0) * 1000,
      license: 'Audius',
    );
  }
}

class RadioStation {
  final String id;
  final String name;
  final String url;
  final String? favicon;
  final String? tags;

  RadioStation({required this.id, required this.name, required this.url, this.favicon, this.tags});

  factory RadioStation.fromJson(Map<String, dynamic> json) {
    return RadioStation(
      id: json['stationuuid'] ?? '',
      name: json['name'] ?? 'Unknown station',
      url: json['url_resolved'] ?? json['url'] ?? '',
      favicon: json['favicon'],
      tags: json['tags'],
    );
  }
}