import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../config.dart';

class PatientBloodPressureDetailsScreen extends StatefulWidget {
  const PatientBloodPressureDetailsScreen({Key? key}) : super(key: key);

  @override
  State<PatientBloodPressureDetailsScreen> createState() =>
      _PatientBloodPressureDetailsScreenState();
}

class _PatientBloodPressureDetailsScreenState
    extends State<PatientBloodPressureDetailsScreen> {
  final String apiUrl = '$baseUrl:3001/api/nivelesP/historial-presion';
  final AuthService _authService = AuthService();

  List<Map<String, dynamic>> _readings = [];
  bool _loading = true;
  String? _patientName;

  List<FlSpot> _systolicSpots = [];
  List<FlSpot> _diastolicSpots = [];
  List<Color> _systolicSpotColors = [];
  List<Color> _diastolicSpotColors = [];
  List<String> _labels = [];

  int _maxRecordsToShow = 5;
  bool _showSystolic = true;
  bool _showDiastolic = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
      return;
    }
    await fetchPatientData();
    await fetchPressureData();
  }

  Future<void> fetchPatientData() async {
    final token = await _authService.getToken();
    if (token == null) return;

    try {
      final response = await http.get(
        Uri.parse('$baseUrl:3001/api/responsable/paciente-asignado'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _patientName = data['nombres'] ?? 'Paciente';
        });
      }
    } catch (e) {
      print('Exception fetching patient data: $e');
    }
  }

  Future<void> fetchPressureData() async {
    final token = await _authService.getToken();
    if (token == null) {
      setState(() => _loading = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse(apiUrl),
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
                  'systolic': systolic,
                  'diastolic': diastolic,
                  'fecha': fecha,
                  'hora': hora,
                  'fechaHora': fechaHora,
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
                  'systolic': systolic,
                  'diastolic': diastolic,
                  'fecha': fecha,
                  'hora': hora,
                  'fechaHora': fechaHora,
                };
              }).toList();
        }

        readings.sort((a, b) => b['fechaHora'].compareTo(a['fechaHora']));

        setState(() {
          _readings = readings;
          _loading = false;
        });

        _updateChartData();
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching pressure data: $e');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _updateChartData() {
    final displayReadings =
        _readings.take(_maxRecordsToShow).toList().reversed.toList();

    _systolicSpots = [];
    _diastolicSpots = [];
    _systolicSpotColors = [];
    _diastolicSpotColors = [];
    _labels = [];

    for (int i = 0; i < displayReadings.length; i++) {
      final item = displayReadings[i];
      _systolicSpots.add(FlSpot(i.toDouble(), item['systolic'].toDouble()));
      _diastolicSpots.add(FlSpot(i.toDouble(), item['diastolic'].toDouble()));
      _systolicSpotColors.add(_getSystolicColor(item['systolic']));
      _diastolicSpotColors.add(_getDiastolicColor(item['diastolic']));
      _labels.add(DateFormat('dd/MM').format(item['fecha']));
    }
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

  String _getPressureCategory(int systolic, int diastolic) {
    if (systolic < 90 || diastolic < 60) return 'Hipotensión';
    if (systolic <= 120 && diastolic <= 80) return 'Normal';
    if (systolic <= 129 && diastolic <= 84) return 'Normal Alta';
    if (systolic <= 139 || diastolic <= 89) return 'Hipertensión Grado 1';
    if (systolic <= 179 || diastolic <= 109) return 'Hipertensión Grado 2';
    return 'Crisis Hipertensiva';
  }

  Widget _bottomTitleWidgets(double value, TitleMeta meta) {
    final index = value.toInt();
    if (index >= 0 && index < _labels.length) {
      return SideTitleWidget(
        child: Text(_labels[index], style: const TextStyle(fontSize: 10)),
        meta: meta,
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        title: Text(
          'Presión Arterial de ${_patientName ?? 'Paciente'}',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _readings.isEmpty
              ? const Center(child: Text('No hay datos disponibles'))
              : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Historial de Presión Arterial',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Mostrar registros:',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: DropdownButton<int>(
                            value: _maxRecordsToShow,
                            isExpanded: true,
                            items: [
                              const DropdownMenuItem(
                                value: 5,
                                child: Text('Últimos 5'),
                              ),
                              const DropdownMenuItem(
                                value: 10,
                                child: Text('Últimos 10'),
                              ),
                              if (_readings.length != 5 &&
                                  _readings.length != 10)
                                DropdownMenuItem(
                                  value: _readings.length,
                                  child: Text('Todos (${_readings.length})'),
                                ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _maxRecordsToShow = value;
                                  _updateChartData();
                                });
                              }
                            },
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          minY: 40,
                          maxY: 200,
                          lineBarsData: [
                            if (_showSystolic)
                              LineChartBarData(
                                spots: _systolicSpots,
                                isCurved: true,
                                color: Colors.blue,
                                barWidth: 3,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter: (
                                    spot,
                                    percent,
                                    barData,
                                    index,
                                  ) {
                                    return FlDotCirclePainter(
                                      radius: 5,
                                      color: _systolicSpotColors[index],
                                      strokeWidth: 2,
                                      strokeColor: Colors.black54,
                                    );
                                  },
                                ),
                              ),
                            if (_showDiastolic)
                              LineChartBarData(
                                spots: _diastolicSpots,
                                isCurved: true,
                                color: Colors.red,
                                barWidth: 3,
                                dotData: FlDotData(
                                  show: true,
                                  getDotPainter: (
                                    spot,
                                    percent,
                                    barData,
                                    index,
                                  ) {
                                    return FlDotCirclePainter(
                                      radius: 5,
                                      color: _diastolicSpotColors[index],
                                      strokeWidth: 2,
                                      strokeColor: Colors.black54,
                                    );
                                  },
                                ),
                              ),
                          ],
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 20,
                          ),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: _bottomTitleWidgets,
                                reservedSize: 30,
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 20,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    '${value.toInt()} mmHg',
                                    style: const TextStyle(fontSize: 10),
                                  );
                                },
                              ),
                            ),
                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Legend chips under the graph
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FilterChip(
                          label: const Text('Sistólica'),
                          selected: _showSystolic,
                          onSelected: (bool selected) {
                            setState(() {
                              _showSystolic = selected;
                            });
                          },
                          selectedColor: Colors.blue.withOpacity(0.2),
                          checkmarkColor: Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        FilterChip(
                          label: const Text('Diastólica'),
                          selected: _showDiastolic,
                          onSelected: (bool selected) {
                            setState(() {
                              _showDiastolic = selected;
                            });
                          },
                          selectedColor: Colors.red.withOpacity(0.2),
                          checkmarkColor: Colors.red,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Últimos Registros:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _readings.length,
                        itemBuilder: (context, index) {
                          final item = _readings[index];
                          final fecha = DateFormat(
                            'dd/MM/yyyy',
                          ).format(item['fecha']);
                          final hora = item['hora'];
                          final systolic = item['systolic'];
                          final diastolic = item['diastolic'];
                          final systolicColor = _getSystolicColor(systolic);
                          final diastolicColor = _getDiastolicColor(diastolic);
                          final category = _getPressureCategory(
                            systolic,
                            diastolic,
                          );

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            child: ListTile(
                              leading: Icon(
                                Icons.monitor_heart,
                                color: systolicColor,
                              ),
                              title: Text('Fecha: $fecha - Hora: $hora'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Sistólica: ',
                                          style: TextStyle(
                                            color: systolicColor,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(
                                          '$systolic mmHg',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: systolicColor,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 15),
                                      Flexible(
                                        child: Text(
                                          'Diastólica: ',
                                          style: TextStyle(
                                            color: diastolicColor,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Flexible(
                                        child: Text(
                                          '$diastolic mmHg',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: diastolicColor,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    category,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: systolicColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}
