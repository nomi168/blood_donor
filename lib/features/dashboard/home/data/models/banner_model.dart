class BannerModel {
  final int id;
  final String path;

  BannerModel({
    required this.id,
    required this.path,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: int.tryParse('${json['id']}') ?? 0,
      path: json['path'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'path': path,
    };
  }
}
