import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sayin/core/database/enums.dart';
import 'package:sayin/core/error/ledger_exception.dart';
import 'package:sayin/core/formatting/dates.dart';
import 'package:sayin/core/formatting/money.dart';
import 'package:sayin/core/formatting/validators.dart';
import 'package:sayin/core/models/ledger_models.dart';
import 'package:sayin/features/ledger/providers.dart';
import 'package:sayin/l10n/app_localizations.dart';
import 'package:sayin/shared/labels.dart';
import 'package:sayin/shared/widgets/amount_keypad.dart';

Future<void> showAddTransactionSheet(
  BuildContext context, {
  required EntryType initialType,
  TransactionItem? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) {
      return AddTransactionSheet(initialType: initialType, existing: existing);
    },
  );
}

class AddTransactionSheet extends ConsumerStatefulWidget {
  const AddTransactionSheet({
    super.key,
    required this.initialType,
    this.existing,
  });

  final EntryType initialType;
  final TransactionItem? existing;

  @override
  ConsumerState<AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  late EntryType _type;
  late PaymentChannel _channel;
  late TxCategory _category;
  late DateTime _day;
  late String _digits;
  int? _customerId;
  _DueChoice? _due = _DueChoice.none;
  DateTime? _preservedDue;
  var _dueTouched = false;
  var _saving = false;
  String? _error;

  final _note = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _customerQuery = TextEditingController();
  final _noteFocus = FocusNode();
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _type = existing?.entryType ?? widget.initialType;
    if (_type == EntryType.repayment) _type = widget.initialType;
    _channel = existing?.channel ?? PaymentChannel.cash;
    if (_type == EntryType.expense && _channel == PaymentChannel.credit) {
      _channel = PaymentChannel.cash;
    }
    _category = existing == null || existing.category == TxCategory.repayment
        ? (_type == EntryType.expense
              ? TxCategory.stockPurchase
              : TxCategory.generalSale)
        : existing.category;
    if (!categoriesFor(_type).contains(_category)) {
      _category = categoriesFor(_type).first;
    }
    _day = dateOnly(existing?.occurredAt ?? DateTime.now());
    _digits = existing == null ? '' : existing.amount.toString();
    _customerId = existing?.customerId;
    _note.text = existing?.note ?? '';
    for (final node in [_noteFocus, _nameFocus, _phoneFocus]) {
      node.addListener(() => setState(() {}));
    }
    if (existing != null && existing.channel == PaymentChannel.credit) {
      Future.microtask(_restoreDueDate);
    }
  }

  Future<void> _restoreDueDate() async {
    final existing = widget.existing;
    if (existing == null) return;
    final credit = await ref
        .read(appDatabaseProvider)
        .creditDao
        .findActiveByTransaction(existing.id);
    if (!mounted || credit?.dueDate == null) return;
    final due = credit!.dueDate!;
    final days = dateOnly(due).difference(_day).inDays;
    setState(() {
      _preservedDue = due;
      _due = switch (days) {
        7 => _DueChoice.days7,
        14 => _DueChoice.days14,
        30 => _DueChoice.days30,
        _ => null,
      };
    });
  }

  @override
  void dispose() {
    _note.dispose();
    _name.dispose();
    _phone.dispose();
    _customerQuery.dispose();
    _noteFocus.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  bool get _showKeypad =>
      !_noteFocus.hasFocus && !_nameFocus.hasFocus && !_phoneFocus.hasFocus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final burmese = Localizations.localeOf(context).languageCode == 'my';
    final amount = int.tryParse(_digits) ?? 0;
    final customers = ref.watch(allCustomersProvider).valueOrNull ?? const [];
    final query = _customerQuery.text.trim().toLowerCase();
    final visible = customers.where((customer) {
      if (query.isEmpty) return true;
      return customer.name.toLowerCase().contains(query) ||
          (customer.phone?.toLowerCase().contains(query) ?? false);
    }).toList();
    final title = widget.existing != null
        ? l10n.editEntryTitle
        : _type == EntryType.sale
        ? l10n.recordSaleTitle
        : l10n.recordExpenseTitle;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.92,
        child: Column(
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(
                amount == 0
                    ? formatKyat(0, burmese: burmese)
                    : formatKyat(amount, burmese: burmese),
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                children: [
                  if (widget.existing == null)
                    SegmentedButton<EntryType>(
                      segments: [
                        ButtonSegment(
                          value: EntryType.sale,
                          label: Text(l10n.sale),
                        ),
                        ButtonSegment(
                          value: EntryType.expense,
                          label: Text(l10n.expense),
                        ),
                      ],
                      selected: {_type},
                      onSelectionChanged: (value) => _setType(value.first),
                    ),
                  const SizedBox(height: 12),
                  _DateRow(
                    day: _day,
                    onToday: () => setState(() => _day = dateOnly(DateTime.now())),
                    onYesterday: () => setState(
                      () => _day = dateOnly(
                        DateTime.now().subtract(const Duration(days: 1)),
                      ),
                    ),
                    onPick: _pickDate,
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.paymentChannel, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final channel in channelsFor(_type))
                        ChoiceChip(
                          label: Text(channelLabel(l10n, channel)),
                          selected: _channel == channel,
                          onSelected: (_) => setState(() {
                            _channel = channel;
                            if (channel != PaymentChannel.credit) {
                              _customerId = null;
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.category, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final category in categoriesFor(_type))
                        ChoiceChip(
                          label: Text(categoryLabel(l10n, category)),
                          selected: _category == category,
                          onSelected: (_) => setState(() => _category = category),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _note,
                    focusNode: _noteFocus,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: l10n.note,
                      hintText: l10n.noteHint,
                    ),
                  ),
                  if (_channel == PaymentChannel.credit) ...[
                    const SizedBox(height: 16),
                    Text(l10n.customer, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _customerQuery,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: l10n.searchCustomers,
                        prefixIcon: const Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (visible.isEmpty)
                      Text(l10n.noCustomers)
                    else
                      SizedBox(
                        height: 120,
                        child: ListView(
                          children: [
                            for (final customer in visible)
                              ListTile(
                                dense: true,
                                selected: _customerId == customer.id,
                                title: Text(customer.name),
                                subtitle: Text(customer.phone ?? ''),
                                onTap: () => setState(() {
                                  _customerId = _customerId == customer.id
                                      ? null
                                      : customer.id;
                                  if (_customerId != null) {
                                    _name.clear();
                                    _phone.clear();
                                  }
                                }),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(l10n.newCustomer, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _name,
                      focusNode: _nameFocus,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() => _customerId = null),
                      decoration: InputDecoration(labelText: l10n.customerName),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _phone,
                      focusNode: _phoneFocus,
                      keyboardType: TextInputType.phone,
                      onChanged: (_) => setState(() => _customerId = null),
                      decoration: InputDecoration(
                        labelText: l10n.phoneNumber,
                        hintText: l10n.phoneHint,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(l10n.dueDate, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final choice in _DueChoice.values)
                          ChoiceChip(
                            label: Text(_dueLabel(l10n, choice)),
                            selected: _due == choice,
                            onSelected: (_) => setState(() {
                              _due = choice;
                              _dueTouched = true;
                            }),
                          ),
                      ],
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                ],
              ),
            ),
            if (_showKeypad)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AmountKeypad(
                  onDigit: (chunk) =>
                      setState(() => _digits = pushDigits(_digits, chunk)),
                  onBackspace: () => setState(() => _digits = popDigits(_digits)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  if (widget.existing != null)
                    TextButton(
                      onPressed: _saving ? null : _delete,
                      child: Text(l10n.delete),
                    ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? '…' : l10n.save),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _setType(EntryType type) {
    setState(() {
      _type = type;
      if (!channelsFor(type).contains(_channel)) {
        _channel = PaymentChannel.cash;
      }
      if (!categoriesFor(type).contains(_category)) {
        _category = categoriesFor(type).first;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _day = dateOnly(picked));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final amount = parseKyats(_digits);
    if (amount == null) {
      setState(() => _error = l10n.invalidAmount);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(ledgerRepositoryProvider).saveEntry(
        EntryDraft(
          id: widget.existing?.id,
          type: _type,
          amount: amount,
          channel: _channel,
          category: _category,
          note: _note.text,
          occurredAt: _day,
          customerId: _channel == PaymentChannel.credit ? _customerId : null,
          newCustomerName: _name.text,
          newCustomerPhone: _phone.text,
          dueDate: _resolvedDue(),
        ),
      );
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.existing == null ? l10n.savedOffline : l10n.updatedOffline,
          ),
        ),
      );
    } on LedgerException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = ledgerErrorText(l10n, error.code);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = '$error';
      });
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteTransactionTitle),
        content: Text(l10n.deleteTransactionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(ledgerRepositoryProvider).deleteEntry(existing.id);
      if (!mounted) return;
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.deletedOffline)));
    } on LedgerException catch (error) {
      if (!mounted) return;
      setState(() => _error = ledgerErrorText(l10n, error.code));
    }
  }

  DateTime? _resolvedDue() {
    if (_channel != PaymentChannel.credit) return null;
    if (!_dueTouched && _preservedDue != null) return _preservedDue;
    return _dueDate();
  }

  DateTime? _dueDate() {
    final days = switch (_due) {
      null || _DueChoice.none => null,
      _DueChoice.days7 => 7,
      _DueChoice.days14 => 14,
      _DueChoice.days30 => 30,
    };
    if (days == null || _channel != PaymentChannel.credit) return null;
    return dateOnly(_day).add(Duration(days: days));
  }
}

enum _DueChoice { none, days7, days14, days30 }

String _dueLabel(AppLocalizations l10n, _DueChoice choice) {
  return switch (choice) {
    _DueChoice.none => l10n.dueNone,
    _DueChoice.days7 => l10n.due7,
    _DueChoice.days14 => l10n.due14,
    _DueChoice.days30 => l10n.due30,
  };
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    required this.day,
    required this.onToday,
    required this.onYesterday,
    required this.onPick,
  });

  final DateTime day;
  final VoidCallback onToday;
  final VoidCallback onYesterday;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final today = dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ChoiceChip(
          label: Text(l10n.today),
          selected: day == today,
          onSelected: (_) => onToday(),
        ),
        ChoiceChip(
          label: Text(l10n.yesterday),
          selected: day == yesterday,
          onSelected: (_) => onYesterday(),
        ),
        ActionChip(
          label: Text('${l10n.pickDate} · ${formatDay(day)}'),
          onPressed: onPick,
        ),
      ],
    );
  }
}
