import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/database_service.dart';
import '../theme.dart';
import '../widgets/stat_card.dart';
import 'vendor_search_screen.dart';
import 'tax_type_selection_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _syncing = false;
  bool _synced = false;
  int _pendingCount = 3;

  Future<void> _onSync() async {
    if (_syncing) return;
    setState(() => _syncing = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _syncing = false;
      _synced = true;
      _pendingCount = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final db = context.watch<DatabaseService>();
    final dash = db.getDashboard();
    final daily = (dash['dailyCollection'] as num?)?.toDouble() ?? 2450.0;
    final count = dash['collectedCount'] as int? ?? 12;
     // Simple proportions for bar visuals
    const todaysFinesAmount = 370.0;
    const pendingAmount = 1520.0;
    final totalForBars = (daily + todaysFinesAmount + pendingAmount).clamp(1.0, double.infinity);
    final dailyRatio = daily / totalForBars;
    final finesRatio = todaysFinesAmount / totalForBars;
    final pendingRatio = pendingAmount / totalForBars;
    final formatter = NumberFormat.currency(locale: 'en_GH', symbol: 'GH¢');

    return Scaffold(
      backgroundColor: AppTheme.surfaceLight,
      body: Stack(
        children: [
          // Purple gradient header (full-width)
          Container(
            height: 200,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryPurpleGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // App bar row over gradient
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 26),
                          onPressed: () {},
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Today: ${formatter.format(daily)}',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                    ),
                              ),
                              Text(
                                'Kwame Mensah · Officer',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Officer',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Main content card (location + quick actions)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.cardWhite,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Location + sync pill
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentGreen.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(Icons.location_on_rounded, color: AppTheme.accentGreen, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Makola Market',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              color: Colors.black87,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      Text(
                                        'Accra Central District',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: Colors.grey.shade600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: (_synced ? AppTheme.accentGreen : Colors.orange)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _synced ? Icons.check_circle_rounded : Icons.sync_rounded,
                                        size: 16,
                                        color: _synced ? AppTheme.accentGreen : Colors.orange,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _synced ? 'Synced' : 'Pending sync',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: _synced ? AppTheme.accentGreen : Colors.orange,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Quick actions grid
                            GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              mainAxisSpacing: 14,
                              crossAxisSpacing: 14,
                              childAspectRatio: 1.15,
                              children: [
                                _ActionCard(
                                  title: 'Collect Tax',
                                  icon: Icons.account_balance_wallet_rounded,
                                  color: AppTheme.accentGreen,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => const TaxTypeSelectionScreen(),
                                      ),
                                    );
                                  },
                                ),
                                _ActionCard(
                                  title: 'Issue Fine',
                                  icon: Icons.warning_amber_rounded,
                                  color: AppTheme.accentOrange,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const VendorSearchScreen(mode: VendorSearchMode.fine),
                                      ),
                                    );
                                  },
                                ),
                                _ActionCard(
                                  title: 'Search Vendor',
                                  icon: Icons.search_rounded,
                                  color: AppTheme.accentTeal,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const VendorSearchScreen(mode: VendorSearchMode.vendorTax),
                                      ),
                                    );
                                  },
                                ),
                                _ActionCard(
                                  title: 'Pending Sync',
                                  icon: Icons.sync_rounded,
                                  color: AppTheme.accentBlue,
                                  badge: _pendingCount > 0 ? _pendingCount.toString() : null,
                                  onTap: _onSync,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                // Today's overview section
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "Today's overview",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.black87,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      StatCard(
                        title: "Today's Collections",
                        value: formatter.format(daily),
                        subtitle: '$count Transactions',
                        icon: Icons.account_balance_wallet_rounded,
                        iconColor: AppTheme.accentGreen,
                        progress: dailyRatio,
                        barColor: AppTheme.accentGreen,
                      ),
                      const SizedBox(height: 12),
                      StatCard(
                        title: "Today's Fines",
                        value: formatter.format(370),
                        subtitle: '5 Fines',
                        icon: Icons.warning_amber_rounded,
                        iconColor: AppTheme.accentOrange,
                        progress: finesRatio,
                        barColor: AppTheme.accentOrange,
                      ),
                      const SizedBox(height: 12),
                      StatCard(
                        title: 'Pending Transactions',
                        value: formatter.format(1520),
                        subtitle: '$_pendingCount Pending',
                        icon: Icons.sync_rounded,
                        iconColor: AppTheme.accentBlue,
                        progress: pendingRatio,
                        barColor: AppTheme.accentBlue,
                      ),
                      const SizedBox(height: 32),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final String? badge;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              if (badge != null)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accentPink,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
