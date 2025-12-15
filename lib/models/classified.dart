import 'package:cloud_firestore/cloud_firestore.dart';

class Classified {
  final String id;
  final String title;
  final String description;
  final String? category;
  final String? price;
  final String? location;
  final String? contact;
  final String? ownerId;
  final String? ownerEmail;
  final String? ownerType;
  final String status; // draft|published|review|expired
  final bool featured;
  final List<String> images;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? expiresAt;
  final int views;
  final int reports;

  Classified({
    required this.id,
    required this.title,
    required this.description,
    this.category,
    this.price,
    this.location,
    this.contact,
    this.ownerId,
    this.ownerEmail,
    this.ownerType,
    this.status = 'published',
    this.featured = false,
    this.images = const [],
    this.createdAt,
    this.updatedAt,
    this.expiresAt,
    this.views = 0,
    this.reports = 0,
  });

  factory Classified.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return Classified(
      id: doc.id,
      title: (data['title'] ?? '').toString(),
      description: (data['description'] ?? '').toString(),
      category: data['category'] as String?,
      price: data['price'] as String?,
      location: data['location'] as String?,
      contact: data['contact'] as String?,
      ownerId: data['userId'] as String? ?? data['ownerId'] as String?,
      ownerEmail: data['userEmail'] as String? ?? data['ownerEmail'] as String?,
      ownerType: data['ownerType'] as String?,
      status: (data['status'] ?? 'published').toString(),
      featured: data['featured'] == true,
      images: List<String>.from(data['images'] ?? const []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate(),
      views: (data['views'] as num?)?.toInt() ?? 0,
      reports: (data['reports'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'location': location,
      'contact': contact,
      'ownerId': ownerId,
      'ownerEmail': ownerEmail,
      'ownerType': ownerType,
      'status': status,
      'featured': featured,
      'images': images,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'expiresAt': expiresAt,
      'views': views,
      'reports': reports,
    };
  }
}
