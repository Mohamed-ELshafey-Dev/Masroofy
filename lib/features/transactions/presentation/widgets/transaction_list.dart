import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/transaction_entity.dart';
import 'transaction_row.dart';

/// Swipe-to-delete transaction list with an overflow delete menu per row.
class TransactionList extends StatelessWidget {
  final List<TransactionEntity> transactions;
  final Future<void> Function(TransactionEntity) onDeleteRequested;

  const TransactionList({
    super.key,
    required this.transactions,
    required this.onDeleteRequested,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return ListView.separated(
      padding: const EdgeInsetsDirectional.only(bottom: 24),
      itemCount: transactions.length,
      separatorBuilder: (_, _) =>
          Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        final id = transaction.id ?? index;
        return Dismissible(
          key: ValueKey('transaction-dismissible-$id'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: AlignmentDirectional.centerEnd,
            padding: const EdgeInsetsDirectional.only(end: 20),
            color: scheme.surfaceContainerHigh,
            child: Icon(Icons.delete_outline, color: scheme.error),
          ),
          confirmDismiss: (_) async {
            await onDeleteRequested(transaction);
            // The watch stream removes the row on success; never let
            // Dismissible remove it optimistically because a failed delete
            // must leave the row in place.
            return false;
          },
          child: TransactionRow(
            key: ValueKey('transaction-row-$id'),
            transaction: transaction,
            trailing: PopupMenuButton<String>(
              key: ValueKey('transaction-menu-$id'),
              tooltip: l10n.deleteTransaction,
              icon: Icon(Icons.more_vert, color: scheme.onSurfaceVariant),
              onSelected: (_) => onDeleteRequested(transaction),
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, color: scheme.error),
                      const SizedBox(width: 12),
                      Text(l10n.delete),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
