import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../config.dart';

class EditMedProfileScreen extends StatefulWidget {
  final Map<String, dynamic> initialData;

  const EditMedProfileScreen({Key? key, required this.initialData})
    : super(key: key);

  @override
  State<EditMedProfileScreen> createState() => _EditMedProfileScreenState();
}

class _EditMedProfileScreenState extends State<EditMedProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  late TextEditingController _nameController;
  late TextEditingController _lastNamePController;
  late TextEditingController _lastNameMController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _cedulaController;
  late TextEditingController _curpController;

  bool _isSaving = false;

  final String updateUrl = '$baseUrl:3001/api/medico/perfil';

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
    _cedulaController = TextEditingController(
      text: widget.initialData['cedula']?.toString() ?? '',
    );
    _curpController = TextEditingController(
      text: widget.initialData['curp'] ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lastNamePController.dispose();
    _lastNameMController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _cedulaController.dispose();
    _curpController.dispose();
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

    final body = json.encode({
      'nombres': _nameController.text.trim(),
      'apellidoP': _lastNamePController.text.trim(),
      'apellidoM': _lastNameMController.text.trim(),
      'telefono': _phoneController.text.trim(),
      'cedula': _cedulaController.text.trim(),
      'curp': _curpController.text.trim(),
    });

    try {
      final response = await http.put(
        Uri.parse(updateUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: body,
      );

      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Perfil actualizado correctamente')),
          );
          Navigator.pop(context, true);
        }
      } else {
        final errorMsg =
            json.decode(response.body)['message'] ?? 'Error al actualizar';
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(errorMsg)));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil Médico'),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildTextField(
                  _nameController,
                  'Nombres',
                  validator:
                      (v) => v == null || v.isEmpty ? 'Ingrese nombres' : null,
                ),
                _buildTextField(
                  _lastNamePController,
                  'Apellido Paterno',
                  validator:
                      (v) =>
                          v == null || v.isEmpty
                              ? 'Ingrese apellido paterno'
                              : null,
                ),
                _buildTextField(
                  _lastNameMController,
                  'Apellido Materno (opcional)',
                ),
                _buildTextField(_phoneController, 'Teléfono'),
                _buildTextField(_cedulaController, 'Cédula Profesional'),
                _buildTextField(_curpController, 'CURP'),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child:
                        _isSaving
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : const Text(
                              'Guardar Cambios',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }
}
