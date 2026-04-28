class ApiEndpoints {
  // 认证相关
  static const String register = '/user/register';
  static const String login = '/user/login';
  static const String logout = '/logout';

  // 用户相关
  static const String userInfo = '/user/info';
  static const String updateProfile = '/user/update';
  static const String changePassword = '/user/change-password';
  static const String uploadAvatar = '/user/avatar';

  // 日程相关
  static const String schedules = '/schedules';
  static const String schedule = '/schedule';

  // 按日期查询
  static String schedulesByDate(String date) => '/schedules/date/$date';

  // 搜索日程
  static String searchSchedules(String keyword) => '/schedules/search?keyword=$keyword';
}
