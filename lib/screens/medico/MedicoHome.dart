import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../config.dart';

class DoctorHomeScreen extends StatefulWidget {
  const DoctorHomeScreen({Key? key}) : super(key: key);

  @override
  State<DoctorHomeScreen> createState() => _DoctorHomeScreenState();
}

class _DoctorHomeScreenState extends State<DoctorHomeScreen> {
  final String patientsApiUrl = '$baseUrl:3001/api/medico/pacientes';
  final String profileApiUrl = '$baseUrl:3001/api/medico/perfil';
  final String notificationsApiUrl =
      '$baseUrl:3001/api/notificaciones/notificaciones';

  final AuthService _authService = AuthService();

  String? _doctorName;
  String? _doctorLastName;
  int? _doctorId;
  List<dynamic> _assignedPatients = [];
  List<dynamic> _notifications = [];
  bool _loadingPatients = true;
  bool _loadingNotifications = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
      return;
    }
    await fetchDoctorProfile();
    await fetchAssignedPatients();
    if (_doctorId != null) {
      await fetchNotifications();
    }
  }

  Future<void> fetchDoctorProfile() async {
    final token = await _authService.getToken();
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse(profileApiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _doctorName = data['nombres'] ?? 'Dr.';
          _doctorLastName = data['apellidoP'] ?? '';
          _doctorId = data['Id_medico'];
        });
      } else {
        print('Error fetching doctor profile: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception fetching doctor profile: $e');
    }
  }

  Future<void> fetchAssignedPatients() async {
    final token = await _authService.getToken();
    if (token == null) {
      setState(() => _loadingPatients = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(patientsApiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 401) {
        await _authService.deleteToken();
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/');
        }
        return;
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _assignedPatients = data;
          _loadingPatients = false;
        });
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching patients data: $e');
      if (mounted) {
        setState(() => _loadingPatients = false);
      }
    }
  }

  Future<void> fetchNotifications() async {
    final token = await _authService.getToken();
    if (token == null || _doctorId == null) {
      setState(() => _loadingNotifications = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$notificationsApiUrl?idMedico=$_doctorId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 401) {
        await _authService.deleteToken();
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/');
        }
        return;
      }

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _notifications = data;
          _loadingNotifications = false;
        });
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching notifications: $e');
      if (mounted) {
        setState(() => _loadingNotifications = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      bottomNavigationBar: _buildBottomNavBar(context, 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Center(
              child: Image.asset(
                'assets/images/htracklogo.png',
                height: 100,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Bienvenido, Dr. ${_doctorName ?? ''} ${_doctorLastName ?? ''}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Patients Section
            _buildSectionTitle('Pacientes asignados'),
            const SizedBox(height: 10),

            _loadingPatients
                ? const Center(child: CircularProgressIndicator())
                : _assignedPatients.isEmpty
                ? const Center(child: Text('No hay pacientes asignados'))
                : Column(
                  children:
                      _assignedPatients.map((patient) {
                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.person,
                              color: Color.fromRGBO(0, 174, 238, 1),
                            ),
                            title: Text(
                              '${patient['nombres']} ${patient['apellidoP']}',
                            ),
                            subtitle: Text('ID: ${patient['Id_paciente']}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.arrow_forward_ios),
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  '/doctorPatientDetail',
                                  arguments: {
                                    'patientId':
                                        patient['Id_paciente']
                                            .toString(), // Ensure string format
                                    'patientName':
                                        '${patient['nombres']} ${patient['apellidoP']}',
                                  },
                                );
                              },
                            ),
                          ),
                        );
                      }).toList(),
                ),

            const SizedBox(height: 20),

            // View All Patients Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, '/allPatients'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Ver todos los pacientes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // In the build method of DoctorHomeScreen, replace the notifications section with:

            // Notifications Section
            const SizedBox(height: 30),
            _buildSectionTitle('Notificaciones recientes'),
            const SizedBox(height: 10),

            _loadingNotifications
                ? const Center(child: CircularProgressIndicator())
                : _notifications.isEmpty
                ? const Center(child: Text('No hay notificaciones'))
                : Column(
                  children:
                      _notifications
                          .take(3) // Only take first 3 notifications
                          .map((notification) {
                            return Card(
                              color: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.notifications,
                                  color: Color.fromRGBO(0, 174, 238, 1),
                                ),
                                title: Text(notification['mensaje'] ?? ''),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (notification['fecha'] != null)
                                      Text(_formatDate(notification['fecha'])),
                                    if (notification['hora'] != null)
                                      Text('Hora: ${notification['hora']}'),
                                  ],
                                ),
                              ),
                            );
                          })
                          .toList(),
                ),

            const SizedBox(height: 20),

            // View All Notifications Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    _notifications.isEmpty
                        ? null
                        : () =>
                            Navigator.pushNamed(context, '/allNotifications'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(
                      color: Color.fromRGBO(0, 174, 238, 1),
                    ),
                  ),
                ),
                child: const Text(
                  'Ver todas las notificaciones',
                  style: TextStyle(
                    color: Color.fromRGBO(0, 174, 238, 1),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return '';
    try {
      final date = DateTime.parse(dateString);
      return 'Fecha: ${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Color.fromRGBO(0, 174, 238, 1),
        ),
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context, int currentIndex) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: const Color.fromRGBO(0, 174, 238, 1),
      unselectedItemColor: Colors.grey,
      onTap: (index) {
        if (index == 0) {
          Navigator.pushNamed(context, '/medHome');
        } else if (index == 1) {
          Navigator.pushNamed(context, '/medChat');
        } else if (index == 2) {
          Navigator.pushNamed(context, '/medProfile');
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
      ],
    );
  }
}
