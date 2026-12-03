import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'rules.dart';
import 'support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('persistencia y aislamiento entre dos usuarios', (tester) async {
    await startApp(tester);
    final emailA = 'it.s5.a.$stamp@example.com';
    final emailB = 'it.s5.b.$stamp@example.com';
    Future<void> signIn(String email) => FirebaseAuth.instance
        .signInWithEmailAndPassword(email: email, password: password);

    await register(tester, emailA);
    await waitFor(tester, find.text('No hay movimientos para mostrar.'));
    await tapText(tester, 'Ingreso');
    await waitFor(tester, find.textContaining('S/ '));
    final uidA = currentUid;
    final saved = await transactions(uidA).get();
    expect(saved.docs, hasLength(1));
    expect(saved.docs.single.data()['createdBy'], uidA);
    await shot(tester, 'usuario_a');

    await FirebaseAuth.instance.signOut();
    await waitFor(tester, find.text('Ingresar'));
    await register(tester, emailB);
    await waitFor(tester, find.text('No hay movimientos para mostrar.'));
    await shot(tester, 'usuario_b');

    await checkRules(uidA);
    await destroyCurrentUser();

    // A recupera sus datos al volver a entrar.
    await waitFor(tester, find.text('Ingresar'));
    await signIn(emailA);
    await waitFor(tester, find.textContaining('S/ '));
    expect(find.text('No hay movimientos para mostrar.'), findsNothing);
    await shot(tester, 'usuario_a_de_vuelta');
    await destroyCurrentUser();
    await waitFor(tester, find.text('Ingresar'));
  });
}
