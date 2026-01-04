import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../providers/water_tracker_provider.dart';
import '../models/user_settings.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _dailyGoalController;
  late TextEditingController _glassSizeController;
  late TextEditingController _weightController;

  bool _notificationsEnabled = true;
  String _activityLevel = 'moderate';
  List<int> _reminderHours = [9, 12, 15, 18, 21];

  @override
  void initState() {
    super.initState();
    _initializeSettings();
  }

  void _initializeSettings() {
    final provider = Provider.of<WaterTrackerProvider>(context, listen: false);
    final settings = provider.userSettings;

    _dailyGoalController = TextEditingController(
      text: settings.dailyGoal.toString(),
    );
    _glassSizeController = TextEditingController(
      text: settings.glassSize.toString(),
    );
    _weightController = TextEditingController(text: settings.weight);
    _notificationsEnabled = settings.notificationsEnabled;
    _activityLevel = settings.activityLevel;
    _reminderHours = List.from(settings.reminderHours);
  }

  @override
  void dispose() {
    _dailyGoalController.dispose();
    _glassSizeController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Cài đặt'),
        backgroundColor: const Color(0xFF4A90E2),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionCard('Mục tiêu hàng ngày', [
              _buildTextField(
                'Mục tiêu nước (ml)',
                _dailyGoalController,
                TextInputType.number,
              ),
              SizedBox(height: 16.h),
              _buildTextField(
                'Kích thước ly (ml)',
                _glassSizeController,
                TextInputType.number,
              ),
            ]),
            SizedBox(height: 20.h),
            _buildSectionCard('Thông tin cá nhân', [
              _buildTextField(
                'Cân nặng (kg)',
                _weightController,
                TextInputType.number,
              ),
              SizedBox(height: 16.h),
              _buildActivityLevelSelector(),
            ]),
            SizedBox(height: 20.h),
            _buildSectionCard('Thông báo', [
              SwitchListTile(
                title: Text('Bật thông báo', style: TextStyle(fontSize: 16.sp)),
                subtitle: Text(
                  'Nhắc nhở uống nước',
                  style: TextStyle(fontSize: 12.sp),
                ),
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
                activeColor: const Color(0xFF4A90E2),
              ),
              if (_notificationsEnabled) ...[
                const Divider(),
                _buildReminderHoursSelector(),
              ],
            ]),
            SizedBox(height: 20.h),
            _buildSectionCard('Hành động', [
              _buildActionButton(
                'Lưu cài đặt',
                Icons.save,
                const Color(0xFF4A90E2),
                _saveSettings,
              ),
              SizedBox(height: 12.h),
              _buildActionButton(
                'Đặt lại dữ liệu',
                Icons.refresh,
                Colors.orange,
                _resetData,
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      child: Padding(
        padding: EdgeInsets.all(16.r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            SizedBox(height: 16.h),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    TextInputType keyboardType,
  ) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.r)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: const BorderSide(color: Color(0xFF4A90E2)),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mức độ vận động',
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 8.h),
        ...activityLevels.map((level) {
          return RadioListTile<String>(
            title: Text(level['label']!),
            value: level['value']!,
            groupValue: _activityLevel,
            onChanged: (value) {
              setState(() {
                _activityLevel = value!;
              });
            },
            activeColor: const Color(0xFF4A90E2),
            dense: true,
          );
        }).toList(),
      ],
    );
  }

  Widget _buildReminderHoursSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Giờ nhắc nhở',
          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          children: List.generate(24, (index) {
            final hour = index;
            final isSelected = _reminderHours.contains(hour);

            return FilterChip(
              label: Text('${hour.toString().padLeft(2, '0')}:00'),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _reminderHours.add(hour);
                  } else {
                    _reminderHours.remove(hour);
                  }
                  _reminderHours.sort();
                });
              },
              selectedColor: const Color(0xFF4A90E2),
              checkmarkColor: Colors.white,
            );
          }),
        ),
      ],
    );
  }

  Widget _buildActionButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 12.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
      ),
    );
  }

  void _saveSettings() async {
    try {
      final dailyGoal = int.tryParse(_dailyGoalController.text) ?? 2000;
      final glassSize = int.tryParse(_glassSizeController.text) ?? 250;

      final newSettings = UserSettings(
        dailyGoal: dailyGoal,
        glassSize: glassSize,
        notificationsEnabled: _notificationsEnabled,
        reminderHours: _reminderHours,
        weight: _weightController.text,
        activityLevel: _activityLevel,
        isFirstTime: false,
      );

      final provider = Provider.of<WaterTrackerProvider>(
        context,
        listen: false,
      );
      await provider.updateUserSettings(newSettings);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Đã lưu cài đặt thành công!'),
            backgroundColor: Color(0xFF4A90E2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi khi lưu cài đặt: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _resetData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận'),
        content: const Text(
          'Bạn có chắc chắn muốn đặt lại tất cả dữ liệu? Hành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement reset data functionality
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Đã đặt lại dữ liệu'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            child: const Text('Đặt lại', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
