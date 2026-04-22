import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

class HardwareService {
  final String arduinoBaseUrl;
  final http.Client _client;

  HardwareService({required this.arduinoBaseUrl, http.Client? client})
    : _client = client ?? http.Client();

  // 🔍 Check Arduino connection
  Future<bool> checkConnection() async {
    try {
      final response = await _client
          .get(Uri.parse('$arduinoBaseUrl/health'))
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('Arduino connection failed: $e');
      return false;
    }
  }

  // 🛏️ Get available bed numbers from Arduino
  Future<List<String>> getAvailableBeds() async {
    try {
      final response = await _client
          .get(Uri.parse('$arduinoBaseUrl/beds'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<String>.from(data['beds'] ?? []);
      }
      return [];
    } catch (e) {
      print('Failed to get beds: $e');
      return [];
    }
  }

  // 📊 Get real-time vitals from Arduino for specific bed
  Future<Map<String, dynamic>?> getVitalsForBed(String bedNumber) async {
    try {
      final response = await _client
          .get(Uri.parse('$arduinoBaseUrl/vitals/$bedNumber'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      return null;
    } catch (e) {
      print('Failed to get vitals for bed $bedNumber: $e');
      return null;
    }
  }

  // 🚨 Trigger alarm on Arduino hardware
  Future<bool> triggerAlarm(String bedNumber, String message) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$arduinoBaseUrl/alarm'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'bedNumber': bedNumber,
              'message': message,
              'timestamp': DateTime.now().toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('Failed to trigger alarm: $e');
      return false;
    }
  }

  // ✅ Clear alarm on Arduino hardware
  Future<bool> clearAlarm(String bedNumber) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$arduinoBaseUrl/alarm/clear'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'bedNumber': bedNumber,
              'timestamp': DateTime.now().toIso8601String(),
            }),
          )
          .timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('Failed to clear alarm: $e');
      return false;
    }
  }

  // 🔄 Sync Arduino vitals to Firebase (called periodically)
  Future<void> syncVitalsToFirebase() async {
    try {
      final beds = await getAvailableBeds();

      for (final bed in beds) {
        final vitals = await getVitalsForBed(bed);
        if (vitals != null) {
          await _saveVitalsToFirebase(bed, vitals);
        }
      }
    } catch (e) {
      print('Failed to sync vitals: $e');
    }
  }

  // 💾 Save Arduino vitals to Firebase
  Future<void> _saveVitalsToFirebase(
    String bedNumber,
    Map<String, dynamic> vitals,
  ) async {
    try {
      // Find patient by bed number
      final patientQuery =
          await FirebaseFirestore.instance
              .collection('patients')
              .where('bedNumber', isEqualTo: bedNumber)
              .get();

      if (patientQuery.docs.isEmpty) {
        print('No patient found for bed $bedNumber');
        return;
      }

      final patientDoc = patientQuery.docs.first;
      final patientId = patientDoc.id;

      // Update patient vitals in Firebase
      await FirebaseFirestore.instance
          .collection('patients')
          .doc(patientId)
          .update({
            'heartRate': vitals['heartRate'] ?? 70,
            'temperature': vitals['temperature'] ?? 37.0,
            'spO2': vitals['spO2'] ?? 98,
            'bloodPressure':
                '${vitals['systolic'] ?? 120}/${vitals['diastolic'] ?? 80}',
            'respiratoryRate': vitals['respiratoryRate'] ?? 16,
            'bloodGlucose': vitals['bloodGlucose'] ?? 100,
            'lastUpdated': FieldValue.serverTimestamp(),
            'heartRateHistory': FieldValue.arrayUnion([
              vitals['heartRate'] ?? 70,
            ]),
            'temperatureHistory': FieldValue.arrayUnion([
              vitals['temperature'] ?? 37.0,
            ]),
          });

      // Check for critical conditions and create alerts
      await _checkAndCreateAlerts(patientDoc, vitals);
    } catch (e) {
      print('Failed to save vitals to Firebase: $e');
    }
  }

  // 🚨 Check vitals and create alerts if needed
  Future<void> _checkAndCreateAlerts(
    DocumentSnapshot patientDoc,
    Map<String, dynamic> vitals,
  ) async {
    final heartRate = vitals['heartRate'] ?? 70;
    final temperature = vitals['temperature'] ?? 37.0;
    final spO2 = vitals['spO2'] ?? 98;
    final systolic = vitals['systolic'] ?? 120;

    String? alertType;
    String? alertMessage;

    // Critical conditions
    if (heartRate < 50 ||
        heartRate > 150 ||
        temperature > 39.0 ||
        spO2 < 90 ||
        systolic > 180) {
      alertType = 'CRITICAL';
      alertMessage = '🚨 CRITICAL: Emergency intervention required!';
    }
    // Warning conditions
    else if (heartRate < 60 ||
        heartRate > 120 ||
        temperature > 38.0 ||
        spO2 < 95 ||
        systolic > 160) {
      alertType = 'WARNING';
      alertMessage = '⚠️ WARNING: Patient needs attention';
    }

    if (alertType != null) {
      await FirebaseFirestore.instance.collection('alerts').add({
        'patientId': patientDoc.id,
        'patientName': patientDoc['name'],
        'bedNumber': patientDoc['bedNumber'],
        'message': alertMessage,
        'type': alertType,
        'vitals': vitals,
        'time': FieldValue.serverTimestamp(),
        'acknowledged': false,
      });

      // Trigger hardware alarm
      await triggerAlarm(patientDoc['bedNumber'], alertMessage!);
    }
  }

  void dispose() {
    _client.close();
  }
}
