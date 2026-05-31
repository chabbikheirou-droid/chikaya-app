import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import 'report_page.dart';
import 'my_reports_page.dart';
import 'announcements_page.dart';
import 'login_page.dart';

class HomePage extends StatelessWidget {
  final String username;
  final String userId;

  const HomePage({super.key, required this.username, required this.userId});

  Future<void> _logout(BuildContext context) async {
    await supabase.auth.signOut();
    if (!context.mounted) return;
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
            Image.asset('assets/logo.png', width: 32, height: 32),
            const SizedBox(width: 8),
            const Text('Chikaya'),
          ],
        ),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WelcomeCard(username: username),
              const SizedBox(height: 28),

              const Text(
                'What would you like to do?',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937)),
              ),
              const SizedBox(height: 14),

              // Report a problem
              _MenuCard(
                color: const Color(0xFF2563EB),
                icon: Icons.warning_amber_rounded,
                iconColor: const Color(0xFFFBBF24),
                iconBg: Colors.white.withValues(alpha: 0.2),
                title: 'Report a Problem',
                subtitle: 'Submit a new report',
                titleColor: Colors.white,
                subtitleColor: Colors.white70,
                arrowColor: Colors.white60,
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => ReportPage(
                            username: username, userId: userId))),
              ),
              const SizedBox(height: 14),

              // My Reports
              _MenuCard(
                color: Colors.white,
                icon: Icons.list_alt_rounded,
                iconColor: const Color(0xFF2563EB),
                iconBg: const Color(0xFFEFF6FF),
                title: 'My Reports',
                subtitle: 'Track your submitted reports',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => MyReportsPage(
                            username: username, userId: userId))),
              ),
              const SizedBox(height: 14),

              // Announcements
              _MenuCard(
                color: Colors.white,
                icon: Icons.campaign_rounded,
                iconColor: const Color(0xFFF59E0B),
                iconBg: const Color(0xFFFFF7ED),
                title: 'Announcements',
                subtitle: 'City news and announcements',
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => AnnouncementsPage(
                            username: username, userId: userId))),
              ),
              const SizedBox(height: 28),

              _QuickStats(userId: userId),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  final String username;
  const _WelcomeCard({required this.username});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(
              username.isNotEmpty ? username[0].toUpperCase() : 'U',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Welcome',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                Text(username,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('Citizen',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Color titleColor;
  final Color subtitleColor;
  final Color arrowColor;
  final VoidCallback onTap;

  const _MenuCard({
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.titleColor = const Color(0xFF1F2937),
    this.subtitleColor = const Color(0xFF6B7280),
    this.arrowColor = const Color(0xFF9CA3AF),
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: titleColor)),
                    const SizedBox(height: 3),
                    Text(subtitle,
                        style:
                            TextStyle(fontSize: 12, color: subtitleColor)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 15, color: arrowColor),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickStats extends StatefulWidget {
  final String userId;
  const _QuickStats({required this.userId});

  @override
  State<_QuickStats> createState() => _QuickStatsState();
}

class _QuickStatsState extends State<_QuickStats> {
  Map<String, int> _stats = {
    'pending': 0,
    'in_progress': 0,
    'verified': 0,
    'rejected': 0
  };
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final data = await supabase
          .from('reports')
          .select('status')
          .eq('user_id', widget.userId);

      int pending = 0, inProgress = 0, verified = 0, rejected = 0;
      for (final row in data) {
        switch (row['status']) {
          case 'pending': pending++; break;
          case 'in_progress': inProgress++; break;
          case 'verified': verified++; break;
          case 'rejected': rejected++; break;
        }
      }
      if (mounted) {
        setState(() {
          _stats = {
            'pending': pending,
            'in_progress': inProgress,
            'verified': verified,
            'rejected': rejected
          };
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('My Statistics',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2937))),
        const SizedBox(height: 12),
        Row(children: [
          _StatBox(
              label: 'Pending',
              count: _stats['pending']!,
              color: const Color(0xFF6B7280),
              bg: const Color(0xFFF3F4F6)),
          const SizedBox(width: 10),
          _StatBox(
              label: 'In Progress',
              count: _stats['in_progress']!,
              color: const Color(0xFFF59E0B),
              bg: const Color(0xFFFEF3C7)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _StatBox(
              label: 'Verified',
              count: _stats['verified']!,
              color: const Color(0xFF059669),
              bg: const Color(0xFFD1FAE5)),
          const SizedBox(width: 10),
          _StatBox(
              label: 'Rejected',
              count: _stats['rejected']!,
              color: const Color(0xFFDC2626),
              bg: const Color(0xFFFEE2E2)),
        ]),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color bg;
  const _StatBox(
      {required this.label,
      required this.count,
      required this.color,
      required this.bg});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Text(count.toString(),
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: color)),
            const SizedBox(width: 10),
            Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        color: color,
                        fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}