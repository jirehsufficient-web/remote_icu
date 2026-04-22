import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class AddPatientScreen extends StatefulWidget {
  const AddPatientScreen({super.key});

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService();

  late TextEditingController nameController;
  late TextEditingController bedController;
  late TextEditingController wardController;
  late TextEditingController ageController;
  late TextEditingController diagnosisController;
  late TextEditingController heartRateController;
  late TextEditingController tempController;
  late TextEditingController spO2Controller;
  late TextEditingController bloodPressureController;
  late TextEditingController deviceIdController;

  bool isLoading = false;
  String selectedGender = 'Male';

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    bedController = TextEditingController();
    wardController = TextEditingController(text: 'General');
    ageController = TextEditingController();
    diagnosisController = TextEditingController();
    heartRateController = TextEditingController();
    tempController = TextEditingController(text: '37.0');
    spO2Controller = TextEditingController(text: '95');
    bloodPressureController = TextEditingController(text: '120/80');
    deviceIdController = TextEditingController();
  }

  @override
  void dispose() {
    nameController.dispose();
    bedController.dispose();
    wardController.dispose();
    ageController.dispose();
    diagnosisController.dispose();
    heartRateController.dispose();
    tempController.dispose();
    spO2Controller.dispose();
    bloodPressureController.dispose();
    deviceIdController.dispose();
    super.dispose();
  }

  Future<void> addPatient() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      await _firestoreService
          .addPatient(
            name: nameController.text,
            bedNumber: bedController.text,
            ward: wardController.text,
            age: int.parse(ageController.text),
            gender: selectedGender,
            diagnosis: diagnosisController.text,
            heartRate: int.parse(heartRateController.text),
            temperature: double.parse(tempController.text),
            spO2: int.parse(spO2Controller.text),
            bloodPressure: bloodPressureController.text,
            deviceId:
                deviceIdController.text.isNotEmpty
                    ? deviceIdController.text
                    : null,
          )
          .timeout(const Duration(seconds: 10));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Patient added successfully'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      String errorMessage = 'Failed to add patient';
      if (e.toString().contains('TimeoutException')) {
        errorMessage =
            'Connection timeout. Please check your internet connection and try again.';
      } else {
        errorMessage = 'Error: $e';
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Patient"),
        backgroundColor: const Color(0xFF0D7B98),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildSectionTitle('Patient Information'),
              TextFormField(
                controller: nameController,
                decoration: _buildInputDecoration("Patient Name", Icons.person),
                validator: (v) => v!.isEmpty ? "Enter patient name" : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: bedController,
                      decoration: _buildInputDecoration(
                        "Bed Number",
                        Icons.bed,
                      ),
                      validator: (v) => v!.isEmpty ? "Enter bed number" : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: wardController,
                      decoration: _buildInputDecoration(
                        "Ward",
                        Icons.location_on,
                      ),
                      validator: (v) => v!.isEmpty ? "Enter ward" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: ageController,
                      keyboardType: TextInputType.number,
                      decoration: _buildInputDecoration(
                        "Age",
                        Icons.calendar_today,
                      ),
                      validator:
                          (v) =>
                              v!.isEmpty
                                  ? "Enter age"
                                  : int.tryParse(v) == null
                                  ? "Enter valid age"
                                  : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedGender,
                      decoration: _buildInputDecoration("Gender", Icons.wc),
                      items:
                          ['Male', 'Female', 'Other']
                              .map(
                                (g) =>
                                    DropdownMenuItem(value: g, child: Text(g)),
                              )
                              .toList(),
                      onChanged: (value) {
                        setState(() => selectedGender = value ?? 'Male');
                      },
                      validator: (v) => v == null ? "Select gender" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: diagnosisController,
                decoration: _buildInputDecoration(
                  "Diagnosis",
                  Icons.description,
                ),
                maxLines: 2,
                validator: (v) => v!.isEmpty ? "Enter diagnosis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: deviceIdController,
                decoration: _buildInputDecoration(
                  "Device ID (Optional)",
                  Icons.device_hub,
                ),
                validator: (v) => null, // Optional field
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Vital Signs'),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: heartRateController,
                      keyboardType: TextInputType.number,
                      decoration: _buildInputDecoration(
                        "Heart Rate (bpm)",
                        Icons.favorite,
                      ),
                      validator:
                          (v) =>
                              v!.isEmpty
                                  ? "Enter heart rate"
                                  : int.tryParse(v) == null
                                  ? "Enter valid heart rate"
                                  : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: tempController,
                      keyboardType: TextInputType.number,
                      decoration: _buildInputDecoration(
                        "Temperature (°C)",
                        Icons.thermostat,
                      ),
                      validator:
                          (v) =>
                              v!.isEmpty
                                  ? "Enter temperature"
                                  : double.tryParse(v) == null
                                  ? "Enter valid temperature"
                                  : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: spO2Controller,
                      keyboardType: TextInputType.number,
                      decoration: _buildInputDecoration("SpO₂ (%)", Icons.air),
                      validator:
                          (v) =>
                              v!.isEmpty
                                  ? "Enter SpO2"
                                  : int.tryParse(v) == null
                                  ? "Enter valid SpO2"
                                  : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: bloodPressureController,
                      decoration: _buildInputDecoration(
                        "Blood Pressure",
                        Icons.show_chart,
                      ),
                      validator:
                          (v) => v!.isEmpty ? "Enter blood pressure" : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: addPatient,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D7B98),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Add Patient',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F2937),
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF0D7B98)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF0D7B98), width: 2),
      ),
    );
  }
}
