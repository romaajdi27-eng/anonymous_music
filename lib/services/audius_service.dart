import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/track.dart';

class AudiusService {
  static const _base = 'https://api.audius.co/v1';
  final http.Client _client;
  AudiusService(this._client);

  Future<List<Track>> searchTracks(String query, {int limit = 20}) async {
    try {
      final uri = Uri.parse('$_base/tracks/search').replace(queryParameters: {
        'query': query, 'limit': '$limit', 'app_name': 'AnonymousMusic',
      });
      final res = await _client.get(uri);
      if (res.statusCode != 200) return [];
      final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final data = body['data'] as List<dynamic>? ?? [];
      return data.map((j) => Track.fromAudius(j as Map<String, dynamic>)).toList();
    } catch (_) { return []; }
  }

  Future<List<Track>> getTrending({int limit = 20}) async {
    try {
      final uri = Uri.parse('$_base/tracks/trending').replace(queryParameters: {
        'limit': '$limit', 'app_name': 'AnonymousMusic',
      });
      final res = await _client.get(uri);
      if (res.statusCode != 200) return [];
      final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final data = body['data'] as List<dynamic>? ?? [];
      return data.map((j) => Track.fromAudius(j as Map<String, dynamic>)).toList();
    } catch (_) { return []; }
  }
}