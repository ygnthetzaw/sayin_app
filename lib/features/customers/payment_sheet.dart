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

Future<void> showPaymentSheet(
  BuildContext context, {
  CustomerSummary? customer,
  TransactionItem? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) =>
        PaymentSheet(customer: customer, existing: existing),
  );
}

class PaymentSheet extends ConsumerStatefulWidget {
  const PaymentSheet({super.key, this.customer, this.existing});

  final CustomerSummary? customer;
  final TransactionItem? existing;

  @override
  ConsumerState<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends ConsumerState<PaymentSheet> {
  late String _digits;
  late PaymentChannel _channel;
  late DateTime _day;
  var _saving = false;
  String? _error;
  final _note = TextEditingController();
  final _noteFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _digits = existing == null ? '' : existing.amount.toString();
    _channel = existing?.channel ?? PaymentChannel.cash;
    if (_channel == PaymentChannel.credit) _channel = PaymentChannel.cash;
    _day = dateOnly(existing?.occurredAt ?? DateTime.now());
    _note.text = existing?.note ?? '';
    _noteFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  int? get _customerId => widget.customer?.id ?? widget.existing?.customerId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final burmese = Localizations.localeOf(context).languageCode == 'my';
    final amount = int.tryParse(_digits) ?? 0;
    final owed = widget.customer?.balance;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.78,
        child: Column(
          children: [
            Text(
              widget.existing == null
                  ? l10n.recordPaymentTitle
                  : l10n.editEntryTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (owed != null)
              Text(l10n.maxPayable(formatKyat(owed, burmese: burmese))),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                formatKyat(amount, burmese: burmese),
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Text(l10n.partialPaymentHint),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final channel in channelsFor(EntryType.repayment))
                        ChoiceChip(
                          label: Text(channelLabel(l10n, channel)),
                          selected: _channel == channel,
                          onSelected: (_) => setState(() => _channel = channel),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _note,
                    focusNode: _noteFocus,
                    decoration: InputDecoration(
                      labelText: l10n.note,
                      hintText: l10n.noteHint,
                    ),
                  ),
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
            if (!_noteFocus.hasFocus)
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

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final amount = parseKyats(_digits);
    final customerId = _customerId;
    if (amount == null) {
      setState(() => _error = l10n.invalidAmount);
      return;
    }
    if (customerId == null) {
      setState(() => _error = l10n.customerRequired);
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
          type: EntryType.repayment,
          amount: amount,
          channel: _channel,
          category: TxCategory.repayment,
          note: _note.text,
          occurredAt: _day,
          customerId: customerId,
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
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final l10n = AppLocalizations.of(context);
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
}
