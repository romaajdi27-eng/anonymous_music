import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/track.dart';

class RadioService {
  static const _base = 'https://de1.api.radio-browser.info/json/stations/search';
  final http.Client _client;
  RadioService(this._client);

  Future<List<RadioStation>> searchStations(String query, {int limit = 30}) async {
    try {
      final uri = Uri.parse(_base).replace(queryParameters: {
        'name': query, 'limit': '$limit', 'hidebroken': 'true',
      });
      final res = await _client.get(uri, headers: {'User-Agent': 'AnonymousMusic/1.0'});
      if (res.statusCode != 200) return [];
      final data = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
      return data.map((j) => RadioStation.fromJson(j as Map<String, dynamic>)).toList();
    } catch (_) { return []; }
  }
}