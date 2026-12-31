class Place {
  const Place({required this.id, required this.title, required this.city, required this.category,
    required this.latitude, required this.longitude, this.description = '', this.historicalInfo = '',
    this.visitingTips = '', this.rating, this.priceLevel, this.images = const []});
  final String id, title, city, category, description, historicalInfo, visitingTips;
  final double latitude, longitude;
  final double? rating;
  final int? priceLevel;
  final List<String> images;
  factory Place.fromJson(Map<String, dynamic> json) => Place(
    id: json['id'] as String, title: (json['title'] as String?) ?? 'Place', city: json['city'] as String,
    category: json['category'] as String, latitude: (json['lat'] as num?)?.toDouble() ?? 0,
    longitude: (json['lng'] as num?)?.toDouble() ?? 0, description: json['description'] as String? ?? '',
    historicalInfo: json['historicalInfo'] as String? ?? '', visitingTips: json['visitingTips'] as String? ?? '',
    rating: (json['rating'] as num?)?.toDouble(), priceLevel: (json['priceLevel'] as num?)?.toInt(),
    images: (json['imagesUrls'] as List<dynamic>?)?.whereType<String>().toList() ?? const []);
}
