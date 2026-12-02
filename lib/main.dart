import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:selab_lab7/pages/home_page.dart';
import 'package:selab_lab7/pages/signup_page.dart';
import 'package:selab_lab7/pages/login_page.dart';
import 'package:selab_lab7/pages/service_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://zwzqxzuhwiokboxjnxrg.supabase.co', 
    publishableKey: 'sb_publishable_M4lrPHvQ_us5-JSYdr-aOg_73mVYwZZ',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Professional UI App',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        primaryColor: Colors.blue,
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (_) => HomePage(),
        '/signup': (_) => SignUpPage(),
        '/login': (_) => LoginPage(),
        '/service': (_) => ServicePage(),
      },
    );
  }
}
