import 'package:flutter/material.dart';

class ProfileBottomNavBar {
  static Widget build(BuildContext context, int currentIndex) {
    return BottomNavigationBar(
      selectedItemColor: const Color.fromRGBO(0, 174, 238, 1),
      unselectedItemColor: Colors.grey,
      currentIndex: currentIndex,
      onTap: (index) {
        if (index == 0) {
          Navigator.pushNamed(context, '/home');
        } else if (index == 1) {
          Navigator.pushNamed(context, '/chat');
        } else if (index == 2) {
          Navigator.pushNamed(context, '/profile');
        } else if (index == 3) {
          Navigator.pushNamed(context, '/emergency');
        }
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