import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(body: Center(
    child: TweenAnimationBuilder<double>(tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      builder: (context, value, child) => Opacity(opacity: value,
        child: Transform.translate(offset: Offset(0, 20 * (1 - value)), child: child)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(30)),
          child: Icon(Icons.eco_rounded, color: Theme.of(context).colorScheme.onPrimary, size: 56)),
        const SizedBox(height: 24),
        Text('HabitFlow', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12), const Text('Build Better Habits, One Day at a Time.'),
      ]),
    ),
  ));
}
