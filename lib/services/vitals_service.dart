import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class VitalsService {
  Timer? _timer;
  StreamSubscription? _vitalsSubscription;

  void startRealTimeMonitoring() {
    // Listen to real-time vitals from Arduino via Firebase
    _vitalsSubscription = FirebaseFirestore.instance
        .collection('vitals_realtime')
        .snapshots()
        .listen((snapshot) {
          for (var doc in snapshot.docs) {
            _processArduinoVitals(doc.data(), doc.id);
          }
        });
  }

  void _processArduinoVitals(Map<String, dynamic> data, String deviceId) async {
    // Extract sensor data from Arduino
    int heartRate = data['heartRate'] ?? 70;
    double temperature = data['temperature'] ?? 37.0;
    int spO2 = data['spO2'] ?? 98;
    int bloodPressureSys = data['bloodPressureSys'] ?? 120;
    int bloodPressureDia = data['bloodPressureDia'] ?? 80;

    // Find patient by device ID
    final patientQuery =
        await FirebaseFirestore.instance
            .collection('patients')
            .where('deviceId', isEqualTo: deviceId)
            .get();

    if (patientQuery.docs.isEmpty) return;

    final patientDoc = patientQuery.docs.first;

    // Update patient vitals
    await FirebaseFirestore.instance
        .collection('patients')
        .doc(patientDoc.id)
        .update({
          'heartRate': heartRate,
          'temperature': temperature,
          'spO2': spO2,
          'bloodPressure': '$bloodPressureSys/$bloodPressureDia',
          'lastUpdated': Timestamp.now(),
          'heartRateHistory': FieldValue.arrayUnion([
            {'value': heartRate, 'timestamp': Timestamp.now()},
          ]),
          'temperatureHistory': FieldValue.arrayUnion([
            {'value': temperature, 'timestamp': Timestamp.now()},
          ]),
        });

    // 🚨 ALERT LOGIC
    if (heartRate < 50 || heartRate > 120 || temperature > 38.5 || spO2 < 95) {
      await FirebaseFirestore.instance.collection('alerts').add({
        'patientId': patientDoc.id,
        'patientName': patientDoc['name'],
        'message': 'Critical condition detected',
        'type': 'CRITICAL',
        'time': Timestamp.now(),
        'deviceId': deviceId,
      });
    } else if (heartRate > 100 || temperature > 37.5 || spO2 < 97) {
      await FirebaseFirestore.instance.collection('alerts').add({
        'patientId': patientDoc.id,
        'patientName': patientDoc['name'],
        'message': 'Warning: vitals abnormal',
        'type': 'WARNING',
        'time': Timestamp.now(),
        'deviceId': deviceId,
      });
    }
  }

  void stopMonitoring() {
    _vitalsSubscription?.cancel();
    _timer?.cancel();
  }

  void stopSimulation() {
    _timer?.cancel();
  }
}
