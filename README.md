# rp_minimal_dart_frog

## Overview

A minimal *Relying Party* (RP) built with [Dart Frog](https://dart-frog.dev) that signs in with eSignet 2.0.0 (OpenID Connect) and shows the user's photo, name and email. It is a browser-only version of [rp_backend_dart_frog](https://github.com/alvaroecp/rp_backend_dart_frog): no frontend app, no session and no logout.

It uses the authorization code flow with PKCE and client authentication with `private_key_jwt`, and it verifies the signatures of the `id_token` and of the userinfo response with eSignet's JWKS. The local eSignet used in the tests is described in [esignet_local_docker](https://github.com/alvaroecp/esignet_local_docker).

**Status.** Learning project. In the tests it worked end to end in the browser, with the RP in WSL. Pending logins are kept in memory without expiry, and there are no automated tests.

## Running

Requirements: Dart SDK 3.14 and the Dart Frog CLI, plus eSignet, the registered client and its private key, set up as in the [BACKEND's README](https://github.com/alvaroecp/rp_backend_dart_frog#running).

The RP reads `CLIENT_ID`, `REDIRECT_URI`, `ISSUER` and `PRIVATE_JWK_PATH` from `~/rp-app/rp.env`, or from the file in `RP_ENV`.

```bash
dart pub get
dart_frog dev --port 3005
```

Open `http://localhost:3005` and press "Sign in with eSignet". The port has to match the one in `REDIRECT_URI`.
