import 'package:cloud_firestore/cloud_firestore.dart';

class NewsModel {
  final String id;
  final Map<String, String> title;
  final Map<String, String> content;
  final String? imageUrl;
  final Timestamp createdAt;

  NewsModel({
    required this.id,
    required this.title,
    required this.content,
    this.imageUrl,
    required this.createdAt,
  });

  factory NewsModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return NewsModel(
      id: snap.id,
      title: Map<String, String>.from(data['title'] ?? {}),
      content: Map<String, String>.from(data['content'] ?? {}),
      imageUrl: data['imageUrl'],
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }

  String getLocalizedTitle(String languageCode) {
    return title[languageCode] ?? title['uz'] ?? 'Nomsiz Sarlavha';
  }

  String getLocalizedContent(String languageCode) {
    return content[languageCode] ?? content['uz'] ?? '';
  }
}