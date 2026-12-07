import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

const _projectId = 'com-example-apexverse-bf4ec';
const _authBaseUrl = 'http://127.0.0.1:9099';
const _firestoreBaseUrl = 'http://127.0.0.1:8080';
const _password = 'Prueba123!';

final _client = IOClient(HttpClient()..maxConnectionsPerHost = 100);

void main() {
  tearDownAll(_client.close);

  group('Firebase Emulator Suite', () {
    test('CP-FB-01: registro válido crea usuario y devuelve token', () async {
      final user = await _createUser('cp-fb-01');

      expect(user.idToken, isNotEmpty);
      expect(user.uid, isNotEmpty);
    });

    test('CP-FB-02: registro duplicado devuelve EMAIL_EXISTS', () async {
      final user = await _createUser('cp-fb-02');
      final response = await _signUp(user.email);

      expect(_authErrorCode(response), 'EMAIL_EXISTS');
    });

    test(
      'CP-FB-03: contraseña incorrecta devuelve error de credenciales',
      () async {
        final user = await _createUser('cp-fb-03');
        final response = await _signIn(user.email, 'Incorrecta123!');

        expect(
          _authErrorCode(response),
          anyOf('INVALID_PASSWORD', 'INVALID_LOGIN_CREDENTIALS'),
        );
      },
    );

    test(
      'CP-FB-04: lectura de chats sin sesión devuelve permission-denied',
      () async {
        final response = await _client.get(
          Uri.parse(
            '$_firestoreBaseUrl/v1/projects/$_projectId/'
            'databases/(default)/documents/chats',
          ),
        );

        _expectPermissionDenied(response);
      },
    );

    test('CP-FB-05: miembro ajeno no puede leer un chat existente', () async {
      final miembroA = await _createUser('cp-fb-05-a');
      final miembroB = await _createUser('cp-fb-05-b');
      final intruso = await _createUser('cp-fb-05-intruso');

      await _crearSeguimientoMutuo(miembroA, miembroB);
      final chatId = _idChat(miembroA.uid, miembroB.uid);
      await _crearChat(miembroA, miembroB, chatId);

      final response = await _client.get(
        _documentUri('chats/$chatId'),
        headers: _firestoreHeaders(intruso.idToken),
      );

      _expectPermissionDenied(response);
    });

    test('CP-FB-07: usuario autenticado crea y lista una comunidad', () async {
      final creador = await _createUser('cp-fb-07');
      final communityId = 'comunidad-cp-fb-07';

      await _commit(creador.idToken, [
        _createWithServerTimestamp('comunidades/$communityId', {
          'nombre': {'stringValue': 'Dart Colaborativo'},
          'descripcion': {'stringValue': 'Comunidad de prueba'},
          'categoria': {'stringValue': 'Tecnologia'},
          'creadorUid': {'stringValue': creador.uid},
          'miembros': {'integerValue': '1'},
        }, 'createdAt'),
        _createWithServerTimestamp(
          'comunidades/$communityId/miembros/${creador.uid}',
          {
            'uid': {'stringValue': creador.uid},
          },
          'createdAt',
        ),
      ]);

      final response = await _client.get(
        Uri.parse(
          '$_firestoreBaseUrl/v1/projects/$_projectId/'
          'databases/(default)/documents/comunidades',
        ),
        headers: _firestoreHeaders(creador.idToken),
      );

      expect(response.statusCode, 200, reason: response.body);
      expect(response.body, contains('Dart Colaborativo'));
    });

    test(
      'CP-FB-08: solo los miembros pueden escribir en chat grupal',
      () async {
        final miembro = await _createUser('cp-fb-08-miembro');
        final intruso = await _createUser('cp-fb-08-intruso');
        final communityId =
            'comunidad-cp-fb-08-${DateTime.now().microsecondsSinceEpoch}';

        await _commit(miembro.idToken, [
          _createWithServerTimestamp('comunidades/$communityId', {
            'nombre': {'stringValue': 'Chat privado'},
            'descripcion': {'stringValue': 'Solo para miembros'},
            'categoria': {'stringValue': 'Prueba'},
            'creadorUid': {'stringValue': miembro.uid},
            'miembros': {'integerValue': '1'},
          }, 'createdAt'),
          _createWithServerTimestamp(
            'comunidades/$communityId/miembros/${miembro.uid}',
            {
              'uid': {'stringValue': miembro.uid},
            },
            'createdAt',
          ),
        ]);

        final mensajePath = 'comunidades/$communityId/mensajes/mensaje-1';
        final mensaje = _createWithServerTimestamp(mensajePath, {
          'senderUid': {'stringValue': miembro.uid},
          'text': {'stringValue': 'Hola, grupo'},
        }, 'createdAt');
        await _commit(miembro.idToken, [mensaje]);

        final respuestaMiembro = await _client.get(
          _documentUri(mensajePath),
          headers: _firestoreHeaders(miembro.idToken),
        );
        expect(respuestaMiembro.statusCode, 200, reason: respuestaMiembro.body);

        final respuestaIntruso = await _client.post(
          Uri.parse(
            '$_firestoreBaseUrl/v1/projects/$_projectId/'
            'databases/(default)/documents:commit',
          ),
          headers: _firestoreHeaders(intruso.idToken),
          body: jsonEncode({
            'writes': [
              _createWithServerTimestamp(
                'comunidades/$communityId/mensajes/mensaje-2',
                {
                  'senderUid': {'stringValue': intruso.uid},
                  'text': {'stringValue': 'No soy miembro'},
                },
                'createdAt',
              ),
            ],
          }),
        );
        _expectPermissionDenied(respuestaIntruso);
      },
    );

    test(
      'CP-FB-09: una publicación solo la leen los destinatarios indicados',
      () async {
        final autor = await _createUser('cp-fb-09-autor');
        final destinatario = await _createUser('cp-fb-09-destinatario');
        final intruso = await _createUser('cp-fb-09-intruso');
        final postId = 'publicacion-cp-fb-09';
        final postPath = 'publicaciones/$postId';

        await _commit(autor.idToken, [
          _createWithServerTimestamp(postPath, {
            'autorUid': {'stringValue': autor.uid},
            'autorNombreUsuario': {'stringValue': 'autor_cp_fb_09'},
            'texto': {'stringValue': 'Hola, seguidores'},
            'visiblePara': {
              'arrayValue': {
                'values': [
                  {'stringValue': autor.uid},
                  {'stringValue': destinatario.uid},
                ],
              },
            },
          }, 'createdAt'),
        ]);

        final lecturaDestinatario = await _client.get(
          _documentUri(postPath),
          headers: _firestoreHeaders(destinatario.idToken),
        );
        expect(
          lecturaDestinatario.statusCode,
          200,
          reason: lecturaDestinatario.body,
        );

        final resultadoFeed = await _client.post(
          Uri.parse(
            '$_firestoreBaseUrl/v1/projects/$_projectId/'
            'databases/(default)/documents:runQuery',
          ),
          headers: _firestoreHeaders(destinatario.idToken),
          body: jsonEncode({
            'structuredQuery': {
              'from': [
                {'collectionId': 'publicaciones'},
              ],
              'where': {
                'fieldFilter': {
                  'field': {'fieldPath': 'visiblePara'},
                  'op': 'ARRAY_CONTAINS',
                  'value': {'stringValue': destinatario.uid},
                },
              },
            },
          }),
        );
        expect(resultadoFeed.statusCode, 200, reason: resultadoFeed.body);
        expect(resultadoFeed.body, contains(postId));

        final lecturaIntruso = await _client.get(
          _documentUri(postPath),
          headers: _firestoreHeaders(intruso.idToken),
        );
        _expectPermissionDenied(lecturaIntruso);
      },
    );

    test(
      'CP-FB-06: promedio de 100 inicios de sesión concurrentes menor a 500 ms',
      () async {
        final user = await _createUser('cp-fb-06');
        final durations = await Future.wait(
          List<Future<Duration>>.generate(100, (_) async {
            final stopwatch = Stopwatch()..start();
            final response = await _signIn(user.email, _password);
            stopwatch.stop();
            expect(
              response.statusCode,
              200,
              reason: 'Respuesta de Auth: ${response.body}',
            );
            return stopwatch.elapsed;
          }),
        );

        final averageMs =
            durations.fold<int>(
              0,
              (total, duration) => total + duration.inMicroseconds,
            ) /
            durations.length /
            1000;
        expect(
          averageMs,
          lessThan(500),
          reason: 'Promedio medido: ${averageMs.toStringAsFixed(2)} ms',
        );
      },
    );

    test(
      'CP-FB-07: mensaje crea una notificación para el destinatario',
      () async {
        final emisor = await _createUser('cp-fb-07-emisor');
        final destinatario = await _createUser('cp-fb-07-destinatario');
        await _crearSeguimientoMutuo(emisor, destinatario);

        final chatId = _idChat(emisor.uid, destinatario.uid);
        await _crearChat(emisor, destinatario, chatId);
        const messageId = 'mensaje-cp-fb-07';
        const notificationId = 'notificacion-cp-fb-07';
        final chatPath =
            'projects/$_projectId/databases/(default)/documents/chats/$chatId';

        await _commit(emisor.idToken, [
          {
            'update': {
              'name': chatPath,
              'fields': {
                'lastMessageId': {'stringValue': messageId},
                'lastMessageUid': {'stringValue': emisor.uid},
              },
            },
            'updateMask': {
              'fieldPaths': ['lastMessageId', 'lastMessageUid'],
            },
            'updateTransforms': [
              {'fieldPath': 'updatedAt', 'setToServerValue': 'REQUEST_TIME'},
            ],
          },
          _createWithServerTimestamp('chats/$chatId/mensajes/$messageId', {
            'senderUid': {'stringValue': emisor.uid},
            'text': {'stringValue': 'Hola, este es un mensaje de prueba.'},
          }, 'createdAt'),
          _createWithServerTimestamp(
            'notificaciones/${destinatario.uid}/items/$notificationId',
            {
              'titulo': {'stringValue': 'Nuevo mensaje'},
              'cuerpo': {'stringValue': 'Hola, este es un mensaje de prueba.'},
              'chatId': {'stringValue': chatId},
              'mensajeId': {'stringValue': messageId},
              'emisorUid': {'stringValue': emisor.uid},
              'leida': {'booleanValue': false},
            },
            'createdAt',
          ),
        ]);

        final response = await _client.get(
          _documentUri(
            'notificaciones/${destinatario.uid}/items/$notificationId',
          ),
          headers: _firestoreHeaders(destinatario.idToken),
        );
        expect(response.statusCode, 200, reason: response.body);
        expect(response.body, contains('Hola, este es un mensaje de prueba.'));
      },
    );
  });
}

Future<_EmulatorUser> _createUser(String prefix) async {
  final email = '$prefix-${DateTime.now().microsecondsSinceEpoch}@example.com';
  final response = await _signUp(email);
  expect(
    response.statusCode,
    200,
    reason: 'No se pudo crear $email: ${response.body}',
  );
  final body = jsonDecode(response.body) as Map<String, dynamic>;
  return _EmulatorUser(
    email: email,
    uid: body['localId'] as String,
    idToken: body['idToken'] as String,
  );
}

Future<http.Response> _signUp(String email) {
  return _client.post(
    Uri.parse('$_authBaseUrl/identitytoolkit.googleapis.com/v1/accounts:signUp')
        .replace(queryParameters: const {'key': 'fake-api-key'}),
    headers: const {'Content-Type': 'application/json'},
    body: jsonEncode({
      'email': email,
      'password': _password,
      'returnSecureToken': true,
    }),
  );
}

Future<http.Response> _signIn(String email, String password) {
  return _client.post(
    Uri.parse(
      '$_authBaseUrl/identitytoolkit.googleapis.com/v1/'
      'accounts:signInWithPassword',
    ).replace(queryParameters: const {'key': 'fake-api-key'}),
    headers: const {'Content-Type': 'application/json'},
    body: jsonEncode({
      'email': email,
      'password': password,
      'returnSecureToken': true,
    }),
  );
}

String? _authErrorCode(http.Response response) {
  final body = jsonDecode(response.body) as Map<String, dynamic>;
  return (body['error'] as Map<String, dynamic>?)?['message'] as String?;
}

Future<void> _crearSeguimientoMutuo(
  _EmulatorUser miembroA,
  _EmulatorUser miembroB,
) async {
  await _commit(miembroA.idToken, [
    _createWithServerTimestamp(
      'seguidos/${miembroA.uid}/usuarios/${miembroB.uid}',
      {
        'uid': {'stringValue': miembroB.uid},
      },
      'createdAt',
    ),
    _createWithServerTimestamp(
      'seguidores/${miembroB.uid}/usuarios/${miembroA.uid}',
      {
        'uid': {'stringValue': miembroA.uid},
      },
      'createdAt',
    ),
  ]);
  await _commit(miembroB.idToken, [
    _createWithServerTimestamp(
      'seguidos/${miembroB.uid}/usuarios/${miembroA.uid}',
      {
        'uid': {'stringValue': miembroA.uid},
      },
      'createdAt',
    ),
    _createWithServerTimestamp(
      'seguidores/${miembroA.uid}/usuarios/${miembroB.uid}',
      {
        'uid': {'stringValue': miembroB.uid},
      },
      'createdAt',
    ),
  ]);
}

Future<void> _crearChat(
  _EmulatorUser miembroA,
  _EmulatorUser miembroB,
  String chatId,
) {
  final miembros = [miembroA.uid, miembroB.uid]..sort();
  return _commit(miembroA.idToken, [
    _createWithServerTimestamp(
      'chats/$chatId',
      {
        'members': {
          'arrayValue': {
            'values': miembros.map((uid) => {'stringValue': uid}).toList(),
          },
        },
        'lastMessageId': {'stringValue': ''},
        'lastMessageUid': {'stringValue': ''},
      },
      'createdAt',
      additionalTimestampFields: ['updatedAt'],
    ),
  ]);
}

Map<String, dynamic> _createWithServerTimestamp(
  String path,
  Map<String, dynamic> fields,
  String timestampField, {
  List<String> additionalTimestampFields = const [],
}) {
  return {
    'update': {
      'name': 'projects/$_projectId/databases/(default)/documents/$path',
      'fields': fields,
    },
    'updateTransforms': [
      for (final field in [timestampField, ...additionalTimestampFields])
        {'fieldPath': field, 'setToServerValue': 'REQUEST_TIME'},
    ],
    'currentDocument': {'exists': false},
  };
}

Future<void> _commit(String idToken, List<Map<String, dynamic>> writes) async {
  final response = await _client.post(
    Uri.parse(
      '$_firestoreBaseUrl/v1/projects/$_projectId/'
      'databases/(default)/documents:commit',
    ),
    headers: _firestoreHeaders(idToken),
    body: jsonEncode({'writes': writes}),
  );
  expect(
    response.statusCode,
    200,
    reason: 'No se pudo preparar el caso Firestore: ${response.body}',
  );
}

Uri _documentUri(String path) {
  return Uri.parse(
    '$_firestoreBaseUrl/v1/projects/$_projectId/'
    'databases/(default)/documents/$path',
  );
}

Map<String, String> _firestoreHeaders(String idToken) => {
  'Authorization': 'Bearer $idToken',
  'Content-Type': 'application/json',
};

void _expectPermissionDenied(http.Response response) {
  expect(
    response.statusCode,
    403,
    reason: 'Se esperaba permission-denied: ${response.body}',
  );
  final body = jsonDecode(response.body) as Map<String, dynamic>;
  final error = body['error'] as Map<String, dynamic>?;
  expect(
    '${error?['status']} ${error?['message']}',
    contains('PERMISSION_DENIED'),
  );
}

String _idChat(String uidA, String uidB) {
  final miembros = [uidA, uidB]..sort();
  return '${base64Url.encode(utf8.encode(miembros[0]))}.'
      '${base64Url.encode(utf8.encode(miembros[1]))}';
}

class _EmulatorUser {
  const _EmulatorUser({
    required this.email,
    required this.uid,
    required this.idToken,
  });

  final String email;
  final String uid;
  final String idToken;
}
