import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';

void main() {
  test('todos los motivos de error tienen un mensaje propio', () {
    final messages = [
      for (final reason in WeatherFailureReason.values)
        WeatherMessages.of(reason),
    ];
    expect(messages, everyElement(isNotEmpty));
    expect(messages.toSet(), hasLength(WeatherFailureReason.values.length));
  });

  test('el error de red conserva su mensaje', () {
    expect(
      WeatherMessages.of(WeatherFailureReason.network),
      'Sin conexión. Revisa tu red.',
    );
  });
}
