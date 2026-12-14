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

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final ledger = state.ledger;
    final summary = state.currentMonthSummary;

    if (ledger == null || summary == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.loading) const CircularProgressIndicator(color: AppColors.lime),
              if (!state.loading) ...[
                Text(state.error ?? 'تعذّر تحميل الدفتر', textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.read<AppState>().loadLedger(),
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        Text('مرحباً ${state.account?.username ?? ''}', style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 4),
        const Text('ملخص التحصيل', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(12, (i) {
              final m = i + 1;
              final selected = m == state.selectedMonth;
              return Padding(
                padding: const EdgeInsets.only(left: 8),
                child: ChoiceChip(
                  label: Text(_monthNames[i]),
                  selected: selected,
                  onSelected: (_) => context.read<AppState>().selectMonth(m),
                  selectedColor: AppColors.lime,
                  labelStyle: TextStyle(color: selected ? Colors.black : Colors.white),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_monthNames[state.selectedMonth - 1]} ${state.year} · ${summary.closed ? 'شهر مغلق' : 'شهر مفتوح'}',
                style: const TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              const Text('المبلغ المتبقي', style: TextStyle(color: AppColors.muted)),
              MoneyText(summary.remaining, style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: AppColors.lime)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _Metric('المستحق', summary.due, AppColors.blue)),
                  const SizedBox(width: 10),
                  Expanded(child: _Metric('المحصّل', summary.received, AppColors.lime)),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _Metric('المصاريف', summary.expenseTotal, Colors.orangeAccent)),
                  const SizedBox(width: 10),
                  Expanded(child: _Metric('الصافي', summary.net, Colors.white)),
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
              const Text('حالة الدفعات المستحقة', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: _CountChip('كامل', summary.paidCount, const Color(0xFF6BCB77))),
                  Expanded(child: _CountChip('جزئي', summary.partialCount, const Color(0xFFFFD93D))),
                  Expanded(child: _CountChip('لم يدفع', summary.unpaidCount, const Color(0xFFFF6B6B))),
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
              const Text('العقود هذا الشهر', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 8),
              if (summary.rows.isEmpty)
                const Text('لا توجد عقود لهذا الشهر.', style: TextStyle(color: AppColors.muted))
              else
                ...summary.rows.take(12).map((row) {
                  final cycle = rentCycles[row.contract.cycle]?.label ?? row.contract.cycle;
                  final dueText = row.contract.firstDue == null
                      ? 'بانتظار تحديد أول استحقاق'
                      : 'استحقاق ${row.contract.firstDue}';
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(row.contract.tenant, style: const TextStyle(fontWeight: FontWeight.w600))),
                            Text(statusLabel(row), style: TextStyle(color: _statusColor(row), fontSize: 12)),
                          ],
                        ),
                        Text('$cycle · $dueText', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(child: Text('مستحق: ${formatMinor(row.due)}', style: const TextStyle(fontSize: 12))),
                            Expanded(child: Text('محصّل: ${formatMinor(row.received)}', style: const TextStyle(fontSize: 12))),
                            Expanded(child: Text('متبقي: ${formatMinor(row.remaining)}', style: const TextStyle(fontSize: 12, color: AppColors.lime))),
                          ],
                        ),
                        const Divider(height: 16, color: Colors.white12),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ],
    );
  }

  Color _statusColor(MonthRow row) {
    if (row.isFull) return const Color(0xFF6BCB77);
    if (row.isPartial) return const Color(0xFFFFD93D);
    if (row.isUnpaid) return const Color(0xFFFF6B6B);
    return AppColors.muted;
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.minor, this.color);
  final String label;
  final int minor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          const SizedBox(height: 4),
          MoneyText(minor, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 16)),
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip(this.label, this.count, this.color);
  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$count', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: const TextStyle(color: AppColors.muted)),
      ],
    );
  }
}
