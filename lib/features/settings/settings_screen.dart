import 'package:material_ui/material_ui.dart';

import '../../core/widgets/phase_placeholder_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderScreen(title: 'Settings', phase: 6);
  }
}
