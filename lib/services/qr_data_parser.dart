class QRDataParser {
  static QRCodeData parseQRData(String rawData) {
    final data = rawData.trim();
    
    // WiFi QR Code
    if (data.startsWith('WIFI:')) {
      return _parseWiFiQR(data);
    }
    
    // vCard (Contact) QR Code
    if (data.startsWith('BEGIN:VCARD')) {
      return _parseVCardQR(data);
    }
    
    // Event (vEvent) QR Code
    if (data.startsWith('BEGIN:VEVENT')) {
      return _parseEventQR(data);
    }
    
    // URL QR Code
    if (_isUrl(data)) {
      return _parseUrlQR(data);
    }
    
    // Email QR Code
    if (data.startsWith('mailto:')) {
      return _parseEmailQR(data);
    }
    
    // Phone QR Code
    if (data.startsWith('tel:')) {
      return _parsePhoneQR(data);
    }
    
    // SMS QR Code
    if (data.startsWith('smsto:') || data.startsWith('sms:')) {
      return _parseSMSQR(data);
    }
    
    // Location QR Code
    if (data.startsWith('geo:')) {
      return _parseLocationQR(data);
    }
    
    // Access/Badge QR Code (simple text patterns)
    if (_isAccessCode(data)) {
      return _parseAccessQR(data);
    }
    
    // Default to text
    return _parseTextQR(data);
  }

  static QRCodeData _parseWiFiQR(String data) {
    final fields = <String, String>{};
    final parts = data.substring(5).split(';'); // Remove "WIFI:" prefix
    
    for (String part in parts) {
      if (part.contains(':')) {
        final colonIndex = part.indexOf(':');
        final key = part.substring(0, colonIndex);
        final value = part.substring(colonIndex + 1);
        fields[key] = value;
      }
    }
    
    return QRCodeData(
      type: QRCodeType.wifi,
      title: 'WiFi Network',
      subtitle: 'SSID: ${fields['S'] ?? 'Unknown'}',
      icon: 'wifi',
      data: {
        'ssid': fields['S'] ?? '',
        'password': fields['P'] ?? '',
        'security': fields['T'] ?? 'WPA',
        'hidden': fields['H'] == 'true',
        'raw_data': data,
      },
    );
  }

  static QRCodeData _parseVCardQR(String data) {
    final fields = <String, String>{};
    final lines = data.split('\n');
    
    for (String line in lines) {
      if (line.contains(':')) {
        final colonIndex = line.indexOf(':');
        final key = line.substring(0, colonIndex);
        final value = line.substring(colonIndex + 1);
        fields[key] = value;
      }
    }
    
    final name = fields['FN'] ?? fields['N'] ?? 'Unknown Contact';
    
    return QRCodeData(
      type: QRCodeType.contact,
      title: 'Contact',
      subtitle: name,
      icon: 'person',
      data: {
        'name': name,
        'phone': fields['TEL'] ?? '',
        'email': fields['EMAIL'] ?? '',
        'organization': fields['ORG'] ?? '',
        'url': fields['URL'] ?? '',
        'note': fields['NOTE'] ?? '',
        'raw_data': data,
      },
    );
  }

  static QRCodeData _parseEventQR(String data) {
    final fields = <String, String>{};
    final lines = data.split('\n');
    
    for (String line in lines) {
      if (line.contains(':')) {
        final colonIndex = line.indexOf(':');
        final key = line.substring(0, colonIndex);
        final value = line.substring(colonIndex + 1);
        fields[key] = value;
      }
    }
    
    final summary = fields['SUMMARY'] ?? 'Event';
    
    return QRCodeData(
      type: QRCodeType.event,
      title: 'Event',
      subtitle: summary,
      icon: 'event',
      data: {
        'summary': summary,
        'description': fields['DESCRIPTION'] ?? '',
        'start_date': fields['DTSTART'] ?? '',
        'end_date': fields['DTEND'] ?? '',
        'location': fields['LOCATION'] ?? '',
        'organizer': fields['ORGANIZER'] ?? '',
        'raw_data': data,
      },
    );
  }

  static QRCodeData _parseUrlQR(String data) {
    return QRCodeData(
      type: QRCodeType.url,
      title: 'Website',
      subtitle: _getDomainFromUrl(data),
      icon: 'link',
      data: {
        'url': data,
        'domain': _getDomainFromUrl(data),
        'raw_data': data,
      },
    );
  }

  static QRCodeData _parseEmailQR(String data) {
    final uri = Uri.parse(data);
    final email = uri.path;
    
    return QRCodeData(
      type: QRCodeType.email,
      title: 'Email',
      subtitle: email,
      icon: 'email',
      data: {
        'email': email,
        'subject': uri.queryParameters['subject'] ?? '',
        'body': uri.queryParameters['body'] ?? '',
        'raw_data': data,
      },
    );
  }

  static QRCodeData _parsePhoneQR(String data) {
    final phone = data.substring(4); // Remove "tel:" prefix
    
    return QRCodeData(
      type: QRCodeType.phone,
      title: 'Phone Number',
      subtitle: phone,
      icon: 'phone',
      data: {
        'phone': phone,
        'raw_data': data,
      },
    );
  }

  static QRCodeData _parseSMSQR(String data) {
    final uri = Uri.parse(data);
    final phone = uri.path;
    
    return QRCodeData(
      type: QRCodeType.sms,
      title: 'SMS',
      subtitle: 'To: $phone',
      icon: 'sms',
      data: {
        'phone': phone,
        'message': uri.queryParameters['body'] ?? '',
        'raw_data': data,
      },
    );
  }

  static QRCodeData _parseLocationQR(String data) {
    final coords = data.substring(4); // Remove "geo:" prefix
    final parts = coords.split(',');
    
    return QRCodeData(
      type: QRCodeType.location,
      title: 'Location',
      subtitle: 'GPS Coordinates',
      icon: 'location_on',
      data: {
        'latitude': parts.isNotEmpty ? parts[0] : '',
        'longitude': parts.length > 1 ? parts[1] : '',
        'coordinates': coords,
        'raw_data': data,
      },
    );
  }

  static QRCodeData _parseAccessQR(String data) {
    return QRCodeData(
      type: QRCodeType.access,
      title: 'Access Code',
      subtitle: data,
      icon: 'badge',
      data: {
        'code': data,
        'raw_data': data,
      },
    );
  }

  static QRCodeData _parseTextQR(String data) {
    return QRCodeData(
      type: QRCodeType.text,
      title: 'Text',
      subtitle: data.length > 50 ? '${data.substring(0, 50)}...' : data,
      icon: 'text_fields',
      data: {
        'text': data,
        'raw_data': data,
      },
    );
  }

  static bool _isUrl(String data) {
    return data.startsWith('http://') || 
           data.startsWith('https://') ||
           data.startsWith('ftp://') ||
           (data.contains('.') && !data.contains(' '));
  }

  static bool _isAccessCode(String data) {
    // Common patterns for access codes
    final accessPatterns = [
      RegExp(r'^[A-Z]{3}\d{3}$'), // EMP001, ADM123, etc.
      RegExp(r'^[A-Z]+-\d+$'),     // EMPLOYEE-001, ACCESS-123, etc.
      RegExp(r'^\d{4,}$'),         // 4+ digit codes
    ];
    
    return accessPatterns.any((pattern) => pattern.hasMatch(data));
  }

  static String _getDomainFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host;
    } catch (e) {
      return url;
    }
  }
}

class QRCodeData {
  final QRCodeType type;
  final String title;
  final String subtitle;
  final String icon;
  final Map<String, dynamic> data;

  QRCodeData({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.data,
  });
}

enum QRCodeType {
  wifi,
  contact,
  event,
  url,
  email,
  phone,
  sms,
  location,
  access,
  text,
}
