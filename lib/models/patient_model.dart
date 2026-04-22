import 'package:cloud_firestore/cloud_firestore.dart';

class VitalReading {
  final dynamic value;
  final Timestamp timestamp;

  VitalReading({required this.value, required this.timestamp});

  factory VitalReading.fromMap(Map<String, dynamic> map) {
    return VitalReading(
      value: map['value'],
      timestamp: map['timestamp'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {'value': value, 'timestamp': timestamp};
  }
}

class Patient {
  final String id;
  final String name;
  final String bedNumber;
  final String ward;
  final int age;
  final String gender;
  final String diagnosis;
  final int heartRate;
  final double temperature;
  final String status; // STABLE, WARNING, CRITICAL
  final List<VitalReading> heartRateHistory;
  final List<VitalReading> temperatureHistory;
  final Timestamp createdAt;
  final Timestamp lastUpdated;

  Patient({
    required this.id,
    required this.name,
    required this.bedNumber,
    required this.ward,
    required this.age,
    required this.gender,
    required this.diagnosis,
    required this.heartRate,
    required this.temperature,
    required this.status,
    required this.heartRateHistory,
    required this.temperatureHistory,
    required this.createdAt,
    required this.lastUpdated,
  });

  factory Patient.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Patient(
      id: doc.id,
      name: data['name'] ?? 'Unknown',
      bedNumber: data['bedNumber'] ?? 'N/A',
      ward: data['ward'] ?? 'General',
      age: data['age'] ?? 0,
      gender: data['gender'] ?? 'Unknown',
      diagnosis: data['diagnosis'] ?? 'Not specified',
      heartRate: data['heartRate'] ?? 0,
      temperature: (data['temperature'] ?? 37.0).toDouble(),
      status: data['status'] ?? 'STABLE',
      heartRateHistory:
          (data['heartRateHistory'] as List<dynamic>? ?? []).map((item) {
            if (item is Map<String, dynamic>) {
              return VitalReading.fromMap(item);
            } else {
              // Handle legacy data (just values without timestamps)
              return VitalReading(
                value: item as int,
                timestamp: Timestamp.now(),
              );
            }
          }).toList(),
      temperatureHistory:
          (data['temperatureHistory'] as List<dynamic>? ?? []).map((item) {
            if (item is Map<String, dynamic>) {
              return VitalReading.fromMap(item);
            } else {
              // Handle legacy data (just values without timestamps)
              return VitalReading(
                value: (item as num).toDouble(),
                timestamp: Timestamp.now(),
              );
            }
          }).toList(),
      createdAt: data['createdAt'] ?? Timestamp.now(),
      lastUpdated: data['lastUpdated'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'bedNumber': bedNumber,
      'ward': ward,
      'age': age,
      'gender': gender,
      'diagnosis': diagnosis,
      'heartRate': heartRate,
      'temperature': temperature,
      'status': status,
      'heartRateHistory':
          heartRateHistory.map((reading) => reading.toMap()).toList(),
      'temperatureHistory':
          temperatureHistory.map((reading) => reading.toMap()).toList(),
      'createdAt': createdAt,
      'lastUpdated': lastUpdated,
    };
  }
}
