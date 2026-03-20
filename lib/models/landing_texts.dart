import 'package:equatable/equatable.dart';

class LandingTexts extends Equatable {
  final String introTitle;
  final String introSubtitle;
  final String philosophyQuote;
  final String philosophyParagraph;
  final String philosophyImageUrl;

  const LandingTexts({
    required this.introTitle,
    required this.introSubtitle,
    required this.philosophyQuote,
    required this.philosophyParagraph,
    required this.philosophyImageUrl,
  });

  static LandingTexts get defaults => const LandingTexts(
        introTitle: 'ARCHITECTURE\nPORTFOLIO',
        introSubtitle:
            '빛과 공간, 재료의 관계를 탐구하며\n사람과 장소가 깊이 연결되는 건축을 설계합니다.',
        philosophyQuote: '"공간은 빛이 조각한\n침묵이다."',
        philosophyParagraph:
            '구조와 소재, 빛과 그림자의 대화를 통해 '
            '사용자가 공간과 깊은 관계를 맺을 수 있도록 '
            '설계합니다. 모든 프로젝트는 그 장소의 역사와 '
            '기후, 사람의 삶을 담은 고유한 이야기입니다.',
        philosophyImageUrl:
            'https://images.unsplash.com/photo-1551632436-cbf8dd35adfa?auto=format&fit=crop&w=680&h=840&q=80',
      );

  LandingTexts copyWith({
    String? introTitle,
    String? introSubtitle,
    String? philosophyQuote,
    String? philosophyParagraph,
    String? philosophyImageUrl,
  }) {
    return LandingTexts(
      introTitle: introTitle ?? this.introTitle,
      introSubtitle: introSubtitle ?? this.introSubtitle,
      philosophyQuote: philosophyQuote ?? this.philosophyQuote,
      philosophyParagraph: philosophyParagraph ?? this.philosophyParagraph,
      philosophyImageUrl: philosophyImageUrl ?? this.philosophyImageUrl,
    );
  }

  Map<String, dynamic> toJson() => {
        'introTitle': introTitle,
        'introSubtitle': introSubtitle,
        'philosophyQuote': philosophyQuote,
        'philosophyParagraph': philosophyParagraph,
        'philosophyImageUrl': philosophyImageUrl,
      };

  factory LandingTexts.fromJson(Map<String, dynamic> json) => LandingTexts(
        introTitle: json['introTitle'] as String? ?? LandingTexts.defaults.introTitle,
        introSubtitle: json['introSubtitle'] as String? ?? LandingTexts.defaults.introSubtitle,
        philosophyQuote: json['philosophyQuote'] as String? ?? LandingTexts.defaults.philosophyQuote,
        philosophyParagraph:
            json['philosophyParagraph'] as String? ?? LandingTexts.defaults.philosophyParagraph,
        philosophyImageUrl:
            json['philosophyImageUrl'] as String? ?? LandingTexts.defaults.philosophyImageUrl,
      );

  @override
  List<Object?> get props => [
        introTitle,
        introSubtitle,
        philosophyQuote,
        philosophyParagraph,
        philosophyImageUrl,
      ];
}
