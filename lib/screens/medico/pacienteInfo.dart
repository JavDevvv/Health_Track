import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../config.dart';

class DoctorPatientDetailScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const DoctorPatientDetailScreen({
    Key? key,
    required this.patientId,
    required this.patientName,
  }) : super(key: key);

  @override
  State<DoctorPatientDetailScreen> createState() =>
      _DoctorPatientDetailScreenState();
}

class _DoctorPatientDetailScreenState extends State<DoctorPatientDetailScreen> {
  final AuthService _authService = AuthService();
  Map<String, dynamic> _patientInfo = {};
  bool _loading = true;
  bool _loadingGlucose = true;
  bool _loadingBloodPressure = true;
  String? _errorMessage;

  List<FlSpot> _glucoseSpots = [];
  List<Color> _glucoseSpotColors = [];
  List<FlSpot> _systolicSpots = [];
  List<FlSpot> _diastolicSpots = [];
  List<Color> _systolicSpotColors = [];
  List<Color> _diastolicSpotColors = [];

  @override
  void initState() {
    super.initState();
    _fetchPatientData();
    _fetchGlucoseData();
    _fetchBloodPressureData();
  }

  Future<void> _fetchPatientData() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl:3001/api/medico/paciente/${widget.patientId}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _patientInfo = json.decode(response.body);
          _loading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Error al cargar datos: ${response.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de conexión: $e';
        _loading = false;
      });
    }
  }

  Future<void> _fetchGlucoseData() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl:3001/api/nivelesG/historial-glucosa/${widget.patientId}',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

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

        final displayReadings = readings.take(5).toList().reversed.toList();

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
          _loadingGlucose = false;
        });
      } else {
        setState(() {
          _loadingGlucose = false;
        });
      }
    } catch (e) {
      setState(() {
        _loadingGlucose = false;
      });
    }
  }

  Future<void> _fetchBloodPressureData() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl:3001/api/nivelesP/historial-presion/${widget.patientId}',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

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

        final displayReadings = readings.take(5).toList().reversed.toList();

        final List<FlSpot> systolicSpots = [];
        final List<FlSpot> diastolicSpots = [];
        final List<Color> systolicColors = [];
        final List<Color> diastolicColors = [];

        for (int i = 0; i < displayReadings.length; i++) {
          final item = displayReadings[i];
          systolicSpots.add(FlSpot(i.toDouble(), item['systolic'].toDouble()));
          diastolicSpots.add(
            FlSpot(i.toDouble(), item['diastolic'].toDouble()),
          );
          systolicColors.add(_getSystolicColor(item['systolic']));
          diastolicColors.add(_getDiastolicColor(item['diastolic']));
        }

        setState(() {
          _systolicSpots = systolicSpots;
          _diastolicSpots = diastolicSpots;
          _systolicSpotColors = systolicColors;
          _diastolicSpotColors = diastolicColors;
          _loadingBloodPressure = false;
        });
      } else {
        setState(() {
          _loadingBloodPressure = false;
        });
      }
    } catch (e) {
      setState(() {
        _loadingBloodPressure = false;
      });
    }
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

  Widget _buildPatientInfoCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: const Color(0xFF00AEEE),
              child: Text(
                widget.patientName.isNotEmpty
                    ? widget.patientName.substring(0, 1).toUpperCase()
                    : '?',
                style: const TextStyle(fontSize: 28, color: Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _patientInfo['nombres'] ?? widget.patientName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_patientInfo['apellidoP'] ?? ''} ${_patientInfo['apellidoM'] ?? ''}'
                        .trim(),
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.badge, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        widget.patientId,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Text(
                        _patientInfo['telefono'] ?? 'No disponible',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.email, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _patientInfo['correo'] ?? 'No disponible',
                          style: const TextStyle(color: Colors.grey),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(widget.patientName),
        backgroundColor: const Color(0xFF00AEEE),
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _errorMessage != null
              ? Center(
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildPatientInfoCard(),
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
                                  color: const Color.fromARGB(
                                    255,
                                    125,
                                    211,
                                    228,
                                  ),
                                  barWidth: 3,
                                  belowBarData: BarAreaData(show: false),
                                  dotData: FlDotData(
                                    show: true,
                                    getDotPainter: (
                                      spot,
                                      percent,
                                      barData,
                                      index,
                                    ) {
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
                            () => Navigator.pushNamed(
                              context,
                              '/medicoPacienteG',
                              arguments: {
                                'patientId': widget.patientId,
                                'patientName': widget.patientName,
                              },
                            ),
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
                        ? const Center(
                          child: Text('No hay datos de presión arterial'),
                        )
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
                                    getDotPainter: (
                                      spot,
                                      percent,
                                      barData,
                                      index,
                                    ) {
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
                                    getDotPainter: (
                                      spot,
                                      percent,
                                      barData,
                                      index,
                                    ) {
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
                            () => Navigator.pushNamed(
                              context,
                              '/medicoPacienteBP',
                              arguments: {
                                'patientId': widget.patientId,
                                'patientName': widget.patientName,
                              },
                            ),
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
}
