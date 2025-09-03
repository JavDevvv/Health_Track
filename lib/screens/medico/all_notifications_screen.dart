import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../config.dart';

class AllNotificationsScreen extends StatefulWidget {
  const AllNotificationsScreen({Key? key}) : super(key: key);

  @override
  State<AllNotificationsScreen> createState() => _AllNotificationsScreenState();
}

class _AllNotificationsScreenState extends State<AllNotificationsScreen> {
  final String notificationsApiUrl =
      '$baseUrl:3001/api/notificaciones/notificaciones';
  final AuthService _authService = AuthService();

  List<dynamic> _notifications = [];
  bool _loading = true;
  int? _doctorId;

  @override
  void initState() {
    super.initState();
    _loadDoctorIdAndNotifications();
  }

  Future<void> _loadDoctorIdAndNotifications() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
      return;
    }

    // First get doctor ID from profile
    try {
      final profileResponse = await http.get(
        Uri.parse('$baseUrl:3001/api/medico/perfil'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (profileResponse.statusCode == 200) {
        final profileData = json.decode(profileResponse.body);
        setState(() {
          _doctorId = profileData['Id_medico'];
        });

        if (_doctorId != null) {
          await _fetchNotifications();
        }
      }
    } catch (e) {
      print('Error loading doctor profile: $e');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _fetchNotifications() async {
    final token = await _authService.getToken();
    if (token == null || _doctorId == null) return;

    try {
      final response = await http.get(
        Uri.parse('$notificationsApiUrl?idMedico=$_doctorId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _notifications = data;
          _loading = false;
        });
      } else {
        throw Exception('Failed to load notifications');
      }
    } catch (e) {
      print('Error fetching notifications: $e');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todas las notificaciones'),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
        foregroundColor: Colors.white,
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _notifications.isEmpty
              ? const Center(child: Text('No hay notificaciones'))
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _notifications.length,
                itemBuilder: (context, index) {
                  final notification = _notifications[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.notifications,
                        color: Color.fromRGBO(0, 174, 238, 1),
                      ),
                      title: Text(
                        notification['mensaje'] ?? 'Notificación',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          if (notification['fecha'] != null)
                            Text(
                              'Fecha: ${_formatDate(notification['fecha'])}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          if (notification['hora'] != null)
                            Text(
                              'Hora: ${notification['hora']}',
                              style: const TextStyle(fontSize: 12),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
