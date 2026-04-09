import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/staff_provider.dart';
import 'screens/admin_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StaffSearchAdminApp());
}

class StaffSearchAdminApp extends StatelessWidget {
  const StaffSearchAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StaffProvider()..initialize(),
      child: MaterialApp(
        title: 'StaffSearch - 運営管理',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const AdminScreen(),
      ),
    );
  }
}
