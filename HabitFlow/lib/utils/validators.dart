abstract final class Validators {
  static String? title(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Give your habit a name.';
    if (text.length > 80) return 'Use at most 80 characters.';
    return null;
  }
  static String? category(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter a category name.';
    if (text.length > 40) return 'Use at most 40 characters.';
    return null;
  }
  static String? description(String? value) =>
      (value?.length ?? 0) > 1000 ? 'Use at most 1000 characters.' : null;
}
