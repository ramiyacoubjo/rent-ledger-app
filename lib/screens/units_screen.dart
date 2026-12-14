import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/accounting.dart';
import '../state/app_state.dart';
import '../widgets/glass_card.dart';

class UnitsScreen extends StatefulWidget {
  const UnitsScreen({super.key});

  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final ledger = state.ledger;
    final summary = state.currentMonthSummary;
    if (ledger == null || summary == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.lime));
    }

    final stats = unitTypeStats(ledger, summary);
    // Preferred order: مخزن (محلات) ثم سطح ثم شقة
    stats.sort((a, b) {
      int rank(String name) {
        if (name.contains('مخزن') || name.contains('محل')) return 0;
        if (name.contains('سطح')) return 1;
        if (name.contains('شقة')) return 2;
        return 3;
      }
      return rank(a.type.name).compareTo(rank(b.type.name));
    });

    final activeByUnit = <int, MonthRow>{};
    for (final row in summary.rows.where((r) => r.active)) {
      for (final id in row.contract.units) {
        activeByUnit[id] = row;
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        const Text('الوحدات', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(
          'شهر ${summary.period % 100} / ${summary.period ~/ 100}',
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 12),
        TextField(
          onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'بحث عن وحدة أو مستأجر…',
          ),
        ),
        const SizedBox(height: 14),
        ...stats.map((s) {
          final units = ledger.units.where((u) => u.type == s.type.id).where((u) {
            if (query.trim().isEmpty) return true;
            final q = query.trim();
            final row = activeByUnit[u.id];
            return u.name.contains(q) || (row?.contract.tenant.contains(q) ?? false);
          }).toList();

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(s.type.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                      Text('${s.total}', style: const TextStyle(color: AppColors.muted)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _pill('مؤجر ${s.rented}', AppColors.lime),
                      _pill('فارغ ${s.vacant}', AppColors.blue),
                      _pill('دفع كامل ${s.paid}', const Color(0xFF6BCB77)),
                      _pill('جزئي ${s.partial}', const Color(0xFFFFD93D)),
                      _pill('ما دفع ${s.unpaid}', const Color(0xFFFF6B6B)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...units.map((u) {
                    final row = activeByUnit[u.id];
                    final rented = row != null;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(u.name),
                      subtitle: Text(
                        rented
                            ? '${row.contract.tenant} · ${statusLabel(row)} · ${rentCycles[row.contract.cycle]?.label ?? ''}'
                            : 'شاغرة',
                        style: const TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                      trailing: Text(
                        rented ? 'مؤجرة' : 'فارغة',
                        style: TextStyle(color: rented ? AppColors.lime : AppColors.blue, fontWeight: FontWeight.w700),
                      ),
                    );
                  }),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
