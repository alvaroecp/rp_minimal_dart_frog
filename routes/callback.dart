import 'dart:convert';

import 'package:dart_frog/dart_frog.dart';
import 'package:http/http.dart' as http;
import 'package:rp_minimal/assertion.dart';
import 'package:rp_minimal/config.dart';
import 'package:rp_minimal/id_token.dart';
import 'package:rp_minimal/page.dart';
import 'package:rp_minimal/pending_logins.dart';
import 'package:rp_minimal/jwks.dart';
import 'package:rp_minimal/signature.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  final params = context.request.uri.queryParameters;
  final error = params['error'];
  final code = params['code'];
  final state = params['state'];

  if (error != null) {
    if (state != null) context.read<PendingLogins>().take(state);
    return Response(
      statusCode: 400,
      body: 'Sign-in failed: $error ${params['error_description'] ?? ''}',
    );
  }

  if (code == null || state == null) {
    return Response(statusCode: 400, body: 'Missing code or state');
  }

  final pending = context.read<PendingLogins>().take(state);
  if (pending == null) {
    return Response(statusCode: 400, body: 'Unknown or already used state');
  }

  final config = context.read<Config>();

  try {
    final tokenResponse = await http.post(
      Uri.parse(config.tokenEndpoint),
      body: {
        'grant_type': 'authorization_code',
        'code': code,
        'redirect_uri': config.redirectUri,
        'code_verifier': pending.codeVerifier,
        'client_id': config.clientId,
        'client_assertion_type':
            'urn:ietf:params:oauth:client-assertion-type:jwt-bearer',
        'client_assertion': clientAssertion(config),
      },
    );

    if (tokenResponse.statusCode != 200) {
      return Response(
        statusCode: 502,
        body: 'Token exchange failed: ${tokenResponse.body}',
      );
    }

    final tokens = jsonDecode(tokenResponse.body) as Map<String, dynamic>;
    // final claims = decodePayload(tokens['id_token'] as String);
    final jwks = context.read<Jwks>();
    final claims = await verifiedPayload(
      tokens['id_token'] as String,
      jwks,
      {'PS256'},
    );

    final problem = idTokenProblem(claims, config, pending.nonce);
    if (problem != null) {
      return Response(statusCode: 502, body: 'Invalid id_token: $problem');
    }

    final userinfoResponse = await http.get(
      Uri.parse(config.userinfoEndpoint),
      headers: {'authorization': 'Bearer ${tokens['access_token']}'},
    );

    if (userinfoResponse.statusCode != 200) {
      return Response(
        statusCode: 502,
        body: 'Userinfo failed: ${userinfoResponse.statusCode}',
      );
    }

    /*final profile = decodePayload(userinfoResponse.body);
    if (profile['sub'] != claims['sub']) {
      return Response(statusCode: 502, body: 'Userinfo sub does not match');
    }*/
    final profile = await verifiedPayload(
      userinfoResponse.body,
      jwks,
      {'RS256', 'PS256'},
    );
    if (profile['aud'] != config.clientId || profile['sub'] != claims['sub']) {
      return Response(statusCode: 502, body: 'Userinfo does not match');
    }

    final name = htmlEscape.convert('${profile['name']}');
    final email = htmlEscape.convert('${profile['email']}');
    final picture = profile['picture'];
    final image = picture is String &&
            (picture.startsWith('data:image/') ||
                picture.startsWith('https://'))
        ? '<img src="${htmlEscape.convert(picture)}" width="120">'
        : '';

    return htmlPage(
      '$image<h1>Hello, $name</h1><p>$email</p>'
      '<a href="/">Back to start</a>',
    );
  } on Exception catch (e) {
    return Response(statusCode: 502, body: 'Could not complete sign-in: $e');
  }
}