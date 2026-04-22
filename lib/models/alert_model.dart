import 'package:cloud_firestore/cloud_firestore.dart';

class Alert {
  final String id;
  final String patientId;
  final String patientName;
  final String bedNumber;
  final String type; // CRITICAL, WARNING, INFO
  final String message;
  final Timestamp timestamp;
  final bool isRead;
  final String severity;

  Alert({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.bedNumber,
    required this.type,
    required this.message,
    required this.timestamp,
    required this.isRead,
    required this.severity,
  });

  factory Alert.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Alert(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      patientName: data['patientName'] ?? 'Unknown',
      bedNumber: data['bedNumber'] ?? 'N/A',
      type: data['type'] ?? 'INFO',
      message: data['message'] ?? '',
      timestamp: data['timestamp'] ?? Timestamp.now(),
      isRead: data['isRead'] ?? false,
      severity: data['severity'] ?? 'medium',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'patientName': patientName,
      'bedNumber': bedNumber,
      'type': type,
      'message': message,
      'timestamp': timestamp,
      'isRead': isRead,
      'severity': severity,
    };
  }
}
