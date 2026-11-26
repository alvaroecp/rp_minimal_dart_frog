import 'dart:io';

class Config {

  final String clientId;
  final String redirectUri;
  final String issuer;
  final String privateJwkPath;
  
  String get authorizationEndpoint => '$issuer/oauth2/authorize';
  String get tokenEndpoint => '$issuer/oauth2/token';
  String get userinfoEndpoint => '$issuer/oauth2/userinfo';
  String get jwksEndpoint => '$issuer/oauth2/jwks';

  Config({
    required this.clientId,
    required this.redirectUri,
    required this.issuer,
    required this.privateJwkPath,
  });

  factory Config.load() {
    final home = Platform.environment['HOME'];
    final path = Platform.environment['RP_ENV'] ?? '$home/rp-app/rp.env';
    final values = <String, String>{};

    for (final line in File(path).readAsLinesSync()) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final index = trimmed.indexOf('=');
      if (index < 0) continue;
      values[trimmed.substring(0, index).trim()] = trimmed.substring(index + 1).trim();
    }

    return Config(
      clientId: values['CLIENT_ID']!,
      redirectUri: values['REDIRECT_URI']!,
      issuer: values['ISSUER']!,
      privateJwkPath: values['PRIVATE_JWK_PATH']!,
    );
  }
}