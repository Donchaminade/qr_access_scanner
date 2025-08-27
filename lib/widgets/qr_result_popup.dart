import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/glass_morphism.dart';
import '../services/qr_data_parser.dart';
import '../services/access_control_service.dart';
import 'package:url_launcher/url_launcher.dart';

class QRResultPopup extends StatefulWidget {
  final QRCodeData qrData;

  const QRResultPopup({
    super.key,
    required this.qrData,
  });

  @override
  State<QRResultPopup> createState() => _QRResultPopupState();
}

class _QRResultPopupState extends State<QRResultPopup>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isMarkedAsViewed = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: GlassMorphism(
              borderRadius: 20,
              padding: const EdgeInsets.all(24),
              blur: 25,
              opacity: 0.15,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildContent(),
                  const SizedBox(height: 20),
                  _buildActions(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        GlassMorphism(
          borderRadius: 12,
          padding: const EdgeInsets.all(8),
          opacity: 0.3,
          color: _getTypeColor().withOpacity(0.3),
          border: Border.all(
            color: _getTypeColor().withOpacity(0.5),
            width: 1,
          ),
          child: Icon(
            _getTypeIcon(),
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.qrData.title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _getTypeLabel(),
                style: TextStyle(
                  color: _getTypeColor(),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: GlassMorphism(
            borderRadius: 8,
            padding: const EdgeInsets.all(4),
            opacity: 0.3,
            child: Icon(
              Icons.close,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    switch (widget.qrData.type) {
      case QRCodeType.wifi:
        return _buildWiFiContent();
      case QRCodeType.contact:
        return _buildContactContent();
      case QRCodeType.event:
        return _buildEventContent();
      case QRCodeType.url:
        return _buildUrlContent();
      case QRCodeType.email:
        return _buildEmailContent();
      case QRCodeType.phone:
        return _buildPhoneContent();
      case QRCodeType.sms:
        return _buildSMSContent();
      case QRCodeType.location:
        return _buildLocationContent();
      case QRCodeType.access:
        return _buildAccessContent();
      case QRCodeType.text:
        return _buildTextContent();
    }
  }

  Widget _buildWiFiContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Network Name (SSID)', data['ssid'] ?? '', Icons.wifi),
          _buildInfoRow('Password', data['password'] ?? '', Icons.lock, isPassword: true),
          _buildInfoRow('Security', data['security'] ?? 'WPA', Icons.security),
          _buildInfoRow('Hidden Network', data['hidden'] ? 'Yes' : 'No', Icons.visibility_off),
          const SizedBox(height: 12),
          GlassButton(
            text: 'Connect to WiFi',
            onPressed: () => _connectToWiFi(),
            icon: Icons.wifi,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildContactContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Name', data['name'] ?? '', Icons.person),
          if (data['phone']?.isNotEmpty == true)
            _buildInfoRow('Phone', data['phone'] ?? '', Icons.phone),
          if (data['email']?.isNotEmpty == true)
            _buildInfoRow('Email', data['email'] ?? '', Icons.email),
          if (data['organization']?.isNotEmpty == true)
            _buildInfoRow('Organization', data['organization'] ?? '', Icons.business),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GlassButton(
                  text: 'Call',
                  onPressed: () => _callPhone(data['phone'] ?? ''),
                  icon: Icons.call,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GlassButton(
                  text: 'Add Contact',
                  onPressed: () => _addContact(),
                  icon: Icons.person_add,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Event Name', data['summary'] ?? '', Icons.event),
          if (data['description']?.isNotEmpty == true)
            _buildInfoRow('Description', data['description'] ?? '', Icons.description),
          if (data['location']?.isNotEmpty == true)
            _buildInfoRow('Location', data['location'] ?? '', Icons.location_on),
          if (data['start_date']?.isNotEmpty == true)
            _buildInfoRow('Start Date', _formatDate(data['start_date'] ?? ''), Icons.schedule),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GlassButton(
                  text: _isMarkedAsViewed ? 'Viewed ✓' : 'Mark as Viewed',
                  onPressed: () {
                    setState(() {
                      _isMarkedAsViewed = true;
                    });
                    _markEventAsViewed();
                  },
                  icon: _isMarkedAsViewed ? Icons.check_circle : Icons.check,
                  color: _isMarkedAsViewed ? Colors.green.withOpacity(0.3) : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GlassButton(
                  text: 'Add to Calendar',
                  onPressed: () => _addToCalendar(),
                  icon: Icons.calendar_month,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUrlContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Website', data['url'] ?? '', Icons.link),
          _buildInfoRow('Domain', data['domain'] ?? '', Icons.public),
          const SizedBox(height: 12),
          GlassButton(
            text: 'Open Website',
            onPressed: () => _openUrl(data['url'] ?? ''),
            icon: Icons.open_in_new,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildEmailContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Email Address', data['email'] ?? '', Icons.email),
          if (data['subject']?.isNotEmpty == true)
            _buildInfoRow('Subject', data['subject'] ?? '', Icons.subject),
          if (data['body']?.isNotEmpty == true)
            _buildInfoRow('Message', data['body'] ?? '', Icons.message),
          const SizedBox(height: 12),
          GlassButton(
            text: 'Send Email',
            onPressed: () => _sendEmail(),
            icon: Icons.send,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Phone Number', data['phone'] ?? '', Icons.phone),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: GlassButton(
                  text: 'Call',
                  onPressed: () => _callPhone(data['phone'] ?? ''),
                  icon: Icons.call,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GlassButton(
                  text: 'SMS',
                  onPressed: () => _sendSMS(data['phone'] ?? ''),
                  icon: Icons.sms,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSMSContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Phone Number', data['phone'] ?? '', Icons.phone),
          if (data['message']?.isNotEmpty == true)
            _buildInfoRow('Message', data['message'] ?? '', Icons.message),
          const SizedBox(height: 12),
          GlassButton(
            text: 'Send SMS',
            onPressed: () => _sendSMS(data['phone'] ?? '', data['message'] ?? ''),
            icon: Icons.sms,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildLocationContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Latitude', data['latitude'] ?? '', Icons.my_location),
          _buildInfoRow('Longitude', data['longitude'] ?? '', Icons.location_on),
          _buildInfoRow('Coordinates', data['coordinates'] ?? '', Icons.place),
          const SizedBox(height: 12),
          GlassButton(
            text: 'Open in Maps',
            onPressed: () => _openInMaps(),
            icon: Icons.map,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildAccessContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow('Access Code', data['code'] ?? '', Icons.badge),
          const SizedBox(height: 12),
          GlassButton(
            text: 'Validate Access',
            onPressed: () => _validateAccess(),
            icon: Icons.verified,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildTextContent() {
    final data = widget.qrData.data;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Text(
              data['text'] ?? '',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon, {bool isPassword = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: Colors.white.withOpacity(0.7),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isPassword ? '••••••••' : value,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isPassword)
                      GestureDetector(
                        onTap: () => _copyToClipboard(value, 'Password'),
                        child: Icon(
                          Icons.copy,
                          color: Colors.white.withOpacity(0.7),
                          size: 16,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: GlassButton(
            text: 'Copy',
            onPressed: () => _copyToClipboard(widget.qrData.data['raw_data'] ?? '', 'QR Code data'),
            icon: Icons.copy,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GlassButton(
            text: 'Share',
            onPressed: () => _shareData(),
            icon: Icons.share,
          ),
        ),
      ],
    );
  }

  // Helper methods
  Color _getTypeColor() {
    switch (widget.qrData.type) {
      case QRCodeType.wifi:
        return Colors.blue;
      case QRCodeType.contact:
        return Colors.green;
      case QRCodeType.event:
        return Colors.purple;
      case QRCodeType.url:
        return Colors.orange;
      case QRCodeType.email:
        return Colors.red;
      case QRCodeType.phone:
        return Colors.teal;
      case QRCodeType.sms:
        return Colors.indigo;
      case QRCodeType.location:
        return Colors.pink;
      case QRCodeType.access:
        return Colors.amber;
      case QRCodeType.text:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon() {
    switch (widget.qrData.type) {
      case QRCodeType.wifi:
        return Icons.wifi;
      case QRCodeType.contact:
        return Icons.person;
      case QRCodeType.event:
        return Icons.event;
      case QRCodeType.url:
        return Icons.link;
      case QRCodeType.email:
        return Icons.email;
      case QRCodeType.phone:
        return Icons.phone;
      case QRCodeType.sms:
        return Icons.sms;
      case QRCodeType.location:
        return Icons.location_on;
      case QRCodeType.access:
        return Icons.badge;
      case QRCodeType.text:
        return Icons.text_fields;
    }
  }

  String _getTypeLabel() {
    switch (widget.qrData.type) {
      case QRCodeType.wifi:
        return 'WiFi Network';
      case QRCodeType.contact:
        return 'Contact Information';
      case QRCodeType.event:
        return 'Calendar Event';
      case QRCodeType.url:
        return 'Website URL';
      case QRCodeType.email:
        return 'Email Address';
      case QRCodeType.phone:
        return 'Phone Number';
      case QRCodeType.sms:
        return 'SMS Message';
      case QRCodeType.location:
        return 'GPS Location';
      case QRCodeType.access:
        return 'Access Code';
      case QRCodeType.text:
        return 'Plain Text';
    }
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return isoDate;
    }
  }

  // Action methods
  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        backgroundColor: Colors.green.withOpacity(0.8),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareData() {
    // Share functionality implementation
    _showSnackBar('Share functionality coming soon!');
  }

  void _connectToWiFi() {
    _showSnackBar('WiFi connection feature coming soon!');
  }

  void _callPhone(String phone) {
    if (phone.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: phone);
    launchUrl(uri);
  }

  void _sendSMS(String phone, [String message = '']) {
    if (phone.isEmpty) return;
    final uri = Uri(scheme: 'sms', path: phone, queryParameters: {
      if (message.isNotEmpty) 'body': message,
    });
    launchUrl(uri);
  }

  void _sendEmail() {
    final data = widget.qrData.data;
    final email = (data['email'] ?? '').toString();
    final subject = (data['subject'] ?? '').toString();
    final body = (data['body'] ?? '').toString();
    if (email.isEmpty) return;
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        if (subject.isNotEmpty) 'subject': subject,
        if (body.isNotEmpty) 'body': body,
      },
    );
    launchUrl(uri);
  }

  void _addContact() {
    _showSnackBar('Adding contact...');
  }

  void _addToCalendar() {
    _showSnackBar('Adding to calendar...');
  }

  void _markEventAsViewed() {
    _showSnackBar('Event marked as viewed!');
  }

  void _openUrl(String url) {
    if (url.isEmpty) return;
    Uri uri;
    try {
      uri = Uri.parse(url);
    } catch (_) {
      return;
    }
    if (!uri.hasScheme) {
      uri = Uri.parse('https://$url');
    }
    launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _openInMaps() {
    final data = widget.qrData.data;
    final lat = (data['latitude'] ?? '').toString();
    final lng = (data['longitude'] ?? '').toString();
    if (lat.isEmpty || lng.isEmpty) return;
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _validateAccess() {
    final code = (widget.qrData.data['code'] ?? '').toString();
    if (code.isEmpty) return;
    final result = AccessControlService.validateQRCode(code);
    final msg = result.isGranted ? 'Access granted' : 'Access denied';
    _showSnackBar('$msg: ${result.message}');
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.white.withOpacity(0.2),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
