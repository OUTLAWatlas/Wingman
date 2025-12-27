/// Base type for Wingman domain failures.
sealed class WingmanException implements Exception {
  const WingmanException(this.message);
  final String message;

  @override
  String toString() => message;
}

class NetworkException extends WingmanException {
  const NetworkException() : super('No internet connection. Check your signal.');
}

class TimeoutException extends WingmanException {
  const TimeoutException() : super('Wingman brain freeze. Try again.');
}

class SafetyException extends WingmanException {
  const SafetyException() : super("I can't reply to that content.");
}

class InputTooShortException extends WingmanException {
  const InputTooShortException() : super('Text is too short to generate a reply.');
}

class UnexpectedException extends WingmanException {
  const UnexpectedException() : super('Unexpected error occurred.');
}

class ServerException extends WingmanException {
  const ServerException([super.message = 'Server error. Try again.']);
}
