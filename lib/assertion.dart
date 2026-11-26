import 'dart:convert';
import 'dart:io';

import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:rp_minimal/config.dart';
import 'package:rp_minimal/pkce.dart';

String clientAssertion(Config config) {
  final jwk = jsonDecode(File(config.privateJwkPath).readAsStringSync())
      as Map<String, dynamic>;

  final jwt = JWT(
    {
      'iss': config.clientId,
      'sub': config.clientId,
      'aud': config.issuer,
      'jti': randomString(),
    },
    header: {'kid': jwk['kid']},
  );

  return jwt.sign(
    JWTKey.fromJWK(jwk),
    algorithm: JWTAlgorithm.PS256,
    expiresIn: const Duration(seconds: 60),
  );
}