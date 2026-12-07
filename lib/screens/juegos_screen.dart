import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class JuegosScreen extends StatelessWidget {
  const JuegosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApexPage(
      title: 'Juegos 1 a 1',
      body: const Center(child: Text('Aún no hay jugadores disponibles.')),
    );
  }
}

@Preview(name: 'Juegos 1 a 1 ApexVerse', group: 'ApexVerse')
Widget juegosScreenPreview() =>
    const MaterialApp(home: Scaffold(body: JuegosScreen()));
