import 'package:flutter/material.dart';
import 'package:kiyo_safe_step/theme/kiyo_theme.dart';
import 'package:kiyo_safe_step/services/summary_service.dart';

class DailyPulseCard extends StatefulWidget {
  const DailyPulseCard({super.key});

  @override
  State<DailyPulseCard> createState() => _DailyPulseCardState();
}

class _DailyPulseCardState extends State<DailyPulseCard> {
  final _summaryService = SummaryService();
  Map<String, dynamic>? _latestSummary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    setState(() => _loading = true);
    
    // Check for latest summary
    var summary = await _summaryService.getLatestSummary();
    
    // If no summary was found, OR it's not today's summary, trigger generation
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    bool needsGeneration = false;
    if (summary == null) {
      needsGeneration = true;
    } else {
      final createdAt = DateTime.parse(summary['created_at']).toLocal();
      final summaryDate = DateTime(createdAt.year, createdAt.month, createdAt.day);
      if (summaryDate.isBefore(today)) {
        needsGeneration = true;
      }
    }

    if (needsGeneration) {
      await _summaryService.generateDailySummary();
      summary = await _summaryService.getLatestSummary();
    }

    if (mounted) {
      setState(() {
        _latestSummary = summary;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator(color: KiyoTheme.safetyYellow)),
      );
    }

    final content = _latestSummary?['content'] ?? "Kiyo is learning your routine. Use our voice chat to help me get to know you!";
    final healthScore = _latestSummary?['health_score'] as int? ?? 0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF002B57), // Deep navy from our theme
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: KiyoTheme.safetyYellow.withValues(alpha: 0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: "Daily Pulse" + Score
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.auto_awesome, color: KiyoTheme.safetyYellow, size: 28),
                    SizedBox(width: 12),
                    Text(
                      'Daily Pulse',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                if (healthScore > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _getScoreColor(healthScore),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Score: $healthScore',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
          ),
          // Content Area
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: const BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Text(
              content,
              style: const TextStyle(
                fontSize: 24,
                height: 1.4,
                color: KiyoTheme.softWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score >= 8) return KiyoTheme.successGreen;
    if (score >= 5) return KiyoTheme.safetyYellow;
    return KiyoTheme.errorRed;
  }
}
