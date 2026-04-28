class AppConfig {

  // 开发环境 - 本地测试用（模拟器使用）
  static const String devBaseUrl = 'http://localhost:8080/api';

  // 测试环境 - 局域网测试用（手机真机测试时需要）
  // 将 192.168.1.100 替换为你电脑的实际IP地址
  static const String testBaseUrl = 'http://192.168.205.4:8080';

  // 生产环境 - 正式上线用
  static const String prodBaseUrl = 'https://api.yourapp.com/api';

  // 当前使用的环境（根据需要切换）
  // static const String baseUrl = devBaseUrl;
  static const String baseUrl = testBaseUrl;  // 链接后端切换到这个
  // static const String baseUrl = prodBaseUrl;   // 发布时切换到这个

  // ==================== 超时配置 ====================
  static const int connectTimeout = 30000; // 连接超时 30秒
  static const int receiveTimeout = 30000; // 接收超时 30秒

  // ==================== 其他配置 ====================
  static const String appName = 'Schedule Hub';
  static const int pageSize = 20; // 分页大小
}
