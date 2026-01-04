import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/water_tracker_provider.dart';
import '../models/water_intake.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Lịch sử'),
        backgroundColor: const Color(0xFF4A90E2),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(child: _buildTabContent()),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1.r,
            blurRadius: 4.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(child: _buildTabButton('Tuần', 0)),
          Expanded(child: _buildTabButton('Tháng', 1)),
          Expanded(child: _buildTabButton('Chi tiết', 2)),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    final isSelected = _selectedTabIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTabIndex = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4A90E2) : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey[600],
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildWeeklyView();
      case 1:
        return _buildMonthlyView();
      case 2:
        return _buildDetailedView();
      default:
        return _buildWeeklyView();
    }
  }

  Widget _buildWeeklyView() {
    return Consumer<WaterTrackerProvider>(
      builder: (context, provider, child) {
        final weeklyData = _getWeeklyData(provider);

        return Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            children: [
              _buildWeeklyChart(weeklyData),
              SizedBox(height: 20.h),
              _buildWeeklyStats(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeeklyChart(List<Map<String, dynamic>> weeklyData) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Biểu đồ tuần',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              height: 200.h,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 3000,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = [
                            'T2',
                            'T3',
                            'T4',
                            'T5',
                            'T6',
                            'T7',
                            'CN',
                          ];
                          if (value.toInt() >= 0 &&
                              value.toInt() < days.length) {
                            return Text(days[value.toInt()]);
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}');
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: weeklyData.asMap().entries.map((entry) {
                    final index = entry.key;
                    final data = entry.value;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: data['amount'].toDouble(),
                          color: const Color(0xFF4A90E2),
                          width: 20.w,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(4),
                            topRight: Radius.circular(4),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyStats(WaterTrackerProvider provider) {
    final weeklyData = _getWeeklyData(provider);
    final totalWeekly = weeklyData.fold(
      0,
      (sum, data) => sum + (data['amount'] as int),
    );
    final averageDaily = totalWeekly ~/ 7;
    final goalDays = weeklyData
        .where((data) => data['amount'] >= provider.userSettings.dailyGoal)
        .length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Tổng tuần',
            '${totalWeekly}ml',
            Icons.water_drop,
            const Color(0xFF4A90E2),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildStatCard(
            'Trung bình/ngày',
            '${averageDaily}ml',
            Icons.trending_up,
            Colors.green,
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildStatCard(
            'Ngày đạt mục tiêu',
            '$goalDays/7',
            Icons.emoji_events,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlyView() {
    return Consumer<WaterTrackerProvider>(
      builder: (context, provider, child) {
        return Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            children: [
              _buildMonthlyChart(provider),
              SizedBox(height: 20.h),
              _buildMonthlyStats(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthlyChart(WaterTrackerProvider provider) {
    // Simplified monthly chart - in real app, you'd get actual monthly data
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Biểu đồ tháng',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              height: 200.h,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bar_chart, size: 64.r, color: Colors.grey[400]),
                    SizedBox(height: 16.h),
                    Text(
                      'Biểu đồ tháng sẽ được hiển thị ở đây',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 16.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyStats(WaterTrackerProvider provider) {
    // Simplified stats - in real app, calculate actual monthly stats
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Tổng tháng',
            '45,000ml',
            Icons.water_drop,
            const Color(0xFF4A90E2),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildStatCard(
            'Ngày tốt nhất',
            '3,200ml',
            Icons.star,
            Colors.amber,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailedView() {
    return Consumer<WaterTrackerProvider>(
      builder: (context, provider, child) {
        final todayIntakes = provider.getTodayIntakes();

        return ListView.builder(
          padding: EdgeInsets.all(16.r),
          itemCount: todayIntakes.length,
          itemBuilder: (context, index) {
            final intake = todayIntakes[index];
            return _buildIntakeCard(intake, provider);
          },
        );
      },
    );
  }

  Widget _buildIntakeCard(WaterIntake intake, WaterTrackerProvider provider) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: ListTile(
        leading: Container(
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: const Color(0xFF4A90E2).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: const Icon(Icons.water_drop, color: Color(0xFF4A90E2)),
        ),
        title: Text('${intake.amount}ml'),
        subtitle: Text(DateFormat('HH:mm').format(intake.dateTime)),
        trailing: intake.note != null
            ? Text(
                intake.note!,
                style: TextStyle(color: Colors.grey[600], fontSize: 12.sp),
              )
            : IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteIntake(intake, provider),
              ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32.r),
            SizedBox(height: 8.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              title,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getWeeklyData(WaterTrackerProvider provider) {
    final now = DateTime.now();
    final List<Map<String, dynamic>> weeklyData = [];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayIntakes = provider.waterIntakeHistory
          .where(
            (intake) =>
                intake.dateTime.year == date.year &&
                intake.dateTime.month == date.month &&
                intake.dateTime.day == date.day,
          )
          .fold(0, (sum, intake) => sum + intake.amount);

      weeklyData.add({'date': date, 'amount': dayIntakes});
    }

    return weeklyData;
  }

  void _deleteIntake(WaterIntake intake, WaterTrackerProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: const Text('Bạn có chắc chắn muốn xóa lần uống nước này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteWaterIntake(intake.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã xóa lần uống nước'),
                  backgroundColor: Color(0xFF4A90E2),
                ),
              );
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
