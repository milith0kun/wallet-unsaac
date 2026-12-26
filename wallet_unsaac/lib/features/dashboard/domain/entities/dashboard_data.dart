import 'package:equatable/equatable.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';

/// Total de una categoría para el gráfico circular.
class CategoryTotal extends Equatable {
  const CategoryTotal({
    required this.category,
    required this.total,
    required this.count,
  });

  final String category;
  final double total;
  final int count;

  @override
  List<Object?> get props => [category, total, count];
}

/// Ingresos y egresos de un mes para el gráfico de barras.
class MonthlyTotal extends Equatable {
  const MonthlyTotal({
    required this.year,
    required this.month,
    required this.income,
    required this.expenses,
  });

  final int year;
  final int month;
  final double income;
  final double expenses;

  String get label {
    const names = [
      'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
      'jul', 'ago', 'set', 'oct', 'nov', 'dic',
    ];
    return '${names[month - 1]} ${year.toString().substring(2)}';
  }

  @override
  List<Object?> get props => [year, month, income, expenses];
}

/// Saldo acumulado al cierre de un día.
class BalancePoint extends Equatable {
  const BalancePoint(this.day, this.balance);

  final DateTime day;
  final double balance;

  @override
  List<Object?> get props => [day, balance];
}

/// Resultado del panel: indicadores y series ya agregadas.
class DashboardData extends Equatable {
  const DashboardData({
    required this.income,
    required this.expenses,
    required this.balance,
    required this.byCategory,
    required this.byMonth,
    required this.balanceSeries,
    required this.movementCount,
  });

  final double income;
  final double expenses;
  final double balance;
  final List<CategoryTotal> byCategory;
  final List<MonthlyTotal> byMonth;
  final List<BalancePoint> balanceSeries;
  final int movementCount;

  bool get isEmpty => movementCount == 0;

  @override
  List<Object?> get props => [
    income,
    expenses,
    balance,
    byCategory,
    byMonth,
    balanceSeries,
    movementCount,
  ];
}

/// Filtros del panel: tipo de movimiento y rango de días (ambos incluidos).
class DashboardFilter extends Equatable {
  const DashboardFilter({this.type, this.from, this.to});

  final MovementType? type;
  final DateTime? from;
  final DateTime? to;

  /// Día como número (20261105). Crear un DateTime por movimiento era lo más
  /// caro del cálculo.
  static int dayKey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  bool accepts(Movement m) {
    if (m.isDeleted) return false;
    if (type != null && m.type != type) return false;
    if (from == null && to == null) return true;
    final day = dayKey(m.date);
    if (from != null && day < dayKey(from!)) return false;
    if (to != null && day > dayKey(to!)) return false;
    return true;
  }

  @override
  List<Object?> get props => [type, from, to];
}

/// Variación de los egresos de un mes frente al anterior.
class ExpenseComparison extends Equatable {
  const ExpenseComparison({required this.current, required this.previous});

  final double current;
  final double previous;

  /// Nulo si el mes anterior no tuvo egresos: no se puede dividir entre cero.
  double? get variation =>
      previous == 0 ? null : (current - previous) / previous * 100;

  @override
  List<Object?> get props => [current, previous];
}

/// Calcula el panel sin widgets ni Firestore. Suma en céntimos para no
/// arrastrar errores de redondeo.
abstract final class DashboardCalculator {
  static int _cents(double amount) => (amount * 100).round();

  static DashboardData build(
    WalletSummary summary, [
    DashboardFilter filter = const DashboardFilter(),
  ]) {
    // Primero se filtra y después se suma, para que todo coincida.
    final selected = summary.movements.where(filter.accepts).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    var income = 0, expenses = 0, balance = 0;
    final categories = <String, ({int cents, int count})>{};
    // Claves numéricas: 202611 para el mes y 20261105 para el día.
    final months = <int, ({int income, int expenses})>{};
    final days = <int, int>{};

    // Sin filtro de tipo, las categorías describen en qué se gasta.
    final categoryType = filter.type ?? MovementType.expense;

    for (final m in selected) {
      final cents = _cents(m.amount);
      if (m.isIncome) {
        income += cents;
      } else {
        expenses += cents;
      }
      balance += m.isIncome ? cents : -cents;
      final day = DashboardFilter.dayKey(m.date);
      days[day] = balance;

      final month = day ~/ 100;
      final total = months[month] ?? (income: 0, expenses: 0);
      months[month] = (
        income: total.income + (m.isIncome ? cents : 0),
        expenses: total.expenses + (m.isIncome ? 0 : cents),
      );

      if (m.type == categoryType) {
        final name = m.category.trim().isEmpty ? 'Sin categoría' : m.category;
        final c = categories[name] ?? (cents: 0, count: 0);
        categories[name] = (cents: c.cents + cents, count: c.count + 1);
      }
    }

    return DashboardData(
      income: income / 100,
      expenses: expenses / 100,
      balance: (income - expenses) / 100,
      byCategory: [
        for (final MapEntry(:key, :value) in categories.entries)
          CategoryTotal(
            category: key,
            total: value.cents / 100,
            count: value.count,
          ),
      ]..sort((a, b) => b.total.compareTo(a.total)),
      byMonth: [
        for (final month in months.keys.toList()..sort())
          MonthlyTotal(
            year: month ~/ 100,
            month: month % 100,
            income: months[month]!.income / 100,
            expenses: months[month]!.expenses / 100,
          ),
      ],
      balanceSeries: [
        for (final MapEntry(:key, :value) in days.entries)
          BalancePoint(
            DateTime(key ~/ 10000, key ~/ 100 % 100, key % 100),
            value / 100,
          ),
      ],
      movementCount: selected.length,
    );
  }

  static ExpenseComparison compareExpenses(
    WalletSummary summary,
    DateTime now,
  ) {
    double expensesOf(DateTime month) => build(
      summary,
      DashboardFilter(
        type: MovementType.expense,
        from: month,
        to: DateTime(month.year, month.month + 1, 0),
      ),
    ).expenses;

    return ExpenseComparison(
      current: expensesOf(DateTime(now.year, now.month)),
      previous: expensesOf(DateTime(now.year, now.month - 1)),
    );
  }

  /// CSV con categoría y total; no incluye títulos, correo ni identificadores.
  static String categoriesCsv(List<CategoryTotal> totals) {
    String field(String value) {
      // Evita que una hoja de cálculo ejecute el texto como fórmula.
      final safe = RegExp(r'^[=+\-@]').hasMatch(value) ? "'$value" : value;
      return safe.contains(RegExp('[",\n]'))
          ? '"${safe.replaceAll('"', '""')}"'
          : safe;
    }

    return [
      'categoria,total',
      for (final t in totals)
        '${field(t.category)},${t.total.toStringAsFixed(2)}',
    ].join('\n');
  }
}
