import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:3000/api/auth';

  static Future<bool> login(String email, String password) async {
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}))
          .timeout(const Duration(seconds: 10));

      print('LOGIN RESPONSE: ${res.statusCode} ${res.body}');
      return res.statusCode == 200;
    } catch (e) {
      print('LOGIN ERROR: $e');
      return false;
    }
  }

  static Future<bool> register(Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data))
          .timeout(const Duration(seconds: 10));

      print('REGISTER RESPONSE: ${res.statusCode} ${res.body}');
      return res.statusCode == 201;
    } catch (e) {
      print('REGISTER ERROR: $e');
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getUser(String email) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/user/$email'))
          .timeout(const Duration(seconds: 10));

      print('GETUSER RESPONSE: ${res.statusCode} ${res.body}');
      if (res.statusCode == 200) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('GET USER ERROR: $e');
      return null;
    }
  }
}