import 'package:equatable/equatable.dart';
import 'post_section.dart';

class Post extends Equatable {
  final String id;
  final String title;
  final String? coverImageBase64;
  final String? coverImageUrl;
  final int order;
  final List<PostSection> sections;
  final DateTime createdAt;

  const Post({
    required this.id,
    required this.title,
    this.coverImageBase64,
    this.coverImageUrl,
    required this.order,
    this.sections = const [],
    required this.createdAt,
  });

  Post copyWith({
    String? id,
    String? title,
    String? coverImageBase64,
    String? coverImageUrl,
    int? order,
    List<PostSection>? sections,
    DateTime? createdAt,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      coverImageBase64: coverImageBase64 ?? this.coverImageBase64,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      order: order ?? this.order,
      sections: sections ?? this.sections,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'coverImageBase64': coverImageBase64,
        'coverImageUrl': coverImageUrl,
        'order': order,
        'sections': sections.map((s) => s.toJson()).toList(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        coverImageBase64: json['coverImageBase64'] as String?,
        coverImageUrl: json['coverImageUrl'] as String?,
        order: json['order'] as int? ?? 0,
        sections: (json['sections'] as List<dynamic>? ?? [])
            .map((e) => PostSection.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  @override
  List<Object?> get props => [id, title, coverImageBase64, coverImageUrl, order, sections, createdAt];
}
