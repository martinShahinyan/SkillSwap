import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'database/database_helper.dart';
import 'providers/auth_provider.dart';
import 'providers/skill_provider.dart';
import 'providers/user_provider.dart';
import 'screens/auth_screens.dart';
import 'screens/main_screens.dart';
import 'services/auth_service.dart';
import 'services/skill_service.dart';
import 'services/user_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.initialize();
  final db = DatabaseHelper.instance;
  final userService = UserService(db);
  final skillService = SkillService(db);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(auth: AuthService(db), users: userService)
            ..initialize(),
        ),
        ChangeNotifierProvider(create: (_) => UserProvider(userService)),
        ChangeNotifierProvider(create: (_) => SkillProvider(skillService)),
        Provider(create: (_) => userService),
      ],
      child: const SkillSwapApp(),
    ),
  );
}

class SkillSwapApp extends StatelessWidget {
  const SkillSwapApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SkillSwap',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
      );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) => Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.loading) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          return auth.isAuthenticated ? const MainShell() : const LoginScreen();
        },
      );
}
