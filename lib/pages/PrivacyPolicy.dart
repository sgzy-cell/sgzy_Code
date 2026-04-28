import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  static const Color primary = Color(0xFF5B86E5);
  static const Color white = Colors.white;
  static const Color textPrimary = Color(0xFF2D3748);
  static const Color textSecondary = Color(0xFF718097);
  static const Color targetBlue = Color(0xFFD4E7FF);

  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: targetBlue,
      body: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                primary.withOpacity(0.15),
                const Color(0xFFB794F4).withOpacity(0.1)
              ]),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                    color: primary.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4))
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '隐私政策',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textPrimary),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.lock_outline,
                    color: white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                  color: white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 3))
                  ]),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Text(
                  """欢迎使用本应用。
我们高度重视您的个人隐私与信息安全，本政策将向您说明我们如何收集、使用、存储和保护您的个人信息。

一、信息收集
1. 仅收集您主动填写的资料：用户名、邮箱、身高、体重等健康相关信息。
2. 不会主动获取手机相册、定位、通讯录等敏感权限。

二、信息使用
1. 用于计算BMI、生成个性化健康规划与运动建议。
2. 不会将您的个人信息出售或共享给第三方。

三、信息保存
1. 所有用户数据仅在本地临时保存，无云端恶意上传。
2. 卸载应用后本地数据将自动清除。

四、信息安全
1. 采用本地安全存储方式保护您的资料。
2. 我们会持续优化安全策略，保障您的信息安全。

五、您的权利
您可以随时在账户设置中修改、编辑个人资料，自主管理个人信息。

如对隐私政策有疑问，可通过帮助与反馈联系我们。""",
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.8,
                    color: textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
