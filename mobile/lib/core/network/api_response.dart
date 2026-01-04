/// Generic API response wrapper.
/// Wraps all API responses with status, message, and typed data.
library;

class ApiResponse<T> {
  final String status;
  final String message;
  final T? data;

  const ApiResponse({
    required this.status,
    required this.message,
    this.data,
  });

  bool get isSuccess => status == 'success';
  bool get isError => status == 'error';
}

