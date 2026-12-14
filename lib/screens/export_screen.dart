import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/accounting.dart';
import '../state/app_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/money_text.dart';

const _monthNames = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
  'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
];

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  bool rangeMode = false;
  late int startMonth;
  late int endMonth;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final selected = context.read<AppState>().selectedMonth;
    startMonth = selected;
    endMonth = selected;
    _ready = true;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.months.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.lime));
    }

    final from = startMonth;
    final to = rangeMode ? (endMonth < startMonth ? startMonth : endMonth) : startMonth;
    final selected = state.months.where((m) {
      final month = m.period % 100;
      return month >= from && month <= to;
    }).toList();

    final due = selected.fold<int>(0, (s, m) => s + m.due);
    final received = selected.fold<int>(0, (s, m) => s + m.received);
    final expenses = selected.fold<int>(0, (s, m) => s + m.expenseTotal);
    final remaining = selected.fold<int>(0, (s, m) => s + m.remaining);
    final net = received - expenses;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        const Text('تصدير / تقرير الفترة', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text('صفحة مستقلة مثل #export في الموقع — اختر شهرًا أو مدة', style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('شهر واحد')),
                  ButtonSegment(value: true, label: Text('مدة')),
                ],
                selected: {rangeMode},
                onSelectionChanged: (v) => setState(() => rangeMode = v.first),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      initialValue: startMonth,
                      decoration: InputDecoration(labelText: rangeMode ? 'من شهر' : 'الشهر'),
                      items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(_monthNames[i]))),
                      onChanged: (v) => setState(() => startMonth = v ?? 1),
                    ),
                  ),
                  if (rangeMode) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: endMonth,
                        decoration: const InputDecoration(labelText: 'إلى شهر'),
                        items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(_monthNames[i]))),
                        onChanged: (v) => setState(() => endMonth = v ?? 1),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ملخص مالي للفترة', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 12),
              _line('إيجار الفترة', due),
              _line('المقبوض', received),
              _line('المصاريف', expenses),
              _line('صافي المقبوض', net),
              _line('المتبقي مع المرحّل', remaining, highlight: true),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...selected.map((summary) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _monthNames[(summary.period % 100) - 1],
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text('مستحق ${formatMinor(summary.due)} · محصّل ${formatMinor(summary.received)} · متبقي ${formatMinor(summary.remaining)}',
                      style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                  const SizedBox(height: 8),
                  ...summary.rows.map((row) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(child: Text(row.contract.tenant)),
                            Text(statusLabel(row), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                            const SizedBox(width: 8),
                            Text(formatMinor(row.remaining), style: const TextStyle(color: AppColors.lime)),
                          ],
                        ),
                      )),
                  if (summary.expenses.isNotEmpty) ...[
                    const Divider(color: Colors.white12),
                    const Text('مصاريف', style: TextStyle(fontWeight: FontWeight.w700)),
                    ...summary.expenses.map((e) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(e.name),
                          trailing: MoneyText(e.amount),
                        )),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _line(String label, int minor, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: highlight ? AppColors.lime : AppColors.muted))),
          MoneyText(minor, style: TextStyle(fontWeight: FontWeight.w700, color: highlight ? AppColors.lime : Colors.white)),
        ],
      ),
    );
  }
}
