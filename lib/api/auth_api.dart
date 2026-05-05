import 'base_api.dart';
import '../constants/api_endpoints.dart';

class AuthApi extends BaseApi {
  // 用户注册
  static Future<Map<String, dynamic>> register(String username, String password) async {
    final response = await BaseApi.post(ApiEndpoints.register, {
      'username': username,
      'password': password,
    });

    return response;
  }

  // 用户登录
  static Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await BaseApi.post(ApiEndpoints.login, {
      'username': username,
      'password': password,
    });

    // 如果登录成功，保存Token
    if (response['code'] == 0 && response['data'] != null) {
      final tokenValue = response['data'];
      if (tokenValue != null) {
        final token = tokenValue.toString();
        await BaseApi.saveToken(token);
      }
    }
    return response;
  }

  // 退出登录
  static Future<void> logout() async {
    try {
      await BaseApi.post(ApiEndpoints.logout, {});
    } catch (e) {
      // 忽略后端错误，继续清除本地Token
      print('退出登录时后端请求失败: $e');
    } finally {
      // 无论后端是否成功，都清除本地Token
      await BaseApi.clearToken();
    }
  }
}
