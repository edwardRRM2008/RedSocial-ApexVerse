import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/screens/chats_screen.dart';
import 'package:redsocial/screens/comunidades_screen.dart';
import 'package:redsocial/screens/juegos_screen.dart';
import 'package:redsocial/screens/perfil_screen.dart';
import 'package:redsocial/screens/sedes_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  int _destinoSeleccionado = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _destinoSeleccionado,
        children: [
          _paginaInicio(),
          const ChatsScreen(),
          const ComunidadesScreen(),
          const JuegosScreen(),
          const SedesScreen(),
          const PerfilScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _destinoSeleccionado,
        onDestinationSelected: (index) {
          setState(() => _destinoSeleccionado = index);
        },
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFFE6D5),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Comunidad',
          ),
          NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports_rounded),
            label: 'Jugar',
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on_rounded),
            label: 'Sedes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  Widget _paginaInicio() {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 226, 226, 226),
      appBar: AppBar(
        title: Image.asset(
          key: const Key('logo_feed'),
          'assets/images/logo_apexverse.png',
          height: 160,
          width: 180,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Aún no hay publicaciones.', key: Key('feed_empty_state')),
      ),
    );
  }
}

@Preview(name: 'Feed ApexVerse', group: 'ApexVerse')
Widget feedScreenPreview() => const MaterialApp(home: FeedScreen());
