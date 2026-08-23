class FlushResult {
  final bool success;
  final int drainedItemsCount;
  final List<String> errors;

  const FlushResult({
    required this.success,
    required this.drainedItemsCount,
    this.errors = const [],
  });
}
