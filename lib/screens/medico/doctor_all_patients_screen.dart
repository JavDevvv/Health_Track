import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../config.dart';

class DoctorAllPatientsScreen extends StatefulWidget {
  const DoctorAllPatientsScreen({Key? key}) : super(key: key);

  @override
  State<DoctorAllPatientsScreen> createState() =>
      _DoctorAllPatientsScreenState();
}

class _DoctorAllPatientsScreenState extends State<DoctorAllPatientsScreen> {
  final String allPatientsApiUrl = '$baseUrl:3001/api/medico/pacientes';
  final AuthService _authService = AuthService();

  List<dynamic> _allPatients = [];
  List<dynamic> _filteredPatients = [];
  bool _loading = true;
  String _searchQuery = '';
  String _filterStatus = 'Todos';

  @override
  void initState() {
    super.initState();
    _fetchAllPatients();
  }

  Future<void> _fetchAllPatients() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(allPatientsApiUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _allPatients = data;
          _filteredPatients = data;
          _loading = false;
        });
      } else {
        setState(() {
          _loading = false;
        });
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching all patients: $e');
      setState(() {
        _loading = false;
      });
    }
  }

  void _filterPatients() {
    List<dynamic> filtered = _allPatients;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered =
          filtered.where((patient) {
            final name =
                '${patient['nombres']} ${patient['apellidoP']}'.toLowerCase();
            final id = patient['Id_paciente'].toString().toLowerCase();
            return name.contains(_searchQuery.toLowerCase()) ||
                id.contains(_searchQuery.toLowerCase());
          }).toList();
    }

    // Apply status filter
    if (_filterStatus != 'Todos') {
      filtered =
          filtered.where((patient) {
            return patient['estado'] == _filterStatus;
          }).toList();
    }

    setState(() {
      _filteredPatients = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Todos los Pacientes'),
        backgroundColor: const Color(0xFF00AEEE),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchAllPatients,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar pacientes...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                    _filterPatients();
                  },
                ),
                const SizedBox(height: 10),
                // Status Filter
                Row(
                  children: [
                    const Text('Filtrar por estado: '),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: _filterStatus,
                      items: const [
                        DropdownMenuItem(value: 'Todos', child: Text('Todos')),
                        DropdownMenuItem(
                          value: 'Activo',
                          child: Text('Activo'),
                        ),
                        DropdownMenuItem(
                          value: 'Inactivo',
                          child: Text('Inactivo'),
                        ),
                        DropdownMenuItem(
                          value: 'En tratamiento',
                          child: Text('En tratamiento'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _filterStatus = value;
                          });
                          _filterPatients();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child:
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _filteredPatients.isEmpty
                    ? const Center(child: Text('No se encontraron pacientes'))
                    : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredPatients.length,
                      itemBuilder: (context, index) {
                        final patient = _filteredPatients[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF00AEEE),
                              child: Text(
                                patient['nombres'][0].toUpperCase(),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                            title: Text(
                              '${patient['nombres']} ${patient['apellidoP']}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ID: ${patient['Id_paciente']}'),
                                Text(
                                  'Estado: ${patient['estado'] ?? 'No especificado'}',
                                  style: TextStyle(
                                    color: _getStatusColor(patient['estado']),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/doctorPatientDetail',
                                arguments: {
                                  'patientId':
                                      patient['Id_paciente'].toString(),
                                  'patientName':
                                      '${patient['nombres']} ${patient['apellidoP']}',
                                },
                              );
                            },
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status) {
      case 'Activo':
        return Colors.green;
      case 'Inactivo':
        return Colors.red;
      case 'En tratamiento':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }
}
