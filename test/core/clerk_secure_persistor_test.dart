import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/storage/clerk_secure_persistor.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  test('ClerkSecurePersistor encodes JSON maps/strings and deletes keys',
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

    await persistor.write<Map<String, dynamic>>('client', {'id': 'cli_1'});
    final readBack = await persistor.read<Map<String, dynamic>>('client');
    expect(readBack?['id'], 'cli_1');

    await persistor.write<String>('jwt', 'tok_abc');
    expect(await persistor.read<String>('jwt'), 'tok_abc');

    await persistor.delete('client');
    expect(await persistor.read<Map<String, dynamic>>('client'), isNull);
  });
}
