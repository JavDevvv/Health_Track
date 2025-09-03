import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ChatService {
  static const String baseUrl = 'http://localhost:3001/api/mensajes';

  // Get conversation messages
  static Future<List<Map<String, dynamic>>> getMessages(
      int idMedico, int idPaciente) async {
    final authService = AuthService();
    final token = await authService.getToken();

    final response = await http.get(
      Uri.parse('$baseUrl/mensajes?Id_medico=$idMedico&Id_paciente=$idPaciente'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) {
        return {
          'sender': e['Id_paciente'] == idPaciente,
          'message': e['contenido_mensaje'],
          'time': e['hora'].toString().substring(0, 5),
        };
      }).toList();
    } else {
      throw Exception('Error getting messages: ${response.statusCode}');
    }
  }

  // Send a message
  static Future<void> sendMessage(
      int idMedico, int idPaciente, String message) async {
    final authService = AuthService();
    final token = await authService.getToken();

    final response = await http.post(
      Uri.parse('$baseUrl/mensajes'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'Id_medico': idMedico,
        'Id_paciente': idPaciente,
        'contenido_mensaje': message,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Error sending message: ${response.statusCode}');
    }
  }
}
