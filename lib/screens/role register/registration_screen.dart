import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:health_trackk/config.dart';
import '../../services/auth_service.dart';

class RegistrationScreen extends StatefulWidget {
  final String role;
  const RegistrationScreen({super.key, required this.role});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  String nombres = '';
  String apellidoP = '';
  String apellidoM = '';
  String telefono = '';

  String sexo = 'M';
  String curp = '';

  String correo = ''; // Se extrae del token

  bool isLoading = false;
  String? errorMessage;

  String get apiUrl {
    switch (widget.role) {
      case 'paciente':
        return '$baseUrl:3001/api/paciente/registrar';
      case 'medico':
        return '$baseUrl:3001/api/medico/registrar-medico';
      case 'responsable':
        return '$baseUrl:3001/api/responsable/registrar';
      default:
        return '';
    }
  }

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
      return;
    }

    try {
      Map<String, dynamic> decodedToken = JwtDecoder.decode(token);
      if (decodedToken.containsKey('correo')) {
        setState(() {
          correo = decodedToken['correo'];
        });
      }
    } catch (e) {
      debugPrint("Error al decodificar el token: $e");
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final token = await _authService.getToken();

      if (token == null) {
        setState(() {
          errorMessage = 'No se encontró token. Inicia sesión.';
          isLoading = false;
        });
        Navigator.pushReplacementNamed(context, '/login');
        return;
      }

      Map<String, dynamic> data;
      if (widget.role == 'paciente') {
        data = {
          'correo': correo,
          'nombres': nombres,
          'apellidoP': apellidoP,
          'apellidoM': apellidoM,
          'sexo': sexo,
          'curp': curp,
          'telefono': telefono,
        };
      } else if (widget.role == 'medico') {
        data = {
          'correo': correo,
          'nombres': nombres,
          'apellidoP': apellidoP,
          'apellidoM': apellidoM,
          'telefono': telefono,
        };
      } else if (widget.role == 'responsable') {
        data = {
          'correo': correo,
          'nombres': nombres,
          'apellidoP': apellidoP,
          'apellidoM': apellidoM.isEmpty ? null : apellidoM,
          'telefono': telefono.isEmpty ? null : telefono,
        };
      } else {
        data = {};
      }

      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode(data),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Registro exitoso como ${widget.role}')),
          );

          if (widget.role == 'paciente') {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (widget.role == 'medico') {
            Navigator.pushReplacementNamed(context, '/medHome');
          } else if (widget.role == 'responsable') {
            Navigator.pushReplacementNamed(context, '/ResHome');
          }
        }
      } else {
        String msg = 'Error al registrar.';
        try {
          final body = json.decode(response.body);
          if (body['message'] != null) msg = body['message'];
        } catch (_) {}
        setState(() {
          errorMessage = msg;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error de conexión: $e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget _buildTextFormField({
    required String label,
    required String? Function(String?) validator,
    required void Function(String?) onSaved,
    TextInputType keyboardType = TextInputType.text,
    String? initialValue,
    bool optional = false,
    bool readOnly = false,
  }) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label + (optional ? ' (Opcional)' : ''),
      ),
      validator: optional ? null : validator,
      onSaved: onSaved,
      keyboardType: keyboardType,
      initialValue: initialValue,
      readOnly: readOnly,
    );
  }

  @override
  Widget build(BuildContext context) {
    final roleCapitalized =
        widget.role[0].toUpperCase() + widget.role.substring(1);

    return Scaffold(
      appBar: AppBar(
        title: Text('Registro como $roleCapitalized'),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      _buildTextFormField(
                        label: 'Nombres',
                        validator:
                            (val) =>
                                val == null || val.isEmpty
                                    ? 'Ingrese su nombre'
                                    : null,
                        onSaved: (val) => nombres = val!.trim(),
                      ),
                      _buildTextFormField(
                        label: 'Apellido Paterno',
                        validator:
                            (val) =>
                                val == null || val.isEmpty
                                    ? 'Ingrese apellido paterno'
                                    : null,
                        onSaved: (val) => apellidoP = val!.trim(),
                      ),
                      _buildTextFormField(
                        label: 'Apellido Materno',
                        validator:
                            widget.role == 'responsable'
                                ? (_) => null
                                : (val) {
                                  if (val == null || val.isEmpty) {
                                    return 'Ingrese apellido materno';
                                  }
                                  return null;
                                },
                        onSaved: (val) => apellidoM = val?.trim() ?? '',
                      ),
                      if (widget.role == 'paciente') ...[
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: sexo,
                          decoration: const InputDecoration(labelText: 'Sexo'),
                          items: const [
                            DropdownMenuItem(
                              value: 'M',
                              child: Text('Masculino'),
                            ),
                            DropdownMenuItem(
                              value: 'F',
                              child: Text('Femenino'),
                            ),
                          ],
                          onChanged: (val) => setState(() => sexo = val ?? 'M'),
                          onSaved: (val) => sexo = val ?? 'M',
                        ),
                        const SizedBox(height: 16),
                        _buildTextFormField(
                          label: 'CURP',
                          validator:
                              (val) =>
                                  val == null || val.isEmpty
                                      ? 'Ingrese CURP'
                                      : null,
                          onSaved: (val) => curp = val!.trim(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _buildTextFormField(
                        label: 'Teléfono',
                        validator:
                            widget.role == 'responsable'
                                ? (_) => null
                                : (val) =>
                                    val == null || val.isEmpty
                                        ? 'Ingrese teléfono'
                                        : null,
                        onSaved: (val) => telefono = val?.trim() ?? '',
                        keyboardType: TextInputType.phone,
                        optional: widget.role == 'responsable',
                      ),
                      const SizedBox(height: 32),
                      if (errorMessage != null)
                        Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ElevatedButton(
                        onPressed: _submit,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Registrar',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
      ),
    );
  }
}
