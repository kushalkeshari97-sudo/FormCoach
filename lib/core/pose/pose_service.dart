import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Converts camera frames to ML Kit input and runs on-device pose detection.
///
/// Frames are processed one at a time. While inference is running, newer frames
/// are dropped (only the latest is kept) to avoid memory buildup on low-end phones.
class PoseService {
  final PoseDetector _detector = PoseDetector(
    options: PoseDetectorOptions(
      model: PoseDetectionModel.base,
      mode: PoseDetectionMode.stream,
    ),
  );

  bool _busy = false;
  CameraImage? _pending;

  Future<Pose?> processFrame(CameraImage image, int sensorOrientation) async {
    if (_busy) {
      _pending = image;
      return null;
    }
    _busy = true;
    try {
      Pose? result = await _detect(image, sensorOrientation);
      // Drain only the latest dropped frame so we stay near real time.
      while (_pending != null) {
        final CameraImage next = _pending!;
        _pending = null;
        result = await _detect(next, sensorOrientation);
      }
      return result;
    } finally {
      _busy = false;
    }
  }

  Future<Pose?> _detect(CameraImage image, int sensorOrientation) async {
    final InputImage? input = _inputImageFromCameraImage(image, sensorOrientation);
    if (input == null) return null;
    final List<Pose> poses = await _detector.processImage(input);
    if (poses.isEmpty) return null;
    return poses.first;
  }

  InputImage? _inputImageFromCameraImage(
    CameraImage image,
    int sensorOrientation,
  ) {
    final InputImageFormat? format = InputImageFormatValue.fromRawValue(
      image.format.raw,
    );
    // Android YUV_420_888 comes through as nv21/yuv420_888; fall back safely.
    final InputImageFormat resolvedFormat = format ?? InputImageFormat.nv21;

    final InputImageRotation rotation =
        InputImageRotationValue.fromRawValue(sensorOrientation) ??
        InputImageRotation.rotation0deg;

    // Concatenate planes into one byte buffer as expected by ML Kit.
    final BytesBuilder allBytes = BytesBuilder(copy: false);
    for (final Plane plane in image.planes) {
      allBytes.add(plane.bytes);
    }
    final Uint8List bytes = allBytes.toBytes();

    final Size imageSize = Size(image.width.toDouble(), image.height.toDouble());
    final int bytesPerRow = image.planes.isNotEmpty
        ? image.planes.first.bytesPerRow
        : image.width;

    final InputImageMetadata metadata = InputImageMetadata(
      size: imageSize,
      rotation: rotation,
      format: resolvedFormat,
      bytesPerRow: bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }

  Future<void> dispose() async {
    _pending = null;
    await _detector.close();
  }
}
