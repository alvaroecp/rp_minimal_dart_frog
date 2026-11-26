import 'package:dart_frog/dart_frog.dart';
import 'package:rp_minimal/config.dart';
import 'package:rp_minimal/pending_logins.dart';
import 'package:rp_minimal/pkce.dart';

Response onRequest(RequestContext context) {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  final config = context.read<Config>();
  final state = randomString();
  final nonce = randomString();
  final codeVerifier = randomString();

  context.read<PendingLogins>().save(
        state,
        PendingLogin(codeVerifier: codeVerifier, nonce: nonce),
      );

  final url = Uri.parse(config.authorizationEndpoint).replace(
    queryParameters: {
      'response_type': 'code',
      'client_id': config.clientId,
      'redirect_uri': config.redirectUri,
      'scope': 'openid profile email',
      'state': state,
      'nonce': nonce,
      'code_challenge': codeChallengeFor(codeVerifier),
      'code_challenge_method': 'S256',
    },
  );

  return Response(statusCode: 302, headers: {'location': url.toString()});
}