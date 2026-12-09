import 'package:flutter_test/flutter_test.dart';

import 'package:sauvepanier/main.dart';

void main() {
  testWidgets('Le choix du profil s\'affiche au démarrage', (tester) async {
    await tester.pumpWidget(const SauvePanierApp());
    expect(find.text('Qui es-tu ?'), findsOneWidget);
    expect(find.text('Je suis client'), findsOneWidget);
  });
}
