import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../models/ticket.dart';
import '../widgets/glass_morphism.dart';
import '../services/ticket_service.dart';

class TicketDetailScreen extends StatelessWidget {
  final Ticket ticket;

  const TicketDetailScreen({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final color = _getTicketTypeColor(ticket.type);
    final icon = _getTicketTypeIcon(ticket.type);
    final label = _getTicketTypeLabel(ticket.type);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Ticket Details', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    GlassMorphism(
                      borderRadius: 12,
                      padding: const EdgeInsets.all(12),
                      opacity: 0.3,
                      color: color.withOpacity(0.3),
                      border: Border.all(color: color.withOpacity(0.5), width: 1),
                      child: Icon(icon, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ticket.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: color.withOpacity(0.5), width: 1),
                            ),
                            child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _infoRow(Icons.access_time, 'Created', _formatDate(ticket.createdAt)),
                    if (ticket.scannedAt != null)
                      _infoRow(Icons.qr_code, 'Last Scan', _formatDate(ticket.scannedAt!)),
                    _infoRow(Icons.flag, 'Status', ticket.statusDisplayName),
                    _infoRow(Icons.location_on, 'Location', ticket.location ?? '-'),
                    _infoRow(Icons.repeat, 'Scan count', '${ticket.scanCount}'),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Data', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                      ),
                      child: Text(ticket.qrData, style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 14)),
                    ),
                    if ((ticket.description ?? '').isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _infoRow(Icons.description, 'Description', ticket.description ?? ''),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 20),

              _buildActions(context, ticket),

              const SizedBox(height: 20),

              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Manage', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Row(
                      children: _withSpacing([
                        Expanded(
                          child: GlassButton(
                            text: 'Edit',
                            icon: Icons.edit,
                            onPressed: () => _showEditDialog(context, ticket),
                          ),
                        ),
                        Expanded(
                          child: GlassButton(
                            text: ticket.status == TicketStatus.used ? 'Mark Active' : 'Mark Used',
                            icon: Icons.verified,
                            onPressed: () => _toggleUsedStatus(context, ticket),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: _withSpacing([
                        Expanded(
                          child: GlassButton(
                            text: 'Archive',
                            icon: Icons.archive,
                            onPressed: () => _archiveTicket(context, ticket),
                          ),
                        ),
                        Expanded(
                          child: GlassButton(
                            text: 'Delete',
                            icon: Icons.delete,
                            color: Colors.red,
                            onPressed: () => _deleteTicket(context, ticket),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    GlassButton(
                      text: 'Share',
                      icon: Icons.share,
                      onPressed: () => Share.share(ticket.qrData, subject: ticket.title),
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.8), size: 18),
          const SizedBox(width: 8),
          Text('$label:', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty ? '-' : value,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context, Ticket t) {
    final List<Widget> actions = [];
    void add(String text, IconData icon, VoidCallback onTap, {Color? color}) {
      actions.add(
        Expanded(
          child: GlassButton(text: text, onPressed: onTap, icon: icon, color: color?.withOpacity(0.3)),
        ),
      );
    }

    switch (t.type) {
      case TicketType.url:
        add('Open', Icons.open_in_new, () => _openUrl(t.qrData));
        add('Copy', Icons.copy, () => _copy(context, t.qrData));
        break;
      case TicketType.phone:
        add('Call', Icons.call, () => _call(t.metadata?['phone'] ?? t.qrData));
        add('SMS', Icons.sms, () => _sms(t.metadata?['phone'] ?? t.qrData));
        break;
      case TicketType.sms:
        add('Send SMS', Icons.sms, () => _sms(t.metadata?['phone'] ?? '', t.metadata?['message'] ?? ''));
        add('Copy', Icons.copy, () => _copy(context, t.qrData));
        break;
      case TicketType.email:
        add('Email', Icons.email, () => _email(t.metadata?['email'] ?? ''));
        add('Copy', Icons.copy, () => _copy(context, t.qrData));
        break;
      case TicketType.location:
        final lat = (t.metadata?['latitude'] ?? '').toString();
        final lng = (t.metadata?['longitude'] ?? '').toString();
        add('Maps', Icons.map, () => _maps(lat, lng));
        add('Copy', Icons.copy, () => _copy(context, t.qrData));
        break;
      case TicketType.wifi:
      case TicketType.contact:
      case TicketType.event:
      case TicketType.access:
      case TicketType.text:
        add('Copy', Icons.copy, () => _copy(context, t.qrData));
        break;
    }

    return Row(children: _withSpacing(actions));
  }

  List<Widget> _withSpacing(List<Widget> children) {
    final spaced = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      spaced.add(children[i]);
      if (i != children.length - 1) spaced.add(const SizedBox(width: 12));
    }
    return spaced;
  }

  void _copy(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const Text('Copied to clipboard'), backgroundColor: Colors.white.withOpacity(0.2)),
    );
  }

  Future<void> _toggleUsedStatus(BuildContext context, Ticket t) async {
    final newStatus = t.status == TicketStatus.used ? TicketStatus.active : TicketStatus.used;
    final ok = await TicketService.updateTicketStatus(t.id, newStatus);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated to ${_statusLabel(newStatus)}')),
      );
    }
  }

  Future<void> _archiveTicket(BuildContext context, Ticket t) async {
    final ok = await TicketService.updateTicketStatus(t.id, TicketStatus.archived);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ticket archived')),
      );
    }
  }

  Future<void> _deleteTicket(BuildContext context, Ticket t) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete ticket?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true) return;
    final ok = await TicketService.deleteTicket(t.id);
    if (ok) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ticket deleted')),
      );
    }
  }

  Future<void> _showEditDialog(BuildContext context, Ticket t) async {
    final titleCtrl = TextEditingController(text: t.title);
    final descCtrl = TextEditingController(text: t.description ?? '');
    final locCtrl = TextEditingController(text: t.location ?? '');
    TicketStatus status = t.status;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit ticket'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
              TextField(controller: locCtrl, decoration: const InputDecoration(labelText: 'Location')),
              const SizedBox(height: 8),
              DropdownButtonFormField<TicketStatus>(
                value: status,
                items: TicketStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(_statusLabel(s)))).toList(),
                onChanged: (s) => status = s ?? status,
                decoration: const InputDecoration(labelText: 'Status'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Save')),
        ],
      ),
    );

    if (saved == true) {
      final res = await TicketService.updateTicket(
        ticketId: t.id,
        title: titleCtrl.text.trim().isEmpty ? t.title : titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        status: status,
        location: locCtrl.text.trim().isEmpty ? null : locCtrl.text.trim(),
      );
      if (res.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ticket updated')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.error ?? 'Update failed')),
        );
      }
    }
  }

  String _statusLabel(TicketStatus s) {
    switch (s) {
      case TicketStatus.active:
        return 'Active';
      case TicketStatus.used:
        return 'Used';
      case TicketStatus.expired:
        return 'Expired';
      case TicketStatus.archived:
        return 'Archived';
    }
  }

  Future<void> _openUrl(String url) async {
    if (url.isEmpty) return;
    Uri uri;
    try {
      uri = Uri.parse(url);
    } catch (_) {
      return;
    }
    if (!uri.hasScheme) uri = Uri.parse('https://$url');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _call(String phone) async {
    if (phone.isEmpty) return;
    await launchUrl(Uri(scheme: 'tel', path: phone));
  }

  Future<void> _sms(String phone, [String body = '']) async {
    if (phone.isEmpty) return;
    final uri = Uri(scheme: 'sms', path: phone, queryParameters: {if (body.isNotEmpty) 'body': body});
    await launchUrl(uri);
  }

  Future<void> _email(String email) async {
    if (email.isEmpty) return;
    await launchUrl(Uri(scheme: 'mailto', path: email));
  }

  Future<void> _maps(String lat, String lng) async {
    if (lat.isEmpty || lng.isEmpty) return;
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Color _getTicketTypeColor(TicketType type) {
    switch (type) {
      case TicketType.wifi:
        return Colors.blue;
      case TicketType.contact:
        return Colors.teal;
      case TicketType.event:
        return Colors.green;
      case TicketType.url:
        return Colors.orange;
      case TicketType.email:
        return Colors.red;
      case TicketType.phone:
        return Colors.cyan;
      case TicketType.sms:
        return Colors.indigo;
      case TicketType.location:
        return Colors.pink;
      case TicketType.access:
        return Colors.amber;
      case TicketType.text:
        return Colors.purple;
    }
  }

  String _getTicketTypeLabel(TicketType type) {
    switch (type) {
      case TicketType.wifi:
        return 'WiFi';
      case TicketType.contact:
        return 'Contact';
      case TicketType.event:
        return 'Event';
      case TicketType.url:
        return 'URL';
      case TicketType.email:
        return 'Email';
      case TicketType.phone:
        return 'Phone';
      case TicketType.sms:
        return 'SMS';
      case TicketType.location:
        return 'Location';
      case TicketType.access:
        return 'Access';
      case TicketType.text:
        return 'Text';
    }
  }

  IconData _getTicketTypeIcon(TicketType type) {
    switch (type) {
      case TicketType.wifi:
        return Icons.wifi;
      case TicketType.contact:
        return Icons.person;
      case TicketType.event:
        return Icons.event;
      case TicketType.url:
        return Icons.link;
      case TicketType.email:
        return Icons.email;
      case TicketType.phone:
        return Icons.phone;
      case TicketType.sms:
        return Icons.sms;
      case TicketType.location:
        return Icons.location_on;
      case TicketType.access:
        return Icons.badge;
      case TicketType.text:
        return Icons.text_fields;
    }
  }
}


