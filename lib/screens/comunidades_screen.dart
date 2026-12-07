import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:redsocial/models/comunidad.dart';
import 'package:redsocial/services/comunidad_repository.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class ComunidadesScreen extends StatefulWidget {
  const ComunidadesScreen({
    super.key,
    this.comunidadRepository = const ComunidadRepository(),
    this.firebaseUid,
  });

  final ComunidadRepository comunidadRepository;
  final String? firebaseUid;

  @override
  State<ComunidadesScreen> createState() => _ComunidadesScreenState();
}

class _ComunidadesScreenState extends State<ComunidadesScreen> {
  final _controladorBusqueda = TextEditingController();
  String _consulta = '';

  @override
  void dispose() {
    _controladorBusqueda.dispose();
    super.dispose();
  }

  String? get _uid =>
      widget.firebaseUid ??
      (Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid);

  Future<void> _crearComunidad() async {
    final uid = _uid;
    if (uid == null) {
      showApexMessage(context, 'Inicia sesión para crear una comunidad.');
      return;
    }

    final nombre = TextEditingController();
    final descripcion = TextEditingController();
    final categoria = TextEditingController();
    final creado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Crear comunidad'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('community_create_name'),
                controller: nombre,
                maxLength: 60,
                decoration: const InputDecoration(labelText: 'Nombre'),
              ),
              TextField(
                key: const Key('community_create_description'),
                controller: descripcion,
                maxLength: 300,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Descripción'),
              ),
              TextField(
                key: const Key('community_create_category'),
                controller: categoria,
                maxLength: 40,
                decoration: const InputDecoration(labelText: 'Categoría'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('community_create_submit'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Crear'),
          ),
        ],
      ),
    );

    if (creado != true) {
      nombre.dispose();
      descripcion.dispose();
      categoria.dispose();
      return;
    }

    try {
      await widget.comunidadRepository.crearComunidad(
        creadorUid: uid,
        nombre: nombre.text,
        descripcion: descripcion.text,
        categoria: categoria.text,
      );
      if (!mounted) return;
      showApexMessage(context, 'Comunidad creada.');
    } on ArgumentError catch (error) {
      if (!mounted) return;
      showApexMessage(
        context,
        error.message?.toString() ?? 'Datos no válidos.',
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      showApexMessage(
        context,
        'No se pudo crear la comunidad (${error.code}).',
      );
    } finally {
      nombre.dispose();
      descripcion.dispose();
      categoria.dispose();
    }
  }

  Future<void> _alternarMembresia(Comunidad comunidad) async {
    final uid = _uid;
    if (uid == null) {
      showApexMessage(context, 'Inicia sesión para unirte.');
      return;
    }

    try {
      await widget.comunidadRepository.unirse(comunidad.id, uid);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      showApexMessage(
        context,
        'No se pudo unir a la comunidad (${error.code}).',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ApexPage(
      title: 'Comunidades',
      actions: [
        IconButton(
          tooltip: 'Crear comunidad',
          onPressed: _crearComunidad,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
        const SizedBox(width: 8),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              key: const Key('community_search_input'),
              controller: _controladorBusqueda,
              onChanged: (value) => setState(() {
                _consulta = value.trim().toLowerCase();
              }),
              decoration: apexSearchDecoration('Buscar comunidades'),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Comunidad>>(
              stream: widget.comunidadRepository.observarComunidades(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text('No se pudieron cargar las comunidades.'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final comunidades = snapshot.data!
                    .where(
                      (comunidad) =>
                          comunidad.nombre.toLowerCase().contains(_consulta) ||
                          comunidad.categoria.toLowerCase().contains(_consulta),
                    )
                    .toList();
                if (comunidades.isEmpty) {
                  return const Center(
                    key: Key('communities_empty_state'),
                    child: Text('Aún no hay comunidades disponibles.'),
                  );
                }

                return ListView.builder(
                  key: const Key('community_list'),
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  itemCount: comunidades.length,
                  itemBuilder: (context, index) =>
                      _tarjetaComunidad(comunidades[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaComunidad(Comunidad comunidad) {
    final uid = _uid;
    return ApexCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFFFE6D5),
                child: Text(
                  comunidad.nombre.isEmpty
                      ? '?'
                      : comunidad.nombre.substring(0, 1).toUpperCase(),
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
                      key: Key('community_card_${comunidad.id}'),
                      style: const TextStyle(
                        color: apexInk,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      comunidad.categoria,
                      style: const TextStyle(color: apexMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(comunidad.descripcion),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                '${comunidad.miembros} miembros',
                style: const TextStyle(color: apexMuted),
              ),
              const Spacer(),
              if (uid == null)
                const SizedBox.shrink()
              else
                StreamBuilder<bool>(
                  stream: widget.comunidadRepository.observarSiEsMiembro(
                    comunidad.id,
                    uid,
                  ),
                  builder: (context, snapshot) {
                    final esMiembro = snapshot.data ?? false;
                    return OutlinedButton(
                      key: Key('community_join_${comunidad.id}'),
                      onPressed: esMiembro
                          ? null
                          : () => _alternarMembresia(comunidad),
                      child: Text(esMiembro ? 'Miembro' : 'Unirme'),
                    );
                  },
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
