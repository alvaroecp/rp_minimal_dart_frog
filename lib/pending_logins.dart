class PendingLogin {
  PendingLogin({required this.codeVerifier, required this.nonce});

  final String codeVerifier;
  final String nonce;
}

class PendingLogins {
  final _byState = <String, PendingLogin>{};

  void save(String state, PendingLogin login) => _byState[state] = login;

  PendingLogin? take(String state) => _byState.remove(state);

  int get count => _byState.length;
}