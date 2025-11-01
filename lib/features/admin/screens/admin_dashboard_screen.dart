import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/ticket.dart';
import '../../../core/utils/app_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../../tickets/providers/ticket_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final ticketStats = ref.watch(ticketStatisticsProvider);
    final recentTickets = ref.watch(ticketProvider).tickets.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              AppRouter.pushAndRemoveUntil(context, '/login');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          AppRouter.pushNamed(context, '/tickets/create');
        },
        icon: const Icon(Icons.add),
        label: const Text('Create Test Ticket'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        user?.name.substring(0, 1) ?? 'A',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, ${user?.name ?? 'Admin'}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Administrator Dashboard',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            '${user?.department ?? 'Administration'}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.admin_panel_settings,
                      size: 32,
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Statistics Overview
            const Text(
              'System Overview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Statistics Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _buildStatCard(
                  context,
                  'Total Tickets',
                  '${ticketStats['total'] ?? 0}',
                  Icons.confirmation_number,
                  Colors.blue,
                ),
                _buildStatCard(
                  context,
                  'Open Tickets',
                  '${ticketStats['open'] ?? 0}',
                  Icons.pending_actions,
                  Colors.orange,
                ),
                _buildStatCard(
                  context,
                  'Resolved Today',
                  '${ticketStats['resolvedToday'] ?? 0}',
                  Icons.check_circle,
                  Colors.green,
                ),
                _buildStatCard(
                  context,
                  'High Priority',
                  '${ticketStats['high'] ?? 0}',
                  Icons.priority_high,
                  Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // System Overview Section
            const Text(
              'System Overview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // System Status Cards
            Row(
              children: [
                Expanded(
                  child: _buildSystemStatusCard(
                    context,
                    'Active Users',
                    '45',
                    Icons.people_alt,
                    Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSystemStatusCard(
                    context,
                    'System Health',
                    'Good',
                    Icons.health_and_safety,
                    Colors.blue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Management Actions Section
            const Text(
              'Administrative Controls',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Admin Control Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.8,
              children: [
                _buildAdminActionCard(
                  context,
                  'User Management',
                  Icons.admin_panel_settings,
                  Colors.purple,
                  () => AppRouter.pushNamed(context, '/admin/users'),
                ),
                _buildAdminActionCard(
                  context,
                  'Ticket Management',
                  Icons.assignment,
                  Colors.orange,
                  () => AppRouter.pushNamed(context, '/admin/tickets'),
                ),
                _buildAdminActionCard(
                  context,
                  'System Settings',
                  Icons.settings,
                  Colors.indigo,
                  () => AppRouter.pushNamed(context, '/admin/settings'),
                ),
                _buildAdminActionCard(
                  context,
                  'Reports & Analytics',
                  Icons.analytics,
                  Colors.teal,
                  () => AppRouter.pushNamed(context, '/admin/reports'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Recent Tickets Section
            const Text(
              'Recent Tickets',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Recent Tickets List
            if (recentTickets.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(Icons.inbox, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text(
                        'No tickets found',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      Text(
                        'Create some test tickets to see them here',
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              ...recentTickets.map(
                (ticket) => _buildAdminTicketCard(context, ticket, ref),
              ),

            const SizedBox(height: 24),

            // Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Action Buttons
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2,
              children: [
                _buildActionCard(
                  context,
                  'View All Tickets',
                  Icons.list_alt,
                  Colors.blue,
                  () => AppRouter.pushNamed(context, '/admin/tickets'),
                ),
                _buildActionCard(
                  context,
                  'User Management',
                  Icons.people,
                  Colors.purple,
                  () => AppRouter.pushNamed(context, '/admin/users'),
                ),
                _buildActionCard(
                  context,
                  'Reports & Analytics',
                  Icons.analytics,
                  Colors.teal,
                  () => AppRouter.pushNamed(context, '/admin/reports'),
                ),
                _buildActionCard(
                  context,
                  'System Settings',
                  Icons.settings,
                  Colors.grey,
                  () => AppRouter.pushNamed(context, '/admin/settings'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // System Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'System Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStatusItem('Server Status', 'Online', Colors.green),
                    _buildStatusItem('Database', 'Connected', Colors.green),
                    _buildStatusItem('Email Service', 'Active', Colors.green),
                    _buildStatusItem('File Storage', 'Available', Colors.green),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminTicketCard(
    BuildContext context,
    Ticket ticket,
    WidgetRef ref,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: _getPriorityColor(ticket.priority),
            shape: BoxShape.circle,
          ),
        ),
        title: Text(
          ticket.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          'ID: ${ticket.id} • ${_getCategoryDisplayName(ticket.category)}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(ticket.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _getStatusColor(ticket.status)),
              ),
              child: Text(
                _getStatusDisplayName(ticket.status),
                style: TextStyle(
                  fontSize: 10,
                  color: _getStatusColor(ticket.status),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) =>
                  _handleTicketAction(context, ticket, value, ref),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'view',
                  child: Row(
                    children: [
                      Icon(Icons.visibility, size: 16),
                      SizedBox(width: 8),
                      Text('View Details'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'assign',
                  child: Row(
                    children: [
                      Icon(Icons.person_add, size: 16),
                      SizedBox(width: 8),
                      Text('Assign'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'resolve',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, size: 16),
                      SizedBox(width: 8),
                      Text('Mark Resolved'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: () {
          AppRouter.pushNamed(context, '/tickets/detail', arguments: ticket.id);
        },
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusItem(String label, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                status,
                style: TextStyle(color: color, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return Colors.green;
      case TicketPriority.medium:
        return Colors.orange;
      case TicketPriority.high:
        return Colors.red;
      case TicketPriority.urgent:
        return Colors.red.shade800;
    }
  }

  Color _getStatusColor(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return Colors.blue;
      case TicketStatus.inProgress:
        return Colors.orange;
      case TicketStatus.resolved:
        return Colors.green;
      case TicketStatus.closed:
        return Colors.grey;
      case TicketStatus.escalated:
        return Colors.red;
    }
  }

  String _getStatusDisplayName(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return 'Open';
      case TicketStatus.inProgress:
        return 'In Progress';
      case TicketStatus.resolved:
        return 'Resolved';
      case TicketStatus.closed:
        return 'Closed';
      case TicketStatus.escalated:
        return 'Escalated';
    }
  }

  String _getCategoryDisplayName(TicketCategory category) {
    switch (category) {
      case TicketCategory.academic:
        return 'Academic Issues';
      case TicketCategory.hostel:
        return 'Hostel & Accommodation';
      case TicketCategory.library:
        return 'Library Services';
      case TicketCategory.transport:
        return 'Transportation';
      case TicketCategory.cafeteria:
        return 'Cafeteria & Food Services';
      case TicketCategory.infrastructure:
        return 'Infrastructure & Facilities';
      case TicketCategory.harassment:
        return 'Harassment & Misconduct';
      case TicketCategory.other:
        return 'Other Issues';
    }
  }

  Widget _buildSystemStatusCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleTicketAction(
    BuildContext context,
    Ticket ticket,
    String action,
    WidgetRef ref,
  ) {
    switch (action) {
      case 'view':
        AppRouter.pushNamed(context, '/tickets/detail', arguments: ticket.id);
        break;
      case 'assign':
        _showAssignDialog(context, ticket, ref);
        break;
      case 'resolve':
        _resolveTicket(context, ticket, ref);
        break;
    }
  }

  void _showAssignDialog(BuildContext context, Ticket ticket, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign Ticket'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Assign ticket "${ticket.title}" to:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Select Officer',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'officer001',
                  child: Text('Academic Officer'),
                ),
                DropdownMenuItem(
                  value: 'officer002',
                  child: Text('Hostel Officer'),
                ),
                DropdownMenuItem(
                  value: 'officer003',
                  child: Text('Infrastructure Officer'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  Navigator.of(context).pop();
                  ref
                      .read(ticketProvider.notifier)
                      .assignTicket(ticket.id, value);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Ticket assigned successfully!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _resolveTicket(BuildContext context, Ticket ticket, WidgetRef ref) {
    ref
        .read(ticketProvider.notifier)
        .updateTicketStatus(ticket.id, TicketStatus.resolved);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ticket marked as resolved!'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
