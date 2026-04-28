import 'package:flutter/material.dart';
import '../viewmodels/schedule.dart';

class AddSchedulePage extends StatefulWidget {
  const AddSchedulePage({super.key});

  @override
  State<AddSchedulePage> createState() => _AddSchedulePageState();
}

class _AddSchedulePageState extends State<AddSchedulePage> {
  final _titleController = TextEditingController();
  // 新增地点
  final _locationController = TextEditingController();
  final _remarkController = TextEditingController();
  int _selectedWeek = 1;
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 9, minute: 0);

  static const Color primary = Color(0xFF5B86E5);
  static const Color bgBlue = Color(0xFFD4E7FF);
  static const Color white = Colors.white;
  static const Color textPrimary = Color(0xFF2D3748);

  final List<Color> _colors = [
    const Color(0xFF5B86E5),
    const Color(0xFF48BB78),
    const Color(0xFFED8936),
    const Color(0xFF9F7AEA),
    const Color(0xFF38B2AC),
  ];
  Color _currentColor = const Color(0xFF5B86E5);

  Future<void> _pickTime(bool isStart) async {
    final time = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: primary),
            useMaterial3: true,
          ),
          child: child!,
        );
      },
    );
    if (time != null) setState(() => isStart ? _startTime = time : _endTime = time);
  }

  void _saveSchedule() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("请输入日程标题"),
          backgroundColor: primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final schedule = Schedule(
      id: DateTime.now().toString(),
      title: _titleController.text.trim(),
      location: _locationController.text.trim(),
      remark: _remarkController.text.trim(),
      weekDay: _selectedWeek,
      startTime: _startTime,
      endTime: _endTime,
      color: _currentColor,
    );

    Navigator.pop(context, schedule);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlue,
      appBar: AppBar(
        title: const Text("添加日程", style: TextStyle(color: white),),
        backgroundColor: primary,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 16, color: textPrimary),
              decoration: InputDecoration(
                labelText: "日程标题",
                labelStyle: const TextStyle(color: primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primary, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primary, width: 2),
                ),
                filled: true,
                fillColor: white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
            ),
            const SizedBox(height: 20),

            // 地点输入框
            TextField(
              controller: _locationController,
              style: const TextStyle(fontSize: 16, color: textPrimary),
              decoration: InputDecoration(
                labelText: "地点",
                labelStyle: const TextStyle(color: primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primary, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primary, width: 2),
                ),
                filled: true,
                fillColor: white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
            ),
            const SizedBox(height: 20),

            TextField(
              controller: _remarkController,
              maxLines: 3,
              style: const TextStyle(fontSize: 16, color: textPrimary),
              decoration: InputDecoration(
                labelText: "日程备注",
                hintText: "请输入备注信息（选填）",
                labelStyle: const TextStyle(color: primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primary, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primary, width: 2),
                ),
                filled: true,
                fillColor: white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
            ),
            const SizedBox(height: 20),

            DropdownButtonFormField<int>(
              value: _selectedWeek,
              decoration: InputDecoration(
                labelText: "选择星期",
                labelStyle: const TextStyle(color: primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primary, width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: primary, width: 2),
                ),
                filled: true,
                fillColor: white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              ),
              items: List.generate(7, (i) => DropdownMenuItem(
                value: i + 1,
                child: Text("周${["一", "二", "三", "四", "五", "六", "日"][i]}"),
              )),
              onChanged: (value) => setState(() => _selectedWeek = value!),
              icon: const Icon(Icons.arrow_drop_down, color: primary),
            ),
            const SizedBox(height: 20),

            const Text(
              "  选择时间",
              style: TextStyle(
                fontSize: 16,
                color: textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: primary, width: 1.5),
                    ),
                    child: GestureDetector(
                      onTap: () => _pickTime(true),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.access_time, color: primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            "开始: ${_startTime.format(context)}",
                            style: const TextStyle(fontSize: 15, color: textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: primary, width: 1.5),
                    ),
                    child: GestureDetector(
                      onTap: () => _pickTime(false),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.access_time_filled, color: primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            "结束: ${_endTime.format(context)}",
                            style: const TextStyle(fontSize: 15, color: textPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            const Text(
              "  选择卡片颜色",
              style: TextStyle(
                fontSize: 16,
                color: textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _colors.map((color) {
                return GestureDetector(
                  onTap: () => setState(() => _currentColor = color),
                  child: Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(12),
                      border: _currentColor == color
                          ? Border.all(width: 3, color: Colors.white)
                          : Border.all(width: 2, color: Colors.grey.shade300),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 40),

            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [primary, Color(0xFF7B9FEA)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: _saveSchedule,
                child: const Text(
                  "保存日程",
                  style: TextStyle(
                    color: white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}