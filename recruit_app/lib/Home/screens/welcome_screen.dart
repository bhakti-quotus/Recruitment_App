import 'package:flutter/material.dart';
import 'package:recruit_app/Utils/Fonts/app_fonts.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.flutter_dash, size: 100, color: Colors.blue),
                const SizedBox(height: 24),
                Text('Welcome', style: AppFontStyles.heading1),
                const SizedBox(height: 12),
                Text(
                  'Welcome to our Flutter application.\nLet\'s get started!',
                  textAlign: TextAlign.center,
                  style: AppFontStyles.bodyLarge,
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate to the next screen
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text('Get Started', style: AppFontStyles.button),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
