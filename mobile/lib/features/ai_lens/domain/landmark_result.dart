class LandmarkResult {
  const LandmarkResult({required this.name, required this.historicalSummary, required this.visitingTips, required this.nearbyRecommendations});
  final String name, historicalSummary, visitingTips;
  final List<String> nearbyRecommendations;
  factory LandmarkResult.fromJson(Map<String,dynamic> json) => LandmarkResult(
    name: json['name'] as String, historicalSummary: json['historical_summary'] as String,
    visitingTips: json['visiting_tips'] as String, nearbyRecommendations: (json['nearby_recommendations'] as List<dynamic>).cast<String>());
}
