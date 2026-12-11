import 'package:flutter/material.dart';
import 'package:sayin/core/formatting/money.dart';

class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.style,
    this.burmese,
  });

  final int amount;
  final TextStyle? style;
  final bool? burmese;

  @override
  Widget build(BuildContext context) {
    final useBurmese =
        burmese ?? Localizations.localeOf(context).languageCode == 'my';
    return Text(
      formatKyat(amount, burmese: useBurmese),
      style: style ?? Theme.of(context).textTheme.titleLarge,
    );
  }
}
