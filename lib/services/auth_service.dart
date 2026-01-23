import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  // Emulador Android: 10.0.2.2, porta 3000 pelo backend
  static const String baseUrl = 'http://10.0.2.2:3000/api/auth';

  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/login'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'email': email.trim().toLowerCase(), 'password': password}))
          .timeout(const Duration(seconds: 10));
      print('LOGIN RESPONSE: ${res.statusCode} ${res.body}');
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      print('LOGIN ERROR: $e');
      return {'ok': false, 'msg': 'Erro no cliente'};
    }
  }

  static Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      if (data['email'] is String) data['email'] = (data['email'] as String).trim().toLowerCase();
      final res = await http
          .post(Uri.parse('$baseUrl/register'),
              headers: {'Content-Type': 'application/json'}, body: jsonEncode(data))
          .timeout(const Duration(seconds: 10));
      print('REGISTER RESPONSE: ${res.statusCode} ${res.body}');
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      print('REGISTER ERROR: $e');
      return {'ok': false, 'msg': 'Erro no cliente: $e'};
    }
  }

  static Future<Map<String, dynamic>?> getUser(String email) async {
    try {
      final res = await http.get(Uri.parse('http://10.0.2.2:3000/api/user/${email.trim().toLowerCase()}')).timeout(const Duration(seconds: 10));
      print('GETUSER RESPONSE: ${res.statusCode} ${res.body}');
      if (res.statusCode == 200) {
        final Map<String, dynamic> map = jsonDecode(res.body);
        // server returns { ok: true, user: { ... } }
        if (map['ok'] == true && map['user'] != null) return Map<String, dynamic>.from(map['user']);
        // fallback: server might return user object directly
        if (map.containsKey('nome')) return Map<String, dynamic>.from(map);
      }
      return null;
    } catch (e) {
      print('GET USER ERROR: $e');
      return null;
    }
  }
}