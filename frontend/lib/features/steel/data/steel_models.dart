import 'package:flutter/foundation.dart';

@immutable
class SteelItem {
  const SteelItem({
    required this.id,
    required this.code,
    required this.name,
    required this.category,
    required this.unit,
    required this.description,
    required this.legacySrNo,
    this.reorderLevel = 0,
    this.economicOrderQty,
    this.leadTimeDays = 0,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    required this.updatedBy,
    required this.isActive,
  });

  factory SteelItem.fromJson(Map<String, dynamic> json) {
    return SteelItem(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      category: json['category'] as String?,
      unit: json['unit'] as String?,
      description: json['description'] as String?,
      legacySrNo: json['legacy_sr_no'] as int?,
      reorderLevel: double.tryParse('${json['reorder_level'] ?? 0}') ?? 0,
      economicOrderQty: json['economic_order_qty'] == null ? null : double.tryParse('${json['economic_order_qty']}'),
      leadTimeDays: json['lead_time_days'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      createdBy: json['created_by'] as String?,
      updatedBy: json['updated_by'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  final String id;
  final String code;
  final String name;
  final String? category;
  final String? unit;
  final String? description;
  final int? legacySrNo;
  final double reorderLevel;
  final double? economicOrderQty;
  final int leadTimeDays;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? createdBy;
  final String? updatedBy;
  final bool isActive;
}

@immutable
class SteelPagination {
  const SteelPagination({
    required this.total,
    required this.page,
    required this.size,
    required this.totalPages,
    required this.sortBy,
    required this.sortOrder,
    required this.search,
    required this.category,
    required this.status,
  });

  factory SteelPagination.fromJson(Map<String, dynamic> json) {
    return SteelPagination(
      total: json['total'] as int? ?? 0,
      page: json['page'] as int? ?? 1,
      size: json['size'] as int? ?? 10,
      totalPages: json['total_pages'] as int? ?? 0,
      sortBy: json['sort_by'] as String? ?? 'name',
      sortOrder: json['sort_order'] as String? ?? 'asc',
      search: json['search'] as String?,
      category: json['category'] as String?,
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
  final String? category;
  final String status;
}

@immutable
class SteelListResult {
  const SteelListResult({required this.items, required this.pagination});

  factory SteelListResult.fromJson(Map<String, dynamic> json) {
    return SteelListResult(
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((item) => SteelItem.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      pagination: SteelPagination.fromJson(json['pagination'] as Map<String, dynamic>),
    );
  }

  final List<SteelItem> items;
  final SteelPagination pagination;
}

@immutable
class SteelUpsertRequest {
  const SteelUpsertRequest({
    required this.code,
    required this.name,
    required this.category,
    required this.unit,
    required this.description,
    required this.legacySrNo,
    this.reorderLevel = 0,
    this.economicOrderQty,
    this.leadTimeDays = 0,
    required this.isActive,
  });

  final String code;
  final String name;
  final String? category;
  final String? unit;
  final String? description;
  final int? legacySrNo;
  final double reorderLevel;
  final double? economicOrderQty;
  final int leadTimeDays;
  final bool isActive;

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'category': category,
      'unit': unit,
      'description': description,
      'legacy_sr_no': legacySrNo,
      'reorder_level': reorderLevel,
      'economic_order_qty': economicOrderQty,
      'lead_time_days': leadTimeDays,
      'is_active': isActive,
    };
  }
}
