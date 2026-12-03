import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

const _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

/// «Hoy», «Ayer» o la fecha escrita.
String dayLabel(DateTime day, DateTime now) {
  bool same(DateTime a) =>
      a.year == day.year && a.month == day.month && a.day == day.day;
  if (same(now)) return 'Hoy';
  if (same(DateTime(now.year, now.month, now.day - 1))) return 'Ayer';
  return '${day.day} de ${_months[day.month - 1]} de ${day.year}';
}

/// Lista plana para un ListView.builder: cada día (un [DateTime] sin hora)
/// seguido de sus movimientos, de lo más reciente a lo más antiguo.
List<Object> groupByDay(List<Movement> movements) {
  final sorted = [...movements]..sort((a, b) => b.date.compareTo(a.date));
  final items = <Object>[];
  DateTime? current;
  for (final m in sorted) {
    final day = DateTime(m.date.year, m.date.month, m.date.day);
    if (day != current) items.add(current = day);
    items.add(m);
  }
  return items;
}
