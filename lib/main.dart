import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/app.dart';
import 'package:sayin/core/database/app_database.dart';
import 'package:sayin/features/ledger/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final database = AppDatabase();
  await database.shopDao.ensureDefault();

  runApp(
    ProviderScope(
      overrides: [
        databaseControllerProvider.overrideWith(
          () => DatabaseController.seed(database),
        ),
      ],
      child: const SayinApp(),
    ),
  );
}
