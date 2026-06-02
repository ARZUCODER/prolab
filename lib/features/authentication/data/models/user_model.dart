import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:intl/intl.dart';

class UserModel extends Equatable {
  final String id;
  final String? email;
  final String? name;
  final String? photoUrl;

  final String? firstName;
  final String? lastName;
  final String? patronymic;
  final String? region;
  final String? phoneNumber;
  final String? dateOfBirth;
  final bool isProfileComplete;

  final String? fullName;
  final Timestamp? createdAt;

  const UserModel({
    required this.id,
    this.email,
    this.name,
    this.photoUrl,
    this.firstName,
    this.lastName,
    this.patronymic,
    this.region,
    this.phoneNumber,
    this.dateOfBirth,
    this.isProfileComplete = false,
    this.fullName,
    this.createdAt,
  });

  static const empty = UserModel(id: '');

  bool get isEmpty => this == UserModel.empty;
  bool get isNotEmpty => this != UserModel.empty;

  factory UserModel.fromFirebaseAuthUser(firebase_auth.User user) {
    return UserModel(
      id: user.uid,
      email: user.email,
      name: user.displayName,
      photoUrl: user.photoURL,
      isProfileComplete: false,
      createdAt: user.metadata.creationTime != null
          ? Timestamp.fromDate(user.metadata.creationTime!)
          : null,
    );
  }

  factory UserModel.fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>? ?? {};

    String? safeString(dynamic value) {
      if (value == null) return null;
      if (value is String) return value;
      if (value is Timestamp) {
        return DateFormat('dd.MM.yyyy').format(value.toDate());
      }
      return value.toString();
    }

    return UserModel(
      id: snap.id,
      email: safeString(data['email']),
      name: safeString(data['name']),
      photoUrl: safeString(data['photoUrl']),
      firstName: safeString(data['firstName']),
      lastName: safeString(data['lastName']),
      patronymic: safeString(data['patronymic']),
      region: safeString(data['region']),
      phoneNumber: safeString(data['phoneNumber']),
      dateOfBirth: safeString(data['dateOfBirth']),
      isProfileComplete: data['isProfileComplete'] ?? false,
      fullName: safeString(data['fullName']),
      createdAt: data['createdAt'] is Timestamp ? data['createdAt'] : null,
    );
  }

  UserModel mergeWith(UserModel? other) {
    if (other == null) return this;
    return copyWith(
      email: email ?? other.email,
      name: name ?? other.name,
      photoUrl: photoUrl ?? other.photoUrl,
      createdAt: createdAt ?? other.createdAt,
      firstName: firstName ?? other.firstName,
      lastName: lastName ?? other.lastName,
      patronymic: patronymic ?? other.patronymic,
      region: region ?? other.region,
      phoneNumber: phoneNumber ?? other.phoneNumber,
      dateOfBirth: dateOfBirth ?? other.dateOfBirth,
      isProfileComplete: isProfileComplete,
      fullName: fullName ?? other.fullName,
    );
  }

  UserModel copyWith({
    String? email,
    String? name,
    String? photoUrl,
    String? firstName,
    String? lastName,
    String? patronymic,
    String? region,
    String? phoneNumber,
    String? dateOfBirth,
    bool? isProfileComplete,
    String? fullName,
    Timestamp? createdAt,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      patronymic: patronymic ?? this.patronymic,
      region: region ?? this.region,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      fullName: fullName ?? this.fullName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get displayName {
    if (fullName != null && fullName!.isNotEmpty) return fullName!;
    if (firstName != null && firstName!.isNotEmpty) {
      return "${lastName ?? ''} ${firstName ?? ''}".trim();
    }
    return name ?? "Foydalanuvchi";
  }

  @override
  List<Object?> get props => [
    id, email, name, photoUrl, firstName, lastName,
    patronymic, region, phoneNumber, isProfileComplete,
    fullName, createdAt
  ];
}