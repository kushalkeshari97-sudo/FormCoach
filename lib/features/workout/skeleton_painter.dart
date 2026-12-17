import 'package:flutter/widgets.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../../core/pose/landmark_utils.dart';
import 'package:camera/camera.dart';

class SkeletonPainter extends CustomPainter {
  SkeletonPainter({
    required this.pose,
    required this.imageSize,
    required this.sensorOrientation,
    required this.lensDirection,
  });

  final Pose? pose;
  final Size imageSize;
  final int sensorOrientation;
  final CameraLensDirection lensDirection;

  static const List<List<PoseLandmarkType>> _connections = <List<PoseLandmarkType>>[
    <PoseLandmarkType>[PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder],
    <PoseLandmarkType>[PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow],
    <PoseLandmarkType>[PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist],
    <PoseLandmarkType>[PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow],
    <PoseLandmarkType>[PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist],
    <PoseLandmarkType>[PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip],
    <PoseLandmarkType>[PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip],
    <PoseLandmarkType>[PoseLandmarkType.leftHip, PoseLandmarkType.rightHip],
    <PoseLandmarkType>[PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee],
    <PoseLandmarkType>[PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle],
    <PoseLandmarkType>[PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee],
    <PoseLandmarkType>[PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final Pose? p = pose;
    if (p == null) return;

    final Paint linePaint = Paint()
      ..color = const Color(0xFF00E5A8)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final Paint pointPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.fill;

    Offset? pointFor(PoseLandmarkType type) {
      final PoseLandmark? lm = p.landmarks[type];
      if (!isLandmarkConfident(lm)) return null;
      return mapLandmarkToWidget(
        lm!,
        imageSize: imageSize,
        widgetSize: size,
        sensorOrientation: sensorOrientation,
        lensDirection: lensDirection,
      );
    }

    for (final List<PoseLandmarkType> pair in _connections) {
      final Offset? a = pointFor(pair[0]);
      final Offset? b = pointFor(pair[1]);
      if (a != null && b != null) {
        canvas.drawLine(a, b, linePaint);
      }
    }

    for (final MapEntry<PoseLandmarkType, PoseLandmark> entry in p.landmarks.entries) {
      if (!isLandmarkConfident(entry.value)) continue;
      final Offset pt = mapLandmarkToWidget(
        entry.value,
        imageSize: imageSize,
        widgetSize: size,
        sensorOrientation: sensorOrientation,
        lensDirection: lensDirection,
      );
      canvas.drawCircle(pt, 4, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant SkeletonPainter oldDelegate) {
    return oldDelegate.pose != pose ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.sensorOrientation != sensorOrientation ||
        oldDelegate.lensDirection != lensDirection;
  }
}
