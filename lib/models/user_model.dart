import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String email;
  final String name;
  final String phone;
  final String specialization;
  final String department;
  final String shift;
  final String profileImageUrl;
  final Timestamp createdAt;
  final Timestamp lastUpdated;

  UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
    required this.specialization,
    required this.department,
    required this.shift,
    required this.profileImageUrl,
    required this.createdAt,
    required this.lastUpdated,
  });

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      email: data['email'] ?? '',
      name: data['name'] ?? 'Unknown',
      phone: data['phone'] ?? '',
      specialization: data['specialization'] ?? 'Doctor',
      department: data['department'] ?? 'ICU',
      shift: data['shift'] ?? '08:00 AM - 04:00 PM',
      profileImageUrl: data['profileImageUrl'] ?? '',
      createdAt: data['createdAt'] ?? Timestamp.now(),
      lastUpdated: data['lastUpdated'] ?? Timestamp.now(),
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json, String uid) {
    return UserProfile(
      uid: uid,
      email: json['email'] ?? '',
      name: json['name'] ?? 'Unknown',
      phone: json['phone'] ?? '',
      specialization: json['specialization'] ?? 'Doctor',
      department: json['department'] ?? 'ICU',
      shift: json['shift'] ?? '08:00 AM - 04:00 PM',
      profileImageUrl: json['profileImageUrl'] ?? '',
      createdAt: json['createdAt'] ?? Timestamp.now(),
      lastUpdated: json['lastUpdated'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'specialization': specialization,
      'department': department,
      'shift': shift,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt,
      'lastUpdated': lastUpdated,
    };
  }
}
