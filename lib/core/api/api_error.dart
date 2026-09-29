/// A failed API call. [status] is 0 for network failures. [errors] carries
/// Laravel validation errors (`{field: [messages]}`).
class ApiError implements Exception {
  ApiError(this.status, this.message, [this.body]) : errors = _errorsOf(body);

  final int status;
  final String message;
  final Object? body;
  final Map<String, List<String>>? errors;

  /// First validation message for [field], if any.
  String? fieldError(String field) => errors?[field]?.firstOrNull;

  static Map<String, List<String>>? _errorsOf(Object? body) {
    if (body is Map && body['errors'] is Map) {
      return (body['errors'] as Map).map(
        (k, v) => MapEntry(k.toString(), v is List ? v.map((e) => e.toString()).toList() : [v.toString()]),
      );
    }
    return null;
  }

  @override
  String toString() => message;
}
