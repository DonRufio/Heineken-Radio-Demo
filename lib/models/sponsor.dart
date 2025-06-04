import 'package:flutter/foundation.dart';

class Sponsor {
  final String id;
  final String imageUrl;
  final String title;
  final String description;
  final String? linkUrl;

  Sponsor({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.description,
    this.linkUrl,
  });

  factory Sponsor.fromMap(Map<String, dynamic> map) {
    return Sponsor(
      id: map['id'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      linkUrl: map['linkUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'imageUrl': imageUrl,
      'title': title,
      'description': description,
      'linkUrl': linkUrl,
    };
  }

  @override
  String toString() {
    return 'Sponsor(id: $id, title: $title, imageUrl: $imageUrl)';
  }
}