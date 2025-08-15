import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phone_book_machine_test/features/auth/screens/splash_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/commons/global_variables/global_variables.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://creiytueprnomdxfbtbc.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNyZWl5dHVlcHJub21keGZidGJjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQ4Mjk0MjksImV4cCI6MjA3MDQwNTQyOX0.8SaS4VsiSY82o3rcWAtlufYKRpy43VN6HkfiqgbFkOk',
  );
  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    height = MediaQuery.of(context).size.height;
    width = MediaQuery.of(context).size.width;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Phone Book App',
      home: SplashScreen(),
    );
  }
}
