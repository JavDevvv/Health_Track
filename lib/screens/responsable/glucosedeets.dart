import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../config.dart';

class PatientGlucoseDetailsScreen extends StatefulWidget {
  const PatientGlucoseDetailsScreen({Key? key}) : super(key: key);

  @override
  State<PatientGlucoseDetailsScreen> createState() =>
      _PatientGlucoseDetailsScreenState();
}

class _PatientGlucoseDetailsScreenState
    extends State<PatientGlucoseDetailsScreen> {
  final String apiUrl = '$baseUrl:3001/api/nivelesG/historial-glucosa';
  final AuthService _authService = AuthService();

  List<Map<String, dynamic>> _readings = [];
  bool _loading = true;
  String? _patientName;

  List<FlSpot> _spots = [];
  List<Color> _spotColors = [];
  List<String> _labels = [];

  int _maxRecordsToShow = 5;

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
    await fetchGlucoseData();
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

  Future<void> fetchGlucoseData() async {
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
          _readings = readings;
          _loading = false;
        });

        _updateChartData();
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching glucose data: $e');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _updateChartData() {
    final displayReadings =
        _readings.take(_maxRecordsToShow).toList().reversed.toList();

    final List<FlSpot> spots = [];
    final List<Color> spotColors = [];
    final List<String> labels = [];

    for (int i = 0; i < displayReadings.length; i++) {
      final item = displayReadings[i];
      spots.add(FlSpot(i.toDouble(), item['nivel']));
      spotColors.add(_getColorForLevel(item['nivel']));
      labels.add(DateFormat('dd/MM').format(item['fecha']));
    }

    setState(() {
      _spots = spots;
      _spotColors = spotColors;
      _labels = labels;
    });
  }

  Color _getColorForLevel(double level) {
    if (level < 54) return Colors.purple;
    if (level < 70) return Colors.blue;
    if (level <= 99) return Colors.green;
    if (level <= 125) return Colors.orange;
    if (level <= 180) return Colors.red;
    if (level <= 250) return Colors.deepOrange;
    return Colors.brown;
  }

  String _getLabelForLevel(double level) {
    if (level < 54) return 'Crítico Bajo';
    if (level < 70) return 'Bajo';
    if (level <= 99) return 'Normal';
    if (level <= 125) return 'Prediabetes';
    if (level <= 180) return 'Alto';
    if (level <= 250) return 'Muy Alto';
    return 'Crítico Alto';
  }

  Widget bottomTitleWidgets(double value, TitleMeta meta) {
    final index = value.toInt();
    if (index < _labels.length) {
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
          'Glucosa de ${_patientName ?? 'Paciente'}',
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
                      'Historial de Glucosa',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Text(
                          'Mostrar registros:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 10),
                        DropdownButton<int>(
                          value: _maxRecordsToShow,
                          items: [
                            DropdownMenuItem(
                              value: 5,
                              child: Text('Últimos 5'),
                            ),
                            DropdownMenuItem(
                              value: 10,
                              child: Text('Últimos 10'),
                            ),
                            if (_readings.length != 5 && _readings.length != 10)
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
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 200,
                      child: LineChart(
                        LineChartData(
                          minY: 0,
                          maxY: 300,
                          lineBarsData: [
                            LineChartBarData(
                              spots: _spots,
                              isCurved: true,
                              color: const Color.fromARGB(255, 125, 211, 228),
                              barWidth: 3,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 5,
                                    color: _spotColors[index],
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
                                getTitlesWidget: bottomTitleWidgets,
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
                                    value.toInt().toString(),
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
                          final String fecha = DateFormat(
                            'dd/MM/yyyy',
                          ).format(item['fecha']);
                          final String hora = item['hora'];
                          final double nivel = item['nivel'];
                          final Color color = _getColorForLevel(nivel);
                          final String label = _getLabelForLevel(nivel);

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            child: ListTile(
                              leading: Icon(
                                Icons.water_drop_rounded,
                                color: color,
                              ),
                              title: Text('Fecha: $fecha - Hora: $hora'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nivel de Glucosa: ${nivel.toStringAsFixed(0)} mg/dL',
                                    style: TextStyle(color: color),
                                  ),
                                  Text(
                                    label,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: color,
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
