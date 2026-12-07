import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:greenyapp/apps/mobile_user/features/disease/data/models/image_result.dart';

class BoundingBoxesPainter extends CustomPainter {
  final Size imageSize; // original image pixel size (width, height)
  final Size displayedSize; // size of the area where the image is displayed
  final List<ImageResult> bboxes; // the boxes to draw

  BoundingBoxesPainter({
    required this.imageSize,
    required this.displayedSize,
    required this.bboxes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Calculate scale for cover fit
    final scaleX = displayedSize.width / imageSize.width;
    final scaleY = displayedSize.height / imageSize.height;
    final scale = scaleX > scaleY ? scaleX : scaleY;

    final scaledWidth = imageSize.width * scale;
    final scaledHeight = imageSize.height * scale;
    final dx = (displayedSize.width - scaledWidth) / 2;
    final dy = (displayedSize.height - scaledHeight) / 2;

    for (var result in bboxes) {
      if (result.bbox.length < 4) continue;

      final bbox = result.bbox;
      double x, y, w, h;

      // Handle normalized coordinates
      if (bbox.reduce((a, b) => a > b ? a : b) <= 1.0001) {
        x = bbox[0] * imageSize.width;
        y = bbox[1] * imageSize.height;
        w = bbox[2] * imageSize.width;
        h = bbox[3] * imageSize.height;
      } else {
        x = bbox[0];
        y = bbox[1];
        w = bbox[2];
        h = bbox[3];
      }

      // Transform to display coordinates
      final rect = Rect.fromLTWH(
        dx + x * scale,
        dy + y * scale,
        w * scale,
        h * scale,
      );

      // Get color based on confidence
      final color = _getColorForConfidence(result.confidence);

      // Draw glow effect
      final glowPaint =
          Paint()
            ..color = color.withValues(alpha: .3)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 8
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        glowPaint,
      );

      // Draw main border
      final borderPaint =
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        borderPaint,
      );

      // Draw corner accents
      _drawCornerAccents(canvas, rect, color);

      // Draw label
      _drawLabel(canvas, rect, result, color);
    }
  }

  void _drawCornerAccents(Canvas canvas, Rect rect, Color color) {
    final accentPaint =
        Paint()
          ..color = color
          ..style = PaintingStyle.fill;

    const cornerLength = 20.0;
    const cornerWidth = 4.0;

    // Top-left
    canvas.drawRect(
      Rect.fromLTWH(rect.left - 2, rect.top - 2, cornerLength, cornerWidth),
      accentPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(rect.left - 2, rect.top - 2, cornerWidth, cornerLength),
      accentPaint,
    );

    // Top-right
    canvas.drawRect(
      Rect.fromLTWH(
        rect.right - cornerLength + 2,
        rect.top - 2,
        cornerLength,
        cornerWidth,
      ),
      accentPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(rect.right - 2, rect.top - 2, cornerWidth, cornerLength),
      accentPaint,
    );

    // Bottom-left
    canvas.drawRect(
      Rect.fromLTWH(rect.left - 2, rect.bottom - 2, cornerLength, cornerWidth),
      accentPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        rect.left - 2,
        rect.bottom - cornerLength + 2,
        cornerWidth,
        cornerLength,
      ),
      accentPaint,
    );

    // Bottom-right
    canvas.drawRect(
      Rect.fromLTWH(
        rect.right - cornerLength + 2,
        rect.bottom - 2,
        cornerLength,
        cornerWidth,
      ),
      accentPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        rect.right - 2,
        rect.bottom - cornerLength + 2,
        cornerWidth,
        cornerLength,
      ),
      accentPaint,
    );
  }

  void _drawLabel(Canvas canvas, Rect rect, ImageResult result, Color color) {
    final labelText =
        '${result.diseaseName} ${(result.confidence * 100).toStringAsFixed(0)}%';

    // Create label background
    final labelPaint = Paint()..color = Colors.black.withValues(alpha: 0.8);

    final labelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(rect.left, rect.top - 32, labelText.length * 8.0 + 16, 28),
      const Radius.circular(14),
    );

    canvas.drawRRect(labelRect, labelPaint);

    // Draw text
    final textPainter = TextPainter(
      text: TextSpan(
        text: labelText,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(canvas, Offset(rect.left + 8, rect.top - 26));
  }

  Color _getColorForConfidence(double confidence) {
    if (confidence >= 0.85) return const Color(0xFFFF5252);
    if (confidence >= 0.6) return const Color(0xFFFFAB40);
    return const Color(0xFF66BB6A);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
