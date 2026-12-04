import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/common.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}
class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _index = 0;
  bool _saving = false;
  static const _content = [
    (Icons.eco_rounded, 'Small habits.\nExtraordinary growth.', 'Build a routine that fits your life, one achievable action at a time.'),
    (Icons.insights_rounded, 'See how far\nyou have come.', 'Find your rhythm with honest statistics, streaks, and a calendar of your progress.'),
    (Icons.notifications_active_outlined, 'A little support.\nRight on time.', 'Set gentle reminders and celebrate meaningful milestones. Your habits work offline.'),
  ];
  @override
  void dispose() { _pages.dispose(); super.dispose(); }
  Future<void> _finish() async {
    setState(() => _saving = true);
    await guard(context, () => context.read<SettingsProvider>().completeOnboarding());
    if (mounted) setState(() => _saving = false);
  }
  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: ContentWidth(child: Column(children: [
    Align(alignment: Alignment.centerRight, child: TextButton(onPressed: _saving ? null : _finish, child: const Text('Skip'))),
    Expanded(child: PageView.builder(controller: _pages, itemCount: _content.length,
      onPageChanged: (index) => setState(() => _index = index),
      itemBuilder: (context, index) {
        final page = _content[index];
        return SingleChildScrollView(padding: const EdgeInsets.all(32), child: Column(children: [
          const SizedBox(height: 36),
          Container(padding: const EdgeInsets.all(40), decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer, borderRadius: BorderRadius.circular(48)),
            child: Icon(page.$1, size: 88, color: Theme.of(context).colorScheme.primary)),
          const SizedBox(height: 40),
          Text(page.$2, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 20), Text(page.$3, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
        ]));
      })),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [for (var i = 0; i < 3; i++)
      AnimatedContainer(duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.all(4), height: 7, width: i == _index ? 26 : 7,
        decoration: BoxDecoration(color: i == _index ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(8))),
    ]),
    Padding(padding: const EdgeInsets.all(24), child: SizedBox(width: double.infinity,
      child: FilledButton(onPressed: _saving ? null : () {
        if (_index == 2) { _finish(); } else {
          _pages.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
        }
      }, child: Text(_index == 2 ? 'Start my journey' : 'Continue')))),
  ]))));
}
