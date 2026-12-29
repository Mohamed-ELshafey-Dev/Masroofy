import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/failure_localizer.dart';
import '../../../../l10n/app_localizations.dart';
import '../cubit/transactions_cubit.dart';
import '../cubit/transactions_state.dart';

/// Shows a localized SnackBar for failed delete actions while leaving the
/// current list or filtered-empty view intact.
class TransactionsFailureListener extends StatelessWidget {
  final Widget child;

  const TransactionsFailureListener({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionsCubit, TransactionsState>(
      listenWhen: (previous, current) =>
          (current is TransactionsActionFailed ||
              current is TransactionsFilteredActionFailed) &&
          previous != current,
      listener: (context, state) {
        final failure = switch (state) {
          TransactionsActionFailed(:final failure) => failure,
          TransactionsFilteredActionFailed(:final failure) => failure,
          _ => null,
        };
        if (failure == null) return;
        final loc = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(failure.localized(loc))));
      },
      child: child,
    );
  }
}
