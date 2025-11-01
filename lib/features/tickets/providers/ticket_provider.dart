import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../../../core/models/ticket.dart';
import '../../auth/providers/auth_provider.dart';

// Ticket state
class TicketState {
  final List<Ticket> tickets;
  final bool isLoading;
  final String? error;
  final Map<String, int> statistics;

  const TicketState({
    this.tickets = const [],
    this.isLoading = false,
    this.error,
    this.statistics = const {},
  });

  TicketState copyWith({
    List<Ticket>? tickets,
    bool? isLoading,
    String? error,
    Map<String, int>? statistics,
  }) {
    return TicketState(
      tickets: tickets ?? this.tickets,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      statistics: statistics ?? this.statistics,
    );
  }
}

// Ticket notifier
class TicketNotifier extends StateNotifier<TicketState> {
  final Logger _logger;

  // In-memory storage for development
  static final List<Ticket> _memoryTickets = [];
  static int _ticketCounter = 1;

  TicketNotifier({required Logger logger})
    : _logger = logger,
      super(const TicketState()) {
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Load tickets from memory storage for development
      final tickets = List<Ticket>.from(_memoryTickets);

      // Calculate statistics
      final stats = _calculateStatistics(tickets);

      state = state.copyWith(
        tickets: tickets,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Loaded ${tickets.length} tickets from storage');
    } catch (e) {
      _logger.e('Failed to load tickets: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load tickets: $e',
      );
    }
  }

  Future<bool> createTicket({
    required String title,
    required String description,
    required TicketCategory category,
    required TicketPriority priority,
    required String reporterId,
    String? location,
    bool isAnonymous = false,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Generate ticket ID
      final ticketId = 'GRV-2024-${_ticketCounter.toString().padLeft(3, '0')}';
      _ticketCounter++;

      // Create new ticket
      final newTicket = Ticket(
        id: ticketId,
        title: title,
        description: description,
        category: category,
        priority: priority,
        status: TicketStatus.open,
        reporterId: reporterId,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isAnonymous: isAnonymous,
        location: location,
        attachmentIds: const [],
      );

      // Add to memory storage
      _memoryTickets.add(newTicket);

      // Update state
      final updatedTickets = List<Ticket>.from(_memoryTickets);
      final stats = _calculateStatistics(updatedTickets);

      state = state.copyWith(
        tickets: updatedTickets,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Created new ticket: ${newTicket.id}');
      return true;
    } catch (e) {
      _logger.e('Failed to create ticket: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to create ticket: $e',
      );
      return false;
    }
  }

  Future<bool> updateTicketStatus(
    String ticketId,
    TicketStatus newStatus,
  ) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Find and update ticket in memory
      final ticketIndex = _memoryTickets.indexWhere((t) => t.id == ticketId);
      if (ticketIndex == -1) {
        throw Exception('Ticket not found');
      }

      final oldTicket = _memoryTickets[ticketIndex];
      final updatedTicket = Ticket(
        id: oldTicket.id,
        title: oldTicket.title,
        description: oldTicket.description,
        category: oldTicket.category,
        priority: oldTicket.priority,
        status: newStatus,
        reporterId: oldTicket.reporterId,
        createdAt: oldTicket.createdAt,
        updatedAt: DateTime.now(),
        isAnonymous: oldTicket.isAnonymous,
        location: oldTicket.location,
        assigneeId: oldTicket.assigneeId,
        slaDueAt: oldTicket.slaDueAt,
        attachmentIds: oldTicket.attachmentIds,
      );

      _memoryTickets[ticketIndex] = updatedTicket;

      // Update state
      final updatedTickets = List<Ticket>.from(_memoryTickets);
      final stats = _calculateStatistics(updatedTickets);

      state = state.copyWith(
        tickets: updatedTickets,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Updated ticket $ticketId status to $newStatus');
      return true;
    } catch (e) {
      _logger.e('Failed to update ticket status: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to update ticket: $e',
      );
      return false;
    }
  }

  Future<bool> assignTicket(String ticketId, String assigneeId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      // Find and update ticket
      final ticketIndex = _memoryTickets.indexWhere((t) => t.id == ticketId);
      if (ticketIndex == -1) {
        throw Exception('Ticket not found');
      }

      final oldTicket = _memoryTickets[ticketIndex];
      final updatedTicket = Ticket(
        id: oldTicket.id,
        title: oldTicket.title,
        description: oldTicket.description,
        category: oldTicket.category,
        priority: oldTicket.priority,
        status: TicketStatus.inProgress,
        reporterId: oldTicket.reporterId,
        createdAt: oldTicket.createdAt,
        updatedAt: DateTime.now(),
        isAnonymous: oldTicket.isAnonymous,
        location: oldTicket.location,
        assigneeId: assigneeId,
        slaDueAt: oldTicket.slaDueAt,
        attachmentIds: oldTicket.attachmentIds,
      );

      _memoryTickets[ticketIndex] = updatedTicket;

      // Update state
      final updatedTickets = List<Ticket>.from(_memoryTickets);
      final stats = _calculateStatistics(updatedTickets);

      state = state.copyWith(
        tickets: updatedTickets,
        statistics: stats,
        isLoading: false,
      );

      _logger.i('Assigned ticket $ticketId to $assigneeId');
      return true;
    } catch (e) {
      _logger.e('Failed to assign ticket: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to assign ticket: $e',
      );
      return false;
    }
  }

  List<Ticket> getTicketsByStatus(TicketStatus status) {
    return state.tickets.where((ticket) => ticket.status == status).toList();
  }

  List<Ticket> getTicketsByReporter(String reporterId) {
    return state.tickets
        .where((ticket) => ticket.reporterId == reporterId)
        .toList();
  }

  List<Ticket> getTicketsByCategory(TicketCategory category) {
    return state.tickets
        .where((ticket) => ticket.category == category)
        .toList();
  }

  List<Ticket> getTicketsByPriority(TicketPriority priority) {
    return state.tickets
        .where((ticket) => ticket.priority == priority)
        .toList();
  }

  Ticket? getTicketById(String ticketId) {
    try {
      return state.tickets.firstWhere((ticket) => ticket.id == ticketId);
    } catch (e) {
      return null;
    }
  }

  Map<String, int> _calculateStatistics(List<Ticket> tickets) {
    final stats = <String, int>{};

    stats['total'] = tickets.length;
    stats['open'] = tickets.where((t) => t.status == TicketStatus.open).length;
    stats['inProgress'] = tickets
        .where((t) => t.status == TicketStatus.inProgress)
        .length;
    stats['resolved'] = tickets
        .where((t) => t.status == TicketStatus.resolved)
        .length;
    stats['closed'] = tickets
        .where((t) => t.status == TicketStatus.closed)
        .length;
    stats['escalated'] = tickets
        .where((t) => t.status == TicketStatus.escalated)
        .length;

    stats['high'] = tickets
        .where((t) => t.priority == TicketPriority.high)
        .length;
    stats['urgent'] = tickets
        .where((t) => t.priority == TicketPriority.urgent)
        .length;

    // Recent activity (today)
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    stats['resolvedToday'] = tickets
        .where(
          (t) =>
              t.status == TicketStatus.resolved &&
              t.updatedAt.isAfter(todayStart),
        )
        .length;

    return stats;
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  Future<void> refreshTickets() async {
    await _loadTickets();
  }
}

// Providers
final ticketProvider = StateNotifierProvider<TicketNotifier, TicketState>((
  ref,
) {
  return TicketNotifier(logger: ref.read(loggerProvider));
});

// Derived providers for specific data
final userTicketsProvider = Provider.family<List<Ticket>, String>((
  ref,
  userId,
) {
  final ticketState = ref.watch(ticketProvider);
  return ticketState.tickets
      .where((ticket) => ticket.reporterId == userId)
      .toList();
});

final ticketStatisticsProvider = Provider<Map<String, int>>((ref) {
  final ticketState = ref.watch(ticketProvider);
  return ticketState.statistics;
});
