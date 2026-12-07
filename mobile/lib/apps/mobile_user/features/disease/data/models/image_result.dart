class ImageResult {
  final List<double> bbox;
  final int classId;
  final double confidence;
  final String diseaseName;
  final int imageIndex;

  ImageResult({
    required this.bbox,
    required this.classId,
    required this.confidence,
    required this.diseaseName,
    required this.imageIndex,
  });

  factory ImageResult.fromJson(Map<String, dynamic> json) {
    // BBox robust parsing: accept list of numbers or map with keys
    List<double> parseBbox(dynamic data) {
      if (data == null) return [];
      if (data is List) return data.map((e) => (e as num).toDouble()).toList();
      if (data is Map) {
        // try common keys
        final keys = ['x', 'y', 'w', 'h'];
        if (keys.every((k) => data.containsKey(k))) {
          return [
            data['x'],
            data['y'],
            data['w'],
            data['h'],
          ].map((e) => (e as num).toDouble()).toList();
        }
        final alt = ['xmin', 'ymin', 'xmax', 'ymax'];
        if (alt.every((k) => data.containsKey(k))) {
          return [
            data['xmin'],
            data['ymin'],
            data['xmax'],
            data['ymax'],
          ].map((e) => (e as num).toDouble()).toList();
        }
      }
      return [];
    }

    return ImageResult(
      bbox: parseBbox(json['bbox']),
      classId: json['class_id'] as int? ?? 0,
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      diseaseName: json['disease'] as String? ?? 'Unknown',
      imageIndex: json['image_index'] as int? ?? 0,
    );
  }
}
