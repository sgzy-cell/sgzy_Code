import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'scheduleDetail.dart';
import '../components/schedule_card.dart';
import '../viewmodels/schedule.dart';
import 'AddSchedule.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final List<Schedule> _scheduleList = [];

  late PageController _weekPageController;
  DateTime _focusedWeekStart = DateTime.now();
  bool _showMonthView = false;
  late PageController _monthPageController;
  DateTime _focusedMonth = DateTime.now();

  static const double hourHeight = 120.0;
  static const int startHour = 6;
  static const int endHour = 23;
  static const List<String> weekNames = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"];

  static const Color primary = Color(0xFF5B86E5);
  static const Color white = Colors.white;
  static const Color textPrimary = Color(0xFF2D3748);
  static const Color textSecondary = Color(0xFF718097);
  static const Color targetBlue = Color(0xFFD4E7FF);

  @override
  void initState() {
    super.initState();
    _weekPageController = PageController(initialPage: 1000);
    _focusedWeekStart = _getWeekStart(DateTime.now());
    _monthPageController = PageController(initialPage: 1000);
  }

  @override
  void dispose() {
    _weekPageController.dispose();
    _monthPageController.dispose();
    super.dispose();
  }

  DateTime _getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  List<DateTime> _getWeekDays(DateTime weekStart) {
    return List.generate(7, (i) => weekStart.add(Duration(days: i)));
  }

  Widget _buildWeekPage(DateTime weekStart) {
    final weekDays = _getWeekDays(weekStart);
    return Column(
      children: [
        Container(
          height: 60,
          color: white,
          child: Row(
            children: [
              const SizedBox(width: 60),
              ...List.generate(7, (i) {
                final d = weekDays[i];
                final isToday = d.day == DateTime.now().day &&
                    d.month == DateTime.now().month &&
                    d.year == DateTime.now().year;
                return Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(weekNames[i],
                            style: TextStyle(
                                fontSize: 13,
                                color: textSecondary,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                              color: isToday ? primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(16)),
                          child: Center(
                            child: Text('${d.day}',
                                style: TextStyle(
                                    fontSize: 15,
                                    color: isToday ? white : textPrimary,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            child: SizedBox(
              height: (endHour - startHour + 1) * hourHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 时间栏 —— 完美对齐顶部，无右边距
                  SizedBox(
                    width: 60,
                    child: Column(
                      children: List.generate(endHour - startHour + 1, (i) {
                        final hour = startHour + i;
                        return SizedBox(
                          height: hourHeight,
                          child: Container(
                            margin: EdgeInsets.zero,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEBF2FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text("$hour:00",
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: textSecondary,
                                      fontWeight: FontWeight.w700)),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  // 7天内容 —— 严格对齐顶部日期
                  Expanded(
                    child: Row(
                      children: List.generate(7, (colIndex) {
                        return Expanded(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Column(
                                children: List.generate(endHour - startHour + 1, (_) {
                                  return Container(
                                    height: hourHeight,
                                    decoration: const BoxDecoration(
                                      border: Border(bottom: BorderSide(color: Color(0xFFEDF2F7))),
                                    ),
                                  );
                                }),
                              ),
                              ..._scheduleList
                                  .where((item) => item.weekDay == colIndex + 1)
                                  .map((item) {
                                int fixHour(int h) => h == 0 ? 12 : h;
                                final startMin = fixHour(item.startTime.hour) * 60 + item.startTime.minute;
                                final endMin = fixHour(item.endTime.hour) * 60 + item.endTime.minute;
                                final baseMin = startHour * 60;

                                final top = (startMin - baseMin) / 60 * hourHeight;
                                final cardH = (endMin - startMin) / 60 * hourHeight;

                                return Positioned(
                                  top: top,
                                  left: 2,
                                  right: 2,
                                  height: cardH,
                                  child: ScheduleCard(
                                    schedule: item,
                                    onTap: () {
                                      Navigator.push(context, MaterialPageRoute(
                                        builder: (_) => ScheduleDetail(
                                          schedule: item,
                                          onDelete: () {
                                            setState(() => _scheduleList.remove(item));
                                            Navigator.pop(context);
                                          },
                                        ),
                                      ));
                                    },
                                  ),
                                );
                              })
                            ],
                          ),
                        );
                      }),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMonthPage(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final lastDay = DateTime(month.year, month.month + 1, 0);
    final startOffset = firstDay.weekday - 1;
    return GridView.count(
      crossAxisCount: 7,
      padding: const EdgeInsets.all(8),
      children: List.generate(42, (i) {
        final dayIndex = i - startOffset;
        if (dayIndex < 0 || dayIndex >= lastDay.day) return Container();
        final d = DateTime(month.year, month.month, dayIndex + 1);
        final isToday = d.day == DateTime.now().day &&
            d.month == DateTime.now().month &&
            d.year == DateTime.now().year;
        final daySchedules = _scheduleList.where((s) => s.weekDay == d.weekday).toList();
        return Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
              color: isToday ? primary.withOpacity(0.15) : white,
              borderRadius: BorderRadius.circular(6)),
          child: Column(
            children: [
              const SizedBox(height: 4),
              Text('${d.day}',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isToday ? primary : textPrimary)),
              const SizedBox(height: 2),
              ...daySchedules.take(2).map((sch) => Container(
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 2),
                  color: sch.color)).toList(),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: targetBlue,
      body: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                primary.withOpacity(0.15),
                const Color(0xFFB794F4).withOpacity(0.1)
              ]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: primary.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4))
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _showMonthView
                      ? DateFormat('yyyy年MM月').format(_focusedMonth)
                      : DateFormat('yyyy年MM月').format(_focusedWeekStart),
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textPrimary),
                ),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => setState(() => _showMonthView = !_showMonthView),
                      child: Text(
                        _showMonthView ? '月视图' : '周视图',
                        style: TextStyle(color: primary, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _focusedWeekStart = _getWeekStart(DateTime.now());
                          _focusedMonth = DateTime.now();
                        });
                        _weekPageController.jumpToPage(1000);
                        _monthPageController.jumpToPage(1000);
                      },
                      style: TextButton.styleFrom(
                          backgroundColor: primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12))),
                      child: const Text(
                        '今天',
                        style: TextStyle(fontSize: 14, color: white, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 3))
                  ]),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: _showMonthView
                    ? PageView.builder(
                  controller: _monthPageController,
                  onPageChanged: (page) => setState(() => _focusedMonth =
                      DateTime(DateTime.now().year, DateTime.now().month + (page - 1000))),
                  itemBuilder: (context, page) => _buildMonthPage(
                      DateTime(DateTime.now().year, DateTime.now().month + (page - 1000))),
                )
                    : PageView.builder(
                  controller: _weekPageController,
                  onPageChanged: (page) => setState(() =>
                  _focusedWeekStart = _getWeekStart(DateTime.now()).add(Duration(days: (page - 1000) * 7))),
                  itemBuilder: (context, page) => _buildWeekPage(
                      _getWeekStart(DateTime.now()).add(Duration(days: (page - 1000) * 7))),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [primary, Color(0xFF7B9FEA)]),
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(color: primary.withOpacity(0.4), blurRadius: 14, offset: const Offset(0, 5))
            ]),
        child: FloatingActionButton(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: white, size: 30),
          onPressed: () async {
            final newSchedule = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddSchedulePage()),
            );
            if (newSchedule != null) {
              setState(() => _scheduleList.add(newSchedule));
            }
          },
        ),
      ),
    );
  }
}