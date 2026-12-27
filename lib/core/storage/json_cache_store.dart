import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class CacheEntry {
  const CacheEntry({required this.cachedAt, required this.data});

  final DateTime cachedAt;
  final Object? data;
}

/// Atomic file-backed read-only JSON cache (temp file + rename).
/// Used for offline events & roster browsing during brief venue Wi-Fi drops.
class JsonCacheStore {
  JsonCacheStore({Future<Directory> Function()? baseDirectoryProvider})
      : _baseDirectoryProvider = baseDirectoryProvider ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _baseDirectoryProvider;

  Future<Directory> _cacheDir() async {
    final root = await _baseDirectoryProvider();
    final dir = Directory('${root.path}/ilckl_cache');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  String _sanitizeKey(String key) =>
      key.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');

  Future<File> _fileFor(String key) async {
    final dir = await _cacheDir();
    return File('${dir.path}/${_sanitizeKey(key)}.json');
  }

  Future<void> write(String key, Object? data) async {
    final file = await _fileFor(key);
    final temp = File('${file.path}.tmp');
    final payload = jsonEncode({
      'cached_at': DateTime.now().toUtc().toIso8601String(),
      'data': data,
    });
    await temp.writeAsString(payload, flush: true);
    if (await file.exists()) {
      await file.delete();
    }
    await temp.rename(file.path);
  }

  Future<CacheEntry?> read(String key) async {
    try {
      final file = await _fileFor(key);
      if (!await file.exists()) return null;
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final cachedAt = DateTime.tryParse(decoded['cached_at']?.toString() ?? '');
      if (cachedAt == null) return null;
      return CacheEntry(cachedAt: cachedAt, data: decoded['data']);
    } catch (_) {
      // Gracefully recover from corrupted cache files.
      return null;
    }
  }

  Future<DateTime?> lastGlobalUpdate() async {
    try {
      final dir = await _cacheDir();
      if (!await dir.exists()) return null;
      DateTime? latest;
      await for (final entity in dir.list()) {
        if (entity is File && entity.path.endsWith('.json')) {
          final stat = await entity.stat();
          if (latest == null || stat.modified.isAfter(latest)) {
            latest = stat.modified;
          }
        }
      }
      return latest;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAll() async {
    try {
      final dir = await _cacheDir();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {
      // Best effort.
    }
  }
}
