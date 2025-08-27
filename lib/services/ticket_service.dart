import 'package:uuid/uuid.dart';
import '../models/ticket.dart';
import '../services/database_service.dart';
import '../services/qr_data_parser.dart';

class TicketService {
  static const Uuid _uuid = Uuid();

  // ========== SCANNING OPERATIONS ==========

  /// Process a scanned QR code and save it to user's history
  static Future<TicketScanResult> processScanResult({
    required String userId,
    required String qrData,
    String? location,
  }) async {
    try {
      // Parse QR data to determine type and extract information
      final parsedData = QRDataParser.parseQRData(qrData);
      
      // Check if this QR code was already scanned by this user
      final existingTicket = _findExistingUserTicket(userId, qrData);
      
      if (existingTicket != null) {
        // Update existing ticket - increment scan count and update scan time
        final updatedTicket = existingTicket.copyWith(
          scannedAt: DateTime.now(),
          scanCount: existingTicket.scanCount + 1,
          location: location ?? existingTicket.location,
        );
        
        await DatabaseService.updateTicket(updatedTicket);
        return TicketScanResult.existing(updatedTicket);
      }
      
      // Create new ticket from scan
      final ticket = Ticket(
        id: _uuid.v4(),
        userId: userId,
        title: parsedData.title,
        qrData: qrData,
        type: _convertQRTypeToTicketType(parsedData.type),
        createdAt: DateTime.now(),
        scannedAt: DateTime.now(),
        isCreatedByUser: false,
        metadata: parsedData.data,
        location: location,
        scanCount: 1,
        status: TicketStatus.active,
      );
      
      await DatabaseService.saveTicket(ticket);
      return TicketScanResult.newTicket(ticket);
    } catch (e) {
      return TicketScanResult.failure('Failed to process scan: ${e.toString()}');
    }
  }

  /// Get scan history for a user
  static List<Ticket> getUserScanHistory(String userId, {
    TicketType? filterByType,
    TicketStatus? filterByStatus,
    int? limit,
    bool sortByNewest = true,
  }) {
    var tickets = DatabaseService.getUserScannedTickets(userId);
    
    // Apply filters
    if (filterByType != null) {
      tickets = tickets.where((t) => t.type == filterByType).toList();
    }
    
    if (filterByStatus != null) {
      tickets = tickets.where((t) => t.status == filterByStatus).toList();
    }
    
    // Sort by scan date
    tickets.sort((a, b) {
      final dateA = a.scannedAt ?? a.createdAt;
      final dateB = b.scannedAt ?? b.createdAt;
      return sortByNewest ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
    });
    
    // Apply limit
    if (limit != null && limit > 0) {
      tickets = tickets.take(limit).toList();
    }
    
    return tickets;
  }

  // ========== TICKET CREATION ==========

  /// Create a new QR code ticket
  static Future<TicketCreationResult> createTicket({
    required String userId,
    required String title,
    required String qrData,
    required TicketType type,
    String? description,
    Map<String, dynamic>? metadata,
    String? location,
  }) async {
    try {
      final ticket = Ticket(
        id: _uuid.v4(),
        userId: userId,
        title: title.trim(),
        qrData: qrData,
        type: type,
        createdAt: DateTime.now(),
        isCreatedByUser: true,
        description: description?.trim(),
        metadata: metadata,
        location: location,
        status: TicketStatus.active,
        scanCount: 0,
      );
      
      await DatabaseService.saveTicket(ticket);
      return TicketCreationResult.success(ticket);
    } catch (e) {
      return TicketCreationResult.failure('Failed to create ticket: ${e.toString()}');
    }
  }

  /// Get created tickets for a user
  static List<Ticket> getUserCreatedTickets(String userId, {
    TicketType? filterByType,
    TicketStatus? filterByStatus,
    int? limit,
    bool sortByNewest = true,
  }) {
    var tickets = DatabaseService.getUserCreatedTickets(userId);
    
    // Apply filters
    if (filterByType != null) {
      tickets = tickets.where((t) => t.type == filterByType).toList();
    }
    
    if (filterByStatus != null) {
      tickets = tickets.where((t) => t.status == filterByStatus).toList();
    }
    
    // Sort by creation date
    tickets.sort((a, b) {
      return sortByNewest 
          ? b.createdAt.compareTo(a.createdAt)
          : a.createdAt.compareTo(b.createdAt);
    });
    
    // Apply limit
    if (limit != null && limit > 0) {
      tickets = tickets.take(limit).toList();
    }
    
    return tickets;
  }

  // ========== TICKET MANAGEMENT ==========

  /// Get all tickets for a user (both scanned and created)
  static List<Ticket> getAllUserTickets(String userId, {
    TicketType? filterByType,
    TicketStatus? filterByStatus,
    bool? createdByUser,
    int? limit,
    bool sortByNewest = true,
  }) {
    var tickets = DatabaseService.getTicketsByUserId(userId);
    
    // Apply filters
    if (filterByType != null) {
      tickets = tickets.where((t) => t.type == filterByType).toList();
    }
    
    if (filterByStatus != null) {
      tickets = tickets.where((t) => t.status == filterByStatus).toList();
    }
    
    if (createdByUser != null) {
      tickets = tickets.where((t) => t.isCreatedByUser == createdByUser).toList();
    }
    
    // Sort by date (using scannedAt for scanned tickets, createdAt for created tickets)
    tickets.sort((a, b) {
      final dateA = a.scannedAt ?? a.createdAt;
      final dateB = b.scannedAt ?? b.createdAt;
      return sortByNewest ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
    });
    
    // Apply limit
    if (limit != null && limit > 0) {
      tickets = tickets.take(limit).toList();
    }
    
    return tickets;
  }

  /// Update ticket status
  static Future<bool> updateTicketStatus(String ticketId, TicketStatus status) async {
    try {
      final ticket = DatabaseService.getTicketById(ticketId);
      if (ticket == null) return false;
      
      final updatedTicket = ticket.copyWith(status: status);
      await DatabaseService.updateTicket(updatedTicket);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Update ticket information
  static Future<TicketUpdateResult> updateTicket({
    required String ticketId,
    String? title,
    String? description,
    TicketStatus? status,
    Map<String, dynamic>? metadata,
    String? location,
  }) async {
    try {
      final ticket = DatabaseService.getTicketById(ticketId);
      if (ticket == null) {
        return TicketUpdateResult.failure('Ticket not found');
      }
      
      final updatedTicket = ticket.copyWith(
        title: title,
        description: description,
        status: status,
        metadata: metadata,
        location: location,
      );
      
      await DatabaseService.updateTicket(updatedTicket);
      return TicketUpdateResult.success(updatedTicket);
    } catch (e) {
      return TicketUpdateResult.failure('Failed to update ticket: ${e.toString()}');
    }
  }

  /// Delete a ticket
  static Future<bool> deleteTicket(String ticketId) async {
    try {
      await DatabaseService.deleteTicket(ticketId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Archive old tickets
  static Future<int> archiveOldTickets(String userId, {int daysOld = 30}) async {
    final userTickets = DatabaseService.getTicketsByUserId(userId);
    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
    
    int archivedCount = 0;
    for (final ticket in userTickets) {
      final dateToCheck = ticket.scannedAt ?? ticket.createdAt;
      if (dateToCheck.isBefore(cutoffDate) && ticket.status != TicketStatus.archived) {
        final success = await updateTicketStatus(ticket.id, TicketStatus.archived);
        if (success) archivedCount++;
      }
    }
    
    return archivedCount;
  }

  // ========== SEARCH AND FILTERING ==========

  /// Search tickets by text
  static List<Ticket> searchUserTickets(String userId, String query, {
    TicketType? filterByType,
    TicketStatus? filterByStatus,
    bool? createdByUser,
  }) {
    var tickets = DatabaseService.searchTickets(query, userId: userId);
    
    // Apply additional filters
    if (filterByType != null) {
      tickets = tickets.where((t) => t.type == filterByType).toList();
    }
    
    if (filterByStatus != null) {
      tickets = tickets.where((t) => t.status == filterByStatus).toList();
    }
    
    if (createdByUser != null) {
      tickets = tickets.where((t) => t.isCreatedByUser == createdByUser).toList();
    }
    
    // Sort by relevance (most recent first)
    tickets.sort((a, b) {
      final dateA = a.scannedAt ?? a.createdAt;
      final dateB = b.scannedAt ?? b.createdAt;
      return dateB.compareTo(dateA);
    });
    
    return tickets;
  }

  /// Get tickets by type
  static List<Ticket> getUserTicketsByType(String userId, TicketType type) {
    return DatabaseService.getTicketsByUserId(userId)
        .where((ticket) => ticket.type == type)
        .toList();
  }

  /// Get recent activity (last 7 days)
  static List<Ticket> getRecentActivity(String userId, {int days = 7}) {
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    return DatabaseService.getTicketsByUserId(userId)
        .where((ticket) {
          final dateToCheck = ticket.scannedAt ?? ticket.createdAt;
          return dateToCheck.isAfter(cutoffDate);
        })
        .toList()
      ..sort((a, b) {
        final dateA = a.scannedAt ?? a.createdAt;
        final dateB = b.scannedAt ?? b.createdAt;
        return dateB.compareTo(dateA);
      });
  }

  // ========== STATISTICS ==========

  /// Get user ticket statistics
  static TicketStatistics getUserTicketStatistics(String userId) {
    final tickets = DatabaseService.getTicketsByUserId(userId);
    final scannedTickets = tickets.where((t) => !t.isCreatedByUser).toList();
    final createdTickets = tickets.where((t) => t.isCreatedByUser).toList();
    
    // Type statistics
    final typeStats = <TicketType, int>{};
    for (final type in TicketType.values) {
      typeStats[type] = tickets.where((t) => t.type == type).length;
    }
    
    // Status statistics
    final statusStats = <TicketStatus, int>{};
    for (final status in TicketStatus.values) {
      statusStats[status] = tickets.where((t) => t.status == status).length;
    }
    
    // Recent activity (last 7 days)
    final recentActivity = getRecentActivity(userId, days: 7);
    
    return TicketStatistics(
      totalTickets: tickets.length,
      scannedTickets: scannedTickets.length,
      createdTickets: createdTickets.length,
      totalScans: tickets.fold(0, (sum, ticket) => sum + ticket.scanCount),
      typeStatistics: typeStats,
      statusStatistics: statusStats,
      recentActivity: recentActivity.length,
      lastActivity: tickets.isNotEmpty 
          ? tickets.map((t) => t.scannedAt ?? t.createdAt).reduce((a, b) => a.isAfter(b) ? a : b)
          : null,
    );
  }

  // ========== PRIVATE HELPER METHODS ==========

  static Ticket? _findExistingUserTicket(String userId, String qrData) {
    return DatabaseService.getTicketsByUserId(userId)
        .where((ticket) => ticket.qrData == qrData)
        .firstOrNull;
  }

  static TicketType _convertQRTypeToTicketType(QRCodeType qrType) {
    switch (qrType) {
      case QRCodeType.wifi:
        return TicketType.wifi;
      case QRCodeType.contact:
        return TicketType.contact;
      case QRCodeType.event:
        return TicketType.event;
      case QRCodeType.url:
        return TicketType.url;
      case QRCodeType.email:
        return TicketType.email;
      case QRCodeType.phone:
        return TicketType.phone;
      case QRCodeType.sms:
        return TicketType.sms;
      case QRCodeType.location:
        return TicketType.location;
      case QRCodeType.access:
        return TicketType.access;
      case QRCodeType.text:
        return TicketType.text;
    }
  }
}

// ========== RESULT CLASSES ==========

class TicketScanResult {
  final bool success;
  final bool isNew;
  final Ticket? ticket;
  final String? error;
  
  TicketScanResult._(this.success, this.isNew, this.ticket, this.error);
  
  factory TicketScanResult.newTicket(Ticket ticket) {
    return TicketScanResult._(true, true, ticket, null);
  }
  
  factory TicketScanResult.existing(Ticket ticket) {
    return TicketScanResult._(true, false, ticket, null);
  }
  
  factory TicketScanResult.failure(String error) {
    return TicketScanResult._(false, false, null, error);
  }
}

class TicketCreationResult {
  final bool success;
  final Ticket? ticket;
  final String? error;
  
  TicketCreationResult._(this.success, this.ticket, this.error);
  
  factory TicketCreationResult.success(Ticket ticket) {
    return TicketCreationResult._(true, ticket, null);
  }
  
  factory TicketCreationResult.failure(String error) {
    return TicketCreationResult._(false, null, error);
  }
}

class TicketUpdateResult {
  final bool success;
  final Ticket? ticket;
  final String? error;
  
  TicketUpdateResult._(this.success, this.ticket, this.error);
  
  factory TicketUpdateResult.success(Ticket ticket) {
    return TicketUpdateResult._(true, ticket, null);
  }
  
  factory TicketUpdateResult.failure(String error) {
    return TicketUpdateResult._(false, null, error);
  }
}

class TicketStatistics {
  final int totalTickets;
  final int scannedTickets;
  final int createdTickets;
  final int totalScans;
  final Map<TicketType, int> typeStatistics;
  final Map<TicketStatus, int> statusStatistics;
  final int recentActivity;
  final DateTime? lastActivity;
  
  TicketStatistics({
    required this.totalTickets,
    required this.scannedTickets,
    required this.createdTickets,
    required this.totalScans,
    required this.typeStatistics,
    required this.statusStatistics,
    required this.recentActivity,
    this.lastActivity,
  });
}
