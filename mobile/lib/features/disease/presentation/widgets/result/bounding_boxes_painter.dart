import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:greenyapp/features/disease/data/models/image_result.dart';
import 'dart:math' as math;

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
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0;

    // Fit math: determine scale & offsets used by BoxFit.contain
    final scale = math.min(
      displayedSize.width / imageSize.width,
      displayedSize.height / imageSize.height,
    );
    final dw = imageSize.width * scale;
    final dh = imageSize.height * scale;
    final dx = (displayedSize.width - dw) / 2.0;
    final dy = (displayedSize.height - dh) / 2.0;

    for (var r in bboxes) {
      final bbox = r.bbox;
      if (bbox.isEmpty) continue;

      // determine absolute coords in original pixels
      double x, y, w, h;
      final maxVal = bbox.reduce((a, b) => a > b ? a : b);
      if (maxVal <= 1.0001 && bbox.length >= 4) {
        // normalized (0..1)
        x = bbox[0] * imageSize.width;
        y = bbox[1] * imageSize.height;
        w = bbox[2] * imageSize.width;
        h = bbox[3] * imageSize.height;
      } else if (bbox.length >= 4) {
        // absolute pixels [x,y,w,h]
        x = bbox[0];
        y = bbox[1];
        w = bbox[2];
        h = bbox[3];
      } else {
        continue; // unsupported format
      }

      // translate to displayed coords
      final rect = Rect.fromLTWH(
        dx + x * scale,
        dy + y * scale,
        w * scale,
        h * scale,
      );

      // color by confidence
      final conf = r.confidence.clamp(0.0, 1.0);
      final color =
          conf >= 0.85
              ? Colors.red.shade400
              : (conf >= 0.6 ? Colors.orange.shade400 : Colors.green.shade400);
      paint.color = color;
      canvas.drawRect(rect, paint);

      // label box (solid) - use a dark or colored background and WHITE text for visibility
      final labelWidth = rect.width.clamp(80.0, 220.0);
      final labelTop = (rect.top - 28).clamp(0.0, displayedSize.height - 24);
      final labelRect = Rect.fromLTWH(rect.left, labelTop, labelWidth, 24);
      final labelPaint = Paint()..color = color.withOpacity(0.86);
      canvas.drawRRect(
        RRect.fromRectAndRadius(labelRect, const Radius.circular(6)),
        labelPaint,
      );

      // draw white text
      final paragraphStyle = ui.ParagraphStyle(
        textAlign: TextAlign.left,
        maxLines: 1,
      );
      final textStyle = ui.TextStyle(color: Colors.white, fontSize: 12);
      final builder =
          ui.ParagraphBuilder(paragraphStyle)
            ..pushStyle(textStyle)
            ..addText(
              '${r.diseaseName} ${(r.confidence * 100).toStringAsFixed(0)}%',
            );
      final paragraph =
          builder.build()
            ..layout(ui.ParagraphConstraints(width: labelWidth - 10));
      canvas.drawParagraph(
        paragraph,
        Offset(labelRect.left + 6, labelRect.top + 4),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true; // repaint always since content may change
}
