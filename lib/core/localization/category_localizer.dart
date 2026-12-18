import '../utils/constants.dart';

/// Maps a stored default category (English) to its Arabic display label.
/// Unknown/custom categories are returned unchanged.
String localizeCategory(String storedCategory, String languageCode) {
  if (languageCode != 'ar') return storedCategory;
  final index = AppConstants.defaultCategories.indexOf(storedCategory);
  if (index < 0) return storedCategory;
  return AppConstants.defaultCategoriesAr[index];
}
