import 'image_result.dart';

class Decision {
  final double confidence;
  final String diseaseName;

  Decision({required this.confidence, required this.diseaseName});
}

class DiseaseResult {
  final Decision decision;
  final String message;
  final List<ImageResult> results;

  DiseaseResult({
    required this.decision,
    required this.message,
    required this.results,
  });

  factory DiseaseResult.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> root = Map<String, dynamic>.from(json);

    // If there's a "data" wrapper (some API responses), unwrap it first
    if (root['data'] is Map<String, dynamic>) {
      root = Map<String, dynamic>.from(root['data'] as Map<String, dynamic>);
    }

    // If root.results is a map that contains decision (your sample), unwrap that too
    if (root['results'] is Map<String, dynamic> &&
        (root['results'] as Map).containsKey('decision')) {
      root = Map<String, dynamic>.from(root['results'] as Map<String, dynamic>);
    }

    // Now root should either contain 'decision' or have decision at top-level
    final decisionJson = root['decision'] as Map<String, dynamic>? ?? {};

    // Parse results array robustly (could be List or Map)
    dynamic rawResults = root['results'];
    List<dynamic> listResults = [];
    if (rawResults == null) {
      listResults = [];
    } else if (rawResults is List) {
      listResults = rawResults;
    } else if (rawResults is Map) {
      // Sometimes results come as an object with numeric keys
      listResults = (rawResults).values.toList();
    }

    return DiseaseResult(
      decision: Decision(
        confidence: (decisionJson['confidence'] as num?)?.toDouble() ?? 0.0,
        diseaseName:
            decisionJson['disease'] as String? ??
            (decisionJson['disease_name'] as String? ?? 'Unknown'),
      ),
      message:
          (root['message'] as String?) ?? (json['message'] as String?) ?? '',
      results:
          listResults
              .map((e) => ImageResult.fromJson(e as Map<String, dynamic>))
              .toList(),
    );
  }
}
