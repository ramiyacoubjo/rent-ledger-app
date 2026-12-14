import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/money_text.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final summary = state.currentMonthSummary;
    if (summary == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.lime));
    }

    final yearExpenses = state.ledger?.expenses ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        const Text('سجل المصاريف', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text('شهر ${state.selectedMonth} / ${state.year}', style: const TextStyle(color: AppColors.muted)),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('إجمالي مصاريف الشهر', style: TextStyle(color: AppColors.muted)),
              MoneyText(summary.expenseTotal, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Colors.orangeAccent)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('مصاريف الشهر المحدد', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 8),
              if (summary.expenses.isEmpty)
                const Text('لا مصاريف لهذا الشهر.', style: TextStyle(color: AppColors.muted))
              else
                ...summary.expenses.map(
                  (e) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(e.name),
                    subtitle: e.note.isEmpty ? null : Text(e.note, style: const TextStyle(color: AppColors.muted)),
                    trailing: MoneyText(e.amount, style: const TextStyle(color: AppColors.lime)),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('كل مصاريف السنة', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 8),
              if (yearExpenses.isEmpty)
                const Text('لا مصاريف مسجّلة لهذه السنة.', style: TextStyle(color: AppColors.muted))
              else
                ...yearExpenses.map(
                  (e) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(e.name),
                    subtitle: Text('فترة ${e.period}', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                    trailing: MoneyText(e.amount),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
