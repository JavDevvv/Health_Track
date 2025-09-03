import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../config.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> initialData;

  const EditProfileScreen({Key? key, required this.initialData})
    : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _lastNamePController;
  late TextEditingController _lastNameMController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  final AuthService _authService = AuthService();
  final String updateUrl =
      '$baseUrl:3001/api/responsable/editar'; // Ajusta a tu ruta real

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialData['nombres'] ?? '',
    );
    _lastNamePController = TextEditingController(
      text: widget.initialData['apellidoP'] ?? '',
    );
    _lastNameMController = TextEditingController(
      text: widget.initialData['apellidoM'] ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.initialData['telefono'] ?? '',
    );
    _emailController = TextEditingController(
      text: widget.initialData['correo'] ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lastNamePController.dispose();
    _lastNameMController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    final body = {
      "nombres": _nameController.text.trim(),
      "apellidoP": _lastNamePController.text.trim(),
      "apellidoM": _lastNameMController.text.trim(),
      "telefono": _phoneController.text.trim(),
      "correo": _emailController.text.trim(),
    };

    try {
      final response = await http.put(
        Uri.parse(updateUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Perfil actualizado correctamente')),
          );
          Navigator.pop(context, true); // Indica que hubo cambio
        }
      } else {
        final errorData = json.decode(response.body);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error: ${errorData['message'] ?? 'No se pudo actualizar'}',
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al actualizar perfil: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil Responsable'),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Nombres'),
                  validator:
                      (value) =>
                          value == null || value.isEmpty
                              ? 'Ingresa los nombres'
                              : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _lastNamePController,
                  decoration: const InputDecoration(
                    labelText: 'Apellido Paterno',
                  ),
                  validator:
                      (value) =>
                          value == null || value.isEmpty
                              ? 'Ingresa el apellido paterno'
                              : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _lastNameMController,
                  decoration: const InputDecoration(
                    labelText: 'Apellido Materno',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Correo'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return 'Ingresa un correo';
                    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                    if (!emailRegex.hasMatch(value)) return 'Correo inválido';
                    return null;
                  },
                ),
                const SizedBox(height: 30),
                _isSaving
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Guardar Cambios',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
