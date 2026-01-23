import 'dart:convert';
import 'package:http/http.dart' as http;

class VolunteerService {
  static const String baseUrl = 'http://10.0.2.2:3000/api/volunteers';

  static Future<List<Map<String, dynamic>>> getOpportunities() async {
    try {
      final res = await http.get(Uri.parse(baseUrl)).timeout(const Duration(seconds: 10));
      print('VOLUNTEERS RESPONSE: ${res.statusCode} ${res.body}');
      if (res.statusCode == 200) {
        final List<dynamic> list = jsonDecode(res.body);
        return List<Map<String, dynamic>>.from(list);
      } else {
        throw Exception('Erro ao buscar oportunidades: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      print('GET VOLUNTEERS ERROR: $e');
      rethrow;
    }
  }

  // Criar nova oportunidade
  static Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    try {
      final res = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      ).timeout(const Duration(seconds: 10));

      print('CREATE VOLUNTEER RESPONSE: ${res.statusCode} ${res.body}');

      if (res.statusCode == 201) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      } else {
        throw Exception('Erro ao criar oportunidade: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      print('CREATE VOLUNTEER ERROR: $e');
      rethrow;
    }
  }
}