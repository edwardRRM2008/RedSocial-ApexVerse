import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class ComunidadesScreen extends StatelessWidget {
  const ComunidadesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApexPage(
      title: 'Comunidades',
      actions: [
        IconButton(
          tooltip: 'Crear comunidad',
          onPressed: () => showApexMessage(context, 'Crear comunidad'),
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
        const SizedBox(width: 8),
      ],
      body: const Center(child: Text('Aún no hay comunidades disponibles.')),
    );
  }
}

@Preview(name: 'Comunidades ApexVerse', group: 'ApexVerse')
Widget comunidadesScreenPreview() =>
    const MaterialApp(home: Scaffold(body: ComunidadesScreen()));
