import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/task_controller.dart'; // 1. Đã import thêm TaskController mới tạo
import 'core/routes/app_routes.dart';
import 'screens/project_list_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const TeamTaskApp());
}

class TeamTaskApp extends StatelessWidget {
  const TeamTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              AuthController(), // SplashScreen sẽ tự gọi checkAuthentication() khi app khởi động
        ),
        ChangeNotifierProvider(
          create: (_) => TaskController(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Team Task Management',
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        home: const SplashScreen(),
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}
