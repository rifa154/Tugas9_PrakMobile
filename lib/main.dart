
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'login_page.dart';
import 'todo_page.dart';

const Color pink = Color(0xFFD978A1);
const Color backgroundPink = Color(0xFFFFF8FB);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pink Auth',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundPink,
        colorScheme: ColorScheme.fromSeed(
          seedColor: pink,
          primary: pink,
          surface: Colors.white,
        ),
        fontFamily: 'Roboto',
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: backgroundPink,
            body: Center(
              child: CircularProgressIndicator(color: pink),
            ),
          );
        }

        if (snapshot.hasData) {
          return const TodoPage();
        }

        return const LoginPage();
      },
    );
  }
}