import 'package:flutter/material.dart';

import '../viewmodels/UserInfo.dart';

// 全局单例，整个App共享这一份数据
class UserStore extends ValueNotifier<UserInfo> {
  // 单例模式
  static final UserStore _instance = UserStore._internal();
  factory UserStore() => _instance;
  UserStore._internal() : super(UserInfo(username: "", nickname: "", role: 0));

  //初始化用户信息
  void initUser(String username, String nickname, int role, String studentId, String jwPassword) {
    value = UserInfo(
      username: username,
      nickname: nickname,
      role: role,
      studentId: studentId,
      jwPassword: jwPassword,
    );
  }

  // 更新身高体重
  void updateHeightWeight(double height, double weight) {
    value = value.copyWith(
      height: height,
      weight: weight,
    );
  }

  // 更新基本信息
  void updateBasicInfo(String username, String nickname) {
    value = value.copyWith(
      username: username,
      nickname: nickname
    );
  }

  // 更新学号和教务密码
  void updateStudentInfo(String? studentId, String? jwPassword) {
    value = value.copyWith(
      studentId: studentId,
      jwPassword: jwPassword,
    );
  }

  //更新BMI
  void updateBMI(double bmi) {
    value = value.copyWith(bmi: bmi);
  }

  // 获取BMI状态
  String get bmiStatus {
    final bmiValue = value.bmi;
    if (bmiValue == null) return "未知，请前往个人信息界面设置身高体重";
    if (bmiValue == 0.0) return "提供信息有误";
    if (bmiValue < 18.5) return "偏瘦";
    if (bmiValue < 24) return "正常";
    if (bmiValue < 28) return "偏胖";
    return "肥胖";
  }

  void logout() {
    // 将用户名、昵称、角色等全部清空，相当于新安装 App 时的状态
    value = UserInfo(username: "", nickname: "", role: 0);
  }

  // 获取BMI对应的颜色
  Color get bmiColor {
    final bmiValue = value.bmi;
    if (bmiValue == null) return Colors.grey;
    if (bmiValue < 18.5) return const Color(0xFF4ecdc4);
    if (bmiValue < 24) return const Color(0xFF66bb6a);
    if (bmiValue < 28) return const Color(0xFFffa726);
    return const Color(0xFFff6b6b);
  }

  // 根据BMI生成个性化健康建议
  List<String> get healthSuggestions {
    final status = bmiStatus;
    switch (status) {
      case "偏瘦":
        return [
          "增加蛋白质摄入，多吃鸡蛋、牛奶、瘦肉",
          "适当进行力量训练，增加肌肉量",
          "保证充足睡眠，每天不少于8小时",
          "少食多餐，避免空腹时间过长"
        ];
      case "正常":
        return [
          "保持均衡饮食，多吃蔬菜水果",
          "每周进行3-4次中等强度运动",
          "保持充足睡眠，规律作息",
          "多喝水，每天不少于1500ml"
        ];
      case "偏胖":
        return [
          "控制热量摄入，减少高糖高脂食物",
          "增加有氧运动，每周至少5次，每次30分钟",
          "避免久坐，每小时起身活动5分钟",
          "晚餐适量减少主食摄入"
        ];
      case "肥胖":
        return [
          "建议咨询专业营养师制定饮食计划",
          "在医生指导下进行科学减重",
          "每天进行45分钟以上的有氧运动",
          "定期监测体重和身体指标"
        ];
      default:
        return [];
    }
  }

  // 根据BMI生成个性化运动规划
  List<String> get exercisePlan {
    final status = bmiStatus;
    switch (status) {
      case "偏瘦":
        return [
          "周一：力量训练（上肢）40分钟",
          "周三：力量训练（下肢）40分钟",
          "周五：力量训练（核心）40分钟",
          "周日：户外散步30分钟"
        ];
      case "正常":
        return [
          "周一：跑步30分钟",
          "周三：跳绳20分钟",
          "周五：力量训练40分钟",
          "周日：户外骑行1小时"
        ];
      case "偏胖":
        return [
          "周一：快走45分钟",
          "周三：游泳30分钟",
          "周五：慢跑30分钟",
          "周日：瑜伽40分钟"
        ];
      case "肥胖":
        return [
          "周一：慢走30分钟",
          "周三：慢走30分钟",
          "周五：慢走30分钟",
          "周日：太极20分钟"
        ];
      default:
        return [];
    }
  }
}

