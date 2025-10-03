import 'package:calmi/auth/signin.dart';
import 'package:calmi/auth/signup.dart';
import 'package:calmi/auth/welcome.dart';
import 'package:calmi/home.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner:false,
       
      initialRoute: "/welcome",
      routes: {
        "/welcome": (context) => WelcomePage(),
        "/signup": (context) => SignUpPage(),
        "/signin": (context) => SignInPage(),
        "/home": (context) => HomeScreen(),
      },
    );
  }
}
