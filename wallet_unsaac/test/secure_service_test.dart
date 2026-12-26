import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wallet_unsaac/core/network/api_client.dart';
import 'package:wallet_unsaac/core/network/api_exception.dart';
import 'package:wallet_unsaac/features/secure/secure_service_card.dart';

void main() {
  String? sent;

  Future<void> check(
    WidgetTester tester, {
    required String token,
    int? status,
  }) {
    final client = ApiClient(
      client: MockClient((request) async {
        sent = request.headers['Authorization'];
        final code = status ?? (sent == null ? 401 : 200);
        return http.Response('{}', code);
      }),
    );
    return tester
        .pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SecureServiceCard(client: client, token: token),
            ),
          ),
        )
        .then((_) => tester.tap(find.text('Comprobar')))
        .then((_) => tester.pumpAndSettle());
  }

  testWidgets('envía la credencial como Bearer', (tester) async {
    await check(tester, token: 'clave-de-prueba');
    expect(sent, 'Bearer clave-de-prueba');
    expect(find.text('El servicio aceptó la credencial.'), findsOneWidget);
    expect(find.textContaining('clave-de-prueba'), findsNothing);
  });

  testWidgets('sin credencial muestra el 401', (tester) async {
    await check(tester, token: '');
    expect(find.text(ApiMessages.unauthorized), findsOneWidget);
  });

  testWidgets('un 403 tiene su propio mensaje', (tester) async {
    await check(tester, token: 'sin-permiso', status: 403);
    expect(find.text(ApiMessages.forbidden), findsOneWidget);
  });
}
