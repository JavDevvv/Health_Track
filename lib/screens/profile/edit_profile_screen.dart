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
  final _baseUrl = '$baseUrl:3001/api/paciente/editPerfil';

  late TextEditingController _nameController;
  late TextEditingController _apellidoPController;
  late TextEditingController _apellidoMController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _curpController;

  String selectedGender = 'genero';

  final List<DropdownMenuEntry<String>> genderMenuItems = const [
    DropdownMenuEntry(value: 'genero', label: 'genero'),
    DropdownMenuEntry(value: 'M', label: 'Masculino'),
    DropdownMenuEntry(value: 'F', label: 'Femenino'),
  ];

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.initialData['nombres'] ?? '',
    );
    _apellidoPController = TextEditingController(
      text: widget.initialData['apellidoP'] ?? '',
    );
    _apellidoMController = TextEditingController(
      text: widget.initialData['apellidoM'] ?? '',
    );
    _emailController = TextEditingController(
      text: widget.initialData['correo'] ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.initialData['telefono'] ?? '',
    );
    _curpController = TextEditingController(
      text: widget.initialData['curp'] ?? '',
    );
    selectedGender = widget.initialData['sexo'] ?? 'genero';
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final token = await AuthService().getToken();

    final response = await http.put(
      Uri.parse(_baseUrl),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'nombres': _nameController.text.trim(),
        'apellidoP': _apellidoPController.text.trim(),
        'apellidoM': _apellidoMController.text.trim(),
        'telefono': _phoneController.text.trim(),
        'curp': _curpController.text.trim(),
        'sexo': selectedGender,
        'correo': _emailController.text.trim(),
      }),
    );

    if (response.statusCode == 200) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Perfil actualizado')));
        Navigator.pop(context);
      }
    } else {
      final error = json.decode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${error['message'] ?? 'Error desconocido'}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Editar Perfil',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage('assets/images/JJ.jpg'),
                ),
              ),
              const SizedBox(height: 10),
              const Center(
                child: Text(
                  'Cambiar foto',
                  style: TextStyle(color: Colors.blue, fontSize: 16),
                ),
              ),

              const SizedBox(height: 20),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                ),
                keyboardType: TextInputType.emailAddress,
                validator:
                    (value) =>
                        (value == null || !value.contains('@'))
                            ? 'Correo no válido'
                            : null,
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _curpController,
                decoration: const InputDecoration(labelText: 'CURP'),
                validator:
                    (value) =>
                        (value == null || value.isEmpty)
                            ? 'Campo requerido'
                            : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nombres'),
                validator:
                    (value) =>
                        (value == null || value.isEmpty)
                            ? 'Campo requerido'
                            : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _apellidoPController,
                decoration: const InputDecoration(
                  labelText: 'Apellido Paterno',
                ),
                validator:
                    (value) =>
                        (value == null || value.isEmpty)
                            ? 'Campo requerido'
                            : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _apellidoMController,
                decoration: const InputDecoration(
                  labelText: 'Apellido Materno',
                ),
                validator:
                    (value) =>
                        (value == null || value.isEmpty)
                            ? 'Campo requerido'
                            : null,
              ),

              const SizedBox(height: 20),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Teléfono'),
                keyboardType: TextInputType.phone,
                validator:
                    (value) =>
                        (value == null || value.isEmpty)
                            ? 'Campo requerido'
                            : null,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: selectedGender,
                items:
                    genderMenuItems
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item.value,
                            child: Text(item.label),
                          ),
                        )
                        .toList(),
                onChanged:
                    (value) => setState(() {
                      if (value != null) selectedGender = value;
                    }),
                decoration: const InputDecoration(labelText: 'Género'),
                validator:
                    (value) =>
                        (value == 'genero') ? 'Seleccione un género' : null,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Guardar cambios',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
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
