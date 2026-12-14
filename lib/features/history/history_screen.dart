import 'package:material_ui/material_ui.dart';

import '../../core/widgets/phase_placeholder_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderScreen(title: 'History', phase: 6);
  }
}
