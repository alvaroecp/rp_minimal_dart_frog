//import 'dart:convert';

import 'package:rp_minimal/config.dart';

/*Map<String, dynamic> decodePayload(String jwt) {
  final payload = jwt.split('.')[1];
  final json = utf8.decode(base64Url.decode(base64Url.normalize(payload)));
  return jsonDecode(json) as Map<String, dynamic>;
}*/

String? idTokenProblem(
  Map<String, dynamic> claims,
  Config config,
  String expectedNonce,
) {
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

  if (claims['iss'] != config.issuer) return 'wrong iss';
  if (claims['aud'] != config.clientId) return 'wrong aud';
  if ((claims['exp'] as int) < now) return 'expired';
  if (claims['nonce'] != expectedNonce) return 'wrong nonce';
  return null;
}