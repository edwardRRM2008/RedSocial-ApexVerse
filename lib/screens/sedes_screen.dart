import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class SedesScreen extends StatefulWidget {
  const SedesScreen({super.key, this.mapWidget});

  final Widget? mapWidget;

  @override
  State<SedesScreen> createState() => _SedesScreenState();
}

class _SedesScreenState extends State<SedesScreen> {
  GoogleMapController? _mapController;
  String _sedeSeleccionada = 'sjl';

  static const _sedes = [
    _SedeCertus(
      id: 'sjl',
      nombre: 'CERTUS SJL',
      distrito: 'San Juan de Lurigancho',
      direccion: 'Av. Próceres de la Independencia, SJL',
      posicion: LatLng(-12.0171, -77.0018),
    ),
    _SedeCertus(
      id: 'surco',
      nombre: 'CERTUS Surco',
      distrito: 'Santiago de Surco',
      direccion: 'Av. Santiago de Surco, Surco Viejo',
      posicion: LatLng(-12.1401034, -76.9935256),
    ),
    _SedeCertus(
      id: 'ves',
      nombre: 'CERTUS VES',
      distrito: 'Villa El Salvador',
      direccion: 'Av. Pachacútec 403, Villa El Salvador',
      posicion: LatLng(-12.1847484, -76.9415238),
    ),
  ];

  _SedeCertus get _sedeActual =>
      _sedes.firstWhere((sede) => sede.id == _sedeSeleccionada);

  Future<void> _seleccionarSede(_SedeCertus sede) async {
    setState(() => _sedeSeleccionada = sede.id);
    final controller = _mapController;
    if (controller != null) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(sede.posicion, 14),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ApexPage(
      title: 'Sedes',
      subtitle: 'Encuentra tu campus Certus',
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: apexOrange,
                    size: 20,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${_sedes.length} sedes en Lima · ${_sedeActual.distrito}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: apexInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    widget.mapWidget ??
                        GoogleMap(
                          initialCameraPosition: const CameraPosition(
                            target: LatLng(-12.087, -76.990),
                            zoom: 10.2,
                          ),
                          markers: {
                            for (final sede in _sedes)
                              Marker(
                                markerId: MarkerId(sede.id),
                                position: sede.posicion,
                                infoWindow: InfoWindow(
                                  title: sede.nombre,
                                  snippet: sede.distrito,
                                ),
                                icon: BitmapDescriptor.defaultMarkerWithHue(
                                  sede.id == _sedeSeleccionada
                                      ? BitmapDescriptor.hueOrange
                                      : BitmapDescriptor.hueRed,
                                ),
                                onTap: () => _seleccionarSede(sede),
                              ),
                          },
                          mapToolbarEnabled: false,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          onMapCreated: (controller) {
                            _mapController = controller;
                          },
                        ),
                    Positioned(
                      right: 12,
                      top: 12,
                      child: IconButton.filled(
                        tooltip: 'Centrar en ${_sedeActual.nombre}',
                        onPressed: () => _seleccionarSede(_sedeActual),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: apexInk,
                        ),
                        icon: const Icon(Icons.my_location_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 108,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _sedes.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final sede = _sedes[index];
                  final seleccionada = sede.id == _sedeSeleccionada;
                  return SizedBox(
                    width: 260,
                    child: Material(
                      color: seleccionada
                          ? const Color(0xFFFFF1E8)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        key: Key('sede_${sede.id}'),
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _seleccionarSede(sede),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: seleccionada ? apexOrange : apexBorder,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: seleccionada
                                      ? apexOrange
                                      : const Color(0xFFFFE6D5),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.location_city_rounded,
                                  color: seleccionada
                                      ? Colors.white
                                      : apexOrange,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      sede.nombre,
                                      style: const TextStyle(
                                        color: apexInk,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      sede.direccion,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: apexMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SedeCertus {
  const _SedeCertus({
    required this.id,
    required this.nombre,
    required this.distrito,
    required this.direccion,
    required this.posicion,
  });

  final String id;
  final String nombre;
  final String distrito;
  final String direccion;
  final LatLng posicion;
}

@Preview(name: 'Sedes ApexVerse', group: 'ApexVerse')
Widget sedesScreenPreview() => const MaterialApp(
  home: SedesScreen(
    mapWidget: ColoredBox(
      color: Color(0xFFE8ECEB),
      child: Center(
        child: Icon(Icons.map_outlined, size: 64, color: apexMuted),
      ),
    ),
  ),
);
