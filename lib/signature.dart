import 'dart:convert';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:rp_minimal/jwks.dart';

Future<Map<String, dynamic>> verifiedPayload(
  String token,
  Jwks jwks,
  Set<String> allowedAlgorithms,
) async {
  final header = _decodeHeader(token);

  final alg = header['alg'];
  if (!allowedAlgorithms.contains(alg)) {
    throw Exception('Algorithm not allowed: $alg');
  }

  final kid = header['kid'];
  if (kid is! String) {
    throw Exception('Token has no kid');
  }

  final key = await jwks.keyFor(kid);
  if (key == null) {
    throw Exception('Unknown kid: $kid');
  }

  final jwt = JWT.verify(token, JWTKey.fromJWK(key), checkHeaderType: false);
  return Map<String, dynamic>.from(jwt.payload as Map);
}

Map<String, dynamic> _decodeHeader(String token) {
  final header = token.split('.').first;
  final json = utf8.decode(base64Url.decode(base64Url.normalize(header)));
  return jsonDecode(json) as Map<String, dynamic>;
}