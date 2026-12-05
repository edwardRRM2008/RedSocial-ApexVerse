import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/models/publicacion.dart';
import 'package:redsocial/services/feed_repository.dart';
import 'package:redsocial/screens/chats_screen.dart';
import 'package:redsocial/screens/comunidades_screen.dart';
import 'package:redsocial/screens/juegos_screen.dart';
import 'package:redsocial/screens/perfil_screen.dart';
import 'package:redsocial/screens/sedes_screen.dart';

const _naranjaApex = Color(0xFFF97316);
const _negroApex = Color(0xFF0B0B0F);
const _fondoApex = Color(0xFFF5F5F7);

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key, this.feedRepository = const FeedRepository()});

  final FeedRepository feedRepository;

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late final List<Publicacion> _publicaciones;
  int _destinoSeleccionado = 0;

  @override
  void initState() {
    super.initState();
    _publicaciones = widget.feedRepository.obtenerPublicaciones();
  }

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
            label: 'Juegos',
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
      backgroundColor: _fondoApex,
      appBar: AppBar(
        title: Image.asset(
          key: const Key('logo_feed'),
          'assets/images/logo_apexverse.jpeg',
          height: 40,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _publicaciones.length,
        itemBuilder: (context, index) {
          final publicacion = _publicaciones[index];
          return _TarjetaPublicacion(
            publicacion: publicacion,
            alAlternarLike: () {
              setState(publicacion.alternarLike);
            },
          );
        },
      ),
    );
  }
}

class _TarjetaPublicacion extends StatelessWidget {
  const _TarjetaPublicacion({
    required this.publicacion,
    required this.alAlternarLike,
  });

  final Publicacion publicacion;
  final VoidCallback alAlternarLike;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('publicacion_${publicacion.id}'),
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              publicacion.autor,
              style: const TextStyle(
                color: _negroApex,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '@${publicacion.username}',
              style: const TextStyle(color: Color(0xFF707078)),
            ),
            const SizedBox(height: 12),
            Text(publicacion.texto, style: const TextStyle(color: _negroApex)),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${publicacion.likesCount}',
                  key: Key('contador_likes_${publicacion.id}'),
                  style: const TextStyle(
                    color: _negroApex,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Me gusta',
                  style: TextStyle(color: Color(0xFF707078)),
                ),
                const Spacer(),
                TextButton.icon(
                  key: Key('boton_like_${publicacion.id}'),
                  onPressed: alAlternarLike,
                  style: TextButton.styleFrom(
                    foregroundColor: publicacion.dioLike
                        ? _naranjaApex
                        : const Color(0xFF707078),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  icon: Icon(
                    publicacion.dioLike
                        ? Icons.favorite
                        : Icons.favorite_border,
                  ),
                  label: const Text('Me gusta'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Feed ApexVerse', group: 'ApexVerse')
Widget feedScreenPreview() => const MaterialApp(home: FeedScreen());
