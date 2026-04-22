import 'package:flutter/material.dart';

class PatientHistoryScreen extends StatefulWidget {
  const PatientHistoryScreen({super.key});

  @override
  State<PatientHistoryScreen> createState() => _PatientHistoryScreenState();
}

class _PatientHistoryScreenState extends State<PatientHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient History'),
        backgroundColor: const Color(0xFF0D7B98),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Bar
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search patient history...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // History Timeline
              const Text(
                'Medical Timeline',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 16),

              // Timeline Item 1
              _buildTimelineItem(
                date: '2024-03-30',
                time: '10:30 AM',
                title: 'Admission',
                description: 'Patient admitted to ICU - Bed 101',
                icon: Icons.login,
                color: const Color(0xFF0D7B98),
              ),

              // Timeline Item 2
              _buildTimelineItem(
                date: '2024-03-30',
                time: '11:00 AM',
                title: 'Initial Assessment',
                description:
                    'Vital signs recorded and initial consultation completed',
                icon: Icons.assignment,
                color: const Color(0xFF2DB879),
              ),

              // Timeline Item 3
              _buildTimelineItem(
                date: '2024-03-30',
                time: '2:15 PM',
                title: 'Lab Tests',
                description: 'Blood work and urinalysis completed',
                icon: Icons.science,
                color: const Color(0xFF0D7B98),
              ),

              // Timeline Item 4
              _buildTimelineItem(
                date: '2024-03-30',
                time: '4:45 PM',
                title: 'Medication Adjustment',
                description: 'Dosage of Lisinopril increased from 5mg to 10mg',
                icon: Icons.medical_services,
                color: const Color(0xFFFFA500),
              ),

              // Timeline Item 5
              _buildTimelineItem(
                date: '2024-03-29',
                time: '9:30 AM',
                title: 'Imaging Study',
                description: 'Chest X-Ray completed - Results normal',
                icon: Icons.image,
                color: const Color(0xFF2DB879),
              ),

              // Timeline Item 6
              _buildTimelineItem(
                date: '2024-03-29',
                time: '3:00 PM',
                title: 'Doctor\'s Round',
                description:
                    'Dr. Smith reviewed patient progress - Stable condition',
                icon: Icons.person,
                color: const Color(0xFF0D7B98),
              ),

              // Timeline Item 7
              _buildTimelineItem(
                date: '2024-03-28',
                time: '1:00 PM',
                title: 'Specialist Consultation',
                description: 'Cardiology consultation regarding hypertension',
                icon: Icons.phone_in_talk,
                color: const Color(0xFF0D7B98),
              ),

              // Timeline Item 8
              _buildTimelineItem(
                date: '2024-03-27',
                time: '6:00 PM',
                title: 'Temperature Alert',
                description:
                    'Temperature spike detected - Antipyretic administered',
                icon: Icons.local_fire_department,
                color: const Color(0xFFFF6B6B),
                isLast: true,
              ),

              const SizedBox(height: 24),

              // Export History Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Patient history exported as PDF'),
                        backgroundColor: Color(0xFF2DB879),
                      ),
                    );
                  },
                  icon: const Icon(Icons.file_download),
                  label: const Text('Export History as PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D7B98),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineItem({
    required String date,
    required String time,
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    bool isLast = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 0),
      child: SizedBox(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline Connector
            Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 60,
                    color: color.withValues(alpha: 0.3),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        Text(
                          time,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF9CA3AF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFFA0A0A0),
                      ),
                    ),
                    if (!isLast) const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
