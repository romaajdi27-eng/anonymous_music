import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../models/track.dart';

part 'database.g.dart';

@DataClassName('TrackRow')
class Tracks extends Table {
  TextColumn get id => text()();
  TextColumn get source => text()();
  TextColumn get title => text()();
  TextColumn get artist => text()();
  TextColumn get artworkUrl => text().nullable()();
  TextColumn get audioUrl => text()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  TextColumn get license => text().nullable()();
  DateTimeColumn get cachedAt => dateTime().withDefault(currentDateAndTime)();
  @override
  Set<Column> get primaryKey => {id, source};
}

class Likes extends Table {
  TextColumn get trackId => text()();
  TextColumn get source => text()();
  DateTimeColumn get likedAt => dateTime().withDefault(currentDateAndTime)();
  @override
  Set<Column> get primaryKey => {trackId, source};
}

class Playlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class PlaylistTracks extends Table {
  IntColumn get playlistId => integer().references(Playlists, #id)();
  TextColumn get trackId => text()();
  TextColumn get source => text()();
  IntColumn get position => integer()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();
  @override
  Set<Column> get primaryKey => {playlistId, trackId, source};
}

class PlayHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get trackId => text()();
  TextColumn get source => text()();
  DateTimeColumn get playedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  BoolColumn get skippedEarly => boolean().withDefault(const Constant(false))();
}

class QueueItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get trackId => text()();
  TextColumn get source => text()();
  IntColumn get position => integer()();
  TextColumn get sourceContext => text().nullable()();
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Tracks, Likes, Playlists, PlaylistTracks, PlayHistory, QueueItems, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbFolder.path, 'anonymous_music.sqlite'));
      return NativeDatabase(file);
    });
  }

  Future<List<Track>> getAllTracks() async {
    final rows = await select(tracks).get();
    return rows.map((r) => Track(
      id: r.id, source: r.source, title: r.title, artist: r.artist,
      artworkUrl: r.artworkUrl, audioUrl: r.audioUrl,
      durationMs: r.durationMs, license: r.license,
    )).toList();
  }

  Future<void> upsertTrack(Track track) async {
    await into(tracks).insertOnConflictUpdate(TracksCompanion(
      id: Value(track.id), source: Value(track.source), title: Value(track.title),
      artist: Value(track.artist), artworkUrl: Value(track.artworkUrl),
      audioUrl: Value(track.audioUrl), durationMs: Value(track.durationMs),
      license: Value(track.license),
    ));
  }

  Future<void> toggleLike(Track track) async {
    final ex = await (select(likes)
      ..where((l) => l.trackId.equals(track.id) & l.source.equals(track.source)))
      .getSingleOrNull();
    if (ex != null) {
      await (delete(likes)..where((l) => l.trackId.equals(track.id) & l.source.equals(track.source))).go();
    } else {
      await into(likes).insert(LikesCompanion.insert(trackId: track.id, source: track.source));
    }
  }
}
