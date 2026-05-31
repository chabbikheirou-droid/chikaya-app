import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = 'citizen';
  bool _obscure = true;
  bool _isLoading = false;

  // ✅ التحقق من صحة الـ email
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$');
    return emailRegex.hasMatch(email);
  }

  Future<void> _register() async {
    // التحقق من الحقول الفارغة
    if (_usernameController.text.trim().isEmpty ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {
      _showMsg('Please fill in all fields', isError: true);
      return;
    }

    // ✅ التحقق من صحة الـ email
    if (!_isValidEmail(_emailController.text.trim())) {
      _showMsg('Please enter a valid email (e.g., name@gmail.com)',
          isError: true);
      return;
    }

    // التحقق من طول كلمة المرور
    if (_passwordController.text.length < 6) {
      _showMsg('Password must be at least 6 characters long',
          isError: true);
      return;
    }

    setState(() => _isLoading = true);

  // 1. إنشاء حساب في Supabase Auth
    try {
      final response = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (response.user == null) {
        _showMsg('Error creating account', isError: true);
        setState(() => _isLoading = false);
        return;
      }

      // 2. حفظ بيانات المستخدم في جدول users
      await supabase.from('users').insert({
        'id': response.user!.id,
        'username': _usernameController.text.trim(),
        'email': _emailController.text.trim(),
        'role': _selectedRole,
      });

      _showMsg('Account created successfully!');
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } on AuthException catch (e) {
      _showMsg(e.message, isError: true);
    } catch (e) {
      _showMsg('Error: ${e.toString()}', isError: true);
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _showMsg(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor:
          isError ? Colors.redAccent : const Color(0xFF059669),
      behavior: SnackBarBehavior.floating,
    ));
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Create an account")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Join the community',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A5F)),
              ),
              const Text('Create your account to get started',
                  style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 32),

              // Username
              TextField(
                controller: _usernameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'First Name',
                  prefixIcon:
                      Icon(Icons.person_outline, color: Color(0xFF2563EB)),
                ),
              ),
              const SizedBox(height: 16),

              // Email مع تلوين الحدود حسب الصحة
              StatefulBuilder(
                builder: (context, setFieldState) {
                  final email = _emailController.text.trim();
                  final isValid = email.isEmpty || _isValidEmail(email);
                  return TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) => setFieldState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      hintText: 'example@gmail.com',
                      prefixIcon: const Icon(Icons.email_outlined,
                          color: Color(0xFF2563EB)),
                      // ✅ أيقونة خضراء إذا صحيح
                      suffixIcon: email.isEmpty
                          ? null
                          : Icon(
                              _isValidEmail(email)
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              color: _isValidEmail(email)
                                  ? const Color(0xFF059669)
                                  : Colors.redAccent,
                            ),
                      // ✅ حدود حمراء إذا غلط
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: email.isEmpty
                              ? const Color(0xFFD1D5DB)
                              : isValid
                                  ? const Color(0xFF059669)
                                  : Colors.redAccent,
                          width: email.isEmpty ? 1 : 2,
                        ),
                      ),
                      // رسالة خطأ تحت الحقل
                      errorText: email.isNotEmpty && !isValid
                          ? 'Invalid email (e.g., name@gmail.com)'
                          : null,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Password
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline,
                      color: Color(0xFF2563EB)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Role
              const Text('Role',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF374151))),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _RoleOption(
                      title: 'Citizen',
                      icon: Icons.person,
                      selected: _selectedRole == 'citizen',
                      onTap: () =>
                          setState(() => _selectedRole = 'citizen'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _RoleOption(
                      title: 'Admin',
                      icon: Icons.admin_panel_settings,
                      selected: _selectedRole == 'admin',
                      onTap: () =>
                          setState(() => _selectedRole = 'admin'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _register,
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5),
                        )
                      : const Text('Create account'),
                ),
              ),
              const SizedBox(height: 16),

              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text.rich(
                    TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(color: Colors.grey),
                      children: [
                        TextSpan(
                          text: 'Log in',
                          style: TextStyle(
                            color: Color(0xFF2563EB),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOption({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFEFF6FF)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? const Color(0xFF2563EB)
                : const Color(0xFFE5E7EB),
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: selected
                    ? const Color(0xFF2563EB)
                    : Colors.grey,
                size: 30),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: selected
                    ? const Color(0xFF2563EB)
                    : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}