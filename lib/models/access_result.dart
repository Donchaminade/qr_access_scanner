// Import Flutter material library for Colors and IconData
import 'package:flutter/material.dart';

/// Enum for different access levels in the system
enum AccessLevel {
  admin,
  manager,
  employee,
  contractor,
  visitor,
}

/// Contains information about a person's access credentials
class AccessInfo {
  final String name;
  final String role;
  final AccessLevel accessLevel;
  final String department;
  final DateTime validUntil;

  AccessInfo({
    required this.name,
    required this.role,
    required this.accessLevel,
    required this.department,
    required this.validUntil,
  });

  /// Gets a color associated with the access level
  /// This can be used for UI theming
  static Color getAccessLevelColor(AccessLevel level) {
    switch (level) {
      case AccessLevel.admin:
        return const Color(0xFF1976D2); // Blue
      case AccessLevel.manager:
        return const Color(0xFF388E3C); // Green
      case AccessLevel.employee:
        return const Color(0xFF7B1FA2); // Purple
      case AccessLevel.contractor:
        return const Color(0xFFD32F2F); // Red
      case AccessLevel.visitor:
        return const Color(0xFFF57C00); // Orange
    }
  }

  /// Gets an icon associated with the access level
  static IconData getAccessLevelIcon(AccessLevel level) {
    switch (level) {
      case AccessLevel.admin:
        return Icons.admin_panel_settings;
      case AccessLevel.manager:
        return Icons.manage_accounts;
      case AccessLevel.employee:
        return Icons.badge;
      case AccessLevel.contractor:
        return Icons.engineering;
      case AccessLevel.visitor:
        return Icons.person_outline;
    }
  }

  /// Converts access level to readable string
  static String getAccessLevelString(AccessLevel level) {
    switch (level) {
      case AccessLevel.admin:
        return 'Administrator';
      case AccessLevel.manager:
        return 'Manager';
      case AccessLevel.employee:
        return 'Employee';
      case AccessLevel.contractor:
        return 'Contractor';
      case AccessLevel.visitor:
        return 'Visitor';
    }
  }

  /// Checks if the access is currently valid (not expired)
  bool get isValid => validUntil.isAfter(DateTime.now());

  /// Gets remaining validity time
  Duration get remainingValidity {
    if (!isValid) return Duration.zero;
    return validUntil.difference(DateTime.now());
  }

  /// Formats the validity duration for display
  String get remainingValidityString {
    if (!isValid) return 'Expired';
    
    final remaining = remainingValidity;
    if (remaining.inDays > 0) {
      return '${remaining.inDays} day${remaining.inDays > 1 ? 's' : ''} remaining';
    } else if (remaining.inHours > 0) {
      return '${remaining.inHours} hour${remaining.inHours > 1 ? 's' : ''} remaining';
    } else {
      return '${remaining.inMinutes} minute${remaining.inMinutes > 1 ? 's' : ''} remaining';
    }
  }
}

/// Result of QR code validation
class AccessResult {
  final bool isGranted;
  final String message;
  final AccessInfo? accessInfo;
  final DateTime timestamp;

  AccessResult({
    required this.isGranted,
    required this.message,
    required this.accessInfo,
    required this.timestamp,
  });

  /// Gets the appropriate color for the result status
  Color get statusColor {
    if (isGranted) {
      return const Color(0xFF4CAF50); // Green for granted
    } else {
      return const Color(0xFFF44336); // Red for denied
    }
  }

  /// Gets the appropriate icon for the result status
  IconData get statusIcon {
    if (isGranted) {
      return Icons.check_circle;
    } else {
      return Icons.cancel;
    }
  }

  /// Gets status text
  String get statusText {
    return isGranted ? 'ACCESS GRANTED' : 'ACCESS DENIED';
  }

  /// Formats timestamp for display
  String get formattedTimestamp {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year} at ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}
