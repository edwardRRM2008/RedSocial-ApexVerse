import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redsocial/screens/sedes_screen.dart';

void main() {
  testWidgets('muestra las sedes y actualiza el campus seleccionado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: SedesScreen(mapWidget: ColoredBox(color: Colors.blueGrey)),
      ),
    );

    expect(find.textContaining('3 sedes en Lima'), findsOneWidget);
    expect(find.byKey(const Key('sede_sjl')), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(-280, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sede_surco')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Santiago de Surco'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
