import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/task_controller.dart'; // 1. Đã import thêm TaskController mới tạo
import 'core/routes/app_routes.dart';
import 'screens/splash_screen.dart';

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
          create: (_) => AuthController(), // SplashScreen sẽ tự gọi checkAuthentication() khi app khởi động
        ),
        ChangeNotifierProvider(
          create: (_) => TaskController(), // 3. Đăng ký TaskController vào hệ thống của dự án
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Team Task Management',
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const SplashScreen(),
        // Tích hợp hệ thống định tuyến URL cho môi trường Web
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}