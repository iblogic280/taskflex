import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:todo_list/constants/constants.dart';
import 'package:todo_list/screen/onboarding_screen.dart';
import 'package:todo_list/screen/tasks_screen.dart';
import 'package:todo_list/services/app_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  bool _navigated = false;

  late final AnimationController _textController;

  @override
  void initState() {
    super.initState();

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    Future.delayed(const Duration(milliseconds: 250), () {
      if (mounted) {
        _textController.forward();
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _goToNextScreen() async {
    if (_navigated || !mounted) return;

    _navigated = true;

    final hasSeenOnboarding = await AppPreferences.hasSeenOnboarding();

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, animation, __) =>
            hasSeenOnboarding ? const TaskScreen() : const OnboardingScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: secondary,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Lottie.asset(
                  'assets/lottie/todo_animation.json',
                  width: 250,
                  repeat: false,
                  fit: BoxFit.contain,
                  onLoaded: (composition) {
                    Future.delayed(composition.duration, _goToNextScreen);
                  },
                ),

                const SizedBox(height: 24),

                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _textController,
                    curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
                  ),
                  child: const Text(
                    'TaskFlex',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                ScaleTransition(
                  scale: CurvedAnimation(
                    parent: _textController,
                    curve: const Interval(0.3, 0.7, curve: Curves.easeOutBack),
                  ),
                  child: Container(
                    width: 90,
                    height: 3,
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _textController,
                    curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
                  ),
                  child: Text(
                    'Organize • Focus • Achieve',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: textBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.4,
                    ),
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
