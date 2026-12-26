import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:wallet_unsaac/core/network/api_exception.dart';

import 'rules.dart';
import 'support.dart';
import 'weather_support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('clima, dólar, caché y servicio con credencial', (tester) async {
    await startApp(tester);
    await register(tester, 'it.s7.$stamp@example.com');
    try {
      await addSamples();
      await waitFor(tester, find.text('Almuerzo'));

      await reveal(tester, find.text('Consultar clima'));
      await shot(tester, 'clima_inicial');

      await network(tester, on: false);
      await tapAndWait(tester, 'Consultar clima', find.text('Reintentar'));
      expect(find.text(ApiMessages.network), findsOneWidget);
      await shot(tester, 'clima_sin_red');

      await network(tester, on: true);
      await tapAndWait(tester, 'Reintentar', find.textContaining('°C'));
      await reveal(tester, find.textContaining('°C'));
      await shot(tester, 'clima_listo');

      await reveal(tester, find.text('Consultar dólar'));
      await tapAndWait(tester, 'Consultar dólar', find.textContaining('1 US'));
      await reveal(tester, find.textContaining('1 US'));
      await shot(tester, 'dolar');

      await network(tester, on: false);
      await reveal(tester, find.textContaining('°C'));
      await tester.tap(find.text('Actualizar').first);
      await waitFor(tester, find.textContaining('Desactualizado'));
      await reveal(tester, find.textContaining('Desactualizado'));
      await shot(tester, 'clima_cache');
      await network(tester, on: true);

      await tapText(tester, 'Ajustes');
      await tapText(tester, 'Servicios externos');
      await tapText(tester, 'Comprobar');
      await waitFor(tester, find.text('El servicio aceptó la credencial.'));
      await shot(tester, 'servicio_aceptado');
    } finally {
      await destroyCurrentUser();
    }
  });
}
