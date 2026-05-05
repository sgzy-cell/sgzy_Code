import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../viewmodels/sport_record.dart';

class RunningPage extends StatefulWidget {
  const RunningPage({super.key});

  @override
  State<RunningPage> createState() => _RunningPageState();
}

class _RunningPageState extends State<RunningPage> {
  Timer? _timer;
  StreamSubscription<Position>? _positionStream;
  RunningData _runningData = RunningData();
  bool _isRunning = false;
  bool _isPaused = false;
  DateTime? _startTime;
  Duration _pausedDuration = Duration.zero;
  DateTime? _pauseStartTime;

  // GPS 相关
  Position? _lastPosition;
  List<LocationPoint> _trackPoints = [];
  static const double _caloriesPerKm = 60.0; // 每公里消耗卡路里

  // 新增：速度平滑和精度控制
  List<double> _recentSpeeds = []; // 最近的速度记录，用于平滑
  static const int _maxSpeedSamples = 5; // 最多保留的速度样本数
  static const double _minAccuracyThreshold = 20.0; // 最小精度阈值（米），超过此值的位置视为不准确
  static const double _minMovementThreshold = 3.0; // 最小移动距离阈值（米），小于此值视为静止
  static const double _maxReasonableSpeed = 20.0; // 最大合理速度（km/h），用于过滤异常值

  static const Color primary = Color(0xFF5B86E5);
  static const Color accent = Color(0xFFFF6B6B);
  static const Color bgGradient1 = Color(0xFF667eea);
  static const Color bgGradient2 = Color(0xFF764ba2);

  @override
  void dispose() {
    _timer?.cancel();
    _positionStream?.cancel();
    super.dispose();
  }

  Future<void> _toggleRunning() async {
    if (!_isRunning) {
      // 开始运动前检查权限
      final hasPermission = await _checkLocationPermission();
      if (!hasPermission) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('需要位置权限才能记录跑步数据'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
    }

    setState(() {
      if (_isRunning && !_isPaused) {
        // 从运行状态变为暂停状态
        _isPaused = true;
        _pauseStartTime = DateTime.now();
        _timer?.cancel();
        _positionStream?.cancel();
      } else if (_isRunning && _isPaused) {
        // 从暂停状态恢复为运行状态
        _isPaused = false;
        if (_pauseStartTime != null) {
          _pausedDuration += DateTime.now().difference(_pauseStartTime!);
          _pauseStartTime = null;
        }
        _startTimer();
        _startLocationTracking();
      } else {
        // 开始运动
        _startTime = DateTime.now();
        _runningData = RunningData();
        _lastPosition = null;
        _trackPoints = [];
        _recentSpeeds = []; // 清空速度样本
        _isRunning = true;
        _isPaused = false;
        _pausedDuration = Duration.zero;
        _pauseStartTime = null;
        _startTimer();
        _startLocationTracking();
      }
    });
  }

  void _stopRunning() {
    _timer?.cancel();
    _positionStream?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
    });
    _showFinishDialog();
  }

  Future<bool> _checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 检查位置服务是否启用
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    // 检查位置权限
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        final now = DateTime.now();
        final totalPausedTime = _pausedDuration +
            (_pauseStartTime != null ? now.difference(_pauseStartTime!) : Duration.zero);
        final elapsed = now.difference(_startTime!);
        final actualDuration = Duration(seconds: elapsed.inSeconds - totalPausedTime.inSeconds);
        _runningData.duration = actualDuration;

        // 重新计算配速（基于实际运动时间和距离）
        if (_runningData.distance > 0 && _runningData.duration.inSeconds > 0) {
          final minutes = _runningData.duration.inSeconds / 60.0;
          _runningData.pace = minutes / _runningData.distance;
        }

        // 计算卡路里
        _runningData.calories = _runningData.distance * _caloriesPerKm;
      });
    });
  }


  void _startLocationTracking() {
    // 优化位置选项设置
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation, // 导航级精度，适合运动追踪
      distanceFilter: 3, // 每移动3米更新一次，平衡精度和性能
      timeLimit: Duration(seconds: 5), // 位置更新超时时间
    );

    // 监听位置变化
    _positionStream = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(
          (Position position) {
        _updatePosition(position);
      },
      onError: (error) {
        debugPrint('位置更新错误: $error');
      },
    );
  }


  void _updatePosition(Position position) {
    // 1. 检查位置精度，过滤低精度数据
    if (position.accuracy > _minAccuracyThreshold) {
      debugPrint('位置精度不足: ${position.accuracy}米，忽略此数据点');
      return;
    }

    // 2. 检查时间戳，确保数据是最新的
    final positionTime = position.timestamp;
    if (positionTime.isBefore(_startTime!)) {
      return;
    }

    if (_lastPosition != null) {
      // 3. 计算与上一个位置的距离（单位：米）
      final distanceInMeters = Geolocator.distanceBetween(
        _lastPosition!.latitude,
        _lastPosition!.longitude,
        position.latitude,
        position.longitude,
      );

      // 4. 过滤微小移动（GPS漂移）
      if (distanceInMeters < _minMovementThreshold) {
        debugPrint('移动距离过小: ${distanceInMeters.toStringAsFixed(2)}米，视为静止');
        return;
      }

      // 5. 计算时间差
      final timeDifference = positionTime.difference(_lastPosition!.timestamp);
      if (timeDifference.inSeconds <= 0) {
        return; // 避免除以零或负数
      }

      // 6. 计算瞬时速度（km/h）
      final distanceInKm = distanceInMeters / 1000.0;
      final timeInHours = timeDifference.inSeconds / 3600.0;
      final instantaneousSpeed = distanceInKm / timeInHours;

      // 7. 过滤异常速度值
      if (instantaneousSpeed > _maxReasonableSpeed || instantaneousSpeed < 0) {
        debugPrint('速度异常: ${instantaneousSpeed.toStringAsFixed(2)} km/h，忽略此数据点');
        return;
      }

      // 8. 累加距离（转换为公里）
      setState(() {
        _runningData.distance += distanceInKm;
      });

      // 9. 更新速度平滑数据
      _recentSpeeds.add(instantaneousSpeed);
      if (_recentSpeeds.length > _maxSpeedSamples) {
        _recentSpeeds.removeAt(0);
      }

      // 10. 计算平均速度（用于更准确的配速计算）
      final averageSpeed = _recentSpeeds.reduce((a, b) => a + b) / _recentSpeeds.length;

      // 11. 更新配速和速度数据
      setState(() {
        _runningData.speed = averageSpeed;
        if (_runningData.distance > 0 && _runningData.duration.inSeconds > 0) {
          final minutes = _runningData.duration.inSeconds / 60.0;
          _runningData.pace = minutes / _runningData.distance;
        }
      });

      // 12. 记录轨迹点
      _trackPoints.add(LocationPoint(
        latitude: position.latitude,
        longitude: position.longitude,
        altitude: position.altitude,
        timestamp: positionTime,
      ));
    }

    _lastPosition = position;
  }


  void _showFinishDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 运动完成！', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatItem('总时长', _runningData.formattedDuration, Icons.timer),
            const SizedBox(height: 12),
            _buildStatItem('总距离', _runningData.formattedDistance, Icons.directions_run),
            const SizedBox(height: 12),
            _buildStatItem('平均配速', _runningData.formattedPace, Icons.speed),
            const SizedBox(height: 12),
            _buildStatItem('消耗热量', _runningData.formattedCalories, Icons.local_fire_department),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // 返回上一页
            },
            child: const Text('完成'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: primary),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [bgGradient1, bgGradient2],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 顶部标题栏
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      '跑步运动',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              const Spacer(),

              // 主要数据显示区
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  children: [
                    // 计时器
                    Container(
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            '运动时长',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _runningData.formattedDuration,
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // 三项数据卡片
                    Row(
                      children: [
                        Expanded(
                          child: _buildDataCard(
                            '配速',
                            _runningData.formattedPace,
                            Icons.speed,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildDataCard(
                            '距离',
                            _runningData.formattedDistance,
                            Icons.directions_run,
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _buildDataCard(
                            '卡路里',
                            _runningData.formattedCalories,
                            Icons.local_fire_department,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // 底部控制按钮
              Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 主控制按钮（开始/暂停/继续）
                    GestureDetector(
                      onTap: _toggleRunning,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isRunning && !_isPaused ? accent : Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: (_isRunning && !_isPaused ? accent : Colors.white).withOpacity(0.5),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            _isRunning && !_isPaused ? Icons.pause : Icons.play_arrow,
                            size: 50,
                            color: _isRunning && !_isPaused ? Colors.white : primary,
                          ),
                        ),
                      ),
                    ),

                    // 显示当前状态
                    if (_isRunning)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Text(
                          _isPaused ? '已暂停' : '运动中...',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                          ),
                        ),
                      ),

                    // 结束按钮（仅在运动进行中或暂停时显示）
                    if (_isRunning)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: ElevatedButton.icon(
                          onPressed: _stopRunning,
                          icon: const Icon(Icons.stop, size: 20),
                          label: const Text('结束运动'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.3),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
