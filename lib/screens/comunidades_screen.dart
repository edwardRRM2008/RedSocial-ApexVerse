import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class ComunidadesScreen extends StatefulWidget {
  const ComunidadesScreen({super.key});

  @override
  State<ComunidadesScreen> createState() => _ComunidadesScreenState();
}

class _ComunidadesScreenState extends State<ComunidadesScreen> {
  final Set<String> _unidas = {'Apex Legends LATAM'};

  static const _comunidades = [
    _ComunidadData(
      nombre: 'Apex Legends LATAM',
      descripcion: 'Arma tu escuadra y comparte tus mejores jugadas.',
      miembros: '12.8k',
      etiqueta: 'Battle royale',
      iniciales: 'AL',
      color: Color(0xFFFFE3D0),
    ),
    _ComunidadData(
      nombre: 'Valorant en español',
      descripcion: 'Agentes, estrategias y partidas con la comunidad.',
      miembros: '8.4k',
      etiqueta: 'FPS',
      iniciales: 'VA',
      color: Color(0xFFFFE0E2),
    ),
    _ComunidadData(
      nombre: 'Gaming chill',
      descripcion: 'Un espacio para conocer gente y jugar sin presión.',
      miembros: '3.1k',
      etiqueta: 'Social',
      iniciales: 'GC',
      color: Color(0xFFE5E2FF),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ApexPage(
      title: 'Comunidades',
      subtitle: 'Encuentra tu próxima escuadra',
      actions: [
        IconButton(
          tooltip: 'Crear comunidad',
          onPressed: () => showApexMessage(context, 'Crear comunidad'),
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
        const SizedBox(width: 8),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          TextField(
            decoration: apexSearchDecoration('Buscar comunidades'),
          ),
          const SizedBox(height: 18),
          const ApexSectionTitle('Recomendadas para ti'),
          for (final comunidad in _comunidades)
            _TarjetaComunidad(
              comunidad: comunidad,
              unida: _unidas.contains(comunidad.nombre),
              alTocarUnirse: () {
                setState(() {
                  if (!_unidas.add(comunidad.nombre)) {
                    _unidas.remove(comunidad.nombre);
                  }
                });
              },
            ),
        ],
      ),
    );
  }
}

class _ComunidadData {
  const _ComunidadData({
    required this.nombre,
    required this.descripcion,
    required this.miembros,
    required this.etiqueta,
    required this.iniciales,
    required this.color,
  });

  final String nombre;
  final String descripcion;
  final String miembros;
  final String etiqueta;
  final String iniciales;
  final Color color;
}

class _TarjetaComunidad extends StatelessWidget {
  const _TarjetaComunidad({
    required this.comunidad,
    required this.unida,
    required this.alTocarUnirse,
  });

  final _ComunidadData comunidad;
  final bool unida;
  final VoidCallback alTocarUnirse;

  @override
  Widget build(BuildContext context) {
    return ApexCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: comunidad.color,
                child: Text(
                  comunidad.iniciales,
                  style: const TextStyle(
                    color: apexInk,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      comunidad.nombre,
                      style: const TextStyle(
                        color: apexInk,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${comunidad.miembros} miembros',
                      style: const TextStyle(color: apexMuted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Más opciones',
                onPressed: () =>
                    showApexMessage(context, comunidad.nombre),
                icon: const Icon(Icons.more_horiz_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            comunidad.descripcion,
            style: const TextStyle(color: apexMuted, height: 1.4),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  comunidad.etiqueta,
                  style: const TextStyle(
                    color: apexOrange,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              unida
                  ? OutlinedButton(
                      onPressed: alTocarUnirse,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: apexInk,
                        side: const BorderSide(color: apexBorder),
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Miembro'),
                    )
                  : FilledButton(
                      onPressed: alTocarUnirse,
                      style: FilledButton.styleFrom(
                        backgroundColor: apexOrange,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Unirme'),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}

@Preview(name: 'Comunidades ApexVerse', group: 'ApexVerse')
Widget comunidadesScreenPreview() =>
    const MaterialApp(home: Scaffold(body: ComunidadesScreen()));
