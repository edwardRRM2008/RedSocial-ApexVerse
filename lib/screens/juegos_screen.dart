import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class JuegosScreen extends StatefulWidget {
  const JuegosScreen({super.key});

  @override
  State<JuegosScreen> createState() => _JuegosScreenState();
}

class _JuegosScreenState extends State<JuegosScreen> {
  final List<String?> _casillas = List<String?>.filled(9, null);
  String _turno = 'X';
  String? _ganador;
  bool _empate = false;

  static const _combinacionesGanadoras = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  void _jugar(int indice) {
    if (_casillas[indice] != null || _ganador != null || _empate) return;

    setState(() {
      _casillas[indice] = _turno;
      if (_combinacionesGanadoras.any(
        (combinacion) =>
            combinacion.every((casilla) => _casillas[casilla] == _turno),
      )) {
        _ganador = _turno;
      } else if (_casillas.every((casilla) => casilla != null)) {
        _empate = true;
      } else {
        _turno = _turno == 'X' ? 'O' : 'X';
      }
    });
  }

  void _reiniciar() {
    setState(() {
      for (var i = 0; i < _casillas.length; i++) {
        _casillas[i] = null;
      }
      _turno = 'X';
      _ganador = null;
      _empate = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final mensaje = _ganador != null
        ? '¡Gana $_ganador!'
        : _empate
        ? '¡Empate!'
        : 'Turno de $_turno';

    return ApexPage(
      title: 'Juegos 1 a 1',
      subtitle: '3 en raya',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Dos jugadores, un mismo dispositivo',
                style: TextStyle(color: apexMuted),
              ),
              const SizedBox(height: 12),
              Text(
                mensaje,
                key: const Key('juego_estado'),
                style: const TextStyle(
                  color: apexInk,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _casillas.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemBuilder: (context, index) {
                      final valor = _casillas[index];
                      return FilledButton(
                        key: Key('casilla_$index'),
                        onPressed: valor == null && _ganador == null && !_empate
                            ? () => _jugar(index)
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          disabledBackgroundColor: Colors.white,
                          foregroundColor: valor == 'X' ? apexOrange : apexInk,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: apexBorder),
                          ),
                        ),
                        child: Text(
                          valor ?? '',
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                key: const Key('reiniciar_juego'),
                onPressed: _reiniciar,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Nueva partida'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Juegos 1 a 1 ApexVerse', group: 'ApexVerse')
Widget juegosScreenPreview() =>
    const MaterialApp(home: Scaffold(body: JuegosScreen()));
