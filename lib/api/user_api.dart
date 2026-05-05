import 'base_api.dart';
import '../constants/api_endpoints.dart';

class UserApi extends BaseApi {
  // 获取用户信息
  static Future<Map<String, dynamic>> getUserInfo() async {
    final response = await BaseApi.get(ApiEndpoints.userInfo);
    return response;
  }

  // 更新用户资料（通用方法，可以更新任意字段）
  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> profileData) async {
    final response = await BaseApi.put(ApiEndpoints.updateProfile, profileData);
    return response;
  }

  // 修改密码
  static Future<Map<String, dynamic>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String rePassword
  }) async {
    final response = await BaseApi.put(ApiEndpoints.changePassword, {
      'old_pwd': oldPassword,
      'new_pwd': newPassword,
      're_pwd': rePassword,
    });
    return response;
  }

  // 上传头像
  static Future<Map<String, dynamic>> uploadAvatar(String avatarUrl) async {
    final response = await BaseApi.post(ApiEndpoints.uploadAvatar, {
      'avatarUrl': avatarUrl,
    });
    return response;
  }
}
