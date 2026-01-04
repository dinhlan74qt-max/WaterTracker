import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:watertracker/pages/main_navigation.dart';
import '../providers/water_tracker_provider.dart';
import '../models/user_settings.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingStep> _steps = [
    OnboardingStep(
      title: 'Chào mừng đến với Water Tracker!',
      description:
          'Ứng dụng giúp bạn theo dõi và duy trì thói quen uống nước lành mạnh.',
      icon: Icons.water_drop,
      color: const Color(0xFF4A90E2),
    ),
    OnboardingStep(
      title: 'Theo dõi lượng nước hàng ngày',
      description:
          'Ghi lại từng lần uống nước và xem tiến độ đạt mục tiêu của bạn.',
      icon: Icons.track_changes,
      color: const Color(0xFF2ECC71),
    ),
    OnboardingStep(
      title: 'Nhắc nhở thông minh',
      description:
          'Nhận thông báo nhắc nhở uống nước vào những thời điểm phù hợp.',
      icon: Icons.notifications,
      color: const Color(0xFFE74C3C),
    ),
    OnboardingStep(
      title: 'Thành tích và thống kê',
      description:
          'Mở khóa các thành tích và xem thống kê chi tiết về thói quen uống nước.',
      icon: Icons.emoji_events,
      color: const Color(0xFFF39C12),
    ),
  ];

  // Form controllers
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _dailyGoalController = TextEditingController();
  String _activityLevel = 'moderate';
  bool _notificationsEnabled = true;

  @override
  void dispose() {
    _pageController.dispose();
    _weightController.dispose();
    _dailyGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4A90E2), Color(0xFF357ABD)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _steps.length + 1, // +1 for setup page
                  itemBuilder: (context, index) {
                    if (index < _steps.length) {
                      return _buildOnboardingStep(_steps[index]);
                    } else {
                      return _buildSetupPage();
                    }
                  },
                ),
              ),
              _buildBottomNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOnboardingStep(OnboardingStep step) {
    return Padding(
      padding: EdgeInsets.all(32.r),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120.w,
            height: 120.w,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(60.r),
            ),
            child: Icon(step.icon, size: 60.r, color: Colors.white),
          ),
          SizedBox(height: 40.h),
          Text(
            step.title,
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20.h),
          Text(
            step.description,
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.white.withOpacity(0.9),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSetupPage() {
    return Padding(
      padding: EdgeInsets.all(32.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Thiết lập cá nhân',
            style: TextStyle(
              fontSize: 28.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Hãy cung cấp một số thông tin để tối ưu hóa trải nghiệm của bạn',
            style: TextStyle(
              fontSize: 16.sp,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          SizedBox(height: 32.h),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildSetupField(
                    'Cân nặng (kg)',
                    _weightController,
                    TextInputType.number,
                    Icons.monitor_weight,
                  ),
                  SizedBox(height: 20.h),
                  _buildSetupField(
                    'Mục tiêu nước hàng ngày (ml)',
                    _dailyGoalController,
                    TextInputType.number,
                    Icons.water_drop,
                  ),
                  SizedBox(height: 20.h),
                  _buildActivityLevelSelector(),
                  SizedBox(height: 20.h),
                  _buildNotificationToggle(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupField(
    String label,
    TextEditingController controller,
    TextInputType keyboardType,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.r),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
          prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.8)),
          border: InputBorder.none,
          contentPadding: EdgeInsets.all(16.r),
        ),
      ),
    );
  }

  Widget _buildActivityLevelSelector() {
    final activityLevels = [
      {'value': 'low', 'label': 'Ít vận động'},
      {'value': 'moderate', 'label': 'Vận động vừa'},
      {'value': 'high', 'label': 'Vận động nhiều'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.r),
      ),
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Mức độ vận động',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 12.h),
          ...activityLevels.map((level) {
            return RadioListTile<String>(
              title: Text(
                level['label']!,
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
              ),
              value: level['value']!,
              groupValue: _activityLevel,
              onChanged: (value) {
                setState(() {
                  _activityLevel = value!;
                });
              },
              activeColor: Colors.white,
              dense: true,
              contentPadding: EdgeInsets.zero,
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildNotificationToggle() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.r),
      ),
      child: SwitchListTile(
        title: Text(
          'Bật thông báo nhắc nhở',
          style: TextStyle(color: Colors.white, fontSize: 16.sp),
        ),
        subtitle: Text(
          'Nhận thông báo nhắc nhở uống nước',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12.sp,
          ),
        ),
        value: _notificationsEnabled,
        onChanged: (value) {
          setState(() {
            _notificationsEnabled = value;
          });
        },
        activeColor: Colors.white,
        contentPadding: EdgeInsets.all(16.r),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Padding(
      padding: EdgeInsets.all(32.r),
      child: Column(
        children: [
          // Page indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _steps.length + 1,
              (index) => Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w),
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  color: index == _currentPage
                      ? Colors.white
                      : Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          // Navigation buttons
          Row(
            children: [
              if (_currentPage > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text('Quay lại', style: TextStyle(fontSize: 16.sp)),
                  ),
                ),
              if (_currentPage > 0) SizedBox(width: 16.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: _currentPage < _steps.length
                      ? () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : _completeOnboarding,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF4A90E2),
                    padding: EdgeInsets.symmetric(vertical: 16.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    _currentPage < _steps.length ? 'Tiếp theo' : 'Hoàn thành',
                    style: TextStyle(fontSize: 16.sp),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _completeOnboarding() async {
    final weight = _weightController.text.isEmpty
        ? '70'
        : _weightController.text;
    final dailyGoal = _dailyGoalController.text.isEmpty
        ? '2000'
        : _dailyGoalController.text;

    final settings = UserSettings(
      dailyGoal: int.tryParse(dailyGoal) ?? 2000,
      weight: weight,
      activityLevel: _activityLevel,
      notificationsEnabled: _notificationsEnabled,
      isFirstTime: false,
    );

    final provider = Provider.of<WaterTrackerProvider>(context, listen: false);
    await provider.updateUserSettings(settings);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainNavigation()),
      );
    }
  }
}

class OnboardingStep {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  OnboardingStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}
