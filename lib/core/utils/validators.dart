/// Centralized input validators for trading and watchlist operations.
abstract final class Validators {
  /// Validates a share quantity string.
  /// Rejects empty, zero, negative, and fractional values.
  static String? validateQuantity(String? input) {
    if (input == null || input.trim().isEmpty) {
      return 'Enter quantity';
    }
    final trimmed = input.trim();
    if (trimmed.contains('.')) {
      return 'Fractional shares are not allowed';
    }
    final parsed = int.tryParse(trimmed);
    if (parsed == null) {
      return 'Enter a valid whole number';
    }
    if (parsed <= 0) {
      return 'Quantity must be at least 1';
    }
    if (parsed > 1000000) {
      return 'Maximum 10,00,000 shares per order';
    }
    return null;
  }

  /// Validates a watchlist name.
  static String? validateWatchlistName(
    String? input, {
    Iterable<String> existingNames = const [],
    String? currentName,
  }) {
    if (input == null || input.trim().isEmpty) {
      return 'Watchlist name is required';
    }
    final trimmed = input.trim();
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters';
    }
    if (trimmed.length > 24) {
      return 'Name must be 24 characters or fewer';
    }
    final normalized = trimmed.toLowerCase();
    final currentNormalized = currentName?.trim().toLowerCase();
    for (final existing in existingNames) {
      final existingNormalized = existing.trim().toLowerCase();
      if (existingNormalized == normalized &&
          existingNormalized != currentNormalized) {
        return 'A watchlist with this name already exists';
      }
    }
    return null;
  }
}
