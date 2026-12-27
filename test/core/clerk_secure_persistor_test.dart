import 'dart:async';

import 'package:clerk_auth/clerk_auth.dart' show Persistor;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/storage/clerk_secure_persistor.dart';
import 'package:ilckl_admin_app/features/setup/data/clerk_event_auth_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

class _FakePersistor implements Persistor {
  final Map<String, Object?> store = {};

  @override
  Future<void> initialize() async {}

  @override
  void terminate() {}

  @override
  FutureOr<T?> read<T>(String key) {
    final val = store[key];
    return val is T ? val : null;
  }

  @override
  FutureOr<void> write<T>(String key, T value) {
    store[key] = value;
  }

  @override
  FutureOr<void> delete(String key) {
    store.remove(key);
  }
}

void main() {
  test('ClerkSecurePersistor encodes JSON maps/strings, untyped reads, and deletes',
      () async {
    final storage = _MockSecureStorage();
    final data = <String, String>{};

    when(() => storage.write(key: any(named: 'key'), value: any(named: 'value')))
        .thenAnswer((inv) async {
      final k = inv.namedArguments[#key] as String;
      final v = inv.namedArguments[#value] as String?;
      if (v != null) data[k] = v;
    });
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((inv) async => data[inv.namedArguments[#key] as String]);
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((inv) async {
      data.remove(inv.namedArguments[#key] as String);
    });

    final persistor = ClerkSecurePersistor(storage);

    await persistor.write(r'$client', {'id': 'cli_1'});
    final untyped = await persistor.read(r'$client');
    expect(untyped, isA<Map<String, dynamic>>());
    expect((untyped as Map<String, dynamic>)['id'], 'cli_1');

    await persistor.write<String>('jwt', 'tok_abc');
    expect(await persistor.read<String>('jwt'), 'tok_abc');

    await persistor.delete(r'$client');
    expect(await persistor.read<Map<String, dynamic>>(r'$client'), isNull);
  });

  test('hasPersistedClient checks r\$client (clerk_auth internal key), not client',
      () async {
    final persistor = _FakePersistor();
    final service = ClerkEventAuthService(persistor);

    // Wrong key alone must not falsely report a persisted session.
    persistor.store['client'] = {'id': 'wrong'};
    expect(await service.hasPersistedClient(), isFalse);

    // Exact clerk_auth key r'$client' must be detected.
    persistor.store[r'$client'] = {'id': 'cli_real'};
    expect(await service.hasPersistedClient(), isTrue);
  });
}
