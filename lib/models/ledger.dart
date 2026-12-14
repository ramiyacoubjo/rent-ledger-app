class Account {
  Account({required this.id, required this.username, required this.role});

  final int id;
  final String username;
  final String role;

  bool get isAdmin => role == 'admin';

  factory Account.fromJson(Map<String, dynamic> json) => Account(
        id: (json['id'] as num).toInt(),
        username: json['username'] as String,
        role: json['role'] as String,
      );
}

class Contract {
  Contract({
    required this.id,
    required this.tenant,
    required this.cycle,
    required this.amount,
    required this.units,
    required this.start,
    this.end,
    this.firstDue,
  });

  final int id;
  final String tenant;
  final String cycle;
  final int amount;
  final List<int> units;
  final int start;
  final int? end;
  final int? firstDue;

  factory Contract.fromJson(Map<String, dynamic> json) => Contract(
        id: (json['id'] as num).toInt(),
        tenant: json['tenant'] as String,
        cycle: json['cycle'] as String,
        amount: (json['amount'] as num).toInt(),
        units: ((json['units'] as List?) ?? []).map((e) => (e as num).toInt()).toList(),
        start: (json['start'] as num).toInt(),
        end: json['end'] == null ? null : (json['end'] as num).toInt(),
        firstDue: json['firstDue'] == null ? null : (json['firstDue'] as num).toInt(),
      );
}

class UnitItem {
  UnitItem({required this.id, required this.name, required this.type});

  final int id;
  final String name;
  final int type;

  factory UnitItem.fromJson(Map<String, dynamic> json) => UnitItem(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
        type: (json['type'] as num).toInt(),
      );
}

class UnitType {
  UnitType({required this.id, required this.name});

  final int id;
  final String name;

  factory UnitType.fromJson(Map<String, dynamic> json) => UnitType(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String,
      );
}

class Receipt {
  Receipt({required this.contract, required this.month, required this.amount, required this.note});

  final int contract;
  final int month;
  final int amount;
  final String note;

  factory Receipt.fromJson(Map<String, dynamic> json) => Receipt(
        contract: (json['contract'] as num).toInt(),
        month: (json['month'] as num).toInt(),
        amount: (json['amount'] as num).toInt(),
        note: (json['note'] as String?) ?? '',
      );
}

class Expense {
  Expense({required this.id, required this.period, required this.name, required this.amount, required this.note});

  final int id;
  final int period;
  final String name;
  final int amount;
  final String note;

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: (json['id'] as num).toInt(),
        period: (json['period'] as num).toInt(),
        name: json['name'] as String,
        amount: (json['amount'] as num).toInt(),
        note: (json['note'] as String?) ?? '',
      );
}

class LedgerData {
  LedgerData({
    required this.year,
    required this.currentPeriod,
    required this.contracts,
    required this.units,
    required this.unitTypes,
    required this.receipts,
    required this.expenses,
    required this.closed,
    required this.previousReceipts,
    this.account,
  });

  final int year;
  final int currentPeriod;
  final List<Contract> contracts;
  final List<UnitItem> units;
  final List<UnitType> unitTypes;
  final List<Receipt> receipts;
  final List<Expense> expenses;
  final Map<int, bool> closed;
  final Map<int, int> previousReceipts;
  final Account? account;

  factory LedgerData.fromJson(Map<String, dynamic> json) {
    return LedgerData(
      year: (json['year'] as num?)?.toInt() ?? DateTime.now().year,
      currentPeriod: (json['currentPeriod'] as num).toInt(),
      contracts: ((json['contracts'] as List?) ?? []).map((e) => Contract.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      units: ((json['units'] as List?) ?? []).map((e) => UnitItem.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      unitTypes: ((json['unitTypes'] as List?) ?? []).map((e) => UnitType.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      receipts: ((json['receipts'] as List?) ?? []).map((e) => Receipt.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      expenses: ((json['expenses'] as List?) ?? []).map((e) => Expense.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      closed: _boolMap(json['closed']),
      previousReceipts: _intMap(json['previousReceipts']),
      account: json['account'] is Map ? Account.fromJson(Map<String, dynamic>.from(json['account'] as Map)) : null,
    );
  }

  static Map<int, bool> _boolMap(dynamic raw) {
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(int.tryParse(k.toString()) ?? 0, v == true || v == 1 || v == '1'));
    }
    return {};
  }

  static Map<int, int> _intMap(dynamic raw) {
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(int.tryParse(k.toString()) ?? 0, (v as num).toInt()));
    }
    return {};
  }
}
