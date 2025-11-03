class DataError<T> {
  final T message;
  final int? code;

  DataError(
    this.message,
    this.code,
  );

  @override
  String toString() {
    return 'DataError{message: $message, code: $code}';
  }
}
