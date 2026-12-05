import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/screens/feed_screen.dart';
import 'package:redsocial/services/feed_repository.dart';

void main() {
  testWidgets('la pantalla del feed muestra las tarjetas de publicaciones', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: FeedScreen(feedRepository: FeedRepository())),
    );

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('logo_feed')), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('publicacion_1')), findsOneWidget);
    expect(find.text('Lucía Martínez'), findsOneWidget);
  });

  testWidgets(
    'presionar me gusta en la primera publicación actualiza el contador en pantalla',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: FeedScreen(feedRepository: FeedRepository())),
      );

      expect(find.text('128'), findsOneWidget);

      await tester.tap(find.byKey(const Key('boton_like_1')));
      await tester.pump();

      expect(find.text('129'), findsOneWidget);
    },
  );

  testWidgets('la navegación abre chats, comunidades, duelos y perfil', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: FeedScreen(feedRepository: FeedRepository())),
    );

    await tester.tap(find.text('Chats').first);
    await tester.pumpAndSettle();
    expect(find.text('Conecta con tu squad'), findsOneWidget);

    await tester.tap(find.text('Comunidades').first);
    await tester.pumpAndSettle();
    expect(find.text('Recomendadas para ti'), findsOneWidget);

    await tester.tap(find.text('1 a 1').first);
    await tester.pumpAndSettle();
    expect(find.text('Jugadores disponibles'), findsOneWidget);

    await tester.tap(find.text('Perfil').first);
    await tester.pumpAndSettle();
    expect(find.text('Edward Martínez'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
