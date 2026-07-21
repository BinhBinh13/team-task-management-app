import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import 'forgot_password_screen.dart';
import 'member_home_screen.dart'; // Đã thêm import màn hình Member mới
import 'project_list_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  // Bạn có thể đổi mặc định thành 'member@gmail.com' và mật khẩu '123456' để tiện kiểm thử nhanh
  final _emailController = TextEditingController(text: 'manager@gmail.com');
  final _passwordController = TextEditingController(text: '123456');
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Team Task Management', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                    validator: (value) => value == null || value.trim().isEmpty ? 'Email is required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _obscure ? 'Show password' : 'Hide password',
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: (value) => value == null || value.isEmpty ? 'Password is required' : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                      ),
                      child: const Text('Forgot password'),
                    ),
                  ),
                  if (auth.errorMessage != null) Text(auth.errorMessage!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: auth.loading ? null : () async {
                      if (!_formKey.currentState!.validate()) return;
                      
                      final ok = await auth.login(_emailController.text, _passwordController.text);
                      if (!mounted || !ok) return;
                      
                      // Lấy thông tin user hiện tại sau khi đăng nhập thành công
                      final user = context.read<AuthController>().currentUser;
                      final role = user?.role;
                      final email = user?.email;

                      // Thực hiện rẽ nhánh điều hướng dựa trên Quyền và Email
                      if (mounted) {
                        Navigator.of(context).pushReplacement(MaterialPageRoute(
                          builder: (_) {
                            if (role == 'Manager') {
                              return const ProjectListScreen();
                            } else if (role == 'TeamMember' || role == 'Member' || email == 'member@gmail.com') {
                              return const MemberHomeScreen(); // Điều hướng đến trang Member của bạn
                            } else {
                              return const ProjectListScreen();
                            }
                          },
                        ));
                      }
                    },
                    child: auth.loading
                        ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Login'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text("Don't have an account? Register"),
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