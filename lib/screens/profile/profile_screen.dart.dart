import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import 'edit_profile_screen.dart';
import 'trusted_contact_screen.dart';
import 'widgets/profile_bottom_nav.dart';
import '../../config.dart';
import 'assign_doctor_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final String patientApiUrl = '$baseUrl:3001/api/paciente/perfil';

  String? _patientName;
  String? _lastNameP;
  String? _lastNameM;
  String? _phone;
  String? _curp;
  String? _gender;
  String? _email;
  String? _role;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(patientApiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _patientName = data['nombres'];
          _lastNameP = data['apellidoP'];
          _lastNameM = data['apellidoM'];
          _phone = data['telefono'];
          _curp = data['curp'];
          _gender = data['sexo'];
          _email = data['correo'];
          _role = data['rol']?.toString();
          _isLoading = false;
        });
      } else if (response.statusCode == 401) {
        await _authService.deleteToken();
        if (mounted) Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      print('Profile load error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getGenderText(String? genderCode) {
    if (genderCode == null) return 'No especificado';
    switch (genderCode.toUpperCase()) {
      case 'M':
        return 'Masculino';
      case 'F':
        return 'Femenino';
      default:
        return '-';
    }
  }

  String _getRoleName(String? roleId) {
    switch (roleId) {
      case '1':
        return 'Usuario';
      case '2':
        return 'Paciente';
      case '3':
        return 'Responsable';
      case '4':
        return 'Médico';
      default:
        return 'Desconocido';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      body: SafeArea(
        child:
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 40),
                      const Center(
                        child: CircleAvatar(
                          radius: 50,
                          backgroundImage: AssetImage('assets/images/JJ.jpg'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          '$_patientName $_lastNameP $_lastNameM',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          _email ?? 'correo@ejemplo.com',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Color.fromARGB(255, 78, 78, 78),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Información:',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF333333),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => EditProfileScreen(
                                        initialData: {
                                          'nombres': _patientName,
                                          'apellidoP': _lastNameP,
                                          'apellidoM': _lastNameM,
                                          'telefono': _phone,
                                          'curp': _curp,
                                          'sexo': _gender,
                                          'correo': _email,
                                          'rol': _role,
                                        },
                                      ),
                                ),
                              ).then((_) => _loadProfileData());
                            },
                            child: const Text(
                              'Editar Perfil',
                              style: TextStyle(
                                color: Colors.blue,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(
                                Icons.phone,
                                color: Colors.blue,
                              ),
                              title: const Text('Teléfono'),
                              subtitle: Text(_phone ?? 'N/A'),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.perm_identity,
                                color: Colors.blue,
                              ),
                              title: const Text('CURP'),
                              subtitle: Text(_curp ?? 'N/A'),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.people,
                                color: Colors.blue,
                              ),
                              title: const Text('Género'),
                              subtitle: Text(_getGenderText(_gender)),
                            ),
                            const Divider(height: 1),
                            ListTile(
                              leading: const Icon(
                                Icons.verified_user,
                                color: Colors.blue,
                              ),
                              title: const Text('Rol'),
                              subtitle: Text(_getRoleName(_role)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                        const RegisterTrustedContactScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromRGBO(
                              0,
                              174,
                              238,
                              1,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Registrar Persona de Confianza',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => const AssignDoctorScreen(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Colors.green, // Different color to distinguish
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Asignar Médico',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            await _authService.deleteToken();
                            if (mounted) {
                              Navigator.pushReplacementNamed(context, '/');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Cerrar Sesión',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
      ),
      bottomNavigationBar: ProfileBottomNavBar.build(context, 2),
    );
  }
}
