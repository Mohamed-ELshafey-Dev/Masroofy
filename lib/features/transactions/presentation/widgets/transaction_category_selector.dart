import 'package:material_ui/material_ui.dart';

import '../../../../core/localization/category_localizer.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/widgets/app_choice_chip.dart';

/// Localized category choice chips for the default category list.
class TransactionCategorySelector extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const TransactionCategorySelector({
    super.key,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < AppConstants.defaultCategories.length; i++)
          AppChoiceChip(
            key: ValueKey('add-category-$i'),
            label: localizeCategory(
              AppConstants.defaultCategories[i],
              languageCode,
            ),
            selected: selectedCategory == AppConstants.defaultCategories[i],
            onTap: () => onSelected(AppConstants.defaultCategories[i]),
          ),
      ],
    );
  }
}
