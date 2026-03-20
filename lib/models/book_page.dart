import 'package:equatable/equatable.dart';

class BookPage extends Equatable {
  final String id;
  final String? imageBase64;
  final String? imageUrl;
  final String text;
  final int order;

  const BookPage({
    required this.id,
    this.imageBase64,
    this.imageUrl,
    required this.text,
    required this.order,
  });

  BookPage copyWith({
    String? id,
    String? imageBase64,
    String? imageUrl,
    String? text,
    int? order,
  }) {
    return BookPage(
      id: id ?? this.id,
      imageBase64: imageBase64 ?? this.imageBase64,
      imageUrl: imageUrl ?? this.imageUrl,
      text: text ?? this.text,
      order: order ?? this.order,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'imageBase64': imageBase64,
        'imageUrl': imageUrl,
        'text': text,
        'order': order,
      };

  factory BookPage.fromJson(Map<String, dynamic> json) => BookPage(
        id: json['id'] as String,
        imageBase64: json['imageBase64'] as String?,
        imageUrl: json['imageUrl'] as String?,
        text: json['text'] as String? ?? '',
        order: json['order'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [id, imageBase64, imageUrl, text, order];
}
