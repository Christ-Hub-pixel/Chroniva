import 'package:chroniva_mobile/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Chroniva splash -> welcome -> login -> dashboard flow', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ChronivaApp()));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.text('Chroniva'), findsOneWidget);
    expect(find.text('Créer un compte gratuitement'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);

    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();
    expect(find.text('Bon retour'), findsOneWidget);

    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Progression du jour'), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    expect(find.text('Planning'), findsOneWidget);
    expect(find.text('Tâches'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });

  testWidgets('Chroniva splash -> 2-step register -> 3-step onboarding -> dashboard', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: ChronivaApp()));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Créer un compte gratuitement'));
    await tester.pumpAndSettle();
    expect(find.text('Création de compte (1/2)'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Alexandre');
    await tester.tap(find.text('Continuer vers la sécurité'));
    await tester.pumpAndSettle();

    expect(find.text('Création de compte (2/2)'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Chroniva2026!');
    await tester.pump();
    expect(find.text('Mot de passe robuste'), findsOneWidget);

    await tester.tap(find.text('Créer mon espace Chroniva'));
    await tester.pumpAndSettle();

    expect(find.text('Configuration (1/3)'), findsOneWidget);
    await tester.tap(find.text('Ignorer'));
    await tester.pumpAndSettle();

    expect(find.text('Progression du jour'), findsOneWidget);
  });
}
