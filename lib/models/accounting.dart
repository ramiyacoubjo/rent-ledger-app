import 'ledger.dart';

class RentCycle {
  const RentCycle(this.label, this.months);
  final String label;
  final int months;
}

const rentCycles = <String, RentCycle>{
  'monthly': RentCycle('شهري', 1),
  'quarterly': RentCycle('كل 3 أشهر', 3),
  'four_months': RentCycle('كل 4 أشهر', 4),
  'semiannual': RentCycle('كل 6 أشهر', 6),
  'annual': RentCycle('سنوي', 12),
};

int periodIndex(int period) => (period ~/ 100) * 12 + period % 100 - 1;

int dueCount(Contract contract, int through) {
  if (contract.firstDue == null) return 0;
  final last = contract.end == null ? through : (through < periodIndex(contract.end!) ? through : periodIndex(contract.end!));
  final first = periodIndex(contract.firstDue!);
  if (last < first) return 0;
  final months = rentCycles[contract.cycle]?.months ?? 1;
  return ((last - first) / months).floor() + 1;
}

class MonthRow {
  MonthRow({
    required this.contract,
    required this.received,
    required this.due,
    required this.opening,
    required this.required,
    required this.remaining,
    required this.balance,
    required this.status,
    required this.active,
    this.receipt,
  });

  final Contract contract;
  final Receipt? receipt;
  final int received;
  final int due;
  final int opening;
  final int required;
  final int remaining;
  final int balance;
  final String status; // paid | late | open | none | unscheduled
  final bool active;

  bool get isPartial => received > 0 && remaining > 0;
  bool get isFull => status == 'paid';
  bool get isUnpaid => remaining > 0 && received == 0;
}

class MonthSummary {
  MonthSummary({
    required this.period,
    required this.closed,
    required this.rows,
    required this.expenses,
    required this.expenseTotal,
    required this.received,
    required this.due,
    required this.remaining,
    required this.net,
    required this.activeCount,
  });

  final int period;
  final bool closed;
  final List<MonthRow> rows;
  final List<Expense> expenses;
  final int expenseTotal;
  final int received;
  final int due;
  final int remaining;
  final int net;
  final int activeCount;

  int get paidCount => rows.where((r) => r.isFull && r.required > 0).length;
  int get partialCount => rows.where((r) => r.isPartial).length;
  int get unpaidCount => rows.where((r) => r.isUnpaid && r.required > 0).length;
}

List<MonthSummary> buildAccounting(LedgerData ledger) {
  final receipts = <String, Receipt>{
    for (final r in ledger.receipts) '${r.contract}/${r.month}': r,
  };
  final openingIndex = periodIndex(ledger.year * 100 + 1) - 1;
  final balances = <int, int>{
    for (final c in ledger.contracts)
      c.id: dueCount(c, openingIndex) * c.amount - (ledger.previousReceipts[c.id] ?? 0),
  };

  return List.generate(12, (index) {
    final month = index + 1;
    final period = ledger.year * 100 + month;
    final monthIndex = periodIndex(period);
    final closed = ledger.closed[period] ?? period < ledger.currentPeriod;
    final rows = <MonthRow>[];

    for (final contract in ledger.contracts) {
      final opening = balances[contract.id] ?? 0;
      final due = (dueCount(contract, monthIndex) - dueCount(contract, monthIndex - 1)) * contract.amount;
      final receipt = receipts['${contract.id}/$month'];
      final received = receipt?.amount ?? 0;
      final balance = opening + due - received;
      final active = contract.start <= period && (contract.end == null || period <= contract.end!);
      balances[contract.id] = balance;
      if (!active && opening <= 0 && receipt == null) continue;

      final required = opening + due > 0 ? opening + due : 0;
      final remaining = balance > 0 ? balance : 0;
      var status = 'none';
      if (contract.firstDue == null) {
        status = 'unscheduled';
      } else if (remaining > 0) {
        status = closed ? 'late' : 'open';
      } else if (required > 0 || received > 0 || balance < 0) {
        status = 'paid';
      }

      rows.add(MonthRow(
        contract: contract,
        receipt: receipt,
        received: received,
        due: due,
        opening: opening,
        required: required,
        remaining: remaining,
        balance: balance,
        status: status,
        active: active,
      ));
    }

    final expenses = ledger.expenses.where((e) => e.period == period).toList();
    final expenseTotal = expenses.fold<int>(0, (s, e) => s + e.amount);
    final received = rows.fold<int>(0, (s, r) => s + r.received);
    final due = rows.fold<int>(0, (s, r) => s + r.due);
    final remaining = rows.fold<int>(0, (s, r) => s + r.remaining);

    return MonthSummary(
      period: period,
      closed: closed,
      rows: rows,
      expenses: expenses,
      expenseTotal: expenseTotal,
      received: received,
      due: due,
      remaining: remaining,
      net: received - expenseTotal,
      activeCount: rows.where((r) => r.active).length,
    );
  });
}

class UnitTypeStats {
  UnitTypeStats({
    required this.type,
    required this.total,
    required this.rented,
    required this.vacant,
    required this.paid,
    required this.partial,
    required this.unpaid,
  });

  final UnitType type;
  final int total;
  final int rented;
  final int vacant;
  final int paid;
  final int partial;
  final int unpaid;
}

List<UnitTypeStats> unitTypeStats(LedgerData ledger, MonthSummary month) {
  final activeByUnit = <int, MonthRow>{};
  for (final row in month.rows.where((r) => r.active)) {
    for (final unitId in row.contract.units) {
      activeByUnit[unitId] = row;
    }
  }

  return ledger.unitTypes.map((type) {
    final units = ledger.units.where((u) => u.type == type.id).toList();
    var rented = 0, paid = 0, partial = 0, unpaid = 0;
    for (final unit in units) {
      final row = activeByUnit[unit.id];
      if (row == null) continue;
      rented++;
      if (row.contract.firstDue == null) continue;
      if (row.isFull && row.required > 0) {
        paid++;
      } else if (row.isPartial) {
        partial++;
      } else if (row.required > 0 && row.received == 0) {
        unpaid++;
      }
    }
    return UnitTypeStats(
      type: type,
      total: units.length,
      rented: rented,
      vacant: units.length - rented,
      paid: paid,
      partial: partial,
      unpaid: unpaid,
    );
  }).where((s) => s.total > 0).toList();
}

String statusLabel(MonthRow row) {
  if (row.isPartial) {
    if (row.status == 'late') return 'دفعة جزئية · متأخر';
    return 'دفعة جزئية';
  }
  switch (row.status) {
    case 'paid':
      return 'مسدّد بالكامل';
    case 'late':
      return 'متأخر';
    case 'open':
      return 'بانتظار الدفع';
    case 'unscheduled':
      return 'بانتظار تحديد الاستحقاق';
    default:
      return 'لا يوجد استحقاق';
  }
}
