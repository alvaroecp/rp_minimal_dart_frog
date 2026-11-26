import 'package:crypto/crypto.dart';
import 'dart:convert';
import 'dart:math';

String randomString() {
  final random = Random.secure();
  final bytes = List<int>.generate(32, (_) => random.nextInt(256));
  return base64UrlEncode(bytes).replaceAll('=', '');
}

String codeChallengeFor(String codeVerifier) {
  final digest = sha256.convert(ascii.encode(codeVerifier));
  return base64UrlEncode(digest.bytes).replaceAll('=', '');
}