
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/device_service.dart';
import 'services/theme_service.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await ThemeService.instance.loadTheme();

  runApp(const SmartIoTApp());
}

class SmartIoTApp extends StatelessWidget {
  const SmartIoTApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeService.instance,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Smart IoT',

          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFF5F7FA),
          ),

          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFF101820),
          ),

          themeMode: ThemeService.instance.themeMode,

          home: StreamBuilder<User?>(
            stream: AuthService.instance.userChanges,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const LoadingScreen();
              }

              if (snapshot.hasError) {
                return const AccessDeniedScreen(
                  message: 'Unable to check login status.',
                );
              }

              final user = snapshot.data;

              if (user == null) {
                return const LoginScreen();
              }

              return StreamBuilder<String?>(
                stream: DeviceService.instance.watchRole(user.uid),
                builder: (context, roleSnapshot) {
                  if (roleSnapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const LoadingScreen();
                  }

                  if (roleSnapshot.hasError) {
                    return const AccessDeniedScreen(
                      message: 'Unable to verify your account role.',
                    );
                  }

                  if (roleSnapshot.data == 'user') {
                    return const MainNavigationScreen();
                  }

                  return const AccessDeniedScreen(
                    message:
                        'This account does not have permission to access '
                        'the Smart Home application.',
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class AccessDeniedScreen extends StatelessWidget {
  final String message;

  const AccessDeniedScreen({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline,
                size: 65,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 18),
              const Text(
                'Access Denied',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  await AuthService.instance.signOut();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Log Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
