import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wallet_unsaac/core/network/api_exception.dart';

import 'rules.dart';
import 'support.dart';
import 'weather_support.dart';

/// Se compila con una URL de clima inexistente y sin credencial.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('servidor apagado: la billetera sigue operativa', (tester) async {
    await startApp(tester);
    await register(tester, 'it.s7.b.$stamp@example.com');
    try {
      await addSamples();
      await waitFor(tester, find.text('Almuerzo'));

      await reveal(tester, find.text('Consultar clima'));
      await tapAndWait(tester, 'Consultar clima', find.text('Reintentar'));
      expect(find.text(ApiMessages.network), findsOneWidget);
      await reveal(tester, find.text('Reintentar'));
      await shot(tester, 'servidor_apagado');

      await reveal(tester, find.text('Almuerzo'));
      await shot(tester, 'servidor_apagado_crud');

      await tapText(tester, 'Ajustes');
      await tapText(tester, 'Servicios externos');
      await tapText(tester, 'Comprobar');
      await waitFor(tester, find.text(ApiMessages.unauthorized));
      await shot(tester, 'servicio_401');
    } finally {
      await destroyCurrentUser();
    }
  });
}
