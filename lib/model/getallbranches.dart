import 'dart:convert';

GetAllBranches getAllBranchesFromJson(String str) =>
    GetAllBranches.fromJson(json.decode(str));

String getAllBranchesToJson(GetAllBranches data) => json.encode(data.toJson());

class GetAllBranches {
  final int count;
  final List<BranchModel> data;
  final bool success;
  final Pagination? pagination;

  GetAllBranches({
    required this.count,
    required this.data,
    required this.success,
    this.pagination,
  });

  factory GetAllBranches.fromJson(Map<String, dynamic> json) {
    return GetAllBranches(
      count: json['count'] ?? 0,
      success: json['success'] ?? false,
      data: (json['data'] as List? ?? [])
          .map((e) => BranchModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      pagination: json['pagination'] == null
          ? null
          : Pagination.fromJson(Map<String, dynamic>.from(json['pagination'])),
    );
  }

  Map<String, dynamic> toJson() => {
    "count": count,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "success": success,
    "pagination": pagination?.toJson(),
  };
}

class BranchModel {
  final int id;
  final String name;
  final String? location;
  final String? address;

  BranchModel({
    required this.id,
    required this.name,
    this.location,
    this.address,
  });

  factory BranchModel.fromJson(Map<String, dynamic> json) {
    return BranchModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      location: json['location'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "location": location,
    "address": address,
  };
}

class Pagination {
  int currentPage;
  int totalPages;
  int totalItems;
  int itemsPerPage;
  bool hasNextPage;
  bool hasPrevPage;
  dynamic nextPage;
  dynamic prevPage;

  Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.itemsPerPage,
    required this.hasNextPage,
    required this.hasPrevPage,
    required this.nextPage,
    required this.prevPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) => Pagination(
    currentPage: json["currentPage"] ?? 1,
    totalPages: json["totalPages"] ?? 1,
    totalItems: json["totalItems"] ?? 0,
    itemsPerPage: json["itemsPerPage"] ?? 20,
    hasNextPage: json["hasNextPage"] ?? false,
    hasPrevPage: json["hasPrevPage"] ?? false,
    nextPage: json["nextPage"],
    prevPage: json["prevPage"],
  );

  Map<String, dynamic> toJson() => {
    "currentPage": currentPage,
    "totalPages": totalPages,
    "totalItems": totalItems,
    "itemsPerPage": itemsPerPage,
    "hasNextPage": hasNextPage,
    "hasPrevPage": hasPrevPage,
    "nextPage": nextPage,
    "prevPage": prevPage,
  };
}
