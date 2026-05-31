import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import 'login_page.dart';
import 'report_details.dart';

class AdminDashboard extends StatefulWidget {
  final String username;
  final String userId;

  const AdminDashboard({super.key, required this.username, required this.userId});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.admin_panel_settings, size: 20),
            const SizedBox(width: 6),
            Text('Hello, ${widget.username}'),
          ],
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.report_problem_outlined), text: 'Reports'),
            Tab(icon: Icon(Icons.campaign_outlined), text: 'Announcements'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ReportsTab(username: widget.username, userId: widget.userId),
          _AnnouncementsTab(username: widget.username, userId: widget.userId),
        ],
      ),
    );
  }
}

class _ReportsTab extends StatefulWidget {
  final String username;
  final String userId;
  const _ReportsTab({required this.username, required this.userId});

  @override
  State<_ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<_ReportsTab> {
  List<Map<String, dynamic>> _reports = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _loading = true);
    try {
      final data = await supabase
          .from('reports')
          .select()
          .order('created_at', ascending: false);
      if (mounted) {
        setState(() {
          _reports = List<Map<String, dynamic>>.from(data);
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _updateStatus(String id, String status) async {
    await supabase.from('reports').update({'status': status}).eq('id', id);
    _loadReports();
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

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    int pending = _reports.where((r) => r['status'] == 'pending').length;
    int inProgress = _reports.where((r) => r['status'] == 'in_progress').length;
    int verified = _reports.where((r) => r['status'] == 'verified').length;

    return Column(
      children: [
        // Stats bar
        Container(
          color: const Color(0xFF2563EB),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Row(
            children: [
              _StatChip('Total', _reports.length, Colors.white, const Color(0xFF1E40AF)),
              const SizedBox(width: 8),
              _StatChip('Pending', pending, const Color(0xFF6B7280), const Color(0xFFF3F4F6)),
              const SizedBox(width: 8),
              _StatChip('In Progress', inProgress, const Color(0xFFF59E0B), const Color(0xFFFEF3C7)),
              const SizedBox(width: 8),
              _StatChip('Verified', verified, const Color(0xFF059669), const Color(0xFFD1FAE5)),
            ],
          ),
        ),

        Expanded(
          child: _reports.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text('No reports yet', style: TextStyle(color: Colors.grey[500])),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadReports,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _reports.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final report = _reports[index];
                      final status = report['status'] ?? 'pending';
                      final imageUrl = report['image_url'] ?? '';

                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        elevation: 2,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReportDetailsPage(
                                  report: report,
                                  username: widget.username,
                                  userId: widget.userId,
                                  isAdmin: true,
                                ),
                              ),
                            );
                            _loadReports();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: imageUrl.isNotEmpty
                                          ? CachedNetworkImage(
                                              imageUrl: imageUrl,
                                              width: 70, height: 70, fit: BoxFit.cover,
                                              errorWidget: (_, __, ___) => Container(
                                                width: 70, height: 70,
                                                color: const Color(0xFFF3F4F6),
                                                child: const Icon(Icons.broken_image, color: Colors.grey),
                                              ),
                                            )
                                          : Container(
                                              width: 70, height: 70,
                                              color: const Color(0xFFF3F4F6),
                                              child: const Icon(Icons.image_not_supported, color: Colors.grey),
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(report['title'] ?? '',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                  color: Color(0xFF1F2937))),
                                          const SizedBox(height: 4),
                                          Text(report['description'] ?? '',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontSize: 12, color: Color(0xFF6B7280))),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              const Icon(Icons.person_outline,
                                                  size: 14, color: Color(0xFF9CA3AF)),
                                              const SizedBox(width: 4),
                                              Text(report['username'] ?? '',
                                                  style: const TextStyle(
                                                      fontSize: 12, color: Color(0xFF9CA3AF))),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _statusBg(status),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(_statusLabel(status),
                                          style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: _statusColor(status))),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                const Divider(height: 1),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    _ActionBtn('Verify', const Color(0xFF059669),
                                        const Color(0xFFD1FAE5),
                                        status != 'verified',
                                        () => _updateStatus(report['id'], 'verified')),
                                    const SizedBox(width: 8),
                                    _ActionBtn('In Progress', const Color(0xFFF59E0B),
                                        const Color(0xFFFEF3C7),
                                        status != 'in_progress',
                                        () => _updateStatus(report['id'], 'in_progress')),
                                    const SizedBox(width: 8),
                                    _ActionBtn('Reject', const Color(0xFFDC2626),
                                        const Color(0xFFFEE2E2),
                                        status != 'rejected',
                                        () => _updateStatus(report['id'], 'rejected')),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

Widget _StatChip(String label, int count, Color textColor, Color bg) {
  return Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
          color: bg, borderRadius: BorderRadius.circular(10)),
      child: Column(
        children: [
          Text(count.toString(),
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor)),
          Text(label,
              style: TextStyle(fontSize: 10, color: textColor),
              textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

Widget _ActionBtn(String label, Color color, Color bg, bool enabled,
    VoidCallback onTap) {
  return Expanded(
    child: GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: enabled ? bg : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: enabled
                  ? color.withValues(alpha: 0.4)
                  : Colors.grey[300]!),
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: enabled ? color : Colors.grey[400])),
      ),
    ),
  );
}

class _AnnouncementsTab extends StatefulWidget {
  final String username;
  final String userId;
  const _AnnouncementsTab({required this.username, required this.userId});

  @override
  State<_AnnouncementsTab> createState() => _AnnouncementsTabState();
}

class _AnnouncementsTabState extends State<_AnnouncementsTab> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _isSaving = false;
  List<Map<String, dynamic>> _announcements = [];

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    try {
      final data = await supabase
          .from('announcements')
          .select()
          .order('created_at', ascending: false);
      if (mounted) {
        setState(() =>
            _announcements = List<Map<String, dynamic>>.from(data));
      }
    } catch (_) {}
  }

  Future<void> _addAnnouncement() async {
    if (_titleController.text.trim().isEmpty ||
        _contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please fill in all fields'),
        backgroundColor: Colors.redAccent,
      ));
      return;
    }
    setState(() => _isSaving = true);
    try {
      await supabase.from('announcements').insert({
        'title': _titleController.text.trim(),
        'content': _contentController.text.trim(),
        'admin_id': widget.userId,
        'admin_name': widget.username,
      });
      _titleController.clear();
      _contentController.clear();
      await _loadAnnouncements();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Announcement published!'),
          backgroundColor: Color(0xFF059669),
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _deleteAnnouncement(String id) async {
    await supabase.from('announcements').delete().eq('id', id);
    _loadAnnouncements();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Form
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('New Announcement',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937))),
                const SizedBox(height: 14),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    prefixIcon:
                        Icon(Icons.title, color: Color(0xFF2563EB)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _contentController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Content',
                    prefixIcon: Icon(Icons.message_outlined,
                        color: Color(0xFF2563EB)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.send),
                    label: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : const Text('Publish Announcement'),
                    onPressed: _isSaving ? null : _addAnnouncement,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text('Published Announcements',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937))),
          const SizedBox(height: 12),

          if (_announcements.isEmpty)
            Center(
              child: Text('No announcements yet',
                  style: TextStyle(color: Colors.grey[500])),
            )
          else
            ...(_announcements.map((ann) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(12),
                      border:
                          Border.all(color: const Color(0xFFBFD4FF)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.campaign,
                            color: Color(0xFF2563EB), size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ann['title'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1E3A5F))),
                              const SizedBox(height: 4),
                              Text(ann['content'] ?? '',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF4B5563))),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent, size: 20),
                          onPressed: () =>
                              _deleteAnnouncement(ann['id']),
                        ),
                      ],
                    ),
                  ),
                ))),
        ],
      ),
    );
  }
}