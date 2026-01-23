import 'dart:convert';
import 'package:http/http.dart' as http;

class VolunteerService {
  static const String baseUrl = 'http://10.0.2.2:3000/api/volunteers';

  static Future<List<Map<String, dynamic>>> getOpportunities() async {
    final res = await http.get(Uri.parse(baseUrl)).timeout(const Duration(seconds: 10));
    print('GET VOLS: ${res.statusCode} ${res.body}');
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body) as List;
      return list.map((e) => Map<String, dynamic>.from(e)).toList();
    }
    throw Exception('Erro ao obter voluntariados: ${res.statusCode}');
  }

  static Future<Map<String, dynamic>> create(Map<String, dynamic> payload) async {
    final res = await http.post(Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'}, body: jsonEncode(payload));
    print('CREATE VOL: ${res.statusCode} ${res.body}');
    if (res.statusCode == 201) {
      return Map<String, dynamic>.from(jsonDecode(res.body));
    }
    throw Exception('Erro ao criar voluntariado: ${res.statusCode} ${res.body}');
  }
}