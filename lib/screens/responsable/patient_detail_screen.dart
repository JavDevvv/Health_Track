import 'package:flutter/material.dart';

class PatientDetailScreen extends StatelessWidget {
  const PatientDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ejemplo de datos del paciente. Puedes reemplazarlos por valores reales desde un backend o argumentos.
    final String name = "Juan Pérez";
    final int age = 45;
    final String gender = "Masculino";
    final String relationship = "Padre";
    final String lastGlucose = "108 mg/dL";
    final String lastPressure = "122/84 mmHg";

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Paciente'),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
        foregroundColor: Colors.white,
      ),
      backgroundColor: const Color(0xFFF3F3F3),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Datos básicos
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Colors.blue.shade100,
                child: const Icon(Icons.person, size: 40, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                "$gender · $age años · Relación: $relationship",
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 30),

            _buildSectionTitle("Últimos Registros de Salud"),

            const SizedBox(height: 16),
            _buildDataCard("Nivel de Glucosa", lastGlucose, Icons.bloodtype),
            const SizedBox(height: 16),
            _buildDataCard(
              "Presión Arterial",
              lastPressure,
              Icons.monitor_heart,
            ),

            const SizedBox(height: 30),

            _buildSectionTitle("Historial de registros"),
            const SizedBox(height: 10),
            _buildHistoryList(),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color.fromRGBO(0, 174, 238, 1),
      ),
    );
  }

  Widget _buildDataCard(String label, String value, IconData icon) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: const Color.fromRGBO(0, 174, 238, 1)),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }

  Widget _buildHistoryList() {
    // Simulación de historial. Reemplaza por datos reales si es necesario.
    final history = [
      {"fecha": "08/07/2025", "glucosa": "105 mg/dL", "presion": "120/80"},
      {"fecha": "07/07/2025", "glucosa": "108 mg/dL", "presion": "122/84"},
      {"fecha": "06/07/2025", "glucosa": "111 mg/dL", "presion": "124/86"},
    ];

    return Column(
      children:
          history.map((registro) {
            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                leading: const Icon(Icons.history, color: Colors.grey),
                title: Text("Fecha: ${registro['fecha']}"),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Glucosa: ${registro['glucosa']}"),
                    Text("Presión: ${registro['presion']}"),
                  ],
                ),
              ),
            );
          }).toList(),
    );
  }
}
