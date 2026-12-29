import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/app_localizations.dart';
import '../cubit/add_transaction_cubit.dart';
import '../cubit/add_transaction_state.dart';

/// Pops the form when it can and shows the localized saved confirmation.
class AddTransactionSuccessListener extends StatelessWidget {
  final Widget child;

  const AddTransactionSuccessListener({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddTransactionCubit, AddTransactionState>(
      listenWhen: (previous, current) =>
          current is AddTransactionSuccess &&
          previous is! AddTransactionSuccess,
      listener: (context, state) {
        final loc = AppLocalizations.of(context)!;
        final messenger = ScaffoldMessenger.of(context);
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop(true);
        }
        messenger.showSnackBar(SnackBar(content: Text(loc.transactionSaved)));
      },
      child: child,
    );
  }
}
