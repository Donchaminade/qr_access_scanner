import '../models/access_result.dart';

class AccessControlService {
  // Simulated database of valid access codes
  // In a real application, this would be fetched from a server
  static final Map<String, AccessInfo> _validCodes = {
    // Employee access codes
    'EMP001': AccessInfo(
      name: 'John Doe',
      role: 'Employee',
      accessLevel: AccessLevel.employee,
      department: 'Engineering',
      validUntil: DateTime.now().add(const Duration(days: 30)),
    ),
    'EMP002': AccessInfo(
      name: 'Jane Smith',
      role: 'Manager',
      accessLevel: AccessLevel.manager,
      department: 'Operations',
      validUntil: DateTime.now().add(const Duration(days: 30)),
    ),
    'ADMIN001': AccessInfo(
      name: 'Admin User',
      role: 'Administrator',
      accessLevel: AccessLevel.admin,
      department: 'IT',
      validUntil: DateTime.now().add(const Duration(days: 365)),
    ),
    
    // Visitor access codes
    'VIS001': AccessInfo(
      name: 'Visitor Guest',
      role: 'Visitor',
      accessLevel: AccessLevel.visitor,
      department: 'Guest',
      validUntil: DateTime.now().add(const Duration(hours: 8)),
    ),
    
    // Contractor access codes
    'CON001': AccessInfo(
      name: 'Contract Worker',
      role: 'Contractor',
      accessLevel: AccessLevel.contractor,
      department: 'Maintenance',
      validUntil: DateTime.now().add(const Duration(days: 7)),
    ),
    
    // Example expired code
    'EXP001': AccessInfo(
      name: 'Expired User',
      role: 'Former Employee',
      accessLevel: AccessLevel.employee,
      department: 'HR',
      validUntil: DateTime.now().subtract(const Duration(days: 1)),
    ),
  };

  /// Validates a QR code and returns the access result
  static AccessResult validateQRCode(String qrData) {
    // Clean the QR data
    final cleanedData = qrData.trim().toUpperCase();
    
    // Check if the code exists in our database
    if (_validCodes.containsKey(cleanedData)) {
      final accessInfo = _validCodes[cleanedData]!;
      
      // Check if the access code is still valid (not expired)
      if (accessInfo.validUntil.isAfter(DateTime.now())) {
        return AccessResult(
          isGranted: true,
          message: _getAccessGrantedMessage(accessInfo.accessLevel),
          accessInfo: accessInfo,
          timestamp: DateTime.now(),
        );
      } else {
        // Code is expired
        return AccessResult(
          isGranted: false,
          message: 'Access code has expired on ${_formatDate(accessInfo.validUntil)}',
          accessInfo: accessInfo,
          timestamp: DateTime.now(),
        );
      }
    } else {
      // Invalid or unrecognized code
      return AccessResult(
        isGranted: false,
        message: 'Invalid access code. Please contact security.',
        accessInfo: null,
        timestamp: DateTime.now(),
      );
    }
  }

  /// Gets appropriate access granted message based on access level
  static String _getAccessGrantedMessage(AccessLevel level) {
    switch (level) {
      case AccessLevel.admin:
        return 'Full access granted - Administrator level';
      case AccessLevel.manager:
        return 'Access granted - Manager level';
      case AccessLevel.employee:
        return 'Access granted - Employee level';
      case AccessLevel.contractor:
        return 'Limited access granted - Contractor level';
      case AccessLevel.visitor:
        return 'Visitor access granted - Escort required';
    }
  }

  /// Formats date for display
  static String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Simulates checking time-based access restrictions
  static bool _isWithinAllowedHours(AccessLevel level) {
    final now = DateTime.now();
    final hour = now.hour;

    switch (level) {
      case AccessLevel.admin:
        return true; // 24/7 access
      case AccessLevel.manager:
        return hour >= 6 && hour <= 22; // 6 AM to 10 PM
      case AccessLevel.employee:
        return hour >= 7 && hour <= 19; // 7 AM to 7 PM
      case AccessLevel.contractor:
        return hour >= 8 && hour <= 17; // 8 AM to 5 PM
      case AccessLevel.visitor:
        return hour >= 9 && hour <= 17; // 9 AM to 5 PM
    }
  }

  /// Gets the appropriate areas accessible by each access level
  static List<String> getAccessibleAreas(AccessLevel level) {
    switch (level) {
      case AccessLevel.admin:
        return [
          'All Areas',
          'Server Room',
          'Executive Offices',
          'Security Center',
          'Building Management',
        ];
      case AccessLevel.manager:
        return [
          'Office Areas',
          'Meeting Rooms',
          'Department Offices',
          'Break Rooms',
          'Parking Garage',
        ];
      case AccessLevel.employee:
        return [
          'General Office Areas',
          'Meeting Rooms',
          'Break Rooms',
          'Parking Areas',
        ];
      case AccessLevel.contractor:
        return [
          'Designated Work Areas',
          'Service Corridors',
          'Loading Dock',
        ];
      case AccessLevel.visitor:
        return [
          'Reception Area',
          'Public Meeting Rooms',
          'Cafeteria',
        ];
    }
  }

  /// Adds a new valid access code (for demonstration)
  static void addValidCode(String code, AccessInfo info) {
    _validCodes[code.toUpperCase()] = info;
  }

  /// Removes an access code
  static void revokeAccess(String code) {
    _validCodes.remove(code.toUpperCase());
  }

  /// Gets all current valid codes (for admin purposes)
  static Map<String, AccessInfo> getAllValidCodes() {
    return Map.from(_validCodes);
  }
}
