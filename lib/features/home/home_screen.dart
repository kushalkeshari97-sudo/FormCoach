import 'package:material_ui/material_ui.dart';

import '../../core/widgets/primary_action_button.dart';
import '../../app.dart';

/// Phase 1 home shell: exercise list plus the entry point to the camera check.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FormCoach')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: <Widget>[
          Text(
            'Learn correct exercise form with on-device pose tracking.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          const ListTile(
            leading: Icon(Icons.accessibility_new),
            title: Text('Squat'),
            subtitle: Text('Setup guide and live coaching'),
          ),
          const ListTile(
            leading: Icon(Icons.fitness_center),
            title: Text('Push-up'),
            subtitle: Text('Setup guide and live coaching'),
          ),
          const SizedBox(height: 20),
          PrimaryActionButton(
            label: 'Open camera preview',
            icon: Icons.camera_alt,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.cameraPreview),
          ),
          const SizedBox(height: 12),
          PrimaryActionButton(
            label: 'History',
            icon: Icons.history,
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.history),
          ),
          const SizedBox(height: 12),
          PrimaryActionButton(
            label: 'Settings',
            icon: Icons.settings,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
        ],
      ),
    );
  }
}
