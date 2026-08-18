class Failure {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

  factory Failure.network() {
    return const Failure(
      message: 'Unable to connect right now. Please check your internet connection and try again.',
      code: -1,
    );
  }

  factory Failure.server([String? message, int? code]) {
    return Failure(
      message: message ?? 'An unexpected error occurred on our server. Please try again later.',
      code: code,
    );
  }

  factory Failure.unauthorized([String? message]) {
    return Failure(
      message: message ?? 'Session expired or unauthorized. Please log in again.',
      code: 401,
    );
  }

  @override
  String toString() => message;
}
