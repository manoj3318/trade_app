abstract final class WatchlistNameValidator {
  static const int maxLength = 24;

  /// Returns an error message, or null if [name] is acceptable.
  static String? validate(String name, Iterable<String> existingNames) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Name cannot be empty';
    if (trimmed.length > maxLength) {
      return 'Keep it under $maxLength characters';
    }
    final lower = trimmed.toLowerCase();
    if (existingNames.any((n) => n.trim().toLowerCase() == lower)) {
      return 'A watchlist with this name already exists';
    }
    return null;
  }
}
