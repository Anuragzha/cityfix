/// Lightweight pure-Dart iterable helpers avoiding transitive package imports.
extension CityFixIterableX<T> on Iterable<T> {
  /// Returns the first element, or `null` if this iterable is empty.
  T? get firstOrNull => isEmpty ? null : first;
}
