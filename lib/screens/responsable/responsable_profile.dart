import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import 'edit_res_profile_screen.dart';
import '../../config.dart';

class ResponsableProfileScreen extends StatefulWidget {
  const ResponsableProfileScreen({Key? key}) : super(key: key);

  @override
  State<ResponsableProfileScreen> createState() =>
      _ResponsableProfileScreenState();
}

class _ResponsableProfileScreenState extends State<ResponsableProfileScreen> {
  final AuthService _authService = AuthService();
  final String responsableApiUrl = '$baseUrl:3001/api/responsable/perfil';

  String? _name;
  String? _lastNameP;
  String? _lastNameM;
  String? _phone;
  String? _email;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoading = true);
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(responsableApiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _name = data['nombres'];
          _lastNameP = data['apellidoP'];
          _lastNameM = data['apellidoM'];
          _phone = data['telefono'];
          _email = data['correo'];
          _isLoading = false;
        });
      } else if (response.statusCode == 401) {
        await _authService.deleteToken();
        if (mounted) Navigator.pushReplacementNamed(context, '/');
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Error loading profile: $e');
      if (mounted) setState(() => _isLoading = false);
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
                          backgroundImage: AssetImage('assets/images/def.png'),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: Text(
                          '$_name $_lastNameP $_lastNameM',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF333333),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Center(
                        child: Text(
                          _email ?? '',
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
                            onPressed: () async {
                              final updated = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (context) => EditProfileScreen(
                                        initialData: {
                                          'nombres': _name,
                                          'apellidoP': _lastNameP,
                                          'apellidoM': _lastNameM,
                                          'telefono': _phone,
                                          'correo': _email,
                                        },
                                      ),
                                ),
                              );
                              if (updated == true) _loadProfileData();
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
                        child: ListTile(
                          leading: const Icon(Icons.phone, color: Colors.blue),
                          title: const Text('Teléfono'),
                          subtitle: Text(_phone ?? 'N/A'),
                        ),
                      ),

                      const SizedBox(height: 15),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            await _authService.deleteToken();
                            if (mounted)
                              Navigator.pushReplacementNamed(context, '/');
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
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
      ),
      bottomNavigationBar: ResponsableBottomNavBar.build(context, 1),
    );
  }
}

class ResponsableBottomNavBar {
  static Widget build(BuildContext context, int currentIndex) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: const Color.fromRGBO(0, 174, 238, 1),
      unselectedItemColor: Colors.grey,
      onTap: (index) {
        if (index == 0) {
          Navigator.pushNamed(context, '/ResHome');
        } else if (index == 1) {
          Navigator.pushNamed(context, '/Resprofile');
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
      ],
    );
  }
}
