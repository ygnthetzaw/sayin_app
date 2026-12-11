import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sayin/app.dart';
import 'package:sayin/core/database/app_database.dart';
import 'package:sayin/features/ledger/providers.dart';

void main() {
  testWidgets('backup screen offers create and restore', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final database = AppDatabase(NativeDatabase.memory());
    await database.shopDao.ensureDefault();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseControllerProvider.overrideWith(
            () => DatabaseController.seed(database),
          ),
        ],
        child: const SayinApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_backup_restore));
    await tester.pumpAndSettle();

    expect(find.text('အရန်ဖိုင်လုပ်မည်'), findsOneWidget);
    expect(find.text('အရန်ဖိုင်မှ ပြန်ထားမည်'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    // Drift schedules a zero-delay timer when a watched query is cancelled.
    await tester.pump(const Duration(seconds: 1));
  });
}
