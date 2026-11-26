import 'package:dart_frog/dart_frog.dart';

Response htmlPage(String content) {
  return Response(
    body: '<!doctype html><html lang="en">'
        '<head><title>RP Minimal Client</title></head>'
        '<body style="font-family: sans-serif; text-align: center; margin-top: 15vh">'
        '$content</body></html>',
    headers: {'content-type': 'text/html; charset=utf-8'},
  );
}