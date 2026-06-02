import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:prolab/features/authentication/data/models/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  UserRepository({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  CollectionReference get _users => _firestore.collection('users');

  Future<void> createUser(UserModel user) async {
    try {
      await _users.doc(user.id).set({
        'email': user.email,
        'photoUrl': user.photoUrl,
        'name': user.name,
        'isProfileComplete': user.isProfileComplete,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<void> completeUserProfile({
    required String userId,
    String? firstName,
    String? lastName,
    String? patronymic,
    String? region,
    String? dateOfBirth,
    String? phoneNumber,
  }) async {
    try {
      final data = <String, dynamic>{
        'isProfileComplete': true,
      };

      if (firstName != null && firstName.isNotEmpty) data['firstName'] = firstName;
      if (lastName != null && lastName.isNotEmpty) data['lastName'] = lastName;
      if (patronymic != null && patronymic.isNotEmpty) data['patronymic'] = patronymic;
      if (region != null && region.isNotEmpty) data['region'] = region;
      if (dateOfBirth != null && dateOfBirth.isNotEmpty) data['dateOfBirth'] = dateOfBirth;
      if (phoneNumber != null && phoneNumber.isNotEmpty) data['phoneNumber'] = phoneNumber;

      String full = "${lastName ?? ''} ${firstName ?? ''}".trim();
      if (full.isNotEmpty) {
        data['fullName'] = full;
      }

      await _users.doc(userId).update(data);
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<String> _uploadProfileImage(String userId, File imageFile) async {
    final ref = _storage.ref('profile_images/$userId');
    final uploadTask = await ref.putFile(imageFile);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> updateProfile({
    required String userId,
    String? fullName,
    File? profileImage,
    String? fcmToken,
  }) async {
    try {
      String? photoUrl;
      if (profileImage != null) {
        photoUrl = await _uploadProfileImage(userId, profileImage);
      }
      final dataToUpdate = <String, dynamic>{};
      if (fullName != null) dataToUpdate['fullName'] = fullName;
      if (photoUrl != null) dataToUpdate['photoUrl'] = photoUrl;
      if (fcmToken != null) dataToUpdate['fcmToken'] = fcmToken;
      if (dataToUpdate.isNotEmpty) {
        await _users.doc(userId).set(dataToUpdate, SetOptions(merge: true));
      }
    } catch (e) {
      throw 'error_generic';
    }
  }

  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _users.doc(userId).get();
      if (doc.exists) {
        return UserModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Stream<UserModel?> getUserStream(String userId) {
    return _users.doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return UserModel.fromSnapshot(doc);
      }
      return null;
    });
  }
}