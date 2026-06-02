import 'package:cloud_firestore/cloud_firestore.dart';

class UniversityModel {
  final String id;
  final Map<String, String> name;
  final Map<String, String> description;
  final Map<String, String> city;
  final String? imageUrl;

  const UniversityModel({
    required this.id,
    required this.name,
    required this.description,
    required this.city,
    this.imageUrl,
  });

  factory UniversityModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return UniversityModel(
      id: snap.id,
      name: Map<String, String>.from(data['name'] ?? {}),
      description: Map<String, String>.from(data['description'] ?? {}),
      city: Map<String, String>.from(data['city'] ?? {}),
      imageUrl: data['imageUrl'],
    );
  }

  String getLocalizedName(String lang) => name[lang] ?? name['uz'] ?? 'Nomsiz';
  String getLocalizedDescription(String lang) => description[lang] ?? description['uz'] ?? '';
  String getLocalizedCity(String lang) => city[lang] ?? city['uz'] ?? '';
}