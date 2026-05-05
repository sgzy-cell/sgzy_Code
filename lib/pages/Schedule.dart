import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'scheduleDetail.dart';
import '../components/schedule_card.dart';
import '../viewmodels/schedule.dart';
import 'AddSchedule.dart';
import '../api/schedule_api.dart';
import '../components/ai_chat_widget.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  List<Schedule> _scheduleList = [];
  bool _isLoading = false;

  late PageController _weekPageController;
  DateTime _focusedWeekStart = DateTime.now();
  bool _showMonthView = false;
  late PageController _monthPageController;
  DateTime _focusedMonth = DateTime.now();

  // 添加缓存，避免重复加载同一周的数据
  final Map<String, List<Schedule>> _scheduleCache = {};
  String? _currentLoadedWeekKey;
  
  // 添加月视图数据缓存
  final Map<String, List<Schedule>> _monthScheduleCache = {};
  String? _currentLoadedMonthKey;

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
    _loadSchedules();
    _loadMonthSchedules();
  }


  Future<void> _loadSchedules() async {
    final weekKey = '${_focusedWeekStart.year}-${_focusedWeekStart.month}-${_focusedWeekStart.day}';

    if (_currentLoadedWeekKey == weekKey && _scheduleCache.containsKey(weekKey)) {
      setState(() {
        _scheduleList = _scheduleCache[weekKey]!;
        _isLoading = false;
      });
      return;
    }

    if (_scheduleCache.containsKey(weekKey)) {
      setState(() {
        _scheduleList = _scheduleCache[weekKey]!;
        _currentLoadedWeekKey = weekKey;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final weekStartStr = '${_focusedWeekStart.year}-${_focusedWeekStart.month.toString().padLeft(2, '0')}-${_focusedWeekStart.day.toString().padLeft(2, '0')}T00:00:00';
      final schedules = await ScheduleApi.getSchedules(weekStartStr);
      if (mounted) {
        setState(() {
          _scheduleList = schedules;
          _isLoading = false;
          _currentLoadedWeekKey = weekKey;
          _scheduleCache[weekKey] = schedules;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载日程失败: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // 加载月视图日程数据
  Future<void> _loadMonthSchedules() async {
    final monthKey = '${_focusedMonth.year}-${_focusedMonth.month}';

    if (_currentLoadedMonthKey == monthKey && _monthScheduleCache.containsKey(monthKey)) {
      return;
    }

    if (_monthScheduleCache.containsKey(monthKey)) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // 获取该月第一天的日期
      final firstDayOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
      final monthStartStr = '${firstDayOfMonth.year}-${firstDayOfMonth.month.toString().padLeft(2, '0')}-01T00:00:00';
      
      // 调用 API 获取该月数据
      final schedules = await ScheduleApi.getSchedules(monthStartStr);
      
      if (mounted) {
        setState(() {
          _monthScheduleCache[monthKey] = schedules;
          _currentLoadedMonthKey = monthKey;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载月日程失败: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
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

  String _formatWeekRange(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    
    // 如果是同一月
    if (weekStart.month == weekEnd.month) {
      return '${weekStart.month}月${weekStart.day}日 - ${weekEnd.day}日';
    }
    
    // 跨月的情况
    return '${weekStart.month}月${weekStart.day}日 - ${weekEnd.month}月${weekEnd.day}日';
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
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
            child: SizedBox(
              height: (endHour - startHour + 1) * hourHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                                final startMin = item.startTime.hour * 60 + item.startTime.minute;
                                final endMin = item.endTime.hour * 60 + item.endTime.minute;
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
                                          onDelete: () async {
                                            try {
                                              await ScheduleApi.deleteSchedule(item.id);
                                              setState(() => _scheduleList.remove(item));
                                              Navigator.pop(context);
                                            } catch (e) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('删除失败: ${e.toString()}'),
                                                  backgroundColor: Colors.red,
                                                ),
                                              );
                                            }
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
    final startOffset = (firstDay.weekday == 7 ? 6 : firstDay.weekday - 1);
    
    // 获取该月的缓存数据
    final monthKey = '${month.year}-${month.month}';
    final monthSchedules = _monthScheduleCache[monthKey] ?? [];
    
    return Column(
      children: [
        // 星期标题
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: ['一', '二', '三', '四', '五', '六', '日'].map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day,
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        // 日期网格
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1.1,
              ),
              itemCount: 42,
              itemBuilder: (context, i) {
                final dayIndex = i - startOffset;
                if (dayIndex < 0 || dayIndex >= lastDay.day) {
                  return Container();
                }
                final d = DateTime(month.year, month.month, dayIndex + 1);
                final isToday = d.day == DateTime.now().day &&
                    d.month == DateTime.now().month &&
                    d.year == DateTime.now().year;
                
                // 筛选当天的日程
                final daySchedules = monthSchedules.where((s) {
                  return s.startTime.year == d.year &&
                      s.startTime.month == d.month &&
                      s.startTime.day == d.day;
                }).toList();
                
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    print('========== 点击了日期: ${d.day} ==========');
                    
                    // 先切换视图模式
                    setState(() {
                      _showMonthView = false;
                    });
                    
                    // 给 UI 一点时间完成视图切换
                    Future.delayed(const Duration(milliseconds: 50), () {
                      // 获取点击的日期（只保留年月日）
                      final clickedDate = DateTime(d.year, d.month, d.day);
                      print('点击的日期: $clickedDate');
                      
                      // 获取今天的日期（只保留年月日）
                      final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
                      print('今天的日期: $today');
                      
                      // 计算两个日期之间相差的天数
                      final diffInDays = clickedDate.difference(today).inDays;
                      print('相差天数: $diffInDays');
                      
                      // 计算目标页面（每 7 天一页）
                      final targetPage = 1000 + diffInDays ~/ 7;
                      print('目标页面: $targetPage');
                      
                      // 计算该日期所在周的周一
                      final weekStart = _getWeekStart(clickedDate);
                      print('该周的周一: $weekStart');
                      
                      // 先更新状态
                      setState(() {
                        _focusedWeekStart = weekStart;
                        _currentLoadedWeekKey = null;
                      });
                      
                      // 跳转页面
                      _weekPageController.jumpToPage(targetPage);
                      
                      print('已切换回周视图，开始加载数据...');
                      _loadSchedules().then((_) {
                        print('数据加载完成');
                      }).catchError((e) {
                        print('数据加载失败: $e');
                      });
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: isToday 
                          ? primary.withOpacity(0.15) 
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: isToday 
                          ? Border.all(color: primary, width: 2)
                          : daySchedules.isNotEmpty
                              ? Border.all(color: primary.withOpacity(0.2), width: 1.5)
                              : Border.all(color: Colors.transparent, width: 1),
                    ),
                    child: Column(
                      children: [
                        // 日期数字
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${d.day}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: isToday ? FontWeight.bold : FontWeight.w600,
                                color: isToday 
                                    ? primary 
                                    : textPrimary,
                              ),
                            ),
                          ),
                        ),
                        // 日程指示点
                        if (daySchedules.isNotEmpty)
                          Expanded(
                            flex: 1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: daySchedules.take(3).map((schedule) {
                                  return Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: schedule.color,
                                      shape: BoxShape.circle,
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );

              },
            ),
          ),
        ),
      ],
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
                      : _formatWeekRange(_focusedWeekStart),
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
                  onPageChanged: (page) {
                    final month = DateTime(_focusedMonth.year, _focusedMonth.month + (page - 1000));
                    setState(() => _focusedMonth = month);
                    _loadMonthSchedules();
                  },
                  itemBuilder: (context, page) {
                    final month = DateTime(_focusedMonth.year, _focusedMonth.month + (page - 1000));
                    return _buildMonthPage(month);
                  },
                )
                    : PageView.builder(
                  controller: _weekPageController,
                  onPageChanged: (page) {
                    final weekStart = _getWeekStart(DateTime.now()).add(Duration(days: (page - 1000) * 7));
                    setState(() => _focusedWeekStart = weekStart);
                    _loadSchedules();
                  },
                  itemBuilder: (context, page) {
                    final weekStart = _getWeekStart(DateTime.now()).add(Duration(days: (page - 1000) * 7));
                    return _buildWeekPage(weekStart);
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          
          // AI 对话组件（可折叠）
          const AiChatWidget(),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
