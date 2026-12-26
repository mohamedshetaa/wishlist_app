/// The kinds of failure the app can show to the user.
///
/// One value per failure family, so the presentation layer can pick the right
/// Arabic message without knowing anything about `http` or sockets.
enum FailureType { network, timeout, server, badResponse, parse, unknown }

/// A failure that is safe to carry across layer boundaries.
///
/// The data layer converts technical exceptions into a [Failure] so the domain
/// and presentation layers never import `dart:async`, `dart:io` or `http`.
class Failure implements Exception {
  const Failure(this.message, this.type);

  /// Developer facing description. Good for logs, never shown to the user.
  final String message;

  /// Machine readable kind, used by the UI to choose an Arabic message.
  final FailureType type;

  @override
  String toString() => 'Failure(${type.name}): $message';
}
