import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/storage/json_cache_store.dart';

void main() {
  late Directory tempDir;
  late JsonCacheStore store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ilckl_cache_test_');
    store = JsonCacheStore(baseDirectoryProvider: () async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('writes and reads cache atomically', () async {
    await store.write('events_list', [
      {'id': '1', 'title': 'AGM 2026'},
    ]);
    final entry = await store.read('events_list');
    expect(entry, isNotNull);
    expect(entry!.data, isA<List<dynamic>>());
    expect((entry.data as List).first['title'], 'AGM 2026');
  });

  test('returns null cleanly on corrupted cache file', () async {
    final dir = Directory('${tempDir.path}/ilckl_cache');
    await dir.create(recursive: true);
    await File('${dir.path}/broken.json').writeAsString('{not-valid-json');
    expect(await store.read('broken'), isNull);
  });

  test('clearAll deletes cached files', () async {
    await store.write('roster_ev1', {'data': []});
    await store.clearAll();
    expect(await store.read('roster_ev1'), isNull);
  });
}
