import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/analytics_model.dart';
import '../../auth/providers/auth_provider.dart';

/// Fetches analytics data for the current user.
final analyticsDataProvider = FutureProvider<AnalyticsData>((ref) async {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) async {
      if (user == null) return AnalyticsData.empty();
      final db = ref.watch(firestoreServiceProvider);
      final raw = await db.getAnalytics(user.uid);
      final events = raw.map((m) => AnalyticsModel.fromMap(m)).toList();
      return AnalyticsData.fromEvents(events);
    },
    loading: () => AnalyticsData.empty(),
    error: (_, __) => AnalyticsData.empty(),
  );
});

/// Aggregated analytics data.
class AnalyticsData {
  final int totalClicks;
  final int totalViews;
  final Map<String, int> topLinks;
  final Map<String, int> devices;
  final Map<String, int> countries;
  final List<DailyCount> weeklyData;

  const AnalyticsData({
    this.totalClicks = 0,
    this.totalViews = 0,
    this.topLinks = const {},
    this.devices = const {},
    this.countries = const {},
    this.weeklyData = const [],
  });

  factory AnalyticsData.empty() => const AnalyticsData();

  factory AnalyticsData.fromEvents(List<AnalyticsModel> events) {
    final topLinks = <String, int>{};
    final devices = <String, int>{};
    final countries = <String, int>{};
    final dailyCounts = <String, int>{};

    for (final e in events) {
      if (e.clickedLinkId.isNotEmpty) {
        topLinks[e.clickedLinkId] = (topLinks[e.clickedLinkId] ?? 0) + 1;
      }
      devices[e.device] = (devices[e.device] ?? 0) + 1;
      countries[e.country] = (countries[e.country] ?? 0) + 1;

      final dayKey = '${e.timestamp.year}-${e.timestamp.month.toString().padLeft(2, '0')}-${e.timestamp.day.toString().padLeft(2, '0')}';
      dailyCounts[dayKey] = (dailyCounts[dayKey] ?? 0) + 1;
    }

    // Build last 7 days data
    final now = DateTime.now();
    final weeklyData = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final key = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      return DailyCount(date: day, count: dailyCounts[key] ?? 0);
    });

    return AnalyticsData(
      totalClicks: events.where((e) => e.clickedLinkId.isNotEmpty).length,
      totalViews: events.length,
      topLinks: topLinks,
      devices: devices,
      countries: countries,
      weeklyData: weeklyData,
    );
  }
}

class DailyCount {
  final DateTime date;
  final int count;

  const DailyCount({required this.date, required this.count});
}
