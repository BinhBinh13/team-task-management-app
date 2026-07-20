import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_controller.dart';
import 'login_screen.dart';
import 'member_home_screen.dart';
import 'project_list_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkLogin());
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.task_alt, size: 64),
            SizedBox(height: 16),
            Text('Team Task Management', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 24),
            CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }

  Future<void> _checkLogin() async {
    final auth = context.read<AuthController>();
    final isLoggedIn = await auth.checkAuthentication(); // đọc token, gọi /auth/me, tự xoá token nếu hết hạn
    if (!mounted) return;

    if (!isLoggedIn) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }

    final role = auth.currentUser?.role;
    final email = auth.currentUser?.email;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) {
        if (role == 'Manager') {
          return const ProjectListScreen();
        } else if (role == 'TeamMember' || role == 'Member' || email == 'member@gmail.com') {
          return const MemberHomeScreen();
        } else {
          return const ProjectListScreen();
        }
      },
    ));
  }
}
