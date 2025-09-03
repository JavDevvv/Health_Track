import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../config.dart';

class BloodPressureDetailsScreen extends StatefulWidget {
  const BloodPressureDetailsScreen({Key? key}) : super(key: key);

  @override
  State<BloodPressureDetailsScreen> createState() =>
      _BloodPressureDetailsScreenState();
}

class _BloodPressureDetailsScreenState
    extends State<BloodPressureDetailsScreen> {
  final String apiUrl = '$baseUrl:3001/api/nivelesP/historial-presion';
  final AuthService _authService = AuthService();

  List<Map<String, dynamic>> _readings = [];
  bool _loading = true;

  List<FlSpot> _systolicSpots = [];
  List<FlSpot> _diastolicSpots = [];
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
        Navigator.pushReplacementNamed(context, '/');
      }
      return;
    }
    await fetchPressureData();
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

        final readings =
            data.map((entry) {
              final sistolica =
                  double.tryParse(entry['presion_sistolica'].toString()) ?? 0;
              final diastolica =
                  double.tryParse(entry['presion_diastolica'].toString()) ?? 0;
              final fecha = DateTime.parse(entry['fecha_registro']);
              final hora = entry['hora_registro'] ?? '';
              DateTime fechaHora;

              try {
                final parts = hora.split(':');
                fechaHora = DateTime(
                  fecha.year,
                  fecha.month,
                  fecha.day,
                  int.parse(parts[0]),
                  int.parse(parts[1]),
                );
              } catch (_) {
                fechaHora = fecha;
              }

              return {
                'sistolica': sistolica,
                'diastolica': diastolica,
                'fecha': fecha,
                'hora': hora,
                'fechaHora': fechaHora,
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
      print('Error fetching pressure data: $e');
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _updateChartData() {
    final display =
        _readings.take(_maxRecordsToShow).toList().reversed.toList();

    _systolicSpots = [];
    _diastolicSpots = [];
    _labels = [];

    for (int i = 0; i < display.length; i++) {
      _systolicSpots.add(FlSpot(i.toDouble(), display[i]['sistolica']));
      _diastolicSpots.add(FlSpot(i.toDouble(), display[i]['diastolica']));
      _labels.add(DateFormat('dd/MM').format(display[i]['fecha']));
    }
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

  Color _getSystolicColor(double value) {
    if (value < 90) return Colors.blue;
    if (value <= 120) return Colors.green;
    if (value <= 129) return Colors.orange;
    if (value <= 139) return Colors.orangeAccent;
    if (value <= 179) return Colors.red;
    return Colors.deepOrange;
  }

  Color _getDiastolicColor(double value) {
    if (value < 60) return Colors.blue;
    if (value <= 80) return Colors.green;
    if (value <= 89) return Colors.orange;
    if (value <= 99) return Colors.orangeAccent;
    if (value <= 119) return Colors.red;
    return Colors.deepOrange;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        title: const Text(
          'Detalles de Presión Arterial',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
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
                      'Historial de Lecturas',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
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
                          minY: 60,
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
                                      color: _getSystolicColor(spot.y),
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
                                      color: _getDiastolicColor(spot.y),
                                      strokeWidth: 2,
                                      strokeColor: Colors.black54,
                                    );
                                  },
                                ),
                              ),
                          ],
                          gridData: FlGridData(
                            show: true,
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
                                reservedSize: 50,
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
                          final sistolica = item['sistolica'];
                          final diastolica = item['diastolica'];
                          final sistolicColor = _getSystolicColor(sistolica);
                          final diastolicColor = _getDiastolicColor(diastolica);

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 5),
                            child: ListTile(
                              leading: Icon(
                                Icons.favorite,
                                color: sistolicColor,
                              ),
                              title: Text('Fecha: $fecha - Hora: $hora'),
                              subtitle: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Sistólica: ',
                                      style: TextStyle(color: sistolicColor),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      '$sistolica mmHg',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: sistolicColor,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Flexible(
                                    child: Text(
                                      'Diastólica: ',
                                      style: TextStyle(color: diastolicColor),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      '$diastolica mmHg',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: diastolicColor,
                                      ),
                                      overflow: TextOverflow.ellipsis,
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
