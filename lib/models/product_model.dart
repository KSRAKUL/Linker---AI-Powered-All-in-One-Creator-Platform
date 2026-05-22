import 'package:cloud_firestore/cloud_firestore.dart';

/// Digital product model for selling PDFs, templates, etc.
class ProductModel {
  final String productId;
  final String userId;
  final String title;
  final String description;
  final double price;
  final String fileUrl;
  final String previewUrl;
  final int downloadCount;
  final DateTime createdAt;

  const ProductModel({
    required this.productId,
    required this.userId,
    required this.title,
    this.description = '',
    this.price = 0.0,
    this.fileUrl = '',
    this.previewUrl = '',
    this.downloadCount = 0,
    required this.createdAt,
  });

  ProductModel copyWith({
    String? title,
    String? description,
    double? price,
    String? fileUrl,
    String? previewUrl,
    int? downloadCount,
  }) {
    return ProductModel(
      productId: productId,
      userId: userId,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      fileUrl: fileUrl ?? this.fileUrl,
      previewUrl: previewUrl ?? this.previewUrl,
      downloadCount: downloadCount ?? this.downloadCount,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'userId': userId,
      'title': title,
      'description': description,
      'price': price,
      'fileUrl': fileUrl,
      'previewUrl': previewUrl,
      'downloadCount': downloadCount,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      productId: map['productId'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      fileUrl: map['fileUrl'] as String? ?? '',
      previewUrl: map['previewUrl'] as String? ?? '',
      downloadCount: map['downloadCount'] as int? ?? 0,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}
