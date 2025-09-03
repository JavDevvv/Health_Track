import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../config.dart';

class DoctorPatientBloodPressureDetailsScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const DoctorPatientBloodPressureDetailsScreen({
    Key? key,
    required this.patientId,
    required this.patientName,
  }) : super(key: key);

  @override
  State<DoctorPatientBloodPressureDetailsScreen> createState() =>
      _DoctorPatientBloodPressureDetailsScreenState();
}

class _DoctorPatientBloodPressureDetailsScreenState
    extends State<DoctorPatientBloodPressureDetailsScreen> {
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _readings = [];
  bool _loading = true;
  int _maxRecordsToShow = 5;

  List<FlSpot> _systolicSpots = [];
  List<FlSpot> _diastolicSpots = [];
  List<Color> _systolicColors = [];
  List<Color> _diastolicColors = [];
  List<String> _labels = [];

  @override
  void initState() {
    super.initState();
    _fetchBloodPressureData();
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

        readings =
            data.map((reading) {
              final int systolic =
                  int.tryParse(reading['presion_sistolica'].toString()) ?? 0;
              final int diastolic =
                  int.tryParse(reading['presion_diastolica'].toString()) ?? 0;
              final DateTime fecha = DateTime.parse(reading['fecha_registro']);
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
      print('Error fetching blood pressure data: $e');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _updateChartData() {
    final displayReadings =
        _readings.take(_maxRecordsToShow).toList().reversed.toList();

    final List<FlSpot> systolicSpots = [];
    final List<FlSpot> diastolicSpots = [];
    final List<Color> systolicColors = [];
    final List<Color> diastolicColors = [];
    final List<String> labels = [];

    for (int i = 0; i < displayReadings.length; i++) {
      final item = displayReadings[i];
      systolicSpots.add(FlSpot(i.toDouble(), item['systolic'].toDouble()));
      diastolicSpots.add(FlSpot(i.toDouble(), item['diastolic'].toDouble()));
      systolicColors.add(_getSystolicColor(item['systolic']));
      diastolicColors.add(_getDiastolicColor(item['diastolic']));
      labels.add(DateFormat('dd/MM').format(item['fecha']));
    }

    setState(() {
      _systolicSpots = systolicSpots;
      _diastolicSpots = diastolicSpots;
      _systolicColors = systolicColors;
      _diastolicColors = diastolicColors;
      _labels = labels;
    });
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

  String _getSystolicLabel(int systolic) {
    if (systolic < 90) return 'Hipotensión';
    if (systolic <= 120) return 'Normal';
    if (systolic <= 129) return 'Elevada';
    if (systolic <= 139) return 'Hipertensión Etapa 1';
    if (systolic <= 179) return 'Hipertensión Etapa 2';
    return 'Crisis Hipertensiva';
  }

  String _getDiastolicLabel(int diastolic) {
    if (diastolic < 60) return 'Hipotensión';
    if (diastolic <= 80) return 'Normal';
    if (diastolic <= 89) return 'Elevada';
    if (diastolic <= 99) return 'Hipertensión Etapa 1';
    if (diastolic <= 119) return 'Hipertensión Etapa 2';
    return 'Crisis Hipertensiva';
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
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'Presión Arterial de ${widget.patientName}',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF00AEEE),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body:
          _loading
              ? const Center(child: CircularProgressIndicator())
              : _readings.isEmpty
              ? const Center(
                child: Text('No hay datos de presión arterial disponibles'),
              )
              : SingleChildScrollView(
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
                          maxY: 200,
                          lineBarsData: [
                            LineChartBarData(
                              spots: _systolicSpots,
                              isCurved: true,
                              color: Colors.red,
                              barWidth: 3,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 5,
                                    color: _systolicColors[index],
                                    strokeWidth: 2,
                                    strokeColor: Colors.black54,
                                  );
                                },
                              ),
                            ),
                            LineChartBarData(
                              spots: _diastolicSpots,
                              isCurved: true,
                              color: Colors.blue,
                              barWidth: 3,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 5,
                                    color: _diastolicColors[index],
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
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _readings.length,
                      itemBuilder: (context, index) {
                        final item = _readings[index];
                        final String fecha = DateFormat(
                          'dd/MM/yyyy',
                        ).format(item['fecha']);
                        final String hora = item['hora'];
                        final int systolic = item['systolic'];
                        final int diastolic = item['diastolic'];
                        final Color systolicColor = _getSystolicColor(systolic);
                        final Color diastolicColor = _getDiastolicColor(
                          diastolic,
                        );
                        final String systolicLabel = _getSystolicLabel(
                          systolic,
                        );
                        final String diastolicLabel = _getDiastolicLabel(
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
                                    Text(
                                      'Sistólica: $systolic mmHg',
                                      style: TextStyle(color: systolicColor),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Diastólica: $diastolic mmHg',
                                      style: TextStyle(color: diastolicColor),
                                    ),
                                  ],
                                ),
                                Text(
                                  '$systolicLabel / $diastolicLabel',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color:
                                        systolic > diastolic
                                            ? systolicColor
                                            : diastolicColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
    );
  }
}
