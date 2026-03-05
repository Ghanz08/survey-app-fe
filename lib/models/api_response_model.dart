class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final String? error;

  ApiResponse({required this.success, this.message, this.data, this.error});

  // From JSON
  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonData,
  ) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message']?.toString(),
      data: fromJsonData != null && json['data'] != null
          ? fromJsonData(json['data'])
          : json['data'] as T?,
      error: json['error']?.toString(),
    );
  }

  // Success response
  factory ApiResponse.success({String? message, T? data}) {
    return ApiResponse(success: true, message: message, data: data);
  }

  // Error response
  factory ApiResponse.error(String error) {
    return ApiResponse(success: false, error: error);
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data,
      'error': error,
    };
  }
}

// Paginated Response
class PaginatedResponse<T> {
  final List<T> data;
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int itemsPerPage;

  PaginatedResponse({
    required this.data,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonItem,
  ) {
    final List<dynamic> items = json['data'] ?? json['surveys'] ?? [];

    return PaginatedResponse(
      data: items
          .map((item) => fromJsonItem(item as Map<String, dynamic>))
          .toList(),
      currentPage: json['current_page'] ?? json['page'] ?? 1,
      totalPages: json['total_pages'] ?? json['totalPages'] ?? 1,
      totalItems: json['total_items'] ?? json['total'] ?? items.length,
      itemsPerPage: json['items_per_page'] ?? json['limit'] ?? items.length,
    );
  }

  bool get hasNextPage => currentPage < totalPages;
  bool get hasPreviousPage => currentPage > 1;
}
