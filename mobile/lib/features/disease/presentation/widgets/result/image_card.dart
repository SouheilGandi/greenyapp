import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:greenyapp/features/disease/data/models/image_result.dart';
import 'package:greenyapp/features/disease/data/models/disease_result.dart';
import 'package:greenyapp/features/disease/presentation/widgets/result/bounding_boxes_painter.dart';

class ImageCard extends StatefulWidget {
  final File image; // image file to display
  final List<ImageResult> results; // bounding boxes + per-spot info
  final Decision decision; // overall decision (for badge color)

  const ImageCard({
    super.key,
    required this.image,
    required this.results,
    required this.decision,
  });

  @override
  State<ImageCard> createState() => _ImageCardState();
}

class _ImageCardState extends State<ImageCard> {
  ui.Image? _decodedImage; // used to get original pixel size
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _decode(); // start decoding immediately
  }

  Future<void> _decode() async {
    try {
      final bytes = await widget.image.readAsBytes(); // read file bytes
      final codec = await ui.instantiateImageCodec(
        bytes,
      ); // create codec (handles resizing frames)
      final frame = await codec.getNextFrame(); // take first frame
      setState(() {
        _decodedImage = frame.image; // store ui.Image
        _isLoading = false; // mark done
      });
    } catch (e) {
      // decoding failed -> continue without overlay (still show the image)
      setState(() {
        _decodedImage = null;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Make the image area large because summary-only UI requires a hero image
        final maxWidth = constraints.maxWidth;
        final displayHeight = (maxWidth * 0.78).clamp(300.0, 820.0);

        return Container(
          height: displayHeight,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.grey.shade100,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Base image - fit: contain keeps aspect ratio and centers image
              Positioned.fill(
                child: Image.file(widget.image, fit: BoxFit.contain),
              ),

              // Only draw painter if we have decoded original image (so we can scale correctly)
              if (!_isLoading &&
                  _decodedImage != null &&
                  widget.results.isNotEmpty)
                CustomPaint(
                  painter: BoundingBoxesPainter(
                    imageSize: Size(
                      _decodedImage!.width.toDouble(),
                      _decodedImage!.height.toDouble(),
                    ),
                    displayedSize: Size(maxWidth, displayHeight),
                    bboxes: widget.results,
                  ),
                ),

              // subtle loader while decoding
              if (_isLoading) const Center(child: CircularProgressIndicator()),

              // Floating badge bottom-left
              Positioned(
                left: 12,
                bottom: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.42),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        height: 10,
                        width: 10,
                        decoration: BoxDecoration(
                          color: _severityColor(widget.decision.confidence),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.decision.diseaseName} • ${(widget.decision.confidence * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _severityColor(double confidence) {
    if (confidence >= 0.85) return Colors.red.shade600;
    if (confidence >= 0.6) return Colors.orange.shade600;
    return Colors.green.shade600;
  }
}
