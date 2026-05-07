import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gitfit_admin/model/user_model.dart';
import 'package:gitfit_admin/presentation/super_admin/dashboard/dashboard_provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool _loading = true;
  String? _error;

  // ── Workout Activity ──────────────────────────────────────────
  int _workoutsTodayActive = 0;
  int _workoutsThisWeek = 0;
  int _workoutsAllTime = 0;
  List<_DayStat> _dailyWorkouts = [];

  // ── Feature usage (collection counts) ────────────────────────
  List<_ScreenStat> _featureUsage = [];

  // ── Screen-time (auto-hidden when empty) ─────────────────────
  List<_ScreenStat> _screenTimeSorted = [];
  List<_ScreenStat> _screenViewsSorted = [];
  double _avgSessionDuration = 0;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await Future.wait([
        _loadWorkoutStats(),
        _loadFeatureUsage(),
        _loadScreenAnalytics(),
      ]);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  // ── Workout Activity ──────────────────────────────────────────
  Future<void> _loadWorkoutStats() async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekAgo = now.subtract(const Duration(days: 7));

    final snap =
        await FirebaseFirestore.instance.collection('loggedWorkout').get();

    int allTime = snap.docs.length;
    int thisWeek = 0;
    final todayUids = <String>{};

    final perDay = <String, int>{};
    for (int i = 6; i >= 0; i--) {
      perDay[DateFormat('EEE').format(now.subtract(Duration(days: i)))] = 0;
    }

    for (final doc in snap.docs) {
      final data = doc.data();
      final raw = data['loggedAt'] ?? data['date'];
      DateTime? dt;
      if (raw is Timestamp) dt = raw.toDate();
      if (dt != null) {
        if (dt.isAfter(todayStart)) {
          final uid = data['userId'] as String?;
          if (uid != null) todayUids.add(uid);
        }
        if (dt.isAfter(weekAgo)) {
          thisWeek++;
          for (int i = 6; i >= 0; i--) {
            final day = now.subtract(Duration(days: i));
            final ds = DateTime(day.year, day.month, day.day);
            final de = ds.add(const Duration(days: 1));
            if (dt.isAfter(ds) && dt.isBefore(de)) {
              final key = DateFormat('EEE').format(day);
              perDay[key] = (perDay[key] ?? 0) + 1;
            }
          }
        }
      }
    }

    setState(() {
      _workoutsAllTime = allTime;
      _workoutsThisWeek = thisWeek;
      _workoutsTodayActive = todayUids.length;
      _dailyWorkouts =
          perDay.entries.map((e) => _DayStat(e.key, e.value)).toList();
    });
  }

  // ── Feature Usage ─────────────────────────────────────────────
  Future<void> _loadFeatureUsage() async {
    final collections = {
      'loggedWorkout': 'Workouts Logged',
      'recipes': 'Recipes',
      'Classes': 'Classes',
      'polls': 'Polls',
      'groups': 'Groups',
      'userRecipes': 'User Recipes',
      'usercoins': 'Rewards/Coins',
      'leads': 'Leads',
    };

    final counts = <_ScreenStat>[];
    for (final entry in collections.entries) {
      try {
        final agg = await FirebaseFirestore.instance
            .collection(entry.key)
            .count()
            .get();
        final c = agg.count ?? 0;
        if (c > 0) counts.add(_ScreenStat(entry.value, c));
      } catch (_) {}
    }

    counts.sort((a, b) => b.value.compareTo(a.value));
    setState(() => _featureUsage = counts);
  }

  // ── Screen-time analytics ─────────────────────────────────────
  Future<void> _loadScreenAnalytics() async {
    final timeSnap = await FirebaseFirestore.instance
        .collection('analytics_screen_time')
        .get();

    final Map<String, int> totals = {};
    int grandTotal = 0;
    for (final doc in timeSnap.docs) {
      final name = (doc.data()['screenName'] as String?) ?? 'Unknown';
      final dur = (doc.data()['duration'] as int?) ?? 0;
      totals[name] = (totals[name] ?? 0) + dur;
      grandTotal += dur;
    }
    _avgSessionDuration =
        timeSnap.docs.isNotEmpty ? grandTotal / timeSnap.docs.length : 0;

    final sortedTime = (totals.entries
            .map((e) => _ScreenStat(e.key, e.value))
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(10)
        .toList();

    final viewSnap = await FirebaseFirestore.instance
        .collection('analytics_screen_views')
        .get();
    final Map<String, int> vcounts = {};
    for (final doc in viewSnap.docs) {
      final name = (doc.data()['screenName'] as String?) ?? 'Unknown';
      vcounts[name] = (vcounts[name] ?? 0) + 1;
    }
    final sortedViews = (vcounts.entries
            .map((e) => _ScreenStat(e.key, e.value))
            .toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(10)
        .toList();

    setState(() {
      _screenTimeSorted = sortedTime;
      _screenViewsSorted = sortedViews;
    });
  }

  // ── Demographics from already-loaded users list ───────────────
  Map<String, Map<String, int>> _computeDemographics(List<UserModel> users) {
    final gender = <String, int>{};
    final role = <String, int>{};
    final city = <String, int>{};
    final dietary = <String, int>{};
    final ethnicity = <String, int>{};
    final occupation = <String, int>{};

    for (final u in users) {
      _incMap(gender, u.gender);
      _incMap(role, u.role);
      _incMap(city, u.city);
      _incMap(ethnicity, u.ethnicity);
      _incMap(occupation, u.occupation);
      for (final p in u.dietaryPreferences ?? []) {
        _incMap(dietary, p);
      }
    }

    // top 6 cities only
    final topCities = Map.fromEntries(
      (city.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
          .take(6),
    );

    return {
      'gender': gender,
      'role': role,
      'city': topCities,
      'dietary': dietary,
      'ethnicity': ethnicity,
      'occupation': occupation,
    };
  }

  void _incMap(Map<String, int> map, String? val) {
    final v = val?.trim();
    if (v == null || v.isEmpty) return;
    map[v] = (map[v] ?? 0) + 1;
  }

  // ─── Build ───────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Error loading analytics',
                style: GoogleFonts.poppins(fontSize: 18)),
            const SizedBox(height: 8),
            Text(_error!, style: GoogleFonts.inter(color: Colors.grey.shade600)),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _loadAll, child: const Text('Retry')),
          ],
        ),
      );
    }

    return Consumer<DashboardProvider>(
      builder: (context, provider, _) {
        final users = provider.users;
        final demo = _computeDemographics(users);

        return RefreshIndicator(
          onRefresh: _loadAll,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('Overview'),
                const SizedBox(height: 16),
                _buildSummaryCards(users.length),
                const SizedBox(height: 32),

                _sectionTitle('Workout Activity — Last 7 Days'),
                const SizedBox(height: 16),
                _buildBarChart(_dailyWorkouts, Colors.orange.shade400),
                const SizedBox(height: 32),

                _sectionTitle('User Demographics'),
                const SizedBox(height: 4),
                Text('Based on ${users.length} registered users',
                    style: GoogleFonts.inter(
                        fontSize: 13, color: Colors.grey.shade500)),
                const SizedBox(height: 16),
                LayoutBuilder(builder: (context, c) {
                  final wide = c.maxWidth > 800;
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: _buildDistributionCard('Gender',
                                demo['gender']!, Icons.people_alt_rounded, Colors.pink)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildDistributionCard('User Role',
                                demo['role']!, Icons.badge_rounded, Colors.indigo)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildDistributionCard('Top Cities',
                                demo['city']!, Icons.location_city_rounded, Colors.teal)),
                      ],
                    );
                  }
                  return Column(children: [
                    _buildDistributionCard('Gender', demo['gender']!,
                        Icons.people_alt_rounded, Colors.pink),
                    const SizedBox(height: 16),
                    _buildDistributionCard('User Role', demo['role']!,
                        Icons.badge_rounded, Colors.indigo),
                    const SizedBox(height: 16),
                    _buildDistributionCard('Top Cities', demo['city']!,
                        Icons.location_city_rounded, Colors.teal),
                  ]);
                }),
                const SizedBox(height: 16),
                LayoutBuilder(builder: (context, c) {
                  final wide = c.maxWidth > 800;
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                            child: _buildDistributionCard(
                                'Dietary Preferences',
                                demo['dietary']!,
                                Icons.restaurant_rounded,
                                Colors.green)),
                        const SizedBox(width: 16),
                        Expanded(
                            child: _buildDistributionCard('Ethnicity',
                                demo['ethnicity']!, Icons.flag_rounded, Colors.deepOrange)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildFeatureUsageCard()),
                      ],
                    );
                  }
                  return Column(children: [
                    _buildDistributionCard('Dietary Preferences',
                        demo['dietary']!, Icons.restaurant_rounded, Colors.green),
                    const SizedBox(height: 16),
                    _buildDistributionCard('Ethnicity', demo['ethnicity']!,
                        Icons.flag_rounded, Colors.deepOrange),
                    const SizedBox(height: 16),
                    _buildFeatureUsageCard(),
                  ]);
                }),
                const SizedBox(height: 32),

                // Screen-time — only shown when data exists
                if (_screenViewsSorted.isNotEmpty ||
                    _screenTimeSorted.isNotEmpty) ...[
                  _sectionTitle('Screen Activity (Live Tracking)'),
                  const SizedBox(height: 16),
                  LayoutBuilder(builder: (context, c) {
                    final wide = c.maxWidth > 800;
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _buildScreenTimeCard()),
                          const SizedBox(width: 24),
                          Expanded(child: _buildScreenViewsCard()),
                        ],
                      );
                    }
                    return Column(children: [
                      _buildScreenTimeCard(),
                      const SizedBox(height: 24),
                      _buildScreenViewsCard(),
                    ]);
                  }),
                  const SizedBox(height: 32),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Summary Cards ────────────────────────────────────────────

  Widget _buildSummaryCards(int totalUsers) {
    final cards = [
      _CardData('Total Users', '$totalUsers', Icons.group_rounded, Colors.blue),
      _CardData('Active Today', '$_workoutsTodayActive',
          Icons.directions_run_rounded, Colors.green),
      _CardData('Workouts This Week', '$_workoutsThisWeek',
          Icons.calendar_view_week_rounded, Colors.orange),
      _CardData('Total Workouts', '$_workoutsAllTime',
          Icons.fitness_center_rounded, Colors.purple),
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: cards.map(_buildSummaryCard).toList(),
    );
  }

  Widget _buildSummaryCard(_CardData d) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: d.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(d.icon, color: d.color, size: 22),
          ),
          const SizedBox(height: 16),
          Text(d.value,
              style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          const SizedBox(height: 4),
          Text(d.label,
              style:
                  GoogleFonts.inter(fontSize: 13, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  // ─── Bar Chart ───────────────────────────────────────────────

  Widget _buildBarChart(List<_DayStat> data, Color color) {
    final maxVal = data.fold(0, (m, d) => d.value > m ? d.value : m);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.map((stat) {
          final fraction = maxVal > 0 ? stat.value / maxVal : 0.0;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(stat.value.toString(),
                      style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87)),
                  const SizedBox(height: 4),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOut,
                    height: 100 * fraction + 4,
                    decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(6)),
                  ),
                  const SizedBox(height: 8),
                  Text(stat.label,
                      style: GoogleFonts.inter(
                          fontSize: 11, color: Colors.grey.shade600)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── Distribution Card ────────────────────────────────────────

  Widget _buildDistributionCard(
      String title, Map<String, int> data, IconData icon, Color color) {
    final sorted = data.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxVal = sorted.isEmpty ? 1 : sorted.first.value;
    final total = sorted.fold(0, (s, e) => s + e.value);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Text(title,
                style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 16),
          if (sorted.isEmpty)
            _emptyState('No data yet')
          else
            ...sorted.take(6).toList().asMap().entries.map((entry) {
              final i = entry.key;
              final e = entry.value;
              final pct = total > 0
                  ? (e.value / total * 100).toStringAsFixed(1)
                  : '0';
              return _buildHorizontalBar(
                rank: i + 1,
                label: e.key,
                sublabel: '$pct% (${e.value})',
                fraction: e.value / maxVal,
                color: _rankColor(i),
              );
            }),
        ],
      ),
    );
  }

  // ─── Feature Usage Card ───────────────────────────────────────

  Widget _buildFeatureUsageCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.bar_chart_rounded,
                size: 18, color: Colors.deepPurple),
            const SizedBox(width: 8),
            Text('Feature Usage',
                style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 4),
          Text('Total records per feature',
              style: GoogleFonts.inter(
                  fontSize: 12, color: Colors.grey.shade500)),
          const SizedBox(height: 16),
          if (_featureUsage.isEmpty)
            _emptyState('No data')
          else
            ..._featureUsage.asMap().entries.map((entry) {
              final i = entry.key;
              final stat = entry.value;
              final maxVal = _featureUsage.first.value;
              return _buildHorizontalBar(
                rank: i + 1,
                label: stat.name,
                sublabel: '${stat.value}',
                fraction: maxVal > 0 ? stat.value / maxVal : 0,
                color: _rankColor(i),
              );
            }),
        ],
      ),
    );
  }

  // ─── Screen Time Card ────────────────────────────────────────

  Widget _buildScreenTimeCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.hourglass_bottom_rounded,
                size: 20, color: Colors.deepOrange),
            const SizedBox(width: 8),
            Text('Top Screens by Time Spent',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 4),
          Text(
              'Avg session: ${(_avgSessionDuration / 60).toStringAsFixed(1)}m',
              style: GoogleFonts.inter(
                  fontSize: 12, color: Colors.grey.shade500)),
          const SizedBox(height: 20),
          ..._screenTimeSorted.asMap().entries.map((entry) {
            final i = entry.key;
            final stat = entry.value;
            final maxVal = _screenTimeSorted.first.value;
            final label = stat.value >= 3600
                ? '${(stat.value / 3600).toStringAsFixed(1)}h'
                : stat.value >= 60
                    ? '${(stat.value / 60).toStringAsFixed(1)}m'
                    : '${stat.value}s';
            return _buildHorizontalBar(
              rank: i + 1,
              label: stat.name,
              sublabel: label,
              fraction: maxVal > 0 ? stat.value / maxVal : 0,
              color: _rankColor(i),
            );
          }),
        ],
      ),
    );
  }

  // ─── Screen Views Card ───────────────────────────────────────

  Widget _buildScreenViewsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.touch_app_rounded,
                size: 20, color: Colors.indigo),
            const SizedBox(width: 8),
            Text('Most Visited Screens',
                style: GoogleFonts.poppins(
                    fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
          const SizedBox(height: 4),
          Text('Total navigation count per screen',
              style: GoogleFonts.inter(
                  fontSize: 12, color: Colors.grey.shade500)),
          const SizedBox(height: 20),
          ..._screenViewsSorted.asMap().entries.map((entry) {
            final i = entry.key;
            final stat = entry.value;
            final maxVal = _screenViewsSorted.first.value;
            return _buildHorizontalBar(
              rank: i + 1,
              label: stat.name,
              sublabel: '${stat.value} visits',
              fraction: maxVal > 0 ? stat.value / maxVal : 0,
              color: _rankColor(i),
            );
          }),
        ],
      ),
    );
  }

  // ─── Shared Widgets ──────────────────────────────────────────

  Widget _buildHorizontalBar({
    required int rank,
    required String label,
    required String sublabel,
    required double fraction,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6)),
                child: Text('$rank',
                    style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label,
                    style: GoogleFonts.inter(
                        fontSize: 13, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis),
              ),
              Text(sublabel,
                  style: GoogleFonts.inter(
                      fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.grey.shade100,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(text,
      style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.black87));

  Widget _emptyState(String message) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: Text(message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                  fontSize: 13, color: Colors.grey.shade400)),
        ),
      );

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      );

  Color _rankColor(int index) {
    const colors = [
      Colors.deepOrange,
      Colors.indigo,
      Colors.teal,
      Colors.purple,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.pink,
      Colors.cyan,
      Colors.brown,
    ];
    return colors[index % colors.length];
  }
}

// ─── Data models ─────────────────────────────────────────────

class _ScreenStat {
  final String name;
  final int value;
  const _ScreenStat(this.name, this.value);
}

class _DayStat {
  final String label;
  final int value;
  const _DayStat(this.label, this.value);
}

class _CardData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _CardData(this.label, this.value, this.icon, this.color);
}
