import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/transaction_type.dart';
import 'transaction_filter_header.dart';

/// Search/type filter header above the current transactions content.
class TransactionsFilteredBody extends StatelessWidget {
  final TextEditingController searchController;
  final TransactionType? selectedType;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<TransactionType?> onSelectType;
  final Widget child;

  const TransactionsFilteredBody({
    super.key,
    required this.searchController,
    required this.selectedType,
    required this.onQueryChanged,
    required this.onSelectType,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TransactionFilterHeader(
          controller: searchController,
          selectedType: selectedType,
          onQueryChanged: onQueryChanged,
          onSelectType: onSelectType,
        ),
        Expanded(child: child),
      ],
    );
  }
}
