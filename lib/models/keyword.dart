import 'package:equatable/equatable.dart';
import 'polaroid.dart';

class Keyword extends Equatable {
  final String id;
  final String text;
  final bool isFleeing; // true = 마우스 피함, false = 고정 버튼
  final double fontSize; // 고정 키워드: 중요도 크기(16~72), 도망 키워드: 기본 크기
  final double maxFontSize; // 도망 키워드 전용: 최대 랜덤 크기
  final double xPercent; // 초기 위치 (0.0~1.0)
  final double yPercent;
  final List<Polaroid> polaroids; // 고정 키워드 전용

  const Keyword({
    required this.id,
    required this.text,
    required this.isFleeing,
    required this.fontSize,
    this.maxFontSize = 36.0,
    required this.xPercent,
    required this.yPercent,
    this.polaroids = const [],
  });

  Keyword copyWith({
    String? id,
    String? text,
    bool? isFleeing,
    double? fontSize,
    double? maxFontSize,
    double? xPercent,
    double? yPercent,
    List<Polaroid>? polaroids,
  }) {
    return Keyword(
      id: id ?? this.id,
      text: text ?? this.text,
      isFleeing: isFleeing ?? this.isFleeing,
      fontSize: fontSize ?? this.fontSize,
      maxFontSize: maxFontSize ?? this.maxFontSize,
      xPercent: xPercent ?? this.xPercent,
      yPercent: yPercent ?? this.yPercent,
      polaroids: polaroids ?? this.polaroids,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isFleeing': isFleeing,
        'fontSize': fontSize,
        'maxFontSize': maxFontSize,
        'xPercent': xPercent,
        'yPercent': yPercent,
        'polaroids': polaroids.map((p) => p.toJson()).toList(),
      };

  factory Keyword.fromJson(Map<String, dynamic> json) => Keyword(
        id: json['id'] as String,
        text: json['text'] as String? ?? '',
        isFleeing: json['isFleeing'] as bool? ?? false,
        fontSize: (json['fontSize'] as num?)?.toDouble() ?? 24.0,
        maxFontSize: (json['maxFontSize'] as num?)?.toDouble() ?? 36.0,
        xPercent: (json['xPercent'] as num?)?.toDouble() ?? 0.5,
        yPercent: (json['yPercent'] as num?)?.toDouble() ?? 0.5,
        polaroids: (json['polaroids'] as List<dynamic>? ?? [])
            .map((e) => Polaroid.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  @override
  List<Object?> get props =>
      [id, text, isFleeing, fontSize, maxFontSize, xPercent, yPercent, polaroids];
}
