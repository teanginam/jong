import 'package:equatable/equatable.dart';

enum PostSectionType { text, image }

class PostSection extends Equatable {
  final String id;
  final PostSectionType type;
  final String? text;
  final String? imageBase64;
  final String? imageUrl;
  final int order;

  const PostSection({
    required this.id,
    required this.type,
    this.text,
    this.imageBase64,
    this.imageUrl,
    required this.order,
  });

  PostSection copyWith({
    String? id,
    PostSectionType? type,
    String? text,
    String? imageBase64,
    String? imageUrl,
    int? order,
  }) {
    return PostSection(
      id: id ?? this.id,
      type: type ?? this.type,
      text: text ?? this.text,
      imageBase64: imageBase64 ?? this.imageBase64,
      imageUrl: imageUrl ?? this.imageUrl,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'text': text,
        'imageBase64': imageBase64,
        'imageUrl': imageUrl,
        'order': order,
      };

  factory PostSection.fromJson(Map<String, dynamic> json) => PostSection(
        id: json['id'] as String,
        type: PostSectionType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => PostSectionType.text,
        ),
        text: json['text'] as String?,
        imageBase64: json['imageBase64'] as String?,
        imageUrl: json['imageUrl'] as String?,
        order: json['order'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [id, type, text, imageBase64, imageUrl, order];
}
