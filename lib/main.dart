import 'package:flexybank_intership/Views/AuthViews/Onboarding/OnboardingScreen.dart';
import 'package:flexybank_intership/Views/AuthViews/SignUp/SignUpScreen.dart';
import 'package:flexybank_intership/Views/core/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'view_model/auth_view_model.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthViewModel(),
      child: MaterialApp(
        title: 'FlexyBanq',
        theme: AppTheme.lightTheme,
        home: const OnboardingScreen(),
      ),
    );
  }
}
