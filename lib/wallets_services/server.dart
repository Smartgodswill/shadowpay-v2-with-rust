
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> sendPubsToBackend({
  required String serverUrl,
  required String spendXpub,
  required String scanXpub,
  required bool isTestnet,
}) async {
  final body = jsonEncode({
    'spend_pub': spendXpub,
    'scan_pub': scanXpub,
    'network': isTestnet ? 'testnet' : 'mainnet',
  });

  final resp = await http.post(
    Uri.parse('$serverUrl/api/silent-address'),
    headers: {'Content-Type': 'application/json'},
    body: body,
  );

  if (resp.statusCode != 200) {
    throw Exception('Server error ${resp.statusCode}: ${resp.body}');
  }

  return jsonDecode(resp.body) as Map<String, dynamic>;
}