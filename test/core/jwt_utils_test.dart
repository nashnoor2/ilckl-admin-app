import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilckl_admin_app/core/utils/jwt_utils.dart';

String _fakeJwt(Map<String, dynamic> payload) {
  String b64(Object obj) =>
      base64Url.encode(utf8.encode(jsonEncode(obj))).replaceAll('=', '');
  return '${b64({'alg': 'ES256'})}.${b64(payload)}.sig';
}

void main() {
  test('extracts sub and email from valid unpadded base64url JWT payload', () {
    final jwt = _fakeJwt({
      'sub': '550e8400-e29b-41d4-a716-446655440000',
      'email': 'admin@ilckl.org.my',
    });
    expect(JwtUtils.extractSub(jwt), '550e8400-e29b-41d4-a716-446655440000');
    expect(JwtUtils.extractEmail(jwt), 'admin@ilckl.org.my');
  });

  test('returns null cleanly on malformed JWT strings', () {
    expect(JwtUtils.extractSub('not-a-jwt'), isNull);
    expect(JwtUtils.extractSub('a.!!!.c'), isNull);
    expect(JwtUtils.extractEmail(null), isNull);
  });
}
