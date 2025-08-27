import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user.dart';
import '../models/ticket.dart';
import '../models/app_settings.dart';

class DatabaseService {
  static const String _usersBox = 'users';
  static const String _ticketsBox = 'tickets';
  static const String _settingsBox = 'settings';
  static const String _settingsKey = 'app_settings';

  static late Box<User> _users;
  static late Box<Ticket> _tickets;
  static late Box<AppSettings> _settings;

  /// Initialize the database
  static Future<void> initialize() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(UserAdapter());
    Hive.registerAdapter(TicketAdapter());
    Hive.registerAdapter(TicketTypeAdapter());
    Hive.registerAdapter(TicketStatusAdapter());
    Hive.registerAdapter(AppSettingsAdapter());

    // Open boxes
    _users = await Hive.openBox<User>(_usersBox);
    _tickets = await Hive.openBox<Ticket>(_ticketsBox);
    _settings = await Hive.openBox<AppSettings>(_settingsBox);

    // Initialize settings if not exists
    if (!_settings.containsKey(_settingsKey)) {
      await _settings.put(_settingsKey, AppSettings());
    }
  }

  /// Close all boxes
  static Future<void> close() async {
    await _users.close();
    await _tickets.close();
    await _settings.close();
  }

  /// Clear all data (for testing or reset)
  static Future<void> clearAll() async {
    await _users.clear();
    await _tickets.clear();
    await _settings.clear();
    await _settings.put(_settingsKey, AppSettings());
  }

  // ========== USER OPERATIONS ==========

  /// Get all users
  static List<User> getAllUsers() {
    return _users.values.toList();
  }

  /// Get user by ID
  static User? getUserById(String id) {
    return _users.get(id);
  }

  /// Get user by email
  static User? getUserByEmail(String email) {
    return _users.values.where((user) => user.email == email).firstOrNull;
  }

  /// Get user by username
  static User? getUserByUsername(String username) {
    return _users.values.where((user) => user.username == username).firstOrNull;
  }

  /// Save user
  static Future<void> saveUser(User user) async {
    await _users.put(user.id, user);
  }

  /// Delete user
  static Future<void> deleteUser(String id) async {
    await _users.delete(id);
    // Also delete user's tickets
    await deleteUserTickets(id);
  }

  /// Update user
  static Future<void> updateUser(User user) async {
    user.updatedAt = DateTime.now();
    await _users.put(user.id, user);
  }

  // ========== TICKET OPERATIONS ==========

  /// Get all tickets
  static List<Ticket> getAllTickets() {
    return _tickets.values.toList();
  }

  /// Get tickets by user ID
  static List<Ticket> getTicketsByUserId(String userId) {
    return _tickets.values.where((ticket) => ticket.userId == userId).toList();
  }

  /// Get ticket by ID
  static Ticket? getTicketById(String id) {
    return _tickets.get(id);
  }

  /// Get user's scanned tickets
  static List<Ticket> getUserScannedTickets(String userId) {
    return _tickets.values
        .where((ticket) => ticket.userId == userId && !ticket.isCreatedByUser)
        .toList();
  }

  /// Get user's created tickets
  static List<Ticket> getUserCreatedTickets(String userId) {
    return _tickets.values
        .where((ticket) => ticket.userId == userId && ticket.isCreatedByUser)
        .toList();
  }

  /// Get tickets by type
  static List<Ticket> getTicketsByType(TicketType type) {
    return _tickets.values.where((ticket) => ticket.type == type).toList();
  }

  /// Get tickets by status
  static List<Ticket> getTicketsByStatus(TicketStatus status) {
    return _tickets.values.where((ticket) => ticket.status == status).toList();
  }

  /// Save ticket
  static Future<void> saveTicket(Ticket ticket) async {
    await _tickets.put(ticket.id, ticket);
  }

  /// Delete ticket
  static Future<void> deleteTicket(String id) async {
    await _tickets.delete(id);
  }

  /// Delete all tickets for a user
  static Future<void> deleteUserTickets(String userId) async {
    final userTickets = getTicketsByUserId(userId);
    for (final ticket in userTickets) {
      await _tickets.delete(ticket.id);
    }
  }

  /// Update ticket
  static Future<void> updateTicket(Ticket ticket) async {
    await _tickets.put(ticket.id, ticket);
  }

  /// Search tickets by text
  static List<Ticket> searchTickets(String query, {String? userId}) {
    final lowerQuery = query.toLowerCase();
    return _tickets.values.where((ticket) {
      final matchesUser = userId == null || ticket.userId == userId;
      final matchesText = ticket.title.toLowerCase().contains(lowerQuery) ||
                         ticket.qrData.toLowerCase().contains(lowerQuery) ||
                         (ticket.description?.toLowerCase().contains(lowerQuery) ?? false);
      return matchesUser && matchesText;
    }).toList();
  }

  // ========== SETTINGS OPERATIONS ==========

  /// Get app settings
  static AppSettings getSettings() {
    return _settings.get(_settingsKey) ?? AppSettings();
  }

  /// Save app settings
  static Future<void> saveSettings(AppSettings settings) async {
    await _settings.put(_settingsKey, settings);
  }

  /// Update current user ID in settings
  static Future<void> setCurrentUserId(String? userId) async {
    final settings = getSettings();
    await saveSettings(settings.copyWith(currentUserId: userId));
  }

  /// Get current user ID
  static String? getCurrentUserId() {
    return getSettings().currentUserId;
  }

  /// Get current user
  static User? getCurrentUser() {
    final userId = getCurrentUserId();
    return userId != null ? getUserById(userId) : null;
  }

  // ========== STATISTICS ==========

  /// Get user statistics
  static Map<String, dynamic> getUserStats(String userId) {
    final userTickets = getTicketsByUserId(userId);
    final scannedTickets = userTickets.where((t) => !t.isCreatedByUser).toList();
    final createdTickets = userTickets.where((t) => t.isCreatedByUser).toList();
    
    final typeStats = <TicketType, int>{};
    for (final type in TicketType.values) {
      typeStats[type] = userTickets.where((t) => t.type == type).length;
    }

    return {
      'totalTickets': userTickets.length,
      'scannedTickets': scannedTickets.length,
      'createdTickets': createdTickets.length,
      'activeTickets': userTickets.where((t) => t.status == TicketStatus.active).length,
      'usedTickets': userTickets.where((t) => t.status == TicketStatus.used).length,
      'typeStats': typeStats,
      'totalScans': userTickets.fold(0, (sum, ticket) => sum + ticket.scanCount),
      'lastActivity': userTickets.isNotEmpty 
          ? userTickets.map((t) => t.scannedAt ?? t.createdAt).reduce((a, b) => a.isAfter(b) ? a : b)
          : null,
    };
  }

  // ========== MAINTENANCE ==========

  /// Archive old tickets
  static Future<int> archiveOldTickets({int daysOld = 30}) async {
    final cutoffDate = DateTime.now().subtract(Duration(days: daysOld));
    final oldTickets = _tickets.values.where((ticket) => 
        ticket.createdAt.isBefore(cutoffDate) && 
        ticket.status != TicketStatus.archived
    ).toList();

    for (final ticket in oldTickets) {
      final updatedTicket = ticket.copyWith(status: TicketStatus.archived);
      await updateTicket(updatedTicket);
    }

    return oldTickets.length;
  }

  /// Get database size information
  static Future<Map<String, dynamic>> getDatabaseInfo() async {
    final appDir = await getApplicationDocumentsDirectory();
    
    return {
      'usersCount': _users.length,
      'ticketsCount': _tickets.length,
      'databasePath': appDir.path,
      'isOpen': _users.isOpen && _tickets.isOpen && _settings.isOpen,
      'version': '1.0.0',
    };
  }
}
