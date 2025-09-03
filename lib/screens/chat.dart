import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:health_trackk/config.dart';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? doctor;
  String? patientId;
  bool _loading = true;
  String? errorMsg;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _fetchPatientId();
    await _fetchDoctor();
  }

  Future<void> _fetchPatientId() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final res = await http.get(
        Uri.parse('$baseUrl:3001/api/paciente/perfil'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          patientId = data['Id_paciente'] ?? data['id'] ?? '';
        });
      } else if (res.statusCode == 401) {
        await _authService.deleteToken();
        if (mounted) Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      print('Error fetching patient profile: $e');
    }
  }

  Future<void> _fetchDoctor() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final res = await http.get(
        Uri.parse('$baseUrl:3001/api/medico/medico-por-paciente'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          doctor = {
            "Id_medico": data["Id_medico"],
            "name":
                "Dr. ${data["nombres"]} ${data["apellidoP"]} ${data["apellidoM"]}",
          };
          _loading = false;
          errorMsg = null;
        });
      } else if (res.statusCode == 401) {
        await _authService.deleteToken();
        if (mounted) Navigator.pushReplacementNamed(context, '/');
      } else {
        setState(() {
          errorMsg = 'No se pudo cargar el médico. Intente nuevamente.';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMsg = 'No se pudo cargar el médico. Intente nuevamente.';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
        bottomNavigationBar: _BottomNavBar(currentIndex: 1),
      );
    }

    if (errorMsg != null) {
      return Scaffold(
        body: Center(child: Text(errorMsg!)),
        bottomNavigationBar: _BottomNavBar(currentIndex: 1),
      );
    }

    if (doctor == null || patientId == null || patientId!.isEmpty) {
      return Scaffold(
        body: const Center(child: Text('No se pudo cargar la información.')),
        bottomNavigationBar: _BottomNavBar(currentIndex: 1),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        title: const Text('Chats'),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
        leading: Container(),
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color.fromRGBO(0, 174, 238, 1),
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(
              doctor!['name'],
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text("Dale click para abrir chat"),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => ChatDetailScreen(
                        doctorId: doctor!["Id_medico"].toString(),
                        patientId: patientId!,
                        doctorName: doctor!["name"],
                      ),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: _BottomNavBar(currentIndex: 1),
    );
  }
}

class ChatDetailScreen extends StatefulWidget {
  final String doctorId;
  final String patientId;
  final String doctorName;

  const ChatDetailScreen({
    Key? key,
    required this.doctorId,
    required this.patientId,
    required this.doctorName,
  }) : super(key: key);

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _messages = [];
  final TextEditingController _messageController = TextEditingController();
  bool _loadingMessages = true;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  Future<void> _loadMessages() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final res = await http.get(
        Uri.parse(
          '$baseUrl:3001/api/mensajes/mensajes?Id_medico=${widget.doctorId}&Id_paciente=${widget.patientId}',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        setState(() {
          _messages =
              data.map<Map<String, dynamic>>((msg) {
                return {
                  "sender": (msg['enviado_por'] == 'paciente'),
                  "message": msg["contenido_mensaje"],
                  "time": msg["hora"] ?? '',
                };
              }).toList();
          _loadingMessages = false;
        });
      } else if (res.statusCode == 401) {
        await _authService.deleteToken();
        if (mounted) Navigator.pushReplacementNamed(context, '/');
      }
    } catch (e) {
      print("Error loading messages: $e");
      setState(() => _loadingMessages = false);
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    final messageText = _messageController.text.trim();
    _messageController.clear();

    setState(() {
      _messages.add({
        "sender": true,
        "message": messageText,
        "time": _getCurrentTime(),
      });
    });

    try {
      final res = await http.post(
        Uri.parse('$baseUrl:3001/api/mensajes/mensajes'),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: json.encode({
          "Id_medico": int.parse(widget.doctorId),
          "Id_paciente": widget.patientId,
          "contenido_mensaje": messageText,
        }),
      );

      if (res.statusCode != 200 && res.statusCode != 201) {
        print('Failed to send message. Status code: ${res.statusCode}');
      }
    } catch (e) {
      print("Error sending message: $e");
    }
  }

  String _getCurrentTime() {
    final now = DateTime.now();
    return '${now.hour}:${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat con ${widget.doctorName}'),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child:
                _loadingMessages
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                      reverse: true,
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[_messages.length - 1 - index];
                        return ChatBubble(
                          isSender: msg['sender'],
                          message: msg['message'],
                          time: msg['time'],
                        );
                      },
                    ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Escribe un mensaje...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _sendMessage,
                  style: ElevatedButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(12),
                    backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
                  ),
                  child: const Icon(Icons.send, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF3F3F3),
    );
  }
}

class ChatBubble extends StatelessWidget {
  final bool isSender;
  final String message;
  final String time;

  const ChatBubble({
    Key? key,
    required this.isSender,
    required this.message,
    required this.time,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        crossAxisAlignment:
            isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color:
                  isSender
                      ? const Color.fromRGBO(0, 174, 238, 1)
                      : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    color: isSender ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    color: isSender ? Colors.white70 : Colors.black54,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;

  const _BottomNavBar({required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      selectedItemColor: const Color.fromRGBO(0, 174, 238, 1),
      unselectedItemColor: Colors.grey,
      currentIndex: currentIndex,
      onTap: (index) {
        if (index == 0)
          Navigator.pushNamed(context, '/home');
        else if (index == 2)
          Navigator.pushNamed(context, '/profile');
        else if (index == 3)
          Navigator.pushNamed(context, '/emergency');
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        BottomNavigationBarItem(icon: Icon(Icons.warning), label: 'Emergencia'),
      ],
    );
  }
}
