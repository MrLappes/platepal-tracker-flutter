import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../models/showcase_post.dart';
import '../storage/database_service.dart';

/// Local tables of the community: the last feed page, blocked authors and
/// which posts were imported as which dish. Nothing here leaves the device.
class CommunityStore {
  CommunityStore({Future<Database> Function()? database})
    : _database = database ?? (() => DatabaseService.instance.database);

  final Future<Database> Function() _database;

  /// Replaces the cached feed with [posts], keeping their order.
  Future<void> cacheFeed(List<ShowcasePost> posts) async {
    final db = await _database();
    await db.transaction((txn) async {
      await txn.delete('showcase_cache');
      final batch = txn.batch();
      for (var i = 0; i < posts.length; i++) {
        batch.insert('showcase_cache', {
          'id': posts[i].id,
          'json': jsonEncode(posts[i].toJson()),
          'position': i,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await batch.commit(noResult: true);
    });
  }

  /// Forgets the cached feed (leaving the community).
  Future<void> clearFeed() async {
    final db = await _database();
    await db.delete('showcase_cache');
  }

  /// The cached feed in its original order. A row that no longer parses
  /// (older app version, damaged data) is skipped.
  Future<List<ShowcasePost>> cachedFeed() async {
    final db = await _database();
    final rows = await db.query('showcase_cache', orderBy: 'position ASC');
    final posts = <ShowcasePost>[];
    for (final row in rows) {
      try {
        posts.add(ShowcasePost.fromJson(jsonDecode('${row['json']}')));
      } on Object {
        continue;
      }
    }
    return posts;
  }

  Future<void> blockAuthor(String publicId, String name) async {
    final db = await _database();
    await db.insert('blocked_authors', {
      'public_id': publicId,
      'name': name,
      'blocked_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> unblockAuthor(String publicId) async {
    final db = await _database();
    await db.delete(
      'blocked_authors',
      where: 'public_id = ?',
      whereArgs: [publicId],
    );
  }

  Future<Set<String>> blockedAuthors() async {
    final db = await _database();
    final rows = await db.query('blocked_authors', columns: ['public_id']);
    return {for (final row in rows) '${row['public_id']}'};
  }

  /// Remembers that [postId] became the local dish [dishId].
  Future<void> recordImport(String postId, String dishId) async {
    final db = await _database();
    await db.insert('imported_posts', {
      'post_id': postId,
      'dish_id': dishId,
      'imported_at': DateTime.now().toUtc().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<String?> importedDishId(String postId) async {
    final db = await _database();
    final rows = await db.query(
      'imported_posts',
      columns: ['dish_id'],
      where: 'post_id = ?',
      whereArgs: [postId],
    );
    return rows.isEmpty ? null : '${rows.first['dish_id']}';
  }
}
