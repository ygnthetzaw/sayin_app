import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/theme/app_theme.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/features/shell/main_shell.dart';
import 'package:sayin/l10n/app_localizations.dart';

class SayinApp extends ConsumerWidget {
  const SayinApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildSayinTheme(Brightness.light),
      darkTheme: buildSayinTheme(Brightness.dark),
      home: const MainShell(),
    );
  }
}
