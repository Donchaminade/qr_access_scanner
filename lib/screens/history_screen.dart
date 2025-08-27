import 'package:flutter/material.dart';
import '../widgets/glass_morphism.dart';
import '../services/database_service.dart';
import '../services/ticket_service.dart';
import '../models/ticket.dart';
import 'ticket_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Ticket> _scanHistory = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();
  TicketType? _filterType;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    final userId = DatabaseService.getCurrentUserId();
    if (userId == null) {
      setState(() {
        _scanHistory = [];
        _loading = false;
      });
      return;
    }
    final tickets = TicketService.getUserScanHistory(userId);
    setState(() {
      _scanHistory = tickets;
      _loading = false;
    });
  }

  List<Ticket> get _filteredHistory {
    final query = _searchController.text.trim().toLowerCase();
    return _scanHistory.where((t) {
      final matchesType = _filterType == null || t.type == _filterType;
      if (!matchesType) return false;
      if (query.isEmpty) return true;
      final inTitle = t.title.toLowerCase().contains(query);
      final inDesc = (t.description ?? '').toLowerCase().contains(query);
      final inData = t.qrData.toLowerCase().contains(query);
      return inTitle || inDesc || inData;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.history, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Scan History',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  GlassCard(
                    padding: const EdgeInsets.all(8),
                    child: Icon(
                      Icons.filter_list,
                      color: Colors.white,
                      size: 20,
                    ),
                    onTap: () => _showFilterDialog(),
                  ),
                ],
              ),
            ),

            // Search & Filter
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Search scans',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.white.withOpacity(0.7),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.06),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip(null, 'All'),
                        const SizedBox(width: 8),
                        _buildFilterChip(TicketType.wifi, 'WiFi'),
                        const SizedBox(width: 8),
                        _buildFilterChip(TicketType.url, 'URL'),
                        const SizedBox(width: 8),
                        _buildFilterChip(TicketType.contact, 'Contact'),
                        const SizedBox(width: 8),
                        _buildFilterChip(TicketType.event, 'Event'),
                        const SizedBox(width: 8),
                        _buildFilterChip(TicketType.access, 'Access'),
                        const SizedBox(width: 8),
                        _buildFilterChip(TicketType.text, 'Text'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // History List
            Expanded(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : (_filteredHistory.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            color: Colors.white,
                            backgroundColor: Colors.black87,
                            onRefresh: () async {
                              _loadHistory();
                            },
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              itemCount: _filteredHistory.length,
                              itemBuilder: (context, index) {
                                final item = _filteredHistory[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: _buildHistoryItem(item),
                                );
                              },
                            ),
                          )),
            ),

            // Bottom spacing for navigation
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(TicketType? type, String label) {
    final bool selected = _filterType == type;
    return ChoiceChip(
      selected: selected,
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.black : Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      selectedColor: Colors.white,
      backgroundColor: Colors.white.withOpacity(0.15),
      shape: StadiumBorder(
        side: BorderSide(color: Colors.white.withOpacity(0.3)),
      ),
      onSelected: (_) {
        setState(() {
          _filterType = type;
        });
      },
    );
  }

  Widget _buildHistoryItem(Ticket item) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => TicketDetailScreen(ticket: item)),
        );
      },
      child: Row(
        children: [
          // Icon container
          GlassMorphism(
            borderRadius: 12,
            padding: const EdgeInsets.all(12),
            opacity: 0.3,
            color: _getTicketTypeColor(item.type).withOpacity(0.3),
            border: Border.all(
              color: _getTicketTypeColor(item.type).withOpacity(0.5),
              width: 1,
            ),
            child: Icon(
              _getTicketTypeIcon(item.type),
              color: Colors.white,
              size: 24,
            ),
          ),

          const SizedBox(width: 16),

          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description ?? item.qrData,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  _formatTimestamp(item.scannedAt ?? item.createdAt),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Type badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getTicketTypeColor(item.type).withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getTicketTypeColor(item.type).withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Text(
              _getTicketTypeLabel(item.type),
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlassMorphism(
              borderRadius: 40,
              padding: const EdgeInsets.all(30),
              opacity: 0.2,
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 2,
              ),
              child: Icon(
                Icons.history,
                size: 60,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No Scan History',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start scanning QR codes to see your history here',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showHistoryDetails(Ticket item) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism(
          borderRadius: 20,
          padding: const EdgeInsets.all(24),
          blur: 20,
          opacity: 0.2,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(
                    _getTicketTypeIcon(item.type),
                    color: _getTicketTypeColor(item.type),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.title,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(Icons.close, color: Colors.white, size: 24),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Text(
                  item.qrData,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Scanned on ${_formatTimestamp(item.scannedAt ?? item.createdAt)}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: GlassButton(
                      text: 'Copy',
                      onPressed: () {
                        // Copy to clipboard
                        Navigator.of(context).pop();
                      },
                      icon: Icons.copy,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassButton(
                      text: 'Share',
                      onPressed: () {
                        // Share functionality
                        Navigator.of(context).pop();
                      },
                      icon: Icons.share,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFilterDialog() {
    // Filter functionality can be implemented here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Filter options coming soon!'),
        backgroundColor: Colors.white.withOpacity(0.2),
      ),
    );
  }

  // Old QRType helpers removed (no longer used)

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}

class ScanHistoryItem {
  final QRType type;
  final String title;
  final String subtitle;
  final String data;
  final DateTime timestamp;
  final IconData icon;

  ScanHistoryItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.data,
    required this.timestamp,
    required this.icon,
  });
}

enum QRType { wifi, event, url, text, access }

// Helpers for TicketType mapping (UI colors/labels/icons)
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
