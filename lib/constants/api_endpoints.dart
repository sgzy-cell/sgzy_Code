class ApiEndpoints {
  // 认证相关
  static const String register = '/user/register';
  static const String login = '/user/login';
  static const String logout = '/logout';

  // 用户相关
  static const String userInfo = '/user/info';
  static const String updateProfile = '/user/update';
  static const String changePassword = '/user/updatePwd';
  static const String uploadAvatar = '/user/avatar';

  //管理员相关
  static const String getUsers = '/user/adminSeeUser';
  static const String editUser = '/user/adminEditUser';
  static const String getFeedbacks = '/feedbacks/adminSeeFeedback';

  // 日程相关
  static const String getSchedules = '/schedue/weekly';
  static const String addSchedule = '/schedue/add';
  static const String deleteSchedule = '/schedue/delete';


  // 搜索日程
  static String searchSchedules(String keyword) => '/schedules/search?keyword=$keyword';
}
