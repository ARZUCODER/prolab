import 'package:cloud_firestore/cloud_firestore.dart';

class ProfessionModel {
  final String id;
  final Map<String, String> title;
  final Map<String, String> description;
  final String? salaryRange;
  final String? imageUrl;

  const ProfessionModel({
    required this.id,
    required this.title,
    required this.description,
    this.salaryRange,
    this.imageUrl,
  });

  factory ProfessionModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return ProfessionModel(
      id: snap.id,
      title: Map<String, String>.from(data['title'] ?? {}),
      description: Map<String, String>.from(data['description'] ?? {}),
      salaryRange: data['salaryRange'],
      imageUrl: data['imageUrl'],
    );
  }

  String getLocalizedTitle(String lang) => title[lang] ?? title['uz'] ?? 'Nomsiz';
  String getLocalizedDescription(String lang) => description[lang] ?? description['uz'] ?? '';
}