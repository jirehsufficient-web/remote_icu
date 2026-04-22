import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../screens/login_screen.dart';
import '../screens/onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _emailAlertsEnabled = true;
  bool _smsAlertsEnabled = true;
  bool _criticalAlertsOnly = false;
  UserProfile? _userProfile;
  String _arduinoUrl = 'http://192.168.1.100:80';
  String _apiBaseUrl = 'https://api.remoteicu.local';
  final String _supportEmail = 'support@remoteicu.monitor';
  final String _supportPhone = '+1 800 555 0199';
  final String _appVersion = '1.0.0+1';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    _arduinoUrl = prefs.getString('arduino_server_url') ?? _arduinoUrl;
    _apiBaseUrl = prefs.getString('api_base_url') ?? _apiBaseUrl;

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot doc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();
      if (doc.exists) {
        _userProfile = UserProfile.fromFirestore(doc);
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: const Color(0xFF0D7B98),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Doctor Profile Section
              const Text(
                'Doctor Profile',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D7B98).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFF0D7B98).withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: const Color(0xFF0D7B98),
                      backgroundImage:
                          _userProfile?.profileImageUrl.isNotEmpty == true
                              ? NetworkImage(_userProfile!.profileImageUrl)
                              : null,
                      child:
                          _userProfile?.profileImageUrl.isEmpty == true
                              ? Text(
                                _userProfile?.name
                                        .substring(0, 2)
                                        .toUpperCase() ??
                                    'DR',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                              : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _userProfile?.name ?? 'Doctor',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _userProfile?.specialization ?? 'Specialist',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _userProfile?.department ?? 'Department',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showEditProfileDialog(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D7B98),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: const Text(
                          'Edit Profile',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Professional Information Section
              const Text(
                'Professional Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),

              _buildProfileField(
                'Shift',
                _userProfile?.shift ?? 'Not assigned',
                Icons.access_time,
              ),
              const SizedBox(height: 12),

              _buildProfileField(
                'Department',
                _userProfile?.department ?? 'Not specified',
                Icons.business,
              ),
              const SizedBox(height: 12),

              _buildProfileField(
                'Specialization',
                _userProfile?.specialization ?? 'Not specified',
                Icons.school,
              ),
              const SizedBox(height: 24),

              // Notification Settings Section
              const Text(
                'Notification Preferences',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),

              // Notifications Toggle
              _buildSettingTile(
                'Enable Notifications',
                'Receive in-app alerts',
                _notificationsEnabled,
                (value) => setState(() => _notificationsEnabled = value),
              ),
              const SizedBox(height: 12),

              // Email Alerts Toggle
              _buildSettingTile(
                'Email Alerts',
                'Receive alerts via email',
                _emailAlertsEnabled,
                (value) => setState(() => _emailAlertsEnabled = value),
              ),
              const SizedBox(height: 12),

              // SMS Alerts Toggle
              _buildSettingTile(
                'SMS Alerts',
                'Receive alerts via SMS',
                _smsAlertsEnabled,
                (value) => setState(() => _smsAlertsEnabled = value),
              ),
              const SizedBox(height: 12),

              // Critical Alerts Only Toggle
              _buildSettingTile(
                'Critical Alerts Only',
                'Only critical condition alerts',
                _criticalAlertsOnly,
                (value) => setState(() => _criticalAlertsOnly = value),
              ),
              const SizedBox(height: 24),

              // Contact Information Section
              const Text(
                'Contact Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),

              _buildEditableContactField(
                'Phone Number',
                _userProfile?.phone ?? 'Not provided',
                Icons.phone,
                'phone',
              ),
              const SizedBox(height: 12),

              _buildProfileField(
                'Email Address',
                _userProfile?.email ?? 'Not provided',
                Icons.email,
              ),
              const SizedBox(height: 24),

              // System Settings Section
              const Text(
                'System Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),

              _buildSystemSettingTile(
                'Arduino Server URL',
                _arduinoUrl,
                Icons.storage,
              ),
              const SizedBox(height: 12),

              _buildSystemSettingTile(
                'API Configuration',
                _apiBaseUrl,
                Icons.cloud,
              ),
              const SizedBox(height: 24),

              // Support Section
              const Text(
                'Support',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),

              _buildSupportTile(
                'Help & Support',
                'Get help with app features',
                Icons.help,
              ),
              const SizedBox(height: 12),

              _buildSupportTile(
                'View Onboarding',
                'Review app introduction and features',
                Icons.school,
              ),
              const SizedBox(height: 12),

              _buildSupportTile(
                'About App',
                'App version and information',
                Icons.info,
              ),
              const SizedBox(height: 24),

              // Logout Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder:
                          (context) => AlertDialog(
                            title: const Text('Logout'),
                            content: const Text(
                              'Are you sure you want to logout?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  final navigator = Navigator.of(context);
                                  final messenger = ScaffoldMessenger.of(
                                    context,
                                  );
                                  await FirebaseAuth.instance.signOut();
                                  if (!mounted) return;
                                  navigator.pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                    (route) => false,
                                  );
                                  messenger.showSnackBar(
                                    const SnackBar(
                                      content: Text('Logged out successfully'),
                                      backgroundColor: Color(0xFF2DB879),
                                    ),
                                  );
                                },
                                child: const Text('Logout'),
                              ),
                            ],
                          ),
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFFF6B6B), width: 2),
                    foregroundColor: const Color(0xFFFF6B6B),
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

  Widget _buildSettingTile(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ],
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF0D7B98),
            activeTrackColor: const Color(0xFF0D7B98).withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemSettingTile(String title, String subtitle, IconData icon) {
    return GestureDetector(
      onTap: () => _handleSystemSettingTap(title),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF0D7B98), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: const Color(0xFF0D7B98),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _handleSystemSettingTap(String title) async {
    switch (title) {
      case 'Arduino Server URL':
        await _configureArduinoServer();
        break;
      case 'API Configuration':
        await _configureApiBaseUrl();
        break;
    }
  }

  Future<void> _configureApiBaseUrl() async {
    final TextEditingController urlController = TextEditingController();
    final prefs = await SharedPreferences.getInstance();
    urlController.text = _apiBaseUrl;

    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('API Base URL'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Enter the backend API base URL used by the app.',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(
                    labelText: 'API Base URL',
                    hintText: 'https://api.remoteicu.local',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final url = urlController.text.trim();
                  if (url.isNotEmpty) {
                    await prefs.setString('api_base_url', url);
                    _apiBaseUrl = url;
                    if (mounted) {
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('API base URL updated: $url'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D7B98),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _showSupportDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Help & Support'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'If you need help, contact the support team below.',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.email, color: Color(0xFF0D7B98)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _supportEmail,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.phone, color: Color(0xFF0D7B98)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _supportPhone,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _showAboutDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('About App'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Remote ICU Monitor',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Version: $_appVersion'),
                const SizedBox(height: 8),
                Text('API Endpoint: $_apiBaseUrl'),
                const SizedBox(height: 8),
                const Text(
                  'A secure ICU monitoring application for doctors. Manage patients, trends, and live alerts from a single dashboard.',
                  style: TextStyle(fontSize: 14),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  Future<void> _configureArduinoServer() async {
    final TextEditingController urlController = TextEditingController();
    final prefs = await SharedPreferences.getInstance();
    final currentUrl =
        prefs.getString('arduino_server_url') ?? 'http://192.168.1.100:80';

    urlController.text = currentUrl;

    await showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Arduino Server Configuration'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Enter the IP address and port of your Arduino server.\n\nExample: http://192.168.1.100:80',
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(
                    labelText: 'Server URL',
                    hintText: 'http://192.168.1.100:80',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final url = urlController.text.trim();
                  if (url.isNotEmpty) {
                    await prefs.setString('arduino_server_url', url);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Arduino server URL updated: $url'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D7B98),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  Widget _buildSupportTile(String title, String subtitle, IconData icon) {
    return GestureDetector(
      onTap: () => _handleSupportTileTap(title),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF0D7B98), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: const Color(0xFF0D7B98),
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileField(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0D7B98), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableContactField(
    String label,
    String value,
    IconData icon,
    String fieldKey,
  ) {
    return GestureDetector(
      onTap: () => _showEditFieldDialog(label, value, fieldKey),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF0D7B98), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.edit, color: const Color(0xFF0D7B98), size: 16),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog() {
    if (_userProfile == null) return;

    final nameController = TextEditingController(text: _userProfile!.name);
    final phoneController = TextEditingController(text: _userProfile!.phone);
    final departmentController = TextEditingController(
      text: _userProfile!.department,
    );
    final specializationController = TextEditingController(
      text: _userProfile!.specialization,
    );
    final shiftController = TextEditingController(text: _userProfile!.shift);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Edit Profile'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: departmentController,
                    decoration: const InputDecoration(
                      labelText: 'Department',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: specializationController,
                    decoration: const InputDecoration(
                      labelText: 'Specialization',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: shiftController,
                    decoration: const InputDecoration(
                      labelText: 'Shift',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .update({
                            'name': nameController.text,
                            'phone': phoneController.text,
                            'department': departmentController.text,
                            'specialization': specializationController.text,
                            'shift': shiftController.text,
                            'lastUpdated': Timestamp.now(),
                          });

                      if (mounted) {
                        await _loadUserProfile();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Profile updated successfully'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    }
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error updating profile: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D7B98),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _showEditFieldDialog(
    String label,
    String currentValue,
    String fieldKey,
  ) {
    final controller = TextEditingController(text: currentValue);

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Edit $label'),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
              ),
              keyboardType:
                  fieldKey == 'phone'
                      ? TextInputType.phone
                      : TextInputType.text,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  try {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      await FirebaseFirestore.instance
                          .collection('users')
                          .doc(user.uid)
                          .update({
                            fieldKey: controller.text,
                            'lastUpdated': Timestamp.now(),
                          });

                      if (mounted) {
                        await _loadUserProfile();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('$label updated successfully'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    }
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error updating $label: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D7B98),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _handleSupportTileTap(String title) {
    switch (title) {
      case 'View Onboarding':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const OnboardingScreen(isReviewMode: true),
          ),
        );
        break;
      case 'Help & Support':
        _showSupportDialog();
        break;
      case 'About App':
        _showAboutDialog();
        break;
    }
  }
}
