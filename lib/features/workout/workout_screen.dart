import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/camera/camera_service.dart';
import '../../core/pose/pose_service.dart';
import 'skeleton_painter.dart';

/// Phase 2: live camera + on-device pose detection + skeleton overlay.
class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen>
    with WidgetsBindingObserver {
  final CameraService _camera = CameraService();
  final PoseService _poseService = PoseService();
  StreamSubscription<CameraImage>? _frameSubscription;
  Timer? _refreshTimer;
  int _frameCount = 0;
  bool _paused = false;
  Pose? _pose;
  Size _imageSize = Size.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Rebuild at ~10 Hz max for overlay updates; never once per camera frame.
    _refreshTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted && _frameCount > 0) setState(() {});
    });
    unawaited(_startCamera());
  }

  Future<void> _startCamera() async {
    await _camera.initialize();
    if (!mounted) return;
    setState(() {});
    if (_camera.isReady) await _startPoseStream();
  }

  Future<void> _startPoseStream() async {
    await _frameSubscription?.cancel();
    _frameSubscription = _camera.frames.listen((CameraImage image) {
      _frameCount++;
      _imageSize = ui.Size(image.width.toDouble(), image.height.toDouble());
      unawaited(_handleFrame(image));
    });
    await _camera.startFrameStream();
  }

  Future<void> _handleFrame(CameraImage image) async {
    if (_paused) return;
    final Pose? pose = await _poseService.processFrame(
      image,
      _camera.sensorOrientation,
    );
    if (pose != null && mounted && !_paused) {
      _pose = pose;
    }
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
      _paused = false;
      await _camera.startFrameStream();
      await _startPoseStream();
    } else {
      _paused = true;
      await _frameSubscription?.cancel();
      _frameSubscription = null;
      await _camera.stopFrameStream();
    }
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _switchCamera() async {
    await _frameSubscription?.cancel();
    _frameSubscription = null;
    _pose = null;
    final bool wasPaused = _paused;
    setState(() {});
    await _camera.switchCamera();
    if (_camera.isReady && !wasPaused) {
      await _startPoseStream();
    } else if (wasPaused) {
      await _camera.stopFrameStream();
    }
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
                child: Center(child: _cameraPreviewWithOverlay()),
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
                        'Pose check',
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
                        'Frames: $_frameCount\nPose: ${_pose == null ? 'searching…' : 'detected'}',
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

  Widget _cameraPreviewWithOverlay() {
    final CameraController controller = _camera.controller!;
    final Size previewSize =
        controller.value.previewSize ?? const Size(480, 720);
    // previewSize is landscape; swap to portrait/upright dimensions.
    final double previewW = previewSize.height;
    final double previewH = previewSize.width;

    return ClipRect(
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: previewW,
            height: previewH,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                CameraPreview(controller),
                CustomPaint(
                  painter: SkeletonPainter(
                    pose: _pose,
                    imageSize: _imageSize == Size.zero
                        ? Size(previewSize.width, previewSize.height)
                        : _imageSize,
                    sensorOrientation: _camera.sensorOrientation,
                    lensDirection: _camera.direction,
                  ),
                ),
              ],
            ),
          ),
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
    unawaited(_frameSubscription?.cancel());
    unawaited(_poseService.dispose());
    unawaited(_camera.dispose());
    super.dispose();
  }
}
