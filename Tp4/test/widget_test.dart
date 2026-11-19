import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tp4_alertes/main.dart';

void main() {
  testWidgets('La page affiche le tableau de bord PulseGuard', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PageAlertes()));
    expect(find.text('Centre de contrôle'), findsOneWidget);
    expect(find.text('Notification instantanée'), findsOneWidget);
  });
}
