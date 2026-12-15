import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.chat_bubble_outline, size: 64),
            SizedBox(height: 20,),
            Text("Connectly", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            SizedBox(height: 24),
            CircularProgressIndicator()
          ],
        ),
      )
    );
  }
}

