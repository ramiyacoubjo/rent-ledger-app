import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/glass_card.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final account = state.account;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
      children: [
        const Text('الحساب', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.lime,
                child: Icon(Icons.person, color: Colors.black),
              ),
              const SizedBox(height: 12),
              Text(account?.username ?? '-', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(account?.isAdmin == true ? 'مدير' : 'مشاهد', style: const TextStyle(color: AppColors.lime)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الخادم', style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 4),
              Text(state.api.baseUrl, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => context.read<AppState>().loadLedger(),
                child: const Text('تحديث البيانات'),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => context.read<AppState>().logout(),
                style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
                child: const Text('تسجيل الخروج'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
