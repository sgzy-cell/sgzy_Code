import 'package:flutter/material.dart';

class SportRecord {
  final int id;
  final String sportType; // 'running', 'walking', 'cycling'
  final double distance; // 公里
  final Duration duration; // 运动时长
  final double calories; // 卡路里
  final DateTime startTime;
  final DateTime? endTime;
  final List<LocationPoint> trackPoints; // 轨迹点

  SportRecord({
    required this.id,
    required this.sportType,
    required this.distance,
    required this.duration,
    required this.calories,
    required this.startTime,
    this.endTime,
    this.trackPoints = const [],
  });

  factory SportRecord.fromJson(Map<String, dynamic> json) {
    return SportRecord(
      id: json['id'] as int,
      sportType: json['sportType'] as String,
      distance: (json['distance'] as num).toDouble(),
      duration: Duration(seconds: json['duration'] as int),
      calories: (json['calories'] as num).toDouble(),
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      trackPoints: json['trackPoints'] != null
          ? (json['trackPoints'] as List)
          .map((p) => LocationPoint.fromJson(p))
          .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sportType': sportType,
      'distance': distance,
      'duration': duration.inSeconds,
      'calories': calories,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'trackPoints': trackPoints.map((p) => p.toJson()).toList(),
    };
  }
}

class LocationPoint {
  final double latitude;
  final double longitude;
  final double altitude;
  final DateTime timestamp;

  LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.altitude,
    required this.timestamp,
  });

  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      altitude: (json['altitude'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'altitude': altitude,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}

// 跑步实时数据
class RunningData {
  double distance; // 公里
  Duration duration; // 运动时长
  double pace; // 配速（分钟/公里）
  double speed; // 速度（公里/小时）
  double calories; // 卡路里

  RunningData({
    this.distance = 0.0,
    this.duration = Duration.zero,
    this.pace = 0.0,
    this.speed = 0.0,
    this.calories = 0.0,
  });

  // 格式化配速显示（如：5'30"/km）
  String get formattedPace {
    if (pace <= 0 || pace.isInfinite) return '--\'--"/km';
    final minutes = pace.floor();
    final seconds = ((pace - minutes) * 60).round();
    return '${minutes}\'${seconds.toString().padLeft(2, '0')}"/km';
  }

  // 格式化距离显示
  String get formattedDistance {
    return '${distance.toStringAsFixed(2)} km';
  }

  // 格式化时间显示（HH:MM:SS）
  String get formattedDuration {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // 格式化卡路里
  String get formattedCalories {
    return '${calories.round()} kcal';
  }
}
