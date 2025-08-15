import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phone_book_machine_test/core/commons/global_variables/global_variables.dart';

import '../../../core/commons/navigation_bar.dart';
import '../../../core/utils/user_storage.dart';
import '../../../theme/palette.dart';
import '../controller/auth_controller.dart';
import 'signup_screen.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) return 'Enter a valid email';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Palette.blackColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: width * 0.08),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(height: height * 0.2),
              Text(
                "Welcome Back",
                style: GoogleFonts.urbanist(
                  color: Palette.primaryColor,
                  fontSize: height * 0.035,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: height * 0.02),
              Text(
                "Sign in to continue",
                style: GoogleFonts.urbanist(
                  color: Colors.white54,
                  fontSize: height * 0.02,
                ),
              ),
              SizedBox(height: height * 0.09),
              TextFormField(
                controller: emailController,
                validator: _validateEmail,
                style: GoogleFonts.urbanist(color: Colors.white),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.email, color: Colors.white54),
                  hintText: 'Email',
                  hintStyle: GoogleFonts.urbanist(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: height * 0.025),
              TextFormField(
                controller: passwordController,
                validator: _validatePassword,
                obscureText: true,
                style: GoogleFonts.urbanist(color: Colors.white),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock, color: Colors.white54),
                  hintText: 'Password',
                  hintStyle: GoogleFonts.urbanist(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.grey[900],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: height * 0.04),
              SizedBox(
                width: double.infinity,
                height: height * 0.065,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Palette.primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final success = await ref
                          .read(authControllerProvider.notifier)
                          .signIn(
                              emailController.text, passwordController.text);

                      if (success) {
                        final userId = ref
                            .read(authControllerProvider.notifier)
                            .currentUserId;
                        if (userId != null) {
                          await UserStorage.saveUserId(userId);
                        }
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const NavBar()),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sign In Failed')),
                        );
                      }
                    }
                  },
                  child: const Text(
                    'Sign In',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
              SizedBox(height: height * 0.02),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SignUpScreen()),
                  );
                },
                child: Text(
                  "Don't have an account? Sign Up",
                  style: GoogleFonts.urbanist(color: Palette.primaryColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
