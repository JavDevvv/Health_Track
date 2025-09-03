import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../config.dart';

class ResponsibleHomeScreen extends StatefulWidget {
  const ResponsibleHomeScreen({Key? key}) : super(key: key);

  @override
  State<ResponsibleHomeScreen> createState() => _ResponsibleHomeScreenState();
}

class _ResponsibleHomeScreenState extends State<ResponsibleHomeScreen> {
  final String glucoseApiUrl = '$baseUrl:3001/api/nivelesG/historial-glucosa';
  final String bloodPressureApiUrl =
      '$baseUrl:3001/api/nivelesP/historial-presion';
  final String patientApiUrl =
      '$baseUrl:3001/api/responsable/paciente-asignado';
  final String notificationsApiUrl = '$baseUrl:3001/api/notificaciones';

  final AuthService _authService = AuthService();

  String? _patientName;
  String? _responsibleName;
  List<Map<String, dynamic>> _glucoseReadings = [];
  List<Map<String, dynamic>> _bloodPressureReadings = [];
  bool _loadingGlucose = true;
  bool _loadingBloodPressure = true;

  List<FlSpot> _glucoseSpots = [];
  List<Color> _glucoseSpotColors = [];
  List<FlSpot> _systolicSpots = [];
  List<FlSpot> _diastolicSpots = [];
  List<Color> _systolicSpotColors = [];
  List<Color> _diastolicSpotColors = [];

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
    await fetchPatientData();
    await fetchResponsibleName();
    await fetchGlucoseData();
    await fetchBloodPressureData();
  }

  Future<void> fetchPatientData() async {
    final token = await _authService.getToken();
    if (token == null) return;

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
          _patientName =
              '${data['nombres'] ?? ''} ${data['apellidoP'] ?? ''} ${data['apellidoM'] ?? ''}'
                  .trim();
          if (_patientName!.isEmpty) {
            _patientName = 'Paciente no asignado';
          }
        });
      } else {
        print('Error fetching patient data: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception fetching patient data: $e');
    }
  }

  Future<void> fetchResponsibleName() async {
    final token = await _authService.getToken();
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse('$baseUrl:3001/api/responsable/perfil'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _responsibleName = data['nombres'] ?? '';
        });
      }
    } catch (e) {
      print('Exception fetching responsible name: $e');
    }
  }

  Future<void> fetchGlucoseData() async {
    final token = await _authService.getToken();
    if (token == null) {
      setState(() => _loadingGlucose = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(glucoseApiUrl),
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
        final List<dynamic> data = json.decode(response.body);
        List<Map<String, dynamic>> readings = [];

        if (data.isNotEmpty &&
            data[0] is Map &&
            data[0].containsKey('historial')) {
          final historial = data[0]['historial'] as List;
          readings =
              historial.map((reading) {
                final double nivel =
                    double.tryParse(reading['nivel_glucosa'].toString()) ?? 0;
                final DateTime fecha = DateTime.parse(
                  reading['fecha_registro'],
                );
                final String hora = reading['hora_registro'] ?? '';

                DateTime fechaHora;
                try {
                  final parts = hora.split(':');
                  if (parts.length >= 2) {
                    fechaHora = DateTime(
                      fecha.year,
                      fecha.month,
                      fecha.day,
                      int.parse(parts[0]),
                      int.parse(parts[1]),
                    );
                  } else {
                    fechaHora = fecha;
                  }
                } catch (_) {
                  fechaHora = fecha;
                }

                return {
                  'fecha': fecha,
                  'hora': hora,
                  'fechaHora': fechaHora,
                  'nivel': nivel,
                };
              }).toList();
        } else {
          readings =
              data.map((reading) {
                final double nivel =
                    double.tryParse(reading['nivel_glucosa'].toString()) ?? 0;
                final DateTime fecha = DateTime.parse(
                  reading['fecha_registro'],
                );
                final String hora = reading['hora_registro'] ?? '';

                DateTime fechaHora;
                try {
                  final parts = hora.split(':');
                  if (parts.length >= 2) {
                    fechaHora = DateTime(
                      fecha.year,
                      fecha.month,
                      fecha.day,
                      int.parse(parts[0]),
                      int.parse(parts[1]),
                    );
                  } else {
                    fechaHora = fecha;
                  }
                } catch (_) {
                  fechaHora = fecha;
                }

                return {
                  'fecha': fecha,
                  'hora': hora,
                  'fechaHora': fechaHora,
                  'nivel': nivel,
                };
              }).toList();
        }

        readings.sort((a, b) => b['fechaHora'].compareTo(a['fechaHora']));

        setState(() {
          _glucoseReadings = readings;
          _loadingGlucose = false;
        });

        _updateGlucoseChartData();
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching glucose data: $e');
      if (mounted) {
        setState(() => _loadingGlucose = false);
      }
    }
  }

  Future<void> fetchBloodPressureData() async {
    final token = await _authService.getToken();
    if (token == null) {
      setState(() => _loadingBloodPressure = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(bloodPressureApiUrl),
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
        final List<dynamic> data = json.decode(response.body);
        List<Map<String, dynamic>> readings = [];

        if (data.isNotEmpty &&
            data[0] is Map &&
            data[0].containsKey('historial')) {
          final historial = data[0]['historial'] as List;
          readings =
              historial.map((reading) {
                final int systolic =
                    int.tryParse(reading['presion_sistolica'].toString()) ?? 0;
                final int diastolic =
                    int.tryParse(reading['presion_diastolica'].toString()) ?? 0;
                final DateTime fecha = DateTime.parse(
                  reading['fecha_registro'],
                );
                final String hora = reading['hora_registro'] ?? '';

                DateTime fechaHora;
                try {
                  final parts = hora.split(':');
                  if (parts.length >= 2) {
                    fechaHora = DateTime(
                      fecha.year,
                      fecha.month,
                      fecha.day,
                      int.parse(parts[0]),
                      int.parse(parts[1]),
                    );
                  } else {
                    fechaHora = fecha;
                  }
                } catch (_) {
                  fechaHora = fecha;
                }

                return {
                  'fecha': fecha,
                  'hora': hora,
                  'fechaHora': fechaHora,
                  'systolic': systolic,
                  'diastolic': diastolic,
                };
              }).toList();
        } else {
          readings =
              data.map((reading) {
                final int systolic =
                    int.tryParse(reading['presion_sistolica'].toString()) ?? 0;
                final int diastolic =
                    int.tryParse(reading['presion_diastolica'].toString()) ?? 0;
                final DateTime fecha = DateTime.parse(
                  reading['fecha_registro'],
                );
                final String hora = reading['hora_registro'] ?? '';

                DateTime fechaHora;
                try {
                  final parts = hora.split(':');
                  if (parts.length >= 2) {
                    fechaHora = DateTime(
                      fecha.year,
                      fecha.month,
                      fecha.day,
                      int.parse(parts[0]),
                      int.parse(parts[1]),
                    );
                  } else {
                    fechaHora = fecha;
                  }
                } catch (_) {
                  fechaHora = fecha;
                }

                return {
                  'fecha': fecha,
                  'hora': hora,
                  'fechaHora': fechaHora,
                  'systolic': systolic,
                  'diastolic': diastolic,
                };
              }).toList();
        }

        readings.sort((a, b) => b['fechaHora'].compareTo(a['fechaHora']));

        setState(() {
          _bloodPressureReadings = readings;
          _loadingBloodPressure = false;
        });

        _updateBloodPressureChartData();
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching blood pressure data: $e');
      if (mounted) {
        setState(() => _loadingBloodPressure = false);
      }
    }
  }

  void _updateGlucoseChartData() {
    final displayReadings = _glucoseReadings.take(5).toList().reversed.toList();

    final List<FlSpot> spots = [];
    final List<Color> spotColors = [];

    for (int i = 0; i < displayReadings.length; i++) {
      final item = displayReadings[i];
      spots.add(FlSpot(i.toDouble(), item['nivel']));
      spotColors.add(_getGlucoseColorForLevel(item['nivel']));
    }

    setState(() {
      _glucoseSpots = spots;
      _glucoseSpotColors = spotColors;
    });
  }

  void _updateBloodPressureChartData() {
    final displayReadings =
        _bloodPressureReadings.take(5).toList().reversed.toList();

    final List<FlSpot> systolicSpots = [];
    final List<FlSpot> diastolicSpots = [];
    final List<Color> systolicColors = [];
    final List<Color> diastolicColors = [];

    for (int i = 0; i < displayReadings.length; i++) {
      final item = displayReadings[i];
      systolicSpots.add(FlSpot(i.toDouble(), item['systolic'].toDouble()));
      diastolicSpots.add(FlSpot(i.toDouble(), item['diastolic'].toDouble()));
      systolicColors.add(_getSystolicColor(item['systolic']));
      diastolicColors.add(_getDiastolicColor(item['diastolic']));
    }

    setState(() {
      _systolicSpots = systolicSpots;
      _diastolicSpots = diastolicSpots;
      _systolicSpotColors = systolicColors;
      _diastolicSpotColors = diastolicColors;
    });
  }

  Color _getGlucoseColorForLevel(double level) {
    if (level < 54) return Colors.purple;
    if (level < 70) return Colors.blue;
    if (level <= 99) return Colors.green;
    if (level <= 125) return Colors.orange;
    if (level <= 180) return Colors.red;
    if (level <= 250) return Colors.deepOrange;
    return Colors.brown;
  }

  Color _getSystolicColor(int systolic) {
    if (systolic < 90) return Colors.blue;
    if (systolic <= 120) return Colors.green;
    if (systolic <= 129) return Colors.orange;
    if (systolic <= 139) return Colors.orangeAccent;
    if (systolic <= 179) return Colors.red;
    return Colors.deepOrange;
  }

  Color _getDiastolicColor(int diastolic) {
    if (diastolic < 60) return Colors.blue;
    if (diastolic <= 80) return Colors.green;
    if (diastolic <= 89) return Colors.orange;
    if (diastolic <= 99) return Colors.orangeAccent;
    if (diastolic <= 119) return Colors.red;
    return Colors.deepOrange;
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
                'Bienvenido, ${_responsibleName ?? '...'}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Paciente asignado: ${_patientName ?? 'No asignado'}',
                style: const TextStyle(fontSize: 15, color: Colors.black54),
              ),
            ),
            const SizedBox(height: 20),

            // Glucose Chart Section
            _buildSectionTitle('Glucosa del Paciente'),
            const SizedBox(height: 10),

            _loadingGlucose
                ? const Center(child: CircularProgressIndicator())
                : _glucoseSpots.isEmpty
                ? const Center(child: Text('No hay datos de glucosa'))
                : SizedBox(
                  height: 150,
                  child: LineChart(
                    LineChartData(
                      minY: 50,
                      maxY: 180,
                      gridData: FlGridData(show: false),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(color: Colors.grey),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _glucoseSpots,
                          isCurved: true,
                          color: const Color.fromARGB(255, 125, 211, 228),
                          barWidth: 3,
                          belowBarData: BarAreaData(show: false),
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: _glucoseSpotColors[index],
                                strokeWidth: 1.5,
                                strokeColor: Colors.black54,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

            const SizedBox(height: 10),

            // Glucose Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    () => Navigator.pushNamed(context, '/patientGlucose'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Ver datos completos de glucosa',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            // Blood Pressure Chart Section
            const SizedBox(height: 30),
            _buildSectionTitle('Presión Arterial del Paciente'),
            const SizedBox(height: 10),
            _loadingBloodPressure
                ? const Center(child: CircularProgressIndicator())
                : _systolicSpots.isEmpty
                ? const Center(child: Text('No hay datos de presión arterial'))
                : SizedBox(
                  height: 150,
                  child: LineChart(
                    LineChartData(
                      minY: 50,
                      maxY: 200,
                      gridData: FlGridData(show: false),
                      borderData: FlBorderData(
                        show: true,
                        border: Border.all(color: Colors.grey),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      lineBarsData: [
                        // Systolic line
                        LineChartBarData(
                          spots: _systolicSpots,
                          isCurved: true,
                          color: Colors.red,
                          barWidth: 3,
                          belowBarData: BarAreaData(show: false),
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: _systolicSpotColors[index],
                                strokeWidth: 1.5,
                                strokeColor: Colors.black54,
                              );
                            },
                          ),
                        ),
                        // Diastolic line
                        LineChartBarData(
                          spots: _diastolicSpots,
                          isCurved: true,
                          color: Colors.blue,
                          barWidth: 3,
                          belowBarData: BarAreaData(show: false),
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: _diastolicSpotColors[index],
                                strokeWidth: 1.5,
                                strokeColor: Colors.black54,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            const SizedBox(height: 10),

            // Blood Pressure Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed:
                    () => Navigator.pushNamed(context, '/patientBloodPressure'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Ver datos completos de presión arterial',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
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
