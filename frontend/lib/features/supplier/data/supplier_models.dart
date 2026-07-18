import 'package:flutter/foundation.dart';

@immutable
class SupplierItem {
  const SupplierItem({
    required this.id,
    required this.name,
    required this.mobile,
    required this.phone,
    required this.address,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    required this.updatedBy,
    required this.isActive,
  });

  factory SupplierItem.fromJson(Map<String, dynamic> json) {
    return SupplierItem(
      id: json['id'] as String,
      name: json['name'] as String,
      mobile: json['mobile'] as String,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      createdBy: json['created_by'] as String?,
      updatedBy: json['updated_by'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  final String id;
  final String name;
  final String mobile;
  final String? phone;
  final String? address;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? createdBy;
  final String? updatedBy;
  final bool isActive;
}

@immutable
class SupplierPagination {
  const SupplierPagination({
    required this.total,
    required this.page,
    required this.size,
    required this.totalPages,
    required this.sortBy,
    required this.sortOrder,
    required this.search,
    required this.status,
  });

  factory SupplierPagination.fromJson(Map<String, dynamic> json) {
    return SupplierPagination(
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      size: json['size'] as int? ?? 10,
      totalPages: json['total_pages'] as int? ?? 0,
      sortBy: json['sort_by'] as String? ?? 'name',
      sortOrder: json['sort_order'] as String? ?? 'asc',
      search: json['search'] as String?,
      status: json['status'] as String? ?? 'all',
    );
  }

  final int total;
  final int page;
  final int size;
  final int totalPages;
  final String sortBy;
  final String sortOrder;
  final String? search;
  final String status;
}

@immutable
class SupplierListResult {
  const SupplierListResult({required this.items, required this.pagination});

  factory SupplierListResult.fromJson(Map<String, dynamic> json) {
    return SupplierListResult(
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((item) => SupplierItem.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      pagination: SupplierPagination.fromJson(
        json['pagination'] as Map<String, dynamic>,
      ),
    );
  }

  final List<SupplierItem> items;
  final SupplierPagination pagination;
}

@immutable
class SupplierUpsertRequest {
  const SupplierUpsertRequest({
    required this.name,
    required this.mobile,
    required this.phone,
    required this.address,
    required this.isActive,
  });

  final String name;
  final String mobile;
  final String? phone;
  final String? address;
  final bool isActive;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'mobile': mobile,
      'phone': phone,
      'address': address,
      'is_active': isActive,
    };
  }
}