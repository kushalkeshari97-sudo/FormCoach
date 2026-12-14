import 'dart:async';

import 'package:camera/camera.dart';

/// Public camera state used by the UI to choose a loading, error or preview view.
enum CameraState {
  uninitialized,
  initializing,
  ready,
  denied,
  failed,
  disposed,
}

/// Owns the camera, its permissions and its lifecycle.
///
/// The rest of the app only sees a broadcast stream of frames. CameraImage
/// planes are reused by the platform, so listeners must read a frame immediately
/// and never keep a reference to it (nothing is written to disk).
class CameraService {
  CameraController? _controller;
  bool _streamWantedByCaller = false;
  final StreamController<CameraImage> _frames =
      StreamController<CameraImage>.broadcast();

  CameraState state = CameraState.uninitialized;
  String? errorMessage;

  Stream<CameraImage> get frames => _frames.stream;

  CameraController? get controller => _controller;

  bool get isReady =>
      state == CameraState.ready && _controller?.value.isInitialized == true;

  /// Initializes the back camera when available (full-body view for the rules).
  ///
  /// camera 0.12.2 requests the Android runtime permission itself and reports
  /// denial as a CameraException with code 'CameraAccessDenied'.
  Future<void> initialize() async {
    if (isReady || state == CameraState.initializing) return;
    state = CameraState.initializing;
    errorMessage = null;

    CameraController? pending;
    try {
      final List<CameraDescription> cameras = await availableCameras();
      if (cameras.isEmpty) {
        state = CameraState.failed;
        errorMessage = 'No camera was found on this device.';
        return;
      }

      final CameraDescription target = cameras.firstWhere(
        (CameraDescription c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      // Medium resolution keeps frame processing affordable on low-end phones.
      pending = CameraController(
        target,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await pending.initialize();

      // The screen may have been closed while permission was being granted.
      if (state == CameraState.disposed) {
        await pending.dispose();
        return;
      }
      _controller = pending;
      state = CameraState.ready;
    } on CameraException catch (e) {
      await _safeDispose(pending);
      state = _isPermissionError(e.code)
          ? CameraState.denied
          : CameraState.failed;
      errorMessage = _messageFor(e.code, e.description);
    } catch (e) {
      await _safeDispose(pending);
      state = CameraState.failed;
      errorMessage = 'Could not start the camera: $e';
    }
  }

  /// Starts delivering raw frames to listeners in memory.
  Future<void> startFrameStream() async {
    await initialize();
    final CameraController? controller = _controller;
    if (!isReady || controller == null || controller.value.isStreamingImages) {
      return;
    }
    _streamWantedByCaller = true;
    await controller.startImageStream((CameraImage image) {
      // A frame with no listener is simply dropped; nothing is buffered or saved.
      if (!_frames.isClosed && _frames.hasListener) {
        _frames.add(image);
      }
    });
  }

  /// Stops delivering frames, e.g. when the set ends.
  Future<void> stopFrameStream() async {
    _streamWantedByCaller = false;
    await _stopStreamNow();
  }

  /// App went to the background: release the camera and stop frame delivery.
  Future<void> pause() async {
    final CameraController? controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    await _stopStreamNow();
    await controller.pausePreview();
  }

  /// App came back: restore preview and any frame stream that was active.
  Future<void> resume() async {
    final CameraController? controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    await controller.resumePreview();
    if (_streamWantedByCaller) await startFrameStream();
  }

  Future<void> dispose() async {
    state = CameraState.disposed;
    _streamWantedByCaller = false;
    final CameraController? controller = _controller;
    _controller = null;
    if (controller != null) {
      await _stopStreamNow(controller);
      await _safeDispose(controller);
    }
    await _frames.close();
  }

  Future<void> _stopStreamNow([CameraController? controller]) async {
    final CameraController? active = controller ?? _controller;
    if (active != null &&
        active.value.isInitialized &&
        active.value.isStreamingImages) {
      await active.stopImageStream();
    }
  }

  Future<void> _safeDispose(CameraController? controller) async {
    if (controller == null) return;
    try {
      await controller.dispose();
    } catch (_) {
      // Disposing an uninitialized controller is harmless; never crash the UI.
    }
  }

  bool _isPermissionError(String code) =>
      code == 'CameraAccessDenied' ||
      code == 'CameraAccessDeniedWithoutPrompt' ||
      code == 'CameraAccessRestricted';

  String _messageFor(String code, String? description) {
    if (_isPermissionError(code)) {
      return 'Camera access is off. Allow it in Android Settings > Apps > '
          'FormCoach > Permissions, then try again.';
    }
    return description ?? 'The camera could not be started ($code).';
  }
}
