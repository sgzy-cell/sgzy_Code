import 'package:flutter/material.dart';
import 'package:schedule_hub/utils/jwt_util.dart';
import '../stores/user_store.dart';
import '../api/user_api.dart';
import 'ChangePassword.dart';

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  static const Color primary = Color(0xFF5B86E5);
  static const Color white = Colors.white;
  static const Color textPrimary = Color(0xFF2D3748);
  static const Color textSecondary = Color(0xFF718097);
  static const Color targetBlue = Color(0xFFD4E7FF);

  late final TextEditingController _usernameController;
  late final TextEditingController _nicknameController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  late final TextEditingController _studentIdController;
  late final TextEditingController _jwPasswordController;

  bool _isSaving = false;
  bool _obscureJwPassword = true;

  @override
  void initState() {
    super.initState();
    final userInfo = UserStore().value;
    print('学号${userInfo.studentId}');
    print('密码${userInfo.jwPassword}');
    _usernameController = TextEditingController(text: userInfo.username);
    _nicknameController = TextEditingController(text: userInfo.nickname);
    _heightController = TextEditingController(text: userInfo.height == null || userInfo.height == 0.0 ? "" : userInfo.height.toString());
    _weightController = TextEditingController(text: userInfo.weight == null || userInfo.weight == 0.0 ? "" : userInfo.weight.toString());
    _studentIdController = TextEditingController(text: userInfo.studentId ?? "");
    _jwPasswordController = TextEditingController(text: userInfo.jwPassword ?? "");
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _nicknameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _studentIdController.dispose();
    _jwPasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final profileData = {
        'username': _usernameController.text.trim(),
        'nickname': _nicknameController.text.trim(),
        'height': double.tryParse(_heightController.text) ?? 175.0,
        'weight': double.tryParse(_weightController.text) ?? 65.0,
        'StudentId': _studentIdController.text.trim().isEmpty ? null : _studentIdController.text.trim(),
        'JWXTPwd': _jwPasswordController.text.trim().isEmpty ? null : _jwPasswordController.text.trim(),
      };

      final result = await UserApi.updateProfile(profileData);

      if (result['code'] == 0) {
        final token = result['data'];
        String username = JwtUtil.getUsername(token) ?? profileData['username'].toString();
        String nickname = JwtUtil.getNickname(token) ?? profileData['nickname'].toString();
        double height = JwtUtil.getHeight(token) ?? profileData['height'] as double;
        double weight = JwtUtil.getWeight(token) ?? profileData['weight'] as double;
        double bmi = JwtUtil.getBMI(token) ?? 0.0;
        String? studentId = JwtUtil.getStudentId(token) ?? profileData['StudentId'] as String?;
        String? jwPassword = JwtUtil.getJwPassword(token) ?? profileData['JWXTPwd'] as String?;

        UserStore().updateBasicInfo(username, nickname);
        UserStore().updateHeightWeight(height, weight);
        UserStore().updateBMI(bmi);
        UserStore().updateStudentInfo(studentId, jwPassword);
        print("用户资料更新成功: $username, $nickname, $height cm, $weight kg, BMI: $bmi");

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Row(
                children: [
                  Icon(Icons.check_circle, color: white),
                  SizedBox(width: 12),
                  Text("保存成功"),
                ],
              ),
              backgroundColor: primary,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }
      } else {
        throw Exception(result['message'] ?? '保存失败');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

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
                  '账户设置',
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
                    Icons.settings,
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
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    _buildSectionTitle("基本信息"),
                    const SizedBox(height: 16),
                    _buildInputItem(
                      title: "用户名",
                      controller: _usernameController,
                      icon: Icons.person_outline,
                      hint: "请输入您的用户名",
                    ),
                    const SizedBox(height: 16),
                    _buildInputItem(
                      title: "昵称",
                      controller: _nicknameController,
                      icon: Icons.badge_outlined,
                      hint: "请输入您的昵称",
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle("教务系统信息"),
                    const SizedBox(height: 16),
                    _buildInputItem(
                      title: "学号",
                      controller: _studentIdController,
                      icon: Icons.school_outlined,
                      hint: "请输入您的学号",
                    ),
                    const SizedBox(height: 16),
                    _buildInputItem(
                      title: "教务系统密码",
                      controller: _jwPasswordController,
                      icon: Icons.admin_panel_settings_outlined,
                      hint: "请输入教务系统登录密码",
                      obscureText: _obscureJwPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureJwPassword ? Icons.visibility_off : Icons.visibility,
                          color: textSecondary,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureJwPassword = !_obscureJwPassword;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSectionTitle("健康资料"),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildInputItem(
                            title: "身高 (cm)",
                            controller: _heightController,
                            icon: Icons.height,
                            keyboardType: TextInputType.number,
                            hint: "请输入身高信息",
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildInputItem(
                            title: "体重 (kg)",
                            controller: _weightController,
                            icon: Icons.monitor_weight_outlined,
                            keyboardType: TextInputType.number,
                            hint: "请输入体重信息",
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildActionItem(
                      title: "修改密码",
                      subtitle: "定期更换密码保护账号安全",
                      icon: Icons.lock_outline,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ChangePasswordPage()),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          backgroundColor: primary,
                          elevation: 2,
                          shadowColor: primary.withOpacity(0.3),
                        ),
                        onPressed: _isSaving ? null : _saveProfile,
                        child: _isSaving
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(white),
                          ),
                        )
                            : const Text(
                          "保存修改",
                          style: TextStyle(fontSize: 16, color: white, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primary, Color(0xFF7B9FEA)],
            ),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildInputItem({
    required String title,
    required TextEditingController controller,
    required IconData icon,
    TextInputType? keyboardType,
    String? hint,
    bool? obscureText,
    Widget? suffixIcon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText ?? false,
          decoration: InputDecoration(
            prefixIcon: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary.withOpacity(0.15), primary.withOpacity(0.08)],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              child: Icon(icon, color: primary, size: 20),
            ),
            suffixIcon: suffixIcon,
            hintText: hint,
            hintStyle: TextStyle(color: textSecondary.withOpacity(0.5), fontSize: 13),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: primary.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: primary.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: primary, width: 2),
            ),
            filled: true,
            fillColor: const Color(0xFFEBF2FF),
            contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildActionItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFFEBF2FF),
              white,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primary.withOpacity(0.15), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5B86E5), Color(0xFF7B9FEA)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: textSecondary.withOpacity(0.5), size: 14),
          ],
        ),
      ),
    );
  }
}
