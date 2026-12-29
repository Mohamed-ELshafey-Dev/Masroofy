import 'package:material_ui/material_ui.dart';

import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../transactions/presentation/widgets/transaction_row.dart';

/// Card listing recent transactions with dividers between rows.
class RecentTransactionsCard extends StatelessWidget {
  final List<TransactionEntity> transactions;

  const RecentTransactionsCard({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
        border: Border.fromBorderSide(BorderSide(color: scheme.outlineVariant)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < transactions.length; i++) ...[
            if (i > 0)
              Divider(height: 1, thickness: 1, color: scheme.outlineVariant),
            TransactionRow(
              key: ValueKey('dashboard-recent-${transactions[i].id ?? i}'),
              transaction: transactions[i],
            ),
          ],
        ],
      ),
    );
  }
}
