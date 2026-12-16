import 'dart:async';

import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/camera/camera_service.dart';

/// Phase 1 live camera check. Later phases add pose, counting and voice here.
class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen>
    with WidgetsBindingObserver {
  final CameraService _camera = CameraService();
  late final StreamSubscription<CameraImage> _frameSubscription;
  Timer? _refreshTimer;
  int _frameCount = 0;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _frameSubscription = _camera.frames.listen((_) => _frameCount++);
    // Rebuild at 1 Hz, never once per camera frame.
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _frameCount > 0) setState(() {});
    });
    unawaited(_startCamera());
  }

  Future<void> _startCamera() async {
    await _camera.initialize();
    if (!mounted) return;
    setState(() {});
    if (_camera.isReady) await _camera.startFrameStream();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.paused ||
        lifecycle == AppLifecycleState.detached) {
      unawaited(_camera.pause());
    } else if (lifecycle == AppLifecycleState.resumed) {
      unawaited(_camera.resume());
    }
  }

  Future<void> _togglePreview() async {
    if (_paused) {
      await _camera.resume();
    } else {
      await _camera.pause();
    }
    if (!mounted) return;
    setState(() => _paused = !_paused);
  }

  Future<void> _switchCamera() async {
    setState(() {});
    await _camera.switchCamera();
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool ready = _camera.isReady;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (ready)
              ColoredBox(
                color: Colors.black,
                child: Center(child: CameraPreview(_camera.controller!)),
              )
            else
              Center(child: _statusView()),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        tooltip: 'Back',
                      ),
                      const Expanded(
                        child: Text(
                          'Camera check',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      ),
                      IconButton(
                        onPressed: () => unawaited(_switchCamera()),
                        icon: const Icon(Icons.cameraswitch, color: Colors.white),
                        tooltip: 'Switch camera',
                      ),
                    ],
                  ),
                ),
              ),
            if (ready)
              Positioned(
                bottom: 24,
                left: 20,
                right: 20,
                child: Row(
                  children: <Widget>[
                    ElevatedButton.icon(
                      onPressed: () => unawaited(_togglePreview()),
                      icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
                      label: Text(_paused ? 'Resume' : 'Pause'),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Frames received: $_frameCount\nPose tracking: Phase 2',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statusView() {
    if (_camera.state == CameraState.initializing ||
        _camera.state == CameraState.uninitialized) {
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Starting camera…', style: TextStyle(color: Colors.white)),
        ],
      );
    }
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.no_photography, size: 64, color: Colors.white70),
          const SizedBox(height: 16),
          Text(
            _camera.errorMessage ?? 'The camera is unavailable.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => unawaited(_startCamera()),
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    _frameSubscription.cancel();
    unawaited(_camera.dispose());
    super.dispose();
  }
}
