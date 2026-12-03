import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';

import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('navegación protegida contra Firebase real', (tester) async {
    await startApp(tester);
    GoRouter router() =>
        GoRouter.of(tester.element(find.byType(Scaffold).first));

    router().go('/home');
    await waitFor(tester, find.text('Ingresar'));
    await shot(tester, 'sin_sesion');

    await register(tester, 'it.s4.$stamp@example.com');
    addTearDown(() async => FirebaseAuth.instance.currentUser?.delete());
    await shot(tester, 'billetera');

    router().go('/movement/tx-001');
    await waitFor(tester, find.text('Detalle del movimiento'));
    await shot(tester, 'detalle');

    router().go('/no-existe');
    await waitFor(tester, find.text('La página no existe.'));
    await shot(tester, 'ruta_error');

    router().go('/settings');
    await waitFor(tester, find.text('Privacidad'));
    await shot(tester, 'ajustes');
    router().go('/settings/privacidad');
    await waitFor(tester, find.text('Ocultar importes'));
    await shot(tester, 'ajustes_seccion');

    await tapText(tester, 'Perfil');
    await waitFor(tester, find.text('Cambiar nombre'));
    await shot(tester, 'perfil');

    final user = FirebaseAuth.instance.currentUser!;
    final email = user.email!;
    await tapText(tester, 'Cerrar sesión');
    await tapText(tester, 'Salir');
    await waitFor(tester, find.text('Ingresar'));
    await shot(tester, 'logout');

    // Se vuelve a entrar para poder borrar la cuenta de prueba.
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await waitFor(tester, find.text('Billetera'));
  });
}
