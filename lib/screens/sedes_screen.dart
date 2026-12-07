import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class SedesScreen extends StatelessWidget {
  const SedesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApexPage(
      title: 'Sedes',
      body: const Center(child: Text('No hay sedes configuradas.')),
    );
  }
}

@Preview(name: 'Sedes ApexVerse', group: 'ApexVerse')
Widget sedesScreenPreview() =>
    const MaterialApp(home: Scaffold(body: SedesScreen()));
