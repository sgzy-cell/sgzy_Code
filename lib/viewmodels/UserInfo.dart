// 用户信息模型
class UserInfo {
  final String username;
  final String nickname;
  final int role; // 0: 普通用户, 1: 管理员
  final double? height; // 单位：cm
  final double? weight; // 单位：kg
  final double? bmi;
  final String? studentId;
  final String? jwPassword;

  UserInfo({
    required this.username,
    required this.nickname,
    required this.role,
    this.height,
    this.weight,
    this.bmi,
    this.studentId,
    this.jwPassword,
  });

  // 复制对象并修改属性
  UserInfo copyWith({
    String? username,
    String? nickname,
    int? role,
    double? height,
    double? weight,
    double? bmi,
    String? studentId,
    String? jwPassword,
  }) {
    return UserInfo(
      username: username ?? this.username,
      nickname: nickname ?? this.nickname,
      role: role ?? this.role,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      bmi: bmi ?? this.bmi,
      studentId: studentId ?? this.studentId,
      jwPassword: jwPassword ?? this.jwPassword,
    );
  }
}