import 'package:flutter/material.dart';
import 'registration_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void _navigateToRegistration(BuildContext context, String role) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => RegistrationScreen(role: role)),
    );
  }

  Widget _buildRoleButton({
    required BuildContext context,
    required String label,
    required Color color,
    required IconData icon,
    required String role,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 28, color: Colors.white),
      label: Text(
        label,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
        backgroundColor: color,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        shadowColor: color.withOpacity(0.6),
      ),
      onPressed: () => _navigateToRegistration(context, role),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecciona tu rol'),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
        centerTitle: true,
        elevation: 3,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildRoleButton(
                  context: context,
                  label: 'Paciente',
                  color: Colors.orange.shade700,
                  icon: Icons.person,
                  role: 'paciente',
                ),
                const SizedBox(height: 24),
                _buildRoleButton(
                  context: context,
                  label: 'Responsable',
                  color: Colors.green.shade700,
                  icon: Icons.supervisor_account,
                  role: 'responsable',
                ),
                const SizedBox(height: 24),
                _buildRoleButton(
                  context: context,
                  label: 'Médico',
                  color: Colors.blue.shade700,
                  icon: Icons.medical_services,
                  role: 'medico',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
