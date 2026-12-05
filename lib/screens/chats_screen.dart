import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:redsocial/widgets/apex_ui.dart';

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  final _busquedaController = TextEditingController();
  String _filtro = 'Todos';

  static const _chats = [
    _ChatData('Lucía Martínez', '¿Jugamos una después?', 'Ahora', 'LM', 2, true),
    _ChatData('Squad nocturno', 'Diego: ¡GG, equipo!', '12:42', 'SN', 0, true),
    _ChatData('Mateo Ríos', 'Te mandé la invitación', 'Ayer', 'MR', 0, false),
    _ChatData('Sofi Vega', 'Nos vemos en la comunidad', 'Ayer', 'SV', 0, false),
    _ChatData('Edward Rosales', 'Acepta el reto', '11:53', 'ER', 7, true)
  ];

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chats = _chats.where((chat) {
      final coincideNombre = chat.nombre
          .toLowerCase()
          .contains(_busquedaController.text.toLowerCase());
      final coincideFiltro = _filtro != 'No leídos' || chat.noLeidos > 0;
      return coincideNombre && coincideFiltro;
    }).toList();

    return ApexPage(
      title: 'Tus Chats',
      subtitle: 'Conversaciones seguras y privadas',
      actions: [
        IconButton(
          tooltip: 'Nuevo chat',
          onPressed: () => showApexMessage(context, 'Nuevo chat'),
          icon: const Icon(Icons.edit_square),
        ),
        const SizedBox(width: 8),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: TextField(
              controller: _busquedaController,
              onChanged: (_) => setState(() {}),
              decoration: apexSearchDecoration('Buscar conversaciones'),
            ),
          ),
          SizedBox(
            height: 74,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: const [
                _ContactoEnLinea('Lucía', 'LM', true),
                _ContactoEnLinea('Diego', 'DR', true),
                _ContactoEnLinea('Nico', 'NG', true),
                _ContactoEnLinea('Sofi', 'SV', false),
                _ContactoEnLinea('Mateo', 'MR', false),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(
              children: [
                _FiltroChat(
                  texto: 'Todos',
                  seleccionado: _filtro == 'Todos',
                  alTocar: () => setState(() => _filtro = 'Todos'),
                ),
                const SizedBox(width: 8),
                _FiltroChat(
                  texto: 'No leídos',
                  seleccionado: _filtro == 'No leídos',
                  alTocar: () => setState(() => _filtro = 'No leídos'),
                ),
              ],
            ),
          ),
          Expanded(
            child: chats.isEmpty
                ? const Center(
                    child: Text(
                      'No hay conversaciones con ese nombre',
                      style: TextStyle(color: apexMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: chats.length,
                    itemBuilder: (context, index) {
                      final chat = chats[index];
                      return _FilaChat(chat: chat);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ChatData {
  const _ChatData(
    this.nombre,
    this.mensaje,
    this.hora,
    this.iniciales,
    this.noLeidos,
    this.enLinea,
  );

  final String nombre;
  final String mensaje;
  final String hora;
  final String iniciales;
  final int noLeidos;
  final bool enLinea;
}

class _ContactoEnLinea extends StatelessWidget {
  const _ContactoEnLinea(this.nombre, this.iniciales, this.enLinea);

  final String nombre;
  final String iniciales;
  final bool enLinea;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 66,
      child: Column(
        children: [
          ApexAvatar(
            initials: iniciales,
            radius: 22,
            online: enLinea,
            color: const Color(0xFFFFE6D5),
          ),
          const SizedBox(height: 4),
          Text(
            nombre,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: apexMuted),
          ),
        ],
      ),
    );
  }
}

class _FiltroChat extends StatelessWidget {
  const _FiltroChat({
    required this.texto,
    required this.seleccionado,
    required this.alTocar,
  });

  final String texto;
  final bool seleccionado;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(texto),
      selected: seleccionado,
      onSelected: (_) => alTocar(),
      selectedColor: const Color(0xFFFFE6D5),
      side: BorderSide(color: seleccionado ? apexOrange : apexBorder),
      labelStyle: TextStyle(
        color: seleccionado ? apexOrange : apexMuted,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _FilaChat extends StatelessWidget {
  const _FilaChat({required this.chat});

  final _ChatData chat;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => showApexMessage(context, 'Chat con ${chat.nombre}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            ApexAvatar(
              initials: chat.iniciales,
              radius: 25,
              online: chat.enLinea,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chat.nombre,
                    style: const TextStyle(
                      color: apexInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    chat.mensaje,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: chat.noLeidos > 0 ? apexInk : apexMuted,
                      fontWeight: chat.noLeidos > 0
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat.hora,
                  style: const TextStyle(color: apexMuted, fontSize: 11),
                ),
                if (chat.noLeidos > 0) ...[
                  const SizedBox(height: 6),
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: apexOrange,
                    child: Text(
                      '${chat.noLeidos}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

@Preview(name: 'Chats ApexVerse', group: 'ApexVerse')
Widget chatsScreenPreview() =>
    const MaterialApp(home: Scaffold(body: ChatsScreen()));
