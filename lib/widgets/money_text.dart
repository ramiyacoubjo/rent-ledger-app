import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

final moneyFormat = NumberFormat('#,##0.###', 'en_US');

String formatMinor(int minor) => moneyFormat.format(minor / 1000.0);

class MoneyText extends StatelessWidget {
  const MoneyText(this.minor, {super.key, this.style, this.suffix = ' د.أ'});

  final int minor;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Text('${formatMinor(minor)}$suffix', style: style);
  }
}
