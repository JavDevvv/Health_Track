import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../services/auth_service.dart';
import '../../config.dart';

class DoctorChatScreen extends StatefulWidget {
  const DoctorChatScreen({Key? key}) : super(key: key);

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final AuthService _authService = AuthService();
  List<dynamic> _assignedPatients = [];
  bool _loading = true;
  String? errorMsg;
  String? _doctorId;

  @override
  void initState() {
    super.initState();
    _fetchDoctorId();
    _fetchAssignedPatients();
  }

  Future<void> _fetchDoctorId() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl:3001/api/medico/perfil'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() => _doctorId = data['Id_medico'].toString());
      }
    } catch (e) {
      print('Error fetching doctor ID: $e');
    }
  }

  Future<void> _fetchAssignedPatients() async {
    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl:3001/api/medico/pacientes'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _assignedPatients = data;
          _loading = false;
          errorMsg = null;
        });
      } else if (response.statusCode == 401) {
        await _authService.deleteToken();
        if (mounted) Navigator.pushReplacementNamed(context, '/');
      } else {
        setState(() {
          errorMsg = 'Error al cargar pacientes';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMsg = 'Error de conexión';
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

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      appBar: AppBar(
        title: const Text('   Chat con Pacientes'),
        backgroundColor: const Color.fromRGBO(0, 174, 238, 1),
        leading: Container(),
      ),
      body:
          _assignedPatients.isEmpty
              ? const Center(child: Text('No tienes pacientes asignados'))
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _assignedPatients.length,
                itemBuilder: (context, index) {
                  final patient = _assignedPatients[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color.fromRGBO(0, 174, 238, 1),
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(
                        '${patient['nombres']} ${patient['apellidoP']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        if (_doctorId != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => DoctorChatDetailScreen(
                                    doctorId: _doctorId!,
                                    patientId:
                                        patient['Id_paciente'].toString(),
                                    patientName:
                                        '${patient['nombres']} ${patient['apellidoP']}',
                                  ),
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
      bottomNavigationBar: _BottomNavBar(currentIndex: 1),
    );
  }
}

class DoctorChatDetailScreen extends StatefulWidget {
  final String doctorId;
  final String patientId;
  final String patientName;

  const DoctorChatDetailScreen({
    Key? key,
    required this.doctorId,
    required this.patientId,
    required this.patientName,
  }) : super(key: key);

  @override
  State<DoctorChatDetailScreen> createState() => _DoctorChatDetailScreenState();
}

class _DoctorChatDetailScreenState extends State<DoctorChatDetailScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _messageController = TextEditingController();
  List<Map<String, dynamic>> _messages = [];
  bool _loading = true;
  bool _sending = false;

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
      final response = await http.get(
        Uri.parse(
          '$baseUrl:3001/api/mensajes/mensajes?Id_medico=${widget.doctorId}&Id_paciente=${widget.patientId}',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        setState(() {
          _messages =
              data.map<Map<String, dynamic>>((msg) {
                return {
                  'isDoctor': msg['enviado_por'] == 'medico',
                  'message': msg['contenido_mensaje'],
                  'time': _formatTime(msg['hora']),
                };
              }).toList();
          _loading = false;
        });
      }
    } catch (e) {
      print('Error loading messages: $e');
      setState(() => _loading = false);
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty || _sending) return;

    final token = await _authService.getToken();
    if (token == null) {
      if (mounted) Navigator.pushReplacementNamed(context, '/');
      return;
    }

    setState(() => _sending = true);
    final messageText = _messageController.text.trim();
    final newMessage = {
      'isDoctor': true,
      'message': messageText,
      'time': _getCurrentTime(),
    };

    setState(() {
      _messages.add(newMessage);
      _messageController.clear();
    });

    try {
      final response = await http.post(
        Uri.parse('$baseUrl:3001/api/mensajes/mensajes'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'Id_medico': int.parse(widget.doctorId),
          'Id_paciente': widget.patientId,
          'contenido_mensaje': messageText,
        }),
      );

      if (response.statusCode != 201) {
        setState(() {
          _messages.removeLast();
          _messageController.text = messageText;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al enviar el mensaje')),
        );
      }
    } catch (e) {
      print('Error sending message: $e');
      setState(() {
        _messages.removeLast();
        _messageController.text = messageText;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Error de conexión')));
    } finally {
      setState(() => _sending = false);
    }
  }

  String _formatTime(String? time) {
    if (time == null) return '';
    try {
      final parts = time.split(':');
      if (parts.length >= 2) {
        return '${parts[0]}:${parts[1]}';
      }
      return time;
    } catch (e) {
      return time;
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
        title: Text('Chat con ${widget.patientName}'),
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
                _loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                      reverse: true,
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[_messages.length - 1 - index];
                        return ChatBubble(
                          isSender: msg['isDoctor'],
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
                _sending
                    ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                    : ElevatedButton(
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
          Navigator.pushNamed(context, '/medHome');
        else if (index == 2)
          Navigator.pushNamed(context, '/medProfile');
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
      ],
    );
  }
}
