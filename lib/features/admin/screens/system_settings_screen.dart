import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SystemSettingsScreen extends ConsumerStatefulWidget {
  const SystemSettingsScreen({super.key});

  @override
  ConsumerState<SystemSettingsScreen> createState() =>
      _SystemSettingsScreenState();
}

class _SystemSettingsScreenState extends ConsumerState<SystemSettingsScreen> {
  // Settings state
  bool allowStudentSubmissions = true;
  bool requireApprovalForSubmissions = false;
  bool enableNotifications = true;
  bool enableEmailNotifications = true;
  bool enableAutoAssignment = false;
  bool enableDuplicateDetection = true;

  int maxTicketsPerUser = 5;
  int ticketResolutionTimeHours = 72;
  int escalationTimeHours = 48;

  final List<String> availableCategories = [
    'Academic Issues',
    'Administrative Services',
    'Hostel/Accommodation',
    'Library Services',
    'Transportation',
    'IT Services',
    'Financial Aid',
    'Campus Facilities',
    'Other',
  ];

  final List<String> priorityLevels = ['Low', 'Medium', 'High', 'Critical'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.save), onPressed: _saveSettings),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Submission Settings'),
            _buildSubmissionSettings(),

            const SizedBox(height: 24),
            _buildSectionHeader('Notification Settings'),
            _buildNotificationSettings(),

            const SizedBox(height: 24),
            _buildSectionHeader('Ticket Management'),
            _buildTicketManagementSettings(),

            const SizedBox(height: 24),
            _buildSectionHeader('Category Management'),
            _buildCategoryManagement(),

            const SizedBox(height: 24),
            _buildSectionHeader('System Limits'),
            _buildSystemLimits(),

            const SizedBox(height: 24),
            _buildSectionHeader('Backup & Recovery'),
            _buildBackupSettings(),

            const SizedBox(height: 32),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildSubmissionSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Allow Student Submissions'),
              subtitle: const Text('Students can submit new grievance tickets'),
              value: allowStudentSubmissions,
              onChanged: (value) {
                setState(() {
                  allowStudentSubmissions = value;
                });
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Require Approval for Submissions'),
              subtitle: const Text(
                'All tickets need admin approval before processing',
              ),
              value: requireApprovalForSubmissions,
              onChanged: (value) {
                setState(() {
                  requireApprovalForSubmissions = value;
                });
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Enable Duplicate Detection'),
              subtitle: const Text('Automatically detect similar tickets'),
              value: enableDuplicateDetection,
              onChanged: (value) {
                setState(() {
                  enableDuplicateDetection = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Enable In-App Notifications'),
              subtitle: const Text('Show notifications within the app'),
              value: enableNotifications,
              onChanged: (value) {
                setState(() {
                  enableNotifications = value;
                });
              },
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Enable Email Notifications'),
              subtitle: const Text('Send notifications via email'),
              value: enableEmailNotifications,
              onChanged: (value) {
                setState(() {
                  enableEmailNotifications = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketManagementSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Enable Auto-Assignment'),
              subtitle: const Text('Automatically assign tickets to officers'),
              value: enableAutoAssignment,
              onChanged: (value) {
                setState(() {
                  enableAutoAssignment = value;
                });
              },
            ),
            const Divider(),
            ListTile(
              title: const Text('Ticket Resolution Time'),
              subtitle: Text('$ticketResolutionTimeHours hours'),
              trailing: SizedBox(
                width: 100,
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    suffix: Text('hrs'),
                    border: OutlineInputBorder(),
                  ),
                  controller: TextEditingController(
                    text: ticketResolutionTimeHours.toString(),
                  ),
                  onChanged: (value) {
                    final hours = int.tryParse(value);
                    if (hours != null) {
                      setState(() {
                        ticketResolutionTimeHours = hours;
                      });
                    }
                  },
                ),
              ),
            ),
            const Divider(),
            ListTile(
              title: const Text('Escalation Time'),
              subtitle: Text('$escalationTimeHours hours'),
              trailing: SizedBox(
                width: 100,
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    suffix: Text('hrs'),
                    border: OutlineInputBorder(),
                  ),
                  controller: TextEditingController(
                    text: escalationTimeHours.toString(),
                  ),
                  onChanged: (value) {
                    final hours = int.tryParse(value);
                    if (hours != null) {
                      setState(() {
                        escalationTimeHours = hours;
                      });
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryManagement() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Ticket Categories',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                TextButton.icon(
                  onPressed: _showAddCategoryDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Category'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...availableCategories.map(
              (category) => ListTile(
                title: Text(category),
                trailing: category != 'Other'
                    ? IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _removeCategory(category),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemLimits() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              title: const Text('Max Tickets per User'),
              subtitle: Text('$maxTicketsPerUser active tickets'),
              trailing: SizedBox(
                width: 100,
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                  controller: TextEditingController(
                    text: maxTicketsPerUser.toString(),
                  ),
                  onChanged: (value) {
                    final max = int.tryParse(value);
                    if (max != null) {
                      setState(() {
                        maxTicketsPerUser = max;
                      });
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackupSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              title: const Text('Export Data'),
              subtitle: const Text('Download system data as backup'),
              trailing: ElevatedButton(
                onPressed: _exportData,
                child: const Text('Export'),
              ),
            ),
            const Divider(),
            ListTile(
              title: const Text('Import Data'),
              subtitle: const Text('Restore system data from backup'),
              trailing: ElevatedButton(
                onPressed: _importData,
                child: const Text('Import'),
              ),
            ),
            const Divider(),
            ListTile(
              title: const Text('Reset System'),
              subtitle: const Text('Clear all data and reset to defaults'),
              trailing: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: _showResetDialog,
                child: const Text('Reset'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: _saveSettings,
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Save All Settings'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: OutlinedButton(
            onPressed: _resetToDefaults,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Reset to Defaults'),
          ),
        ),
      ],
    );
  }

  void _saveSettings() {
    // TODO: Implement actual settings save
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _resetToDefaults() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset to Defaults'),
        content: const Text(
          'Are you sure you want to reset all settings to default values?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () {
              setState(() {
                allowStudentSubmissions = true;
                requireApprovalForSubmissions = false;
                enableNotifications = true;
                enableEmailNotifications = true;
                enableAutoAssignment = false;
                enableDuplicateDetection = true;
                maxTicketsPerUser = 5;
                ticketResolutionTimeHours = 72;
                escalationTimeHours = 48;
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Settings reset to defaults'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Category'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Category Name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  availableCategories.insert(
                    availableCategories.length - 1,
                    controller.text,
                  );
                });
                Navigator.of(context).pop();
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _removeCategory(String category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Category'),
        content: Text('Are you sure you want to remove "$category"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              setState(() {
                availableCategories.remove(category);
              });
              Navigator.of(context).pop();
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data export started...'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _importData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please select a backup file to import'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset System'),
        content: const Text(
          'WARNING: This will permanently delete all tickets, users, and settings. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'System reset function is disabled in demo mode',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('RESET SYSTEM'),
          ),
        ],
      ),
    );
  }
}
