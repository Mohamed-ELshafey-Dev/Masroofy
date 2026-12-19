import '../../l10n/app_localizations.dart';
import '../error/failure.dart';
import '../utils/constants.dart';

/// Maps a domain [Failure] to localized copy; never reads [Failure.message].
extension FailureLocalizer on Failure {
  String localized(AppLocalizations l10n) => switch (this) {
    ValidationFailure(:final code) => switch (code) {
      ValidationCode.amountNotPositive => l10n.validationAmountNotPositive,
      ValidationCode.amountInvalid => l10n.validationAmountInvalid,
      ValidationCode.categoryEmpty => l10n.validationCategoryEmpty,
      ValidationCode.descriptionTooLong => l10n.validationDescriptionTooLong(
        AppConstants.maxDescriptionLength,
      ),
      ValidationCode.invalidId => l10n.validationInvalidId,
    },
    DatabaseFailure() => l10n.errorCouldNotComplete,
    UnexpectedFailure() => l10n.errorOccurred,
  };
}
