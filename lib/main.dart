import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  // Ye ensure karta hai ki Flutter engine initialize ho gaya ho
  // Kyuki hum async Firebase initialize kar rahe hain
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase ko app start hote hi initialize kar diya
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Riverpod ka root container
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // 🎯 Ye automatically check karega user logged in hai ya nahi
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // Jab tak Firebase user check kar raha hai
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // Agar user logged in hai
          if (snapshot.hasData) {
            return const HomeScreen();
          }

          // Agar login nahi hai
          return const LoginScreen();
        },
      ),
    );
  }
}
