import 'package:material_ui/material_ui.dart';

import '../../core/widgets/phase_placeholder_screen.dart';

class SetupGuideScreen extends StatelessWidget {
  const SetupGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PhasePlaceholderScreen(title: 'Setup guide', phase: 5);
  }
}
