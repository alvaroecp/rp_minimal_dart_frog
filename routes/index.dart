import 'package:dart_frog/dart_frog.dart';
import 'package:rp_minimal/config.dart';
import 'package:rp_minimal/page.dart';
import 'package:rp_minimal/pending_logins.dart';

Response onRequest(RequestContext context) {
  if (context.request.method != HttpMethod.get) {
    return Response(statusCode: 405);
  }

  final config = context.read<Config>();

  return htmlPage(
    '<h1>RP Minimal Client</h1>'
    '<p>Client: ${config.clientId}</p>'
    '<p>Pending logins: ${context.read<PendingLogins>().count}</p>'
    '<a href="/login">Sign in with eSignet</a>',
  );
}