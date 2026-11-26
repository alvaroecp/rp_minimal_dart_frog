import 'package:dart_frog/dart_frog.dart';
import 'package:rp_minimal/config.dart';
import 'package:rp_minimal/jwks.dart';
import 'package:rp_minimal/pending_logins.dart';

final _config = Config.load();
final _pendingLogins = PendingLogins();
final _jwks = Jwks(_config.jwksEndpoint);

Handler middleware(Handler handler) {
  return handler
      .use(provider<Config>((_) => _config))
      .use(provider<PendingLogins>((_) => _pendingLogins))
      .use(provider<Jwks>((_) => _jwks));
}