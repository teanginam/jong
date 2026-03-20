import '../models/book_page.dart';
import '../models/image_point.dart';
import '../models/keyword.dart';
import '../models/landing_image.dart';
import '../models/polaroid.dart';
import '../models/post.dart';
import '../models/post_section.dart';
import '../repositories/gallery_repository.dart';
import '../repositories/keyword_repository.dart';
import '../repositories/landing_repository.dart';

/// 목업 데이터 — 실제 Unsplash 건축 사진 URL 사용
class MockData {
  MockData._();

  static Future<void> seedIfEmpty() async {
    final landingRepo = LandingRepository();
    final galleryRepo = GalleryRepository();
    final keywordRepo = KeywordRepository();

    final hasLanding = (await landingRepo.getAll()).isNotEmpty;
    final hasPosts = (await galleryRepo.getAll()).isNotEmpty;
    final hasKeywords = await keywordRepo.hasKeywords();

    if (!hasLanding) await _seedLanding(landingRepo);
    if (!hasPosts) await _seedGallery(galleryRepo);
    if (!hasKeywords) await _seedKeywords(keywordRepo);
  }

  // ─── Landing ────────────────────────────────────────────────────────────

  static Future<void> _seedLanding(LandingRepository repo) async {
    final images = [
      LandingImage(
        id: 'landing_1',
        imageUrl:
            'https://images.unsplash.com/photo-1486325212027-8081e485255e?auto=format&fit=crop&w=1400&h=788&q=80',
        order: 0,
        points: [
          ImagePoint(
            id: 'p1_1',
            xPercent: 0.30,
            yPercent: 0.45,
            tooltipText: '주거 공간 — 거실',
            pages: [
              BookPage(
                id: 'pg1_1_1',
                imageUrl:
                    'https://images.unsplash.com/photo-1551632436-cbf8dd35adfa?auto=format&fit=crop&w=800&h=500&q=80',
                text: '도시와 자연이 만나는 경계에 위치한 단독 주거 프로젝트입니다.\n\n'
                    '남향 배치와 깊은 처마로 사계절 자연광을 조율하고, '
                    '거실 전면의 대형 유리를 통해 내부와 외부 경관이 연속됩니다.',
                order: 0,
              ),
              BookPage(
                id: 'pg1_1_2',
                imageUrl:
                    'https://images.unsplash.com/photo-1503174971373-b1f69850bded?auto=format&fit=crop&w=800&h=500&q=80',
                text: '건물 소재는 노출 콘크리트와 자연석을 병용하여 '
                    '시간이 지날수록 주변 환경과 어우러지도록 설계되었습니다.\n\n'
                    '주요 재료: 노출 콘크리트, 현무암, 오크 원목',
                order: 1,
              ),
            ],
          ),
          ImagePoint(
            id: 'p1_2',
            xPercent: 0.65,
            yPercent: 0.35,
            tooltipText: '옥상 테라스',
            pages: [
              BookPage(
                id: 'pg1_2_1',
                imageUrl:
                    'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=800&h=500&q=80',
                text: '옥상 테라스는 도시 풍경을 360° 조망할 수 있는 휴식 공간입니다.\n\n'
                    '내수성 루버와 조경을 조합해 프라이버시를 확보하면서도 개방감을 유지했습니다.',
                order: 0,
              ),
            ],
          ),
          ImagePoint(
            id: 'p1_3',
            xPercent: 0.50,
            yPercent: 0.65,
            tooltipText: '진입로 / 포치',
            pages: [
              BookPage(
                id: 'pg1_3_1',
                imageUrl:
                    'https://images.unsplash.com/photo-1489171078254-c3365d6e359f?auto=format&fit=crop&w=800&h=500&q=80',
                text: '진입 시퀀스는 공공 영역에서 사적 영역으로 점진적으로 전환되도록 계획했습니다.\n\n'
                    '돌담, 수목 열지, 포치의 3단계 전이 공간이 방문객을 맞이합니다.',
                order: 0,
              ),
              BookPage(
                id: 'pg1_3_2',
                imageUrl:
                    'https://images.unsplash.com/photo-1494533552069-7d0e5f2bb3db?auto=format&fit=crop&w=800&h=500&q=80',
                text: '야간 조명은 간접광 중심으로 구성하여 외부에서의 시인성을 낮추고 '
                    '내부에서 바라보는 경관을 극대화했습니다.',
                order: 1,
              ),
            ],
          ),
        ],
      ),
      LandingImage(
        id: 'landing_2',
        imageUrl:
            'https://images.unsplash.com/photo-1487958449943-2429e8be8625?auto=format&fit=crop&w=1400&h=788&q=80',
        order: 1,
        points: [
          ImagePoint(
            id: 'p2_1',
            xPercent: 0.40,
            yPercent: 0.40,
            tooltipText: '중앙 아트리움',
            pages: [
              BookPage(
                id: 'pg2_1_1',
                imageUrl:
                    'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&fit=crop&w=800&h=500&q=80',
                text: '중앙 아트리움은 건물의 심장부로, '
                    '자연채광이 3층 높이를 관통하는 공공 광장 역할을 합니다.\n\n'
                    '건물 내 모든 동선이 이 공간을 중심으로 연결됩니다.',
                order: 0,
              ),
              BookPage(
                id: 'pg2_1_2',
                imageUrl:
                    'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=800&h=500&q=80',
                text: '상단 천창은 계절에 따라 자동 개폐되며, '
                    '여름엔 차광, 겨울엔 일사 취득을 최대화합니다.\n\n'
                    '연간 냉난방 에너지의 약 23%를 절감하는 효과가 있습니다.',
                order: 1,
              ),
            ],
          ),
          ImagePoint(
            id: 'p2_2',
            xPercent: 0.72,
            yPercent: 0.55,
            tooltipText: '전시 갤러리 동',
            pages: [
              BookPage(
                id: 'pg2_2_1',
                imageUrl:
                    'https://images.unsplash.com/photo-1561214115-f2f134cc4912?auto=format&fit=crop&w=800&h=500&q=80',
                text: '전시 공간은 가변형 파티션 시스템을 적용해 '
                    '소규모 개인전부터 대형 그룹전까지 유연하게 대응합니다.\n\n'
                    '전면 이중 외피로 자연광을 확산시켜 직사광선을 차단합니다.',
                order: 0,
              ),
            ],
          ),
        ],
      ),
      LandingImage(
        id: 'landing_3',
        imageUrl:
            'https://images.unsplash.com/photo-1486049236887-88e72cf0a1c5?auto=format&fit=crop&w=1400&h=788&q=80',
        order: 2,
        points: [
          ImagePoint(
            id: 'p3_1',
            xPercent: 0.25,
            yPercent: 0.50,
            tooltipText: '외부 파사드 시스템',
            pages: [
              BookPage(
                id: 'pg3_1_1',
                imageUrl:
                    'https://images.unsplash.com/photo-1519501025264-65ba15a82390?auto=format&fit=crop&w=800&h=500&q=80',
                text: '이중 외피 시스템은 단순한 미학적 요소를 넘어 '
                    '건물 에너지 성능의 핵심 장치로 기능합니다.\n\n'
                    '루버의 각도는 건물 방위각에 따라 최적화되어 있으며, '
                    '계절별 태양 고도를 고려한 수동적 차양 효과를 제공합니다.',
                order: 0,
              ),
              BookPage(
                id: 'pg3_1_2',
                imageUrl:
                    'https://images.unsplash.com/photo-1477959858617-67f85cf4f1df?auto=format&fit=crop&w=800&h=500&q=80',
                text: '외피 재료는 알루미늄 퍼포레이티드 패널을 사용했으며, '
                    '천공률은 위치별로 30~70%로 변화를 줘 입면에 그라데이션 효과를 냈습니다.',
                order: 1,
              ),
            ],
          ),
          ImagePoint(
            id: 'p3_2',
            xPercent: 0.60,
            yPercent: 0.30,
            tooltipText: '루프탑 커뮤니티 공간',
            pages: [
              BookPage(
                id: 'pg3_2_1',
                imageUrl:
                    'https://images.unsplash.com/photo-1509042239860-f550ce710b93?auto=format&fit=crop&w=800&h=500&q=80',
                text: '최상층 루프탑은 입주사 직원들을 위한 비공개 커뮤니티 공간입니다.\n\n'
                    '도심 경관을 배경으로 미팅 룸, 소셜 라운지, 텃밭 구역이 배치되어 있습니다.',
                order: 0,
              ),
            ],
          ),
          ImagePoint(
            id: 'p3_3',
            xPercent: 0.45,
            yPercent: 0.70,
            tooltipText: '로비 & 공용 공간',
            pages: [
              BookPage(
                id: 'pg3_3_1',
                imageUrl:
                    'https://images.unsplash.com/photo-1497366412874-3415097a27e7?auto=format&fit=crop&w=800&h=500&q=80',
                text: '저층부 로비는 도시와 건물을 연결하는 반공공 공간으로 계획했습니다.\n\n'
                    '카페, 팝업 전시 구역, 코워킹 라운지가 자유롭게 운영될 수 있도록 '
                    '무주 대공간으로 설계되었습니다.',
                order: 0,
              ),
              BookPage(
                id: 'pg3_3_2',
                imageUrl:
                    'https://images.unsplash.com/photo-1524758631624-e2822e304c36?auto=format&fit=crop&w=800&h=500&q=80',
                text: '로비 천장고는 6m로, 외부 광장의 연속된 공간감을 실내로 끌어들입니다.\n\n'
                    '바닥 마감은 지역 채석장에서 공수한 화강석을 사용했습니다.',
                order: 1,
              ),
            ],
          ),
        ],
      ),
    ];

    await repo.saveAll(images);
  }

  // ─── Gallery ────────────────────────────────────────────────────────────

  static Future<void> _seedGallery(GalleryRepository repo) async {
    final posts = [
      Post(
        id: 'post_1',
        title: '도심 속 단독 주거 — RESIDENCE 2023',
        coverImageUrl:
            'https://images.unsplash.com/photo-1564013799919-ab600027ffc6?auto=format&fit=crop&w=800&h=500&q=80',
        order: 0,
        createdAt: DateTime(2023, 4, 15),
        sections: [
          PostSection(
            id: 's1_1',
            order: 0,
            type: PostSectionType.text,
            text: '프로젝트 개요\n\n'
                '서울 성북구에 위치한 대지 면적 230㎡, 연면적 320㎡의 단독 주거 프로젝트입니다. '
                '건축주의 요청은 단 하나였습니다. "집이 정원처럼 느껴지면 좋겠다."\n\n'
                '이 한 마디로부터 설계가 시작되었습니다.',
          ),
          PostSection(
            id: 's1_2',
            order: 1,
            type: PostSectionType.image,
            imageUrl:
                'https://images.unsplash.com/photo-1551632436-cbf8dd35adfa?auto=format&fit=crop&w=1200&h=750&q=80',
          ),
          PostSection(
            id: 's1_3',
            order: 2,
            type: PostSectionType.text,
            text: '설계 개념\n\n'
                '경사진 대지의 지형을 따라 건물을 3개 레벨로 분절하고, '
                '각 레벨 사이에 중정과 테라스를 배치했습니다. '
                '지하에서 옥상까지 수직으로 연속된 녹지 축이 공간 전체를 관통합니다.\n\n'
                '남향 거실에는 폴딩 도어를 두어 실내외 경계를 허물었으며, '
                '깊은 처마(D=1,800mm)가 하계 직사광을 차단하면서도 동계에는 일사를 허용합니다.',
          ),
          PostSection(
            id: 's1_4',
            order: 3,
            type: PostSectionType.image,
            imageUrl:
                'https://images.unsplash.com/photo-1503174971373-b1f69850bded?auto=format&fit=crop&w=1200&h=750&q=80',
          ),
          PostSection(
            id: 's1_5',
            order: 4,
            type: PostSectionType.text,
            text: '주요 사양\n\n'
                '• 위치: 서울특별시 성북구\n'
                '• 용도: 단독주택\n'
                '• 대지면적: 230㎡\n'
                '• 연면적: 320㎡\n'
                '• 규모: 지상 3층\n'
                '• 구조: 철근콘크리트조\n'
                '• 외장재: 노출 콘크리트, 현무암 패널\n'
                '• 준공: 2023년 4월',
          ),
        ],
      ),
      Post(
        id: 'post_2',
        title: '지역 문화센터 재생 프로젝트 — CULTURAL CENTER 2022',
        coverImageUrl:
            'https://images.unsplash.com/photo-1487958449943-2429e8be8625?auto=format&fit=crop&w=800&h=500&q=80',
        order: 1,
        createdAt: DateTime(2022, 9, 1),
        sections: [
          PostSection(
            id: 's2_1',
            order: 0,
            type: PostSectionType.text,
            text: '프로젝트 배경\n\n'
                '1980년대 건립된 노후 지역 문화센터의 리노베이션 프로젝트입니다. '
                '기존 건물의 구조체를 최대한 보존하면서, '
                '현재의 문화 수요와 에너지 기준에 맞게 탈바꿈시키는 것이 목표였습니다.',
          ),
          PostSection(
            id: 's2_2',
            order: 1,
            type: PostSectionType.image,
            imageUrl:
                'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&fit=crop&w=1200&h=750&q=80',
          ),
          PostSection(
            id: 's2_3',
            order: 2,
            type: PostSectionType.text,
            text: '리노베이션 전략\n\n'
                '기존 건물의 외벽을 내부에 그대로 드러내 역사적 흔적을 보존했습니다. '
                '새로운 외피는 기존 외벽으로부터 600mm 이격하여 설치, '
                '이중 외피 사이 공간이 단열 버퍼 및 전시 통로로 기능합니다.\n\n'
                '노후 지붕을 철거하고 신설된 상부 구조물은 유리와 ETFE 패널을 사용해 '
                '기존 조적 외벽과 시각적 대비를 이룹니다.',
          ),
          PostSection(
            id: 's2_4',
            order: 3,
            type: PostSectionType.image,
            imageUrl:
                'https://images.unsplash.com/photo-1561214115-f2f134cc4912?auto=format&fit=crop&w=1200&h=750&q=80',
          ),
        ],
      ),
      Post(
        id: 'post_3',
        title: '복합 업무 시설 설계 — OFFICE COMPLEX 2024',
        coverImageUrl:
            'https://images.unsplash.com/photo-1486049236887-88e72cf0a1c5?auto=format&fit=crop&w=800&h=500&q=80',
        order: 2,
        createdAt: DateTime(2024, 2, 10),
        sections: [
          PostSection(
            id: 's3_1',
            order: 0,
            type: PostSectionType.text,
            text: '도시 컨텍스트\n\n'
                '마포구 상암동 미디어시티 인근의 대형 복합 업무 시설로, '
                '연면적 12,000㎡, 지상 12층 규모입니다. '
                '주변 미디어 클러스터의 성격을 반영해 투명성과 역동성을 설계 언어로 채택했습니다.',
          ),
          PostSection(
            id: 's3_2',
            order: 1,
            type: PostSectionType.image,
            imageUrl:
                'https://images.unsplash.com/photo-1519501025264-65ba15a82390?auto=format&fit=crop&w=1200&h=750&q=80',
          ),
          PostSection(
            id: 's3_3',
            order: 2,
            type: PostSectionType.text,
            text: '지속가능성 전략\n\n'
                '이중 외피, 옥상 태양광 패널, 우수 재이용 시스템을 통합 설계해 '
                'LEED Gold 인증을 획득했습니다.\n\n'
                '건물 에너지 소요량은 동급 일반 사무소 대비 38% 절감이 예측되며, '
                '태양광 발전이 연간 전력 소요량의 약 12%를 충당합니다.',
          ),
        ],
      ),
      Post(
        id: 'post_4',
        title: '소규모 공공 도서관 — LIBRARY PAVILION 2021',
        coverImageUrl:
            'https://images.unsplash.com/photo-1565362837886-bef2c8fbcb4c?auto=format&fit=crop&w=800&h=500&q=80',
        order: 3,
        createdAt: DateTime(2021, 6, 20),
        sections: [
          PostSection(
            id: 's4_1',
            order: 0,
            type: PostSectionType.text,
            text: '개요\n\n'
                '공원 내 소규모 공공 도서관 신축 프로젝트입니다. '
                '연면적 180㎡의 단층 구조물로, 자연 속에 스며드는 건축을 지향했습니다.\n\n'
                '지역 주민 누구나 언제든 접근 가능한 24시간 개방형 독서 공간으로 운영됩니다.',
          ),
          PostSection(
            id: 's4_2',
            order: 1,
            type: PostSectionType.image,
            imageUrl:
                'https://images.unsplash.com/photo-1524758631624-e2822e304c36?auto=format&fit=crop&w=1200&h=750&q=80',
          ),
          PostSection(
            id: 's4_3',
            order: 2,
            type: PostSectionType.text,
            text: '구조와 재료\n\n'
                '지역산 낙엽송 집성재로 구조체와 마감재를 동시에 해결하는 '
                '목구조 시스템을 채택했습니다. '
                '지붕은 살아있는 녹화 지붕으로 조성해 공원 경관과 연속성을 확보했습니다.\n\n'
                '기초는 파일리스(pileless) 공법으로 수목 뿌리 훼손을 최소화했습니다.',
          ),
        ],
      ),
    ];

    for (final post in posts) {
      await repo.save(post);
    }
  }

  // ─── Keywords ───────────────────────────────────────────────────────────

  static Future<void> _seedKeywords(KeywordRepository repo) async {
    final keywords = [
      // ── 고정 키워드 (클릭 → 코르크 게시판) ──
      Keyword(
        id: 'kw_space',
        text: '공간',
        isFleeing: false,
        fontSize: 56,
        xPercent: 0.12,
        yPercent: 0.15,
        polaroids: [
          Polaroid(
            id: 'pol_space_1',
            imageUrl:
                'https://images.unsplash.com/photo-1486325212027-8081e485255e?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '비움으로써 채워지는 공간. 여백이 곧 설계의 언어다.',
            rotation: -5.2,
            order: 0,
          ),
          Polaroid(
            id: 'pol_space_2',
            imageUrl:
                'https://images.unsplash.com/photo-1497366216548-37526070297c?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '동선이 만드는 공간 경험 — 걷는 행위 자체가 건축이 된다.',
            rotation: 3.8,
            order: 1,
          ),
          Polaroid(
            id: 'pol_space_3',
            imageUrl:
                'https://images.unsplash.com/photo-1524758631624-e2822e304c36?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '스케일의 대비. 큰 공간 속 작은 인간이 느끼는 숭고함.',
            rotation: 6.1,
            order: 2,
          ),
        ],
      ),
      Keyword(
        id: 'kw_light',
        text: '빛',
        isFleeing: false,
        fontSize: 48,
        xPercent: 0.55,
        yPercent: 0.10,
        polaroids: [
          Polaroid(
            id: 'pol_light_1',
            imageUrl:
                'https://images.unsplash.com/photo-1551632436-cbf8dd35adfa?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '오후 세 시의 빛이 콘크리트 벽을 가로지른다. 그것이 설계의 목적이었다.',
            rotation: -3.5,
            order: 0,
          ),
          Polaroid(
            id: 'pol_light_2',
            imageUrl:
                'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '천창에서 내려오는 빛기둥. 하루 중 매 순간이 다른 공간이 된다.',
            rotation: 7.2,
            order: 1,
          ),
        ],
      ),
      Keyword(
        id: 'kw_material',
        text: '재료',
        isFleeing: false,
        fontSize: 38,
        xPercent: 0.75,
        yPercent: 0.55,
        polaroids: [
          Polaroid(
            id: 'pol_mat_1',
            imageUrl:
                'https://images.unsplash.com/photo-1519501025264-65ba15a82390?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '노출 콘크리트의 거친 질감이 공간에 중량감과 고요함을 부여한다.',
            rotation: -6.8,
            order: 0,
          ),
          Polaroid(
            id: 'pol_mat_2',
            imageUrl:
                'https://images.unsplash.com/photo-1503174971373-b1f69850bded?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '목재의 온기. 차가운 콘크리트와의 대비가 공간에 생명을 더한다.',
            rotation: 4.3,
            order: 1,
          ),
          Polaroid(
            id: 'pol_mat_3',
            imageUrl:
                'https://images.unsplash.com/photo-1489171078254-c3365d6e359f?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '현무암 — 지역의 땅에서 채취한 돌이 건물과 장소를 연결한다.',
            rotation: -2.1,
            order: 2,
          ),
        ],
      ),
      Keyword(
        id: 'kw_structure',
        text: '구조',
        isFleeing: false,
        fontSize: 32,
        xPercent: 0.30,
        yPercent: 0.68,
        polaroids: [
          Polaroid(
            id: 'pol_str_1',
            imageUrl:
                'https://images.unsplash.com/photo-1477959858617-67f85cf4f1df?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '구조가 드러날 때 건축은 정직해진다. 숨김 없는 골조의 아름다움.',
            rotation: 5.9,
            order: 0,
          ),
          Polaroid(
            id: 'pol_str_2',
            imageUrl:
                'https://images.unsplash.com/photo-1486049236887-88e72cf0a1c5?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '수직과 수평의 대화. 구조 시스템 자체가 공간 미학이 된다.',
            rotation: -7.4,
            order: 1,
          ),
        ],
      ),
      Keyword(
        id: 'kw_boundary',
        text: '경계',
        isFleeing: false,
        fontSize: 44,
        xPercent: 0.60,
        yPercent: 0.82,
        polaroids: [
          Polaroid(
            id: 'pol_bnd_1',
            imageUrl:
                'https://images.unsplash.com/photo-1545324418-cc1a3fa10c00?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '내부와 외부의 경계가 흐려지는 순간. 건축이 자연과 대화한다.',
            rotation: 2.7,
            order: 0,
          ),
          Polaroid(
            id: 'pol_bnd_2',
            imageUrl:
                'https://images.unsplash.com/photo-1494533552069-7d0e5f2bb3db?auto=format&fit=crop&w=600&h=450&q=80',
            memo: '문턱 — 공/사 영역의 전이. 경계는 단절이 아닌 연결이다.',
            rotation: -4.9,
            order: 1,
          ),
        ],
      ),

      // ── 도망 키워드 ──
      Keyword(
        id: 'kw_flee_form',
        text: '형태',
        isFleeing: true,
        fontSize: 18,
        maxFontSize: 42,
        xPercent: 0.42,
        yPercent: 0.28,
      ),
      Keyword(
        id: 'kw_flee_memory',
        text: '기억',
        isFleeing: true,
        fontSize: 14,
        maxFontSize: 36,
        xPercent: 0.82,
        yPercent: 0.20,
      ),
      Keyword(
        id: 'kw_flee_time',
        text: '시간',
        isFleeing: true,
        fontSize: 22,
        maxFontSize: 52,
        xPercent: 0.18,
        yPercent: 0.45,
      ),
      Keyword(
        id: 'kw_flee_dialogue',
        text: '대화',
        isFleeing: true,
        fontSize: 16,
        maxFontSize: 38,
        xPercent: 0.68,
        yPercent: 0.42,
      ),
      Keyword(
        id: 'kw_flee_silence',
        text: '침묵',
        isFleeing: true,
        fontSize: 20,
        maxFontSize: 48,
        xPercent: 0.35,
        yPercent: 0.88,
      ),
      Keyword(
        id: 'kw_flee_scale',
        text: '스케일',
        isFleeing: true,
        fontSize: 14,
        maxFontSize: 32,
        xPercent: 0.88,
        yPercent: 0.72,
      ),
      Keyword(
        id: 'kw_flee_context',
        text: 'context',
        isFleeing: true,
        fontSize: 12,
        maxFontSize: 28,
        xPercent: 0.50,
        yPercent: 0.62,
      ),
      Keyword(
        id: 'kw_flee_void',
        text: '여백',
        isFleeing: true,
        fontSize: 20,
        maxFontSize: 44,
        xPercent: 0.70,
        yPercent: 0.30,
      ),
      Keyword(
        id: 'kw_flee_proportion',
        text: '비례',
        isFleeing: true,
        fontSize: 16,
        maxFontSize: 38,
        xPercent: 0.22,
        yPercent: 0.22,
      ),
      Keyword(
        id: 'kw_flee_shadow',
        text: '그림자',
        isFleeing: true,
        fontSize: 13,
        maxFontSize: 32,
        xPercent: 0.48,
        yPercent: 0.50,
      ),
      Keyword(
        id: 'kw_flee_texture',
        text: '질감',
        isFleeing: true,
        fontSize: 18,
        maxFontSize: 42,
        xPercent: 0.08,
        yPercent: 0.75,
      ),
      Keyword(
        id: 'kw_flee_horizon',
        text: '수평선',
        isFleeing: true,
        fontSize: 14,
        maxFontSize: 34,
        xPercent: 0.90,
        yPercent: 0.48,
      ),
      Keyword(
        id: 'kw_flee_axis',
        text: '축',
        isFleeing: true,
        fontSize: 22,
        maxFontSize: 50,
        xPercent: 0.55,
        yPercent: 0.78,
      ),
      Keyword(
        id: 'kw_flee_layer',
        text: '층위',
        isFleeing: true,
        fontSize: 13,
        maxFontSize: 30,
        xPercent: 0.15,
        yPercent: 0.58,
      ),
      Keyword(
        id: 'kw_flee_density',
        text: '밀도',
        isFleeing: true,
        fontSize: 17,
        maxFontSize: 40,
        xPercent: 0.78,
        yPercent: 0.88,
      ),
      Keyword(
        id: 'kw_flee_flow',
        text: '흐름',
        isFleeing: true,
        fontSize: 19,
        maxFontSize: 46,
        xPercent: 0.62,
        yPercent: 0.12,
      ),
      Keyword(
        id: 'kw_flee_threshold',
        text: '문턱',
        isFleeing: true,
        fontSize: 15,
        maxFontSize: 36,
        xPercent: 0.38,
        yPercent: 0.38,
      ),
      Keyword(
        id: 'kw_flee_circulation',
        text: '동선',
        isFleeing: true,
        fontSize: 11,
        maxFontSize: 26,
        xPercent: 0.25,
        yPercent: 0.92,
      ),
      Keyword(
        id: 'kw_flee_program',
        text: 'program',
        isFleeing: true,
        fontSize: 12,
        maxFontSize: 30,
        xPercent: 0.85,
        yPercent: 0.15,
      ),
    ];

    await repo.saveAll(keywords);
  }
}
