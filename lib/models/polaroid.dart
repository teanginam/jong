import 'package:equatable/equatable.dart';

class Polaroid extends Equatable {
  final String id;
  final String? imageBase64;
  final String? imageUrl;
  final String memo;
  final double rotation; // -8.0 ~ 8.0 도
  final int order;

  const Polaroid({
    required this.id,
    this.imageBase64,
    this.imageUrl,
    required this.memo,
    required this.rotation,
    required this.order,
  });

  Polaroid copyWith({
    String? id,
    String? imageBase64,
    String? imageUrl,
    String? memo,
    double? rotation,
    int? order,
  }) {
    return Polaroid(
      id: id ?? this.id,
      imageBase64: imageBase64 ?? this.imageBase64,
      imageUrl: imageUrl ?? this.imageUrl,
      memo: memo ?? this.memo,
      rotation: rotation ?? this.rotation,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'imageBase64': imageBase64,
        'imageUrl': imageUrl,
        'memo': memo,
        'rotation': rotation,
        'order': order,
      };

  factory Polaroid.fromJson(Map<String, dynamic> json) => Polaroid(
        id: json['id'] as String,
        imageBase64: json['imageBase64'] as String?,
        imageUrl: json['imageUrl'] as String?,
        memo: json['memo'] as String? ?? '',
        rotation: (json['rotation'] as num?)?.toDouble() ?? 0.0,
        order: json['order'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [id, imageBase64, imageUrl, memo, rotation, order];
}
