import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:redsocial/firebase_options.dart';
import 'package:redsocial/screens/chats_screen.dart';
import 'package:redsocial/screens/feed_screen.dart';
import 'package:redsocial/screens/login_screen.dart';
import 'package:redsocial/services/chat_repository.dart';
import 'package:redsocial/services/seguimiento_repository.dart';

const _emulatorHostOverride = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
const _password = 'Prueba123!';

late String _emulatorHost;
late FirebaseAuth _auth;
late FirebaseFirestore _firestore;
int _userSequence = 0;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
  _emulatorHost = 'localhost';
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    _auth = FirebaseAuth.instance;
    _auth.useAuthEmulator(_emulatorHost, 9099);
    _firestore = FirebaseFirestore.instance;
    _firestore.useFirestoreEmulator(_emulatorHost, 8080);
  });

  tearDown(() async {
    await _auth.signOut();
  });

  testWidgets('CP-APP-01: inicio válido lleva a la pantalla principal', (
    tester,
  ) async {
    final user = await _createMainUser();
    await _auth.signOut();

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.enterText(find.byKey(const Key('login_email')), user.email);
    await tester.enterText(find.byKey(const Key('login_password')), _password);
    await tester.tap(find.byKey(const Key('login_button')));

    await _pumpUntil(tester, find.byType(FeedScreen));
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byKey(const Key('feed_empty_state')), findsOneWidget);
  });

  testWidgets(
    'CP-APP-03: chats propios se muestran del más reciente al más antiguo',
    (tester) async {
      final current = await _createMainUser();
      await _auth.signOut();
      final contactOlder = await _createMainUser();
      await _auth.signOut();
      final contactNewer = await _createMainUser();
      await _auth.signOut();

      await _makeMutualFollow(current, contactOlder, _auth, _firestore);
      await _makeMutualFollow(current, contactNewer, _auth, _firestore);
      await _makeMutualFollow(contactOlder, contactNewer, _auth, _firestore);

      await _signInMain(current);
      final olderChatId = await const ChatRepository().abrirChatDirecto(
        current.uid,
        contactOlder.uid,
      );
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final newerChatId = await const ChatRepository().abrirChatDirecto(
        current.uid,
        contactNewer.uid,
      );

      await _auth.signOut();
      await _signInMain(contactOlder);
      final unrelatedChatId = await const ChatRepository().abrirChatDirecto(
        contactOlder.uid,
        contactNewer.uid,
      );
      await _signInMain(current);

      await tester.pumpWidget(const MaterialApp(home: FeedScreen()));
      await tester.tap(find.text('Chat').last);
      await _pumpUntil(tester, find.byKey(Key('conversation_$newerChatId')));

      final newerPosition = tester
          .getTopLeft(find.byKey(Key('conversation_$newerChatId')))
          .dy;
      final olderPosition = tester
          .getTopLeft(find.byKey(Key('conversation_$olderChatId')))
          .dy;

      expect(newerPosition, lessThan(olderPosition));
      expect(find.byKey(Key('conversation_$unrelatedChatId')), findsNothing);
    },
  );

  testWidgets(
    'CP-APP-04: un mensaje de otro dispositivo aparece en tiempo real',
    (tester) async {
      final current = await _createMainUser();
      final remote = await _createSecondaryUser(
        nombre: 'Contacto remoto',
        username: 'contacto.remoto',
      );
      addTearDown(remote.app.delete);

      await _makeMutualFollow(
        current,
        remote.user,
        _auth,
        _firestore,
        authB: remote.auth,
        firestoreB: remote.firestore,
      );
      await _signInMain(current);
      final chatId = await const ChatRepository().abrirChatDirecto(
        current.uid,
        remote.user.uid,
      );
      await remote.auth.signInWithEmailAndPassword(
        email: remote.user.email,
        password: _password,
      );

      await tester.pumpWidget(const MaterialApp(home: ChatsScreen()));
      await _pumpUntil(tester, find.byKey(Key('conversation_$chatId')));
      await tester.tap(find.byKey(Key('conversation_$chatId')));
      await _pumpUntil(tester, find.byKey(const Key('chat_message_input')));

      await ChatRepository(firestore: remote.firestore).enviarMensaje(
        chatId: chatId,
        emisorUid: remote.user.uid,
        texto: 'Mensaje enviado desde el segundo dispositivo',
      );

      await _pumpUntil(
        tester,
        find.text('Mensaje enviado desde el segundo dispositivo'),
      );
      expect(
        find.text('Mensaje enviado desde el segundo dispositivo'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'CP-APP-05: buscar el propio usuario muestra error y no crea chat',
    (tester) async {
      final user = await _createMainUser();

      await tester.pumpWidget(const MaterialApp(home: ChatsScreen()));
      await tester.tap(find.byKey(const Key('chats_search_button')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('user_search_input')),
        user.username,
      );

      await _pumpUntil(
        tester,
        find.text('No puedes iniciar un chat contigo mismo.'),
      );
      final chats = await _firestore
          .collection('chats')
          .where('members', arrayContains: user.uid)
          .get();

      expect(
        find.text('No puedes iniciar un chat contigo mismo.'),
        findsOneWidget,
      );
      expect(chats.docs, isEmpty);
    },
  );

  testWidgets(
    'CP-APP-06: el nombre editado se conserva al volver a abrir el perfil',
    (tester) async {
      final user = await _createMainUser();

      await tester.pumpWidget(const MaterialApp(home: FeedScreen()));
      await tester.tap(find.text('Perfil').last);
      await _pumpUntil(tester, find.byKey(const Key('profile_edit_button')));
      await tester.tap(find.byKey(const Key('profile_edit_button')));
      await _pumpUntil(tester, find.byKey(const Key('edit_profile_name')));
      await tester.enterText(
        find.byKey(const Key('edit_profile_name')),
        'Nombre persistido CP-APP-06',
      );
      await tester.tap(find.byKey(const Key('edit_profile_save')));
      await _pumpUntil(tester, find.text('Nombre persistido CP-APP-06'));

      final perfilGuardado = await _firestore
          .collection('perfiles_publicos')
          .doc(user.uid)
          .get();
      expect(perfilGuardado.data()?['nombre'], 'Nombre persistido CP-APP-06');

      await tester.pumpWidget(const MaterialApp(home: FeedScreen()));
      await tester.tap(find.text('Perfil').last);
      await _pumpUntil(tester, find.text('Nombre persistido CP-APP-06'));
      expect(find.text('Nombre persistido CP-APP-06'), findsOneWidget);
    },
  );
}

Future<_TestUser> _createMainUser() async {
  return _createUser(_auth, _firestore);
}

Future<_TestUser> _createUser(
  FirebaseAuth auth,
  FirebaseFirestore firestore,
) async {
  final number = ++_userSequence;
  final suffix = DateTime.now().microsecondsSinceEpoch;
  final email =
      'cp-app-$number-$suffix@example.com';
  final username = 'cpapp$number$suffix';
  final credential = await auth.createUserWithEmailAndPassword(
    email: email,
    password: _password,
  );
  final user = _TestUser(
    email: email,
    uid: credential.user!.uid,
    username: username,
  );
  await firestore.collection('perfiles_publicos').doc(user.uid).set({
    'uid': user.uid,
    'nombre': 'Usuario $number',
    'nombreUsuario': username,
    'usernameSearch': username,
    'sobreMi': '',
  });
  return user;
}

Future<_SecondaryUser> _createSecondaryUser({
  required String nombre,
  required String username,
}) async {
  final app = await Firebase.initializeApp(
    name: 'cp-app-secondary-${DateTime.now().microsecondsSinceEpoch}',
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final auth = FirebaseAuth.instanceFor(app: app);
  auth.useAuthEmulator(_emulatorHost, 9099);
  final firestore = FirebaseFirestore.instanceFor(app: app);
  firestore.useFirestoreEmulator(_emulatorHost, 8080);
  final user = await _createUser(auth, firestore);
  await firestore.collection('perfiles_publicos').doc(user.uid).set({
    'uid': user.uid,
    'nombre': nombre,
    'nombreUsuario': username,
    'usernameSearch': username,
    'sobreMi': '',
  });
  return _SecondaryUser(
    app: app,
    auth: auth,
    firestore: firestore,
    user: _TestUser(email: user.email, uid: user.uid, username: username),
  );
}

Future<void> _makeMutualFollow(
  _TestUser userA,
  _TestUser userB,
  FirebaseAuth authA,
  FirebaseFirestore firestoreA, {
  FirebaseAuth? authB,
  FirebaseFirestore? firestoreB,
}) async {
  await _followAs(userA, userB, authA, firestoreA);
  await _followAs(userB, userA, authB ?? authA, firestoreB ?? firestoreA);
}

Future<void> _followAs(
  _TestUser follower,
  _TestUser followed,
  FirebaseAuth auth,
  FirebaseFirestore firestore,
) async {
  await auth.signInWithEmailAndPassword(
    email: follower.email,
    password: _password,
  );
  await SeguimientoRepository(firestore: firestore)
      .seguir(follower.uid, followed.uid);
  await auth.signOut();
}

Future<void> _signInMain(_TestUser user) async {
  await _auth.signInWithEmailAndPassword(
    email: user.email,
    password: _password,
  );
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 100; attempt++) {
    if (finder.evaluate().isNotEmpty) return;
    await tester.pump(const Duration(milliseconds: 100));
  }
  fail('Timed out waiting for $finder');
}

class _TestUser {
  const _TestUser({
    required this.email,
    required this.uid,
    required this.username,
  });

  final String email;
  final String uid;
  final String username;
}

class _SecondaryUser {
  const _SecondaryUser({
    required this.app,
    required this.auth,
    required this.firestore,
    required this.user,
  });

  final FirebaseApp app;
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
  final _TestUser user;
}
