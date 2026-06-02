import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:prolab/data/models/news_model.dart';
import 'package:prolab/features/more/data/models/profession_model.dart';
import 'package:prolab/features/more/data/models/university_model.dart';

class AdminContentRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  AdminContentRepository({FirebaseFirestore? firestore, FirebaseStorage? storage})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  // --- NEWS ---
  Stream<List<NewsModel>> getNews() {
    return _firestore.collection('news').orderBy('createdAt', descending: true).snapshots().map((snap) => snap.docs.map((d) => NewsModel.fromSnapshot(d)).toList());
  }

  Future<void> saveNews(NewsModel news, Uint8List? imageBytes) async {
    try {
      String? imageUrl = news.imageUrl;
      if (imageBytes != null) {
        final ref = _storage.ref().child('news/${DateTime.now().millisecondsSinceEpoch}.jpg');
        final metadata = SettableMetadata(contentType: 'image/jpeg');
        await ref.putData(imageBytes, metadata);
        imageUrl = await ref.getDownloadURL();
      }

      final docRef = news.id.isEmpty ? _firestore.collection('news').doc() : _firestore.collection('news').doc(news.id);
      await docRef.set({
        'title': news.title,
        'content': news.content,
        'imageUrl': imageUrl,
        'isPublished': true,
        'createdAt': news.createdAt,
      }, SetOptions(merge: true));
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> bulkCreateNews(List<dynamic> jsonList) async {
    try {
      final batch = _firestore.batch();
      for (var item in jsonList) {
        final docRef = _firestore.collection('news').doc();
        batch.set(docRef, {
          'title': item['title'] ?? {'uz': 'Nomsiz Sarlavha'},
          'content': item['content'] ?? {'uz': ''},
          'imageUrl': item['imageUrl'],
          'isPublished': item['isPublished'] ?? true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> deleteNews(String id) async {
    try {
      await _firestore.collection('news').doc(id).delete();
    } catch (e) {
      throw 'error_generic';
    }
  }

  // --- PROFESSIONS ---
  Stream<List<ProfessionModel>> getProfessions() {
    return _firestore.collection('professions').orderBy('createdAt', descending: true).snapshots().map((snap) => snap.docs.map((d) => ProfessionModel.fromSnapshot(d)).toList());
  }

  Future<void> saveProfession(ProfessionModel prof, Uint8List? imageBytes) async {
    try {
      String? imageUrl = prof.imageUrl;
      if (imageBytes != null) {
        final ref = _storage.ref().child('professions/${DateTime.now().millisecondsSinceEpoch}.jpg');
        final metadata = SettableMetadata(contentType: 'image/jpeg');
        await ref.putData(imageBytes, metadata);
        imageUrl = await ref.getDownloadURL();
      }

      final docRef = prof.id.isEmpty ? _firestore.collection('professions').doc() : _firestore.collection('professions').doc(prof.id);
      await docRef.set({
        'title': prof.title,
        'description': prof.description,
        'salaryRange': prof.salaryRange,
        'imageUrl': imageUrl,
        'isPublished': true,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> bulkCreateProfessions(List<dynamic> jsonList) async {
    try {
      final batch = _firestore.batch();
      for (var item in jsonList) {
        final docRef = _firestore.collection('professions').doc();
        batch.set(docRef, {
          'title': item['title'] ?? {'uz': 'Nomsiz'},
          'description': item['description'] ?? {'uz': ''},
          'salaryRange': item['salaryRange'],
          'imageUrl': item['imageUrl'],
          'isPublished': item['isPublished'] ?? true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> deleteProfession(String id) async {
    try {
      await _firestore.collection('professions').doc(id).delete();
    } catch (e) {
      throw 'error_generic';
    }
  }

  // --- UNIVERSITIES ---
  Stream<List<UniversityModel>> getUniversities() {
    return _firestore.collection('universities').orderBy('createdAt', descending: true).snapshots().map((snap) => snap.docs.map((d) => UniversityModel.fromSnapshot(d)).toList());
  }

  Future<void> saveUniversity(UniversityModel uni, Uint8List? imageBytes) async {
    try {
      String? imageUrl = uni.imageUrl;
      if (imageBytes != null) {
        final ref = _storage.ref().child('universities/${DateTime.now().millisecondsSinceEpoch}.jpg');
        final metadata = SettableMetadata(contentType: 'image/jpeg');
        await ref.putData(imageBytes, metadata);
        imageUrl = await ref.getDownloadURL();
      }

      final docRef = uni.id.isEmpty ? _firestore.collection('universities').doc() : _firestore.collection('universities').doc(uni.id);
      await docRef.set({
        'name': uni.name,
        'description': uni.description,
        'city': uni.city,
        'imageUrl': imageUrl,
        'isPublished': true,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> bulkCreateUniversities(List<dynamic> jsonList) async {
    try {
      final batch = _firestore.batch();
      for (var item in jsonList) {
        final docRef = _firestore.collection('universities').doc();
        batch.set(docRef, {
          'name': item['name'] ?? {'uz': 'Nomsiz'},
          'description': item['description'] ?? {'uz': ''},
          'city': item['city'] ?? {'uz': ''},
          'imageUrl': item['imageUrl'],
          'isPublished': item['isPublished'] ?? true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> deleteUniversity(String id) async {
    try {
      await _firestore.collection('universities').doc(id).delete();
    } catch (e) {
      throw 'error_generic';
    }
  }
}