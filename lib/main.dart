import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/database_service.dart';
import 'theme.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = DatabaseService();
  await db.init();
  runApp(GhanaTaxApp(db: db));
}

class GhanaTaxApp extends StatelessWidget {
  final DatabaseService db;

  const GhanaTaxApp({super.key, required this.db});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<DatabaseService>.value(
      value: db,
      child: MaterialApp(
        title: 'Ghana Tax Collection',
        theme: AppTheme.theme,
        home: const SplashScreen(),
      ),
    );
  }
}
