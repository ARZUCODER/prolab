import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prolab/data/models/news_model.dart';

class NewsRepository {
  final FirebaseFirestore _firestore;

  NewsRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<NewsModel>> getNews() {
    return _firestore
        .collection('news')
        .where('isPublished', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => NewsModel.fromSnapshot(doc)).toList();
    }).handleError((error) {
      if (error.toString().contains('permission-denied') ||
          error.toString().contains('PERMISSION_DENIED')) {
        return <NewsModel>[];
      }
      throw 'error_generic';
    });
  }
}