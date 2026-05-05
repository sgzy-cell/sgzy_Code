import 'package:jwt_decoder/jwt_decoder.dart';

class JwtUtil {
  // 解码 Token，返回 payload 数据
  static Map<String, dynamic> decode(String token) {
    try {
      return JwtDecoder.decode(token);
    } catch (e) {
      throw Exception('Token 解码失败: ${e.toString()}');
    }
  }

  // 检查 Token 是否已过期
  static bool isExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (e) {
      return true; // 如果解码失败，视为已过期
    }
  }

  // 获取 Token 的过期时间
  static DateTime? getExpirationDate(String token) {
    try {
      return JwtDecoder.getExpirationDate(token);
    } catch (e) {
      return null;
    }
  }

  // 获取 Token 剩余有效时间（秒）
  static int? getTimeToExpiration(String token) {
    try {
      final expirationDate = JwtDecoder.getExpirationDate(token);
      if (expirationDate == null) return null;

      final now = DateTime.now();
      final difference = expirationDate.difference(now).inSeconds;
      return difference > 0 ? difference : 0;
    } catch (e) {
      return null;
    }
  }

  // 从 Token 中获取用户 ID
  static String? getUserId(String token) {
    try {
      final decoded = decode(token);
      return decoded['claims']['id']?.toString();
    } catch (e) {
      return null;
    }
  }

  // 从 Token 中获取用户名
  static String? getUsername(String token) {
    try {
      final decoded = decode(token);
      return decoded['claims']['username']?.toString();
    } catch (e) {
      return null;
    }
  }

  //从Token中获取昵称，如果没有昵称则返回用户名
  static String? getNickname(String token) {
    try {
      final decoded = decode(token);
      if (decoded['claims']['nickname'] == null) {
        return decoded['claims']['username']?.toString();
      }
      return decoded['claims']['nickname']?.toString();
    } catch(e) {
      return null;
    }
  }

  //从Token中获取角色
  static int? getRole(String token) {
    try {
      final decoded = decode(token);
      return decoded['claims']['role'] as int?;
    } catch (e) {
      return null;
    }
  }

  //从Token中获取身高
  static double? getHeight(String token) {
    try {
      final decoded = decode(token);
      print("列表${decoded}");
      // print("身高:${decoded['claims']['height'] as double?}");
      return decoded['claims']['height'] as double?;
    } catch (e) {
      return null;
    }
  }

  //从Token中获取体重
  static double? getWeight(String token) {
    try {
      final decoded = decode(token);
      // print("体重:${decoded['claims']['weight'] as double?}");
      return decoded['claims']['weight'] as double?;
    } catch (e) {
      return null;
    }
  }

  //从Token获取BMI
  static double? getBMI(String token) {
    try {
      final decoded = decode(token);
      // print("BMI:${decoded['claims']['bmi']}");
      return decoded['claims']['bmi'] as double?;
    } catch (e) {
      return null;
    }
  }
  static String? getStudentId(String token) {
    try {
      final decoded = decode(token);
      return decoded['claims']['studentid']?.toString();
    } catch (e) {
      return null;
    }
  }

  static String? getJwPassword(String token) {
    try {
      final decoded = decode(token);
      return decoded['claims']['jwxtpwd']?.toString();
    } catch (e) {
      return null;
    }
  }

  // 验证 Token 是否有效（未过期且可解码）
  static bool isValid(String token) {
    if (token.isEmpty) return false;
    try {
      return !JwtDecoder.isExpired(token);
    } catch (e) {
      return false;
    }
  }
}
