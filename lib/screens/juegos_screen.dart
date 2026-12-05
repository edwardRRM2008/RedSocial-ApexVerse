import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class JuegosScreen extends StatelessWidget {
  const JuegosScreen({super.key});

  static const _retos = [
    _RetoData(
      nombre: 'Lucía Martínez',
      juego: 'Apex Legends',
      rango: 'Platino II',
      iniciales: 'LM',
      color: Color(0xFFFFE3D0),
    ),
    _RetoData(
      nombre: 'Diego Ruiz',
      juego: 'Valorant',
      rango: 'Oro I',
      iniciales: 'DR',
      color: Color(0xFFFFE0E2),
    ),
    _RetoData(
      nombre: 'Nico García',
      juego: 'Overwatch 2',
      rango: 'Diamante',
      iniciales: 'NG',
      color: Color(0xFFE5E2FF),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ApexPage(
      title: 'Juegos 1 a 1',
      subtitle: 'Reta a alguien y demuestra tu nivel',
      actions: [
        IconButton(
          tooltip: 'Historial',
          onPressed: () => showApexMessage(context, 'Historial de partidas'),
          icon: const Icon(Icons.history_rounded),
        ),
        const SizedBox(width: 8),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _BannerReto(onTap: () => showApexMessage(context, 'Buscando rival...')),
          const ApexSectionTitle('Jugadores disponibles'),
          for (final reto in _retos)
            _TarjetaReto(
              reto: reto,
              alRetar: () => showApexMessage(
                context,
                'Invitación enviada a ${reto.nombre}',
              ),
            ),
          const SizedBox(height: 4),
          const Center(
            child: Text(
              'Las partidas son amistosas y se juegan por invitación.',
              textAlign: TextAlign.center,
              style: TextStyle(color: apexMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerReto extends StatelessWidget {
  const _BannerReto({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF17171D), Color(0xFF343139)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '¿Listo para el duelo?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Encuentra un rival para jugar 1 a 1.',
                  style: TextStyle(color: Color(0xFFD0CFD4), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Buscar rival',
            onPressed: onTap,
            style: IconButton.styleFrom(
              backgroundColor: apexOrange,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.sports_martial_arts_rounded),
          ),
        ],
      ),
    );
  }
}

class _RetoData {
  const _RetoData({
    required this.nombre,
    required this.juego,
    required this.rango,
    required this.iniciales,
    required this.color,
  });

  final String nombre;
  final String juego;
  final String rango;
  final String iniciales;
  final Color color;
}

class _TarjetaReto extends StatelessWidget {
  const _TarjetaReto({required this.reto, required this.alRetar});

  final _RetoData reto;
  final VoidCallback alRetar;

  @override
  Widget build(BuildContext context) {
    return ApexCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          ApexAvatar(
            initials: reto.iniciales,
            radius: 25,
            online: true,
            color: reto.color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reto.nombre,
                  style: const TextStyle(
                    color: apexInk,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${reto.juego} · ${reto.rango}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: apexMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: alRetar,
            style: FilledButton.styleFrom(
              backgroundColor: apexOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: const StadiumBorder(),
            ),
            child: const Text('Retar'),
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Juegos 1 a 1 ApexVerse', group: 'ApexVerse')
Widget juegosScreenPreview() =>
    const MaterialApp(home: Scaffold(body: JuegosScreen()));
