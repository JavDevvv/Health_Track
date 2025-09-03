import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/medico/all_notifications_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/forgot_password.dart';
import 'screens/home.dart';
import 'screens/glucosedeets.dart';
import 'screens/blood_deets.dart';
import 'screens/emergency.dart';
import 'screens/profile/profile_screen.dart.dart';
import 'screens/chat.dart';
import 'screens/regGlucosa.dart';
import 'screens/regPresion.dart';
import 'screens/medico/MedicoHome.dart';
import 'screens/role register/newUser.dart';
import 'screens/responsable/responsible_home_screen.dart';
import 'screens/responsable/patient_detail_screen.dart';
import 'screens/role register/role_selection_screen.dart';
import 'screens/role register/registration_screen.dart';
import 'screens/responsable/responsable_profile.dart';
import 'screens/responsable/glucosedeets.dart';
import 'screens/responsable/blooddeets.dart';
import 'screens/medico/pacienteInfo.dart';
import 'screens/medico/doctor_patient_glucose_details.dart';
import 'screens/medico/doctor_patient_blood_pressure_details.dart';
import 'screens/medico/doctor_all_patients_screen.dart';
import 'screens/medico/doctor_chat_screen.dart';
import 'screens/medico/medico_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Widget _buildErrorScreen(String message) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(child: Text('Error: $message')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HealthTrack',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot_password': (context) => ForgotPasswordScreen(),
        '/home': (context) => const HomeScreen(),
        '/glucose': (context) => const GlucoseDetailsScreen(),
        '/blood': (context) => const BloodPressureDetailsScreen(),
        '/emergency': (context) => const EmergencyAlertScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/chat': (context) => const ChatScreen(),
        '/regGlucose': (context) => const RegisterGlucoseScreen(),
        '/regPressure': (context) => const RegisterBloodPressureScreen(),
        '/medHome': (context) => const DoctorHomeScreen(),
        '/new': (context) => const NewUserScreen(),
        '/ResHome': (context) => const ResponsibleHomeScreen(),
        '/patientDetails': (context) => const PatientDetailScreen(),
        '/roleSelection': (context) => const RoleSelectionScreen(),
        '/registration': (context) => RegistrationScreen(role: 'paciente'),
        '/Resprofile': (context) => const ResponsableProfileScreen(),
        '/allPatients': (context) => const DoctorAllPatientsScreen(),
        '/patientGlucose': (context) => const PatientGlucoseDetailsScreen(),
        '/medChat': (context) => const DoctorChatScreen(),
        '/medProfile': (context) => const MedicoProfileScreen(),
        '/allNotifications': (context) => const AllNotificationsScreen(),

        '/patientBloodPressure':
            (context) => const PatientBloodPressureDetailsScreen(),
        '/medicoPacienteG': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map;
          return DoctorPatientGlucoseDetailsScreen(
            patientId: args['patientId'],
            patientName: args['patientName'],
          );
        },
        '/medicoPacienteBP': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map;
          return DoctorPatientBloodPressureDetailsScreen(
            patientId: args['patientId'],
            patientName: args['patientName'],
          );
        },
        '/doctorPatientDetail': (context) {
          final args = ModalRoute.of(context)?.settings.arguments;

          if (args == null || args is! Map<String, dynamic>) {
            return _buildErrorScreen(
              'No se proporcionó información del paciente',
            );
          }

          final patientId =
              args['patientId']?.toString(); // Ensure it's a string
          final patientName = args['patientName']?.toString() ?? 'Paciente';

          if (patientId == null || patientId.isEmpty) {
            return _buildErrorScreen('ID de paciente no proporcionado');
          }

          return DoctorPatientDetailScreen(
            patientId: patientId, // Now passing as String
            patientName: patientName,
          );
        },
      },
      locale: const Locale('es', 'ES'),
      supportedLocales: const [Locale('es', 'ES')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
