import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../main.dart';

class ReportDetailsPage extends StatefulWidget {
  final Map<String, dynamic> report;
  final String username;
  final String userId;
  final bool isAdmin;

  const ReportDetailsPage({
    super.key,
    required this.report,
    required this.username,
    required this.userId,
    required this.isAdmin,
  });

  @override
  State<ReportDetailsPage> createState() => _ReportDetailsPageState();
}

class _ReportDetailsPageState extends State<ReportDetailsPage> {
  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.report['status'] ?? 'pending';
  }

  Future<void> _updateStatus(String newStatus) async {
    try {
      await supabase
          .from('reports')
          .update({'status': newStatus})
          .eq('id', widget.report['id']);
      setState(() => _currentStatus = newStatus);
      _showMsg('Status updated: ${_statusLabel(newStatus)}');
    } catch (e) {
      _showMsg('Error: $e', isError: true);
    }
  }

  void _showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.redAccent : const Color(0xFF059669),
      behavior: SnackBarBehavior.floating,
    ));
  }

  String _statusLabel(String s) {
    switch (s) {
      case 'verified': return 'Verified';
      case 'in_progress': return 'In Progress';
      case 'rejected': return 'Rejected';
      default: return 'Pending';
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'verified': return const Color(0xFF059669);
      case 'in_progress': return const Color(0xFFF59E0B);
      case 'rejected': return const Color(0xFFDC2626);
      default: return const Color(0xFF6B7280);
    }
  }

  Color _statusBg(String s) {
    switch (s) {
      case 'verified': return const Color(0xFFD1FAE5);
      case 'in_progress': return const Color(0xFFFEF3C7);
      case 'rejected': return const Color(0xFFFEE2E2);
      default: return const Color(0xFFF3F4F6);
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'verified': return Icons.check_circle;
      case 'in_progress': return Icons.pending;
      case 'rejected': return Icons.cancel;
      default: return Icons.hourglass_empty;
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = widget.report['image_url'] ?? '';
    final lat = widget.report['latitude'];
    final lon = widget.report['longitude'];
    final date = widget.report['created_at'] != null
        ? widget.report['created_at'].toString().substring(0, 10)
        : '';

    return Scaffold(
      appBar: AppBar(title: const Text('Report Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      height: 220, width: double.infinity, fit: BoxFit.cover,
                      placeholder: (_, __) => Container(height: 220, color: const Color(0xFFF3F4F6),
                          child: const Center(child: CircularProgressIndicator())),
                      errorWidget: (_, __, ___) => Container(height: 220, color: const Color(0xFFF3F4F6),
                          child: const Icon(Icons.broken_image, size: 60, color: Colors.grey)),
                    )
                  : Container(
                      height: 180, color: const Color(0xFFE5E7EB),
                      child: const Center(child: Icon(Icons.image_not_supported, size: 60, color: Colors.grey))),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge statut
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: _statusBg(_currentStatus),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _statusColor(_currentStatus).withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_statusIcon(_currentStatus), size: 16, color: _statusColor(_currentStatus)),
                          const SizedBox(width: 6),
                          Text(_statusLabel(_currentStatus),
                              style: TextStyle(color: _statusColor(_currentStatus),
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    _InfoRow('Type', widget.report['title'] ?? ''),
                    const Divider(height: 24),
                    _InfoRow('Description', widget.report['description'] ?? ''),
                    const Divider(height: 24),
                    _InfoRow('Reported by', widget.report['username'] ?? ''),
                    if (date.isNotEmpty) ...[
                      const Divider(height: 24),
                      _InfoRowIcon('Date', date, Icons.calendar_today_outlined),
                    ],
                    if (lat != null && lon != null) ...[
                      const Divider(height: 24),
                      _InfoRowIcon('GPS Position',
                          '${(lat as double).toStringAsFixed(4)}, ${(lon as double).toStringAsFixed(4)}',
                          Icons.location_on_outlined),
                    ],

                    // Boutons admin
                    if (widget.isAdmin) ...[
                      const SizedBox(height: 28),
                      const Text('Admin Actions',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                      const SizedBox(height: 12),
                      _StatusButton(
                        label: 'Verify',
                        icon: Icons.verified_outlined,
                        color: const Color(0xFF059669),
                        enabled: _currentStatus != 'verified',
                        onTap: () => _updateStatus('verified'),
                      ),
                      const SizedBox(height: 10),
                      _StatusButton(
                        label: 'Mark In Progress',
                        icon: Icons.pending_outlined,
                        color: const Color(0xFF2563EB),
                        enabled: _currentStatus != 'in_progress',
                        onTap: () => _updateStatus('in_progress'),
                      ),
                      const SizedBox(height: 10),
                      _StatusButton(
                        label: 'Reject',
                        icon: Icons.cancel_outlined,
                        color: const Color(0xFFDC2626),
                        enabled: _currentStatus != 'rejected',
                        onTap: () => _updateStatus('rejected'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 120,
            child: Text('$label :',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF374151)))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 14, color: Color(0xFF4B5563)))),
      ],
    );
  }
}

class _InfoRowIcon extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _InfoRowIcon(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 120,
            child: Text('$label :',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF374151)))),
        Icon(icon, size: 16, color: const Color(0xFF6B7280)),
        const SizedBox(width: 6),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 14, color: Color(0xFF4B5563)))),
      ],
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label, required this.icon,
    required this.color, required this.enabled, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: Icon(icon),
        label: Text(label),
        onPressed: enabled ? onTap : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? color : Colors.grey[300],
          foregroundColor: enabled ? Colors.white : Colors.grey,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}