import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/database/app_database.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/models/ledger_models.dart';
import 'package:sayin/features/ledger/ledger_repository.dart';
import 'package:sayin/features/reports/report_math.dart';

DatabaseController _databaseControllerMustBeSeeded() {
  throw StateError('DatabaseController must be overridden at startup.');
}

/// Holds the open ledger so a restore can close it and open the replacement.
final databaseControllerProvider =
    NotifierProvider<DatabaseController, AppDatabase>(
      _databaseControllerMustBeSeeded,
    );

class DatabaseController extends Notifier<AppDatabase> {
  DatabaseController.seed(this._initial);

  final AppDatabase _initial;
  var _closed = false;

  @override
  AppDatabase build() {
    ref.onDispose(() {
      if (_closed) return;
      _closed = true;
      state.close();
    });
    return _initial;
  }

  /// Closes the current file so it can be replaced on disk.
  Future<void> closeForRestore() async {
    if (_closed) return;
    await state.close();
    _closed = true;
  }

  /// Publishes [next]. A database already closed by [closeForRestore] is left alone.
  void adopt(AppDatabase next) {
    final previous = state;
    final alreadyClosed = _closed;
    state = next;
    _closed = false;
    if (!alreadyClosed && !identical(previous, next)) {
      previous.close();
    }
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return ref.watch(databaseControllerProvider);
});

final ledgerRepositoryProvider = Provider<LedgerRepository>((ref) {
  return LedgerRepository(ref.watch(appDatabaseProvider));
});

final todayProvider = NotifierProvider<TodayController, DateTime>(
  TodayController.new,
);

class TodayController extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void refresh() => state = DateTime.now();
}

final shopProvider = StreamProvider<ShopProfileModel>((ref) {
  return ref.watch(appDatabaseProvider).shopDao.watchProfile();
});

final localeProvider = Provider<Locale>((ref) {
  final code = ref.watch(shopProvider).valueOrNull?.localeCode ?? 'my';
  return Locale(code == 'en' ? 'en' : 'my');
});

final shellTabProvider = NotifierProvider<ShellTabController, int>(
  ShellTabController.new,
);

class ShellTabController extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final dashboardProvider = StreamProvider<DashboardSummary>((ref) {
  final day = ref.watch(todayProvider);
  return ref.watch(appDatabaseProvider).transactionsDao.watchDashboard(day);
});

final recentTransactionsProvider = StreamProvider<List<TransactionItem>>((ref) {
  return ref.watch(appDatabaseProvider).transactionsDao.watchRecent();
});

final allCustomersProvider = StreamProvider<List<CustomerSummary>>((ref) {
  return ref.watch(appDatabaseProvider).customersDao.watchSummaries();
});

final customerSortProvider =
    NotifierProvider<CustomerSortController, CustomerSort>(
      CustomerSortController.new,
    );

class CustomerSortController extends Notifier<CustomerSort> {
  @override
  CustomerSort build() => CustomerSort.highestDebt;

  void set(CustomerSort sort) => state = sort;
}

final outstandingOnlyProvider =
    NotifierProvider<OutstandingOnlyController, bool>(
      OutstandingOnlyController.new,
    );

class OutstandingOnlyController extends Notifier<bool> {
  @override
  bool build() => true;

  void set(bool value) => state = value;
}

final customerSearchProvider =
    NotifierProvider<CustomerSearchController, String>(
      CustomerSearchController.new,
    );

class CustomerSearchController extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value;
}

final visibleCustomersProvider = Provider<AsyncValue<List<CustomerSummary>>>((
  ref,
) {
  final customers = ref.watch(allCustomersProvider);
  final sort = ref.watch(customerSortProvider);
  final onlyOutstanding = ref.watch(outstandingOnlyProvider);
  final query = ref.watch(customerSearchProvider).trim().toLowerCase();

  return customers.whenData((rows) {
    final filtered = rows.where((customer) {
      if (onlyOutstanding && customer.balance <= 0) return false;
      if (query.isEmpty) return true;
      final phone = customer.phone?.toLowerCase() ?? '';
      return customer.name.toLowerCase().contains(query) ||
          phone.contains(query);
    }).toList();

    filtered.sort((a, b) {
      if (sort == CustomerSort.highestDebt) {
        final byBalance = b.balance.compareTo(a.balance);
        if (byBalance != 0) return byBalance;
        return a.name.compareTo(b.name);
      }
      final aKey = a.oldestDueAt ?? a.oldestCreditAt ?? DateTime(9999);
      final bKey = b.oldestDueAt ?? b.oldestCreditAt ?? DateTime(9999);
      final byDate = aKey.compareTo(bKey);
      if (byDate != 0) return byDate;
      return b.balance.compareTo(a.balance);
    });
    return filtered;
  });
});

final customerDetailProvider = StreamProvider.family<CustomerDetail?, int>((
  ref,
  id,
) {
  return ref.watch(appDatabaseProvider).customersDao.watchDetail(id);
});

final reportPeriodProvider =
    NotifierProvider<ReportPeriodController, ReportPeriod>(
      ReportPeriodController.new,
    );

class ReportPeriodController extends Notifier<ReportPeriod> {
  @override
  ReportPeriod build() => ReportPeriod.daily;

  void set(ReportPeriod period) => state = period;
}

final reportProvider = StreamProvider<ProfitReport>((ref) {
  final period = ref.watch(reportPeriodProvider);
  final now = ref.watch(todayProvider);
  final from = DateTime(now.year, now.month - 7, 1);
  return ref
      .watch(appDatabaseProvider)
      .transactionsDao
      .watchSince(from)
      .map(
        (rows) =>
            buildProfitReport(period: period, now: now, transactions: rows),
      );
});
