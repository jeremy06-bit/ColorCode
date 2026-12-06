class CodeGuideModel {
  final String id, make, location;
  final String? imageUrl;
  const CodeGuideModel({
    required this.id, required this.make, required this.location, this.imageUrl,
  });

  factory CodeGuideModel.fromMap(String id, Map<String, dynamic> m) => CodeGuideModel(
        id: id,
        make: m['make'] ?? '',
        location: m['location'] ?? '',
        imageUrl: m['imageUrl'],
      );
}