import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

const double kMinLandmarkLikelihood = 0.5;

bool isLandmarkConfident(PoseLandmark? landmark,
    {double minLikelihood = kMinLandmarkLikelihood}) {
  return landmark != null && landmark.likelihood >= minLikelihood;
}

Offset mapLandmarkToWidget(
  PoseLandmark landmark, {
  required Size imageSize,
  required Size widgetSize,
  required int sensorOrientation,
  required CameraLensDirection lensDirection,
}) {
  final bool swap = sensorOrientation == 90 || sensorOrientation == 270;
  final double imageW = swap ? imageSize.height : imageSize.width;
  final double imageH = swap ? imageSize.width : imageSize.height;

  final double scale = _fitScale(imageW, imageH, widgetSize.width, widgetSize.height);
  final double scaledW = imageW * scale;
  final double scaledH = imageH * scale;
  final double dx = (widgetSize.width - scaledW) / 2;
  final double dy = (widgetSize.height - scaledH) / 2;

  double x = landmark.x * scale + dx;
  final double y = landmark.y * scale + dy;

  if (lensDirection == CameraLensDirection.front) {
    x = widgetSize.width - x;
  }
  return Offset(x, y);
}

double _fitScale(double srcW, double srcH, double dstW, double dstH) {
  if (srcW <= 0 || srcH <= 0 || dstW <= 0 || dstH <= 0) return 1;
  final double scaleW = dstW / srcW;
  final double scaleH = dstH / srcH;
  return scaleW < scaleH ? scaleW : scaleH;
}
