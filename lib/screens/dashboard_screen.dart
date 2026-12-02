import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../core/api_service.dart';
import '../core/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loading = true;
  JsonMap _users = {};
  JsonMap _assessments = {};
  JsonMap _searches = {};

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport() async {
    setState(() => _loading = true);
    try {
      final res = await ApiService.get('/admin/reports/usage');
      if (mounted && res['success'] == true) {
        setState(() {
          _users = res['users'] ?? {};
          _assessments = res['assessments'] ?? {};
          _searches = res['searches'] ?? {};
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(color: AppTheme.orange),
        ),
      );
    }

    final List<dynamic> byCategory = _searches['byCategory'] ?? [];
    final List<dynamic> topKeywords = _searches['topKeywords'] ?? [];

    final kpiCards = [
      {
        'title': 'Tổng người dùng',
        'value': '${_users['total'] ?? 0}',
        'sub': 'Đang hoạt động: ${_users['active'] ?? 0}',
      },
      {
        'title': 'Bài đánh giá (30 ngày)',
        'value': '${_assessments['total'] ?? 0}',
        'sub': 'Hoàn thành: ${_assessments['completed'] ?? 0}',
      },
      {
        'title': 'Tỷ lệ hoàn thành',
        'value': '${_assessments['completionRate'] ?? 0}%',
        'sub': 'Trên tổng phiên làm bài',
      },
      {
        'title': 'Lượt tra cứu (30 ngày)',
        'value': '${_searches['total'] ?? 0}',
        'sub': 'Ngành học & Tuyển sinh',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thống kê & Báo cáo hệ thống',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textMain,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Tổng hợp dữ liệu người dùng, hiệu suất đánh giá và xu hướng tra cứu 30 ngày gần nhất',
                  style: TextStyle(fontSize: 14, color: AppTheme.textMuted),
                ),
              ],
            ),
            OutlinedButton.icon(
              onPressed: _loadReport,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Làm mới số liệu'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.textMain,
                side: const BorderSide(color: AppTheme.borderColor),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // 4 THẺ KPI TỔNG QUAN
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: kpiCards.map((s) {
            return Container(
              width: 250,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s['title']!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    s['value']!,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMain,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s['sub']!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF16A34A),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),

        // BIỂU ĐỒ PHÂN LOẠI TRA CỨU & TOP TỪ KHÓA
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                height: 380,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Phân bổ lượt tra cứu theo danh mục',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textMain,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: byCategory.isEmpty
                          ? const Center(
                              child: Text(
                                'Chưa có dữ liệu tra cứu trong 30 ngày qua',
                                style: TextStyle(color: AppTheme.textMuted),
                              ),
                            )
                          : BarChart(
                              BarChartData(
                                borderData: FlBorderData(show: false),
                                gridData: const FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                ),
                                titlesData: FlTitlesData(
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (val, meta) {
                                        final idx = val.toInt();
                                        if (idx < 0 ||
                                            idx >= byCategory.length) {
                                          return const SizedBox();
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8,
                                          ),
                                          child: Text(
                                            (byCategory[idx]['category'] ??
                                                    'Khác')
                                                .toString(),
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.textMuted,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                barGroups: List.generate(byCategory.length, (
                                  i,
                                ) {
                                  final count =
                                      double.tryParse(
                                        byCategory[i]['count'].toString(),
                                      ) ??
                                      0;
                                  return BarChartGroupData(
                                    x: i,
                                    barRods: [
                                      BarChartRodData(
                                        toY: count,
                                        color: AppTheme.orange,
                                        width: 36,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(6),
                                            ),
                                      ),
                                    ],
                                  );
                                }),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              flex: 2,
              child: Container(
                height: 380,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Top từ khóa xu hướng',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textMain,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: topKeywords.isEmpty
                          ? const Center(
                              child: Text(
                                'Chưa có từ khóa tra cứu nào',
                                style: TextStyle(color: AppTheme.textMuted),
                              ),
                            )
                          : ListView.separated(
                              itemCount: topKeywords.length,
                              separatorBuilder: (_, index) =>
                                  const Divider(color: AppTheme.borderColor),
                              itemBuilder: (_, idx) {
                                final item = topKeywords[idx];
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${idx + 1}. ${item['keyword'] ?? '—'}',
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textMain,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.orangeLight,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          '${item['count']} lượt',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.textBrown,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
