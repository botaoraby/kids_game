import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/mascot.dart';
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  static const List<String> _avatars = [
    '🦁', '🐼', '🦊', '🐯', '🐸', '🐵', '🦄', '🐙',
  ];

  static const List<String> _grades = [
    'الصف الأول الابتدائي',
    'الصف الرابع الابتدائي',
  ];

  final AuthService _authService = AuthService();
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();

  bool _isRegisterMode = false;
  bool _isLoading = false;
  String _avatar = AuthService.defaultAvatar;
  String _selectedGrade = AuthService.defaultGrade;
  String? _errorMessage;

  Future<void> _submit() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final error = _isRegisterMode
        ? await _authService.registerUser(
            username: _userController.text,
            password: _passController.text,
            email: _emailController.text,
            grade: _selectedGrade,
            avatar: _avatar,
          )
        : await _authService.loginUser(
            username: _userController.text,
            password: _passController.text,
          );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _errorMessage = error;
    });

    if (error == null) {
      final activeUser =
          await _authService.getCurrentUser() ?? _userController.text.trim();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(username: activeUser)),
      );
    }
  }

  Future<void> _showResetPasswordDialog() async {
    final resetUserCtrl = TextEditingController(text: _userController.text);
    final resetEmailCtrl = TextEditingController(text: _emailController.text);
    final resetPassCtrl = TextEditingController();
    String? dialogError;
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('إعادة تعيين كلمة المرور 🔑'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: resetUserCtrl,
                      decoration: const InputDecoration(
                        labelText: 'اسم المستخدم',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: resetEmailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'البريد الإلكتروني المسجل',
                        prefixIcon: Icon(Icons.email),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: resetPassCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'كلمة المرور الجديدة',
                        prefixIcon: Icon(Icons.lock_reset),
                      ),
                    ),
                    if (dialogError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        dialogError!,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setDialogState(() {
                            saving = true;
                            dialogError = null;
                          });
                          final err = await _authService.resetPassword(
                            username: resetUserCtrl.text,
                            email: resetEmailCtrl.text,
                            newPassword: resetPassCtrl.text,
                          );
                          if (!ctx.mounted) return;
                          if (err != null) {
                            setDialogState(() {
                              saving = false;
                              dialogError = err;
                            });
                            return;
                          }
                          Navigator.pop(ctx);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('تم تحديث كلمة المرور بنجاح، يمكنك تسجيل الدخول الآن'),
                            ),
                          );
                        },
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('تحديث كلمة المرور'),
                ),
              ],
            );
          },
        );
      },
    );

    resetUserCtrl.dispose();
    resetEmailCtrl.dispose();
    resetPassCtrl.dispose();
  }

  @override
  void dispose() {
    _userController.dispose();
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Mascot(
                    message: _isRegisterMode
                        ? 'أهلاً بالبطل الجديد! اختر صورتك وسنتك الدراسية 🎉'
                        : 'مرحباً بك في أذكياء المدارس! 🌟',
                  ),
                  const SizedBox(height: 20),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _isRegisterMode ? 'تسجيل حساب جديد' : 'تسجيل الدخول',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_isRegisterMode) ...[
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (final a in _avatars)
                                  GestureDetector(
                                    onTap: () => setState(() => _avatar = a),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      width: 56,
                                      height: 56,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _avatar == a
                                            ? AppTheme.brightYellow.withValues(alpha: 0.5)
                                            : Colors.grey.shade100,
                                        border: Border.all(
                                          color: _avatar == a
                                              ? AppTheme.primaryBlue
                                              : Colors.transparent,
                                          width: 3,
                                        ),
                                      ),
                                      child: Text(a, style: const TextStyle(fontSize: 30)),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextField(
                            controller: _userController,
                            style: const TextStyle(fontSize: 18),
                            decoration: const InputDecoration(
                              labelText: 'اسم المستخدم',
                              prefixIcon: Icon(Icons.person),
                            ),
                          ),
                          if (_isRegisterMode) ...[
                            const SizedBox(height: 14),
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(fontSize: 18),
                              decoration: const InputDecoration(
                                labelText: 'البريد الإلكتروني',
                                prefixIcon: Icon(Icons.email),
                              ),
                            ),
                            const SizedBox(height: 14),
                            DropdownButtonFormField<String>(
                              value: _selectedGrade,
                              decoration: const InputDecoration(
                                labelText: 'السنة الدراسية',
                                prefixIcon: Icon(Icons.school),
                              ),
                              items: _grades
                                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedGrade = val);
                                }
                              },
                            ),
                          ],
                          const SizedBox(height: 14),
                          TextField(
                            controller: _passController,
                            obscureText: true,
                            style: const TextStyle(fontSize: 18),
                            decoration: const InputDecoration(
                              labelText: 'كلمة المرور',
                              prefixIcon: Icon(Icons.lock),
                            ),
                            onSubmitted: (_) => _submit(),
                          ),
                          if (!_isRegisterMode)
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton(
                                onPressed: _showResetPasswordDialog,
                                child: const Text('نسيت كلمة المرور؟ إعادة تعيين'),
                              ),
                            ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _errorMessage!,
                              style: TextStyle(
                                color: Colors.red.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _isLoading ? null : _submit,
                              child: _isLoading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : Text(_isRegisterMode ? 'إنشاء الحساب والدخول' : 'دخول'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _isRegisterMode = !_isRegisterMode;
                                _errorMessage = null;
                              });
                            },
                            child: Text(
                              _isRegisterMode
                                  ? 'لديك حساب بالفعل؟ تسجيل الدخول'
                                  : 'ليس لديك حساب؟ تسجيل جديد',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}