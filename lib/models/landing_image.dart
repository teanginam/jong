import 'package:equatable/equatable.dart';
import 'image_point.dart';

class LandingImage extends Equatable {
  final String id;
  final String imageBase64;
  final String? imageUrl;   // 네트워크 이미지 URL (목업 등)
  final int order;
  final List<ImagePoint> points;

  const LandingImage({
    required this.id,
    this.imageBase64 = '',
    this.imageUrl,
    required this.order,
    this.points = const [],
  });

  LandingImage copyWith({
    String? id,
    String? imageBase64,
    String? imageUrl,
    int? order,
    List<ImagePoint>? points,
  }) {
    return LandingImage(
      id: id ?? this.id,
      imageBase64: imageBase64 ?? this.imageBase64,
      imageUrl: imageUrl ?? this.imageUrl,
      order: order ?? this.order,
      points: points ?? this.points,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'imageBase64': imageBase64,
        'imageUrl': imageUrl,
        'order': order,
        'points': points.map((p) => p.toJson()).toList(),
      };

  factory LandingImage.fromJson(Map<String, dynamic> json) => LandingImage(
        id: json['id'] as String,
        imageBase64: json['imageBase64'] as String? ?? '',
        imageUrl: json['imageUrl'] as String?,
        order: json['order'] as int? ?? 0,
        points: (json['points'] as List<dynamic>? ?? [])
            .map((e) => ImagePoint.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  @override
  List<Object?> get props => [id, imageBase64, imageUrl, order, points];
}
