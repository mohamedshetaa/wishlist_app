import 'failures.dart';

/// Base class for every technical error raised by the data layer.
///
/// Each subclass fixes its own [FailureType], so the repository can map any
/// [AppException] to a [Failure] with a single line.
abstract class AppException implements Exception {
  const AppException(this.message, this.type);

  final String message;
  final FailureType type;

  @override
  String toString() => 'AppException(${type.name}): $message';
}

/// No connection, DNS failure, or the connection was closed by the peer.
class NetworkException extends AppException {
  const NetworkException([String message = 'No internet connection'])
      : super(message, FailureType.network);
}

/// The request took longer than the allowed time.
class RequestTimeoutException extends AppException {
  const RequestTimeoutException([String message = 'The request timed out'])
      : super(message, FailureType.timeout);
}

/// The server answered with a status code other than 200.
class ServerException extends AppException {
  ServerException(this.statusCode)
      : super('Server responded with status $statusCode', FailureType.server);

  final int statusCode;
}

/// The response arrived but its shape is not what the app expects.
class BadResponseException extends AppException {
  const BadResponseException([String message = 'Unexpected response body'])
      : super(message, FailureType.badResponse);
}

/// The response body could not be decoded or converted to a model.
class ParseException extends AppException {
  const ParseException([String message = 'Could not parse the response'])
      : super(message, FailureType.parse);
}
