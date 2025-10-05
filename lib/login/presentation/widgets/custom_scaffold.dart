import 'package:flutter/material.dart';

import 'animated_bubble_background.dart';

class CustomScaffold extends StatelessWidget {
  const CustomScaffold({super.key, this.child});
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Fond d'écran original
          Image.asset(
            'assets/images/bg1.png',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),

          // Fond animé avec bulles
          Positioned.fill(
            child: IgnorePointer(child: AnimatedBubbleBackground()),
          ),

          // Contenu principal
          SafeArea(child: child!),
        ],
      ),
    );
  }
}
