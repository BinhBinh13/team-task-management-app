import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/task_controller.dart'; // 1. Đã import thêm TaskController mới tạo
import 'core/routes/app_routes.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const TeamTaskApp());
}

class TeamTaskApp extends StatelessWidget {
  const TeamTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. Chuyển đổi thành MultiProvider để quản lý đa trạng thái
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthController()..loadCurrentUser(), // Tự động đọc phiên đăng nhập từ secure storage
        ),
        ChangeNotifierProvider(
          create: (_) => TaskController(), // 3. Đăng ký TaskController vào hệ thống của dự án
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Team Task Management',
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const LoginScreen(),
        // Tích hợp hệ thống định tuyến URL cho môi trường Web
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}