import 'package:material_ui/material_ui.dart';

import '../../core/widgets/phase_placeholder_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderScreen(title: 'Safety disclaimer', phase: 6);
  }
}
