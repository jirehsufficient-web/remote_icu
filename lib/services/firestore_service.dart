import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/index.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ===================== PATIENT OPERATIONS =====================
  Future<void> addPatient({
    required String name,
    required String bedNumber,
    required String ward,
    required int age,
    required String gender,
    required String diagnosis,
    required int heartRate,
    required double temperature,
    required int spO2,
    required String bloodPressure,
    String? deviceId,
  }) async {
    await _db.collection('patients').add({
      'name': name,
      'bedNumber': bedNumber,
      'ward': ward,
      'age': age,
      'gender': gender,
      'diagnosis': diagnosis,
      'heartRate': heartRate,
      'temperature': temperature,
      'spO2': spO2,
      'bloodPressure': bloodPressure,
      'deviceId': deviceId ?? '',
      'status': 'STABLE',
      'heartRateHistory': [heartRate],
      'temperatureHistory': [temperature],
      'createdAt': FieldValue.serverTimestamp(),
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getPatients() {
    return _db
        .collection('patients')
        .orderBy('lastUpdated', descending: true)
        .snapshots();
  }

  Stream<DocumentSnapshot> getPatientStream(String patientId) {
    return _db.collection('patients').doc(patientId).snapshots();
  }

  Future<Patient?> getPatient(String patientId) async {
    try {
      DocumentSnapshot doc =
          await _db.collection('patients').doc(patientId).get();
      if (doc.exists) {
        return Patient.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting patient: $e');
      return null;
    }
  }

  Future<void> updatePatient(
    String patientId,
    Map<String, dynamic> data,
  ) async {
    await _db.collection('patients').doc(patientId).update({
      ...data,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePatientVitals({
    required String patientId,
    required int heartRate,
    required double temperature,
    required int spO2,
    required String bloodPressure,
    required String status,
  }) async {
    await _db.collection('patients').doc(patientId).update({
      'heartRate': heartRate,
      'temperature': temperature,
      'spO2': spO2,
      'bloodPressure': bloodPressure,
      'status': status,
      'heartRateHistory': FieldValue.arrayUnion([heartRate]),
      'temperatureHistory': FieldValue.arrayUnion([temperature]),
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deletePatient(String patientId) async {
    await _db.collection('patients').doc(patientId).delete();
  }

  // ===================== ALERT OPERATIONS =====================
  Future<void> createAlert({
    required String patientId,
    required String patientName,
    required String bedNumber,
    required String type,
    required String message,
    required String severity,
  }) async {
    await _db.collection('alerts').add({
      'patientId': patientId,
      'patientName': patientName,
      'bedNumber': bedNumber,
      'type': type,
      'message': message,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
      'severity': severity,
    });
  }

  Stream<QuerySnapshot> getAlerts() {
    return _db
        .collection('alerts')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot> getUnreadAlerts() {
    return _db
        .collection('alerts')
        .where('isRead', isEqualTo: false)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> markAlertAsRead(String alertId) async {
    await _db.collection('alerts').doc(alertId).update({'isRead': true});
  }

  Future<void> deleteAlert(String alertId) async {
    await _db.collection('alerts').doc(alertId).delete();
  }

  // ===================== USER OPERATIONS =====================
  Future<void> createOrUpdateUser({
    required String uid,
    required String email,
    required String name,
    required String specialization,
    required String department,
    required String shift,
  }) async {
    await _db.collection('users').doc(uid).set({
      'email': email,
      'name': name,
      'specialization': specialization,
      'department': department,
      'shift': shift,
      'profileImageUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<DocumentSnapshot> getUserStream(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<UserProfile?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserProfile.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting user: $e');
      return null;
    }
  }

  Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String specialization,
    required String department,
    required String shift,
  }) async {
    await _db.collection('users').doc(uid).update({
      'name': name,
      'specialization': specialization,
      'department': department,
      'shift': shift,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  // ===================== SEARCH OPERATIONS =====================
  Stream<QuerySnapshot> searchPatients(String searchTerm) {
    return _db
        .collection('patients')
        .where('name', isGreaterThanOrEqualTo: searchTerm)
        .where('name', isLessThanOrEqualTo: '$searchTerm\uf8ff')
        .snapshots();
  }

  Stream<QuerySnapshot> getPatientsByWard(String ward) {
    return _db
        .collection('patients')
        .where('ward', isEqualTo: ward)
        .orderBy('lastUpdated', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot> getPatientsByStatus(String status) {
    return _db
        .collection('patients')
        .where('status', isEqualTo: status)
        .orderBy('lastUpdated', descending: true)
        .snapshots();
  }

  // ===================== ALERT STATISTICS =====================
  Future<int> getCriticalPatientCount() async {
    final snapshot =
        await _db
            .collection('patients')
            .where('status', isEqualTo: 'CRITICAL')
            .count()
            .get();
    return snapshot.count ?? 0;
  }

  Future<int> getWarningPatientCount() async {
    final snapshot =
        await _db
            .collection('patients')
            .where('status', isEqualTo: 'WARNING')
            .count()
            .get();
    return snapshot.count ?? 0;
  }

  Future<int> getTotalPatientCount() async {
    final snapshot = await _db.collection('patients').count().get();
    return snapshot.count ?? 0;
  }
}
