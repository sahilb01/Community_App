import 'dart:async';
import 'package:flutter/material.dart';
import 'package:anand_ms_main/screens/guest/guesthiddenDrawer.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<StatefulWidget> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<Splashscreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    // Initialize the animation controller and the animation itself
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();

    // Navigate to the next screen after the animation is done
    Timer(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const guestHiddenDrawer()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: <Widget>[
          Center(
            child: FadeTransition(
              opacity: _animation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Image.asset('assets/SplashScreenLogo.png'),
                  const SizedBox(height: 20),
                  const Text(
                    "Anand Club",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            bottom: 100, // Adjust this to control the distance from the bottom
            right: 20, // Adjust this to control the distance from the right
            child: Text(
              "~ Sahil",
              style: TextStyle(
                fontSize: 20,
                color: Color.fromARGB(255, 165, 206, 234),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
