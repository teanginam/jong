import 'package:equatable/equatable.dart';
import 'book_page.dart';

class ImagePoint extends Equatable {
  final String id;
  final double xPercent;
  final double yPercent;
  final String tooltipText;
  final List<BookPage> pages;

  const ImagePoint({
    required this.id,
    required this.xPercent,
    required this.yPercent,
    required this.tooltipText,
    this.pages = const [],
  });

  ImagePoint copyWith({
    String? id,
    double? xPercent,
    double? yPercent,
    String? tooltipText,
    List<BookPage>? pages,
  }) {
    return ImagePoint(
      id: id ?? this.id,
      xPercent: xPercent ?? this.xPercent,
      yPercent: yPercent ?? this.yPercent,
      tooltipText: tooltipText ?? this.tooltipText,
      pages: pages ?? this.pages,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'xPercent': xPercent,
        'yPercent': yPercent,
        'tooltipText': tooltipText,
        'pages': pages.map((p) => p.toJson()).toList(),
      };

  factory ImagePoint.fromJson(Map<String, dynamic> json) => ImagePoint(
        id: json['id'] as String,
        xPercent: (json['xPercent'] as num).toDouble(),
        yPercent: (json['yPercent'] as num).toDouble(),
        tooltipText: json['tooltipText'] as String? ?? '',
        pages: (json['pages'] as List<dynamic>? ?? [])
            .map((e) => BookPage.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  @override
  List<Object?> get props => [id, xPercent, yPercent, tooltipText, pages];
}
