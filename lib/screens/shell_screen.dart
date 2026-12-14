import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/scoop_nav.dart';
import 'account_screen.dart';
import 'expenses_screen.dart';
import 'export_screen.dart';
import 'home_screen.dart';
import 'units_screen.dart';

class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [
      HomeScreen(),
      UnitsScreen(),
      ExpensesScreen(),
      ExportScreen(),
      AccountScreen(),
    ];

    return Scaffold(
      body: Container(
        decoration: gradientBackground(),
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(child: pages[index]),
              if (context.watch<AppState>().loading)
                const Positioned(
                  top: 8,
                  left: 0,
                  right: 0,
                  child: Center(child: LinearProgressIndicator(color: AppColors.lime, minHeight: 2)),
                ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ScoopNavBar(
                  index: index,
                  onChanged: (i) => setState(() => index = i),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
