import 'dart:convert';
import 'package:http/http.dart' as http;

class Jwks {
  Jwks(this.url);

  final String url;
  List<Map<String, dynamic>> _keys = [];

  Future<Map<String, dynamic>?> keyFor(String kid) async {
    var key = _find(kid);
    if (key == null) {
      await _download();
      key = _find(kid);
    }
    return key;
  }

  Map<String, dynamic>? _find(String kid) {
    for (final key in _keys) {
      if (key['kid'] == kid) return key;
    }
    return null;
  }

  Future<void> _download() async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('JWKS download failed: ${response.statusCode}');
    }
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    _keys = (body['keys'] as List).cast<Map<String, dynamic>>();
  }
}