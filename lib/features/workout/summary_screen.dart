import 'package:material_ui/material_ui.dart';

import '../../core/widgets/phase_placeholder_screen.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderScreen(title: 'Set summary', phase: 6);
  }
}
