import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

import 'auth/login.dart';
import 'onboarding.dart';

void main() async {
  // Garante que o Flutter inicializa antes de aceder à memória local
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final bool hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;

  runApp(EcoWearApp(hasSeenOnboarding: hasSeenOnboarding));
}

class EcoWearApp extends StatelessWidget {
  final bool hasSeenOnboarding;

  const EcoWearApp({super.key, required this.hasSeenOnboarding});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoWear',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: GoogleFonts.jost().fontFamily,
      ),
      // Mostra o Onboarding se for a primeira vez; caso contrário, vai para o Login
      home: hasSeenOnboarding ? const LoginScreen() : const OnboardingScreen(),
    );
  }
}
