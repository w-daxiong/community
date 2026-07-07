import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _codeSent = false;
  int _countdown = 0;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_phoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请先输入手机号')));
      return;
    }
    setState(() {
      _codeSent = true;
      _countdown = 60;
    });
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _countdown--);
      return _countdown > 0;
    });
  }

  Future<void> _onRegister() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isLoading = false);
    // TODO: 跳转到主页
  }

  @override
  Widget build(BuildContext context) {

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(28, 20, 28, 30),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '创建你的账号',
              style: TextStyle(fontFamily: 'Inter', fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A)),
            ),
            const SizedBox(height: 4),
            const Text(
              '填写以下信息完成注册',
              style: TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w400, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 24),

            _buildLabel('手机号'),
            const SizedBox(height: 6),
            _buildTextField(
              controller: _phoneController,
              hint: '请输入手机号',
              prefixIcon: Icons.smartphone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) => v == null || v.length < 11 ? '请输入正确的手机号' : null,
            ),
            const SizedBox(height: 16),

            _buildLabel('验证码'),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _codeController,
                    hint: '验证码',
                    prefixIcon: Icons.shield_outlined,
                    keyboardType: TextInputType.number,
                    validator: (v) => v == null || v.isEmpty ? '请输入验证码' : null,
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _codeSent && _countdown > 0 ? null : _sendCode,
                  child: Container(
                    width: 100, // 按钮宽度收窄
                    height: 48, // 高度与瘦身后的输入框保持一致
                    margin: const EdgeInsets.only(top: 0), // 对齐上方
                    decoration: BoxDecoration(
                      color: _codeSent && _countdown > 0 ? const Color(0xFFF6F7F8) : const Color(0xFF6366F1).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        _codeSent && _countdown > 0 ? '${_countdown}s 后重发' : '获取验证码',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _codeSent && _countdown > 0 ? const Color(0xFF9CA3AF) : const Color(0xFF6366F1),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildLabel('设置密码'),
            const SizedBox(height: 6),
            _buildTextField(
              controller: _passwordController,
              hint: '请设置密码（至少6位）',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: _obscurePassword,
              suffixIcon: _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              onSuffixTap: () => setState(() => _obscurePassword = !_obscurePassword),
              validator: (v) => v == null || v.length < 6 ? '密码不能少于6位' : null,
            ),
            const SizedBox(height: 24),

            _buildPrimaryButton(
              label: '立即注册',
              gradient: const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF8B8FFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shadowColor: const Color(0xFF6366F1),
              onTap: _onRegister,
              isLoading: _isLoading,
            ),
            const SizedBox(height: 16),

            Wrap(
              alignment: WrapAlignment.center,
              runAlignment: WrapAlignment.center,
              children: [
                const Text('注册即代表同意', style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: Color(0xFF9CA3AF))),
                GestureDetector(
                  onTap: () {},
                  child: const Text('《用户协议》', style: TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6366F1))),
                ),
                const Text('和', style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: Color(0xFF9CA3AF))),
                GestureDetector(
                  onTap: () {},
                  child: const Text('《隐私政策》', style: TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFF6366F1))),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    bool obscureText = false,
    IconData? suffixIcon,
    VoidCallback? onSuffixTap,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: Color(0xFF1A1A1A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontFamily: 'Inter', fontSize: 14, color: Color(0xFF9CA3AF)),
        prefixIcon: Icon(prefixIcon, size: 18, color: const Color(0xFF9CA3AF)),
        suffixIcon: suffixIcon != null
            ? GestureDetector(onTap: onSuffixTap, child: Icon(suffixIcon, size: 18, color: const Color(0xFF9CA3AF)))
            : null,
        filled: true,
        fillColor: const Color(0xFFF6F7F8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.2)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFF3F4F6), width: 1.2)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 1.2)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red, width: 1.2)),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required LinearGradient gradient,
    required Color shadowColor,
    required VoidCallback onTap,
    required bool isLoading,
  }) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: shadowColor.withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Text(
            label,
            style: const TextStyle(fontFamily: 'Inter', fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
      ),
    );
  }
}