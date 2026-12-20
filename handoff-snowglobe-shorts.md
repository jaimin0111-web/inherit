# 인수인계: 쇼츠 「마을 하늘 끝 유리벽을 절대 두드리면 안 되는 이유」

작성일: 2026-12-20
상태: 대본·이미지 프롬프트 확정 → **이미지 생성 단계부터 시작**

---

## 1. 한 줄 요약
레퍼런스 쇼츠의 **구조만** 빌려 새 소재(스노우볼 속 마을)로 만든 약 86초 분량의 블록형 3D 스타일 쇼츠. 대본과 15장면 이미지 프롬프트는 확정, 제작은 아직 시작 전.

## 2. 레퍼런스 영상
- 「마을 끝 거대한 문을 절대 열면 안 되는 이유」 / MIROTALE / 약 2분 37초 / 로블록스풍 3D 애니메이션
- URL: https://youtube.com/shorts/8vid0OFcx0Q
- 분석 출처: 뮤즈 요약 (원본 대사·컷 길이·나레이션 톤·BGM은 **확인 안 됨**)
- 원본 구조:
  1. 문을 지날 때마다 몸 크기가 변하는 귀여운 설정
  2. 마을 끝 거대한 문을 열자 → 마을은 벽장 속 미니어처였다는 반전
  3. 주민 대피 액션 → 구름 위 또 다른 거대한 문 (세계 속 세계 여운)

## 3. 결정 사항과 이유
| 결정 | 이유 |
|---|---|
| 문 → **스노우볼 유리벽**, 크기 변화 규칙 → **매일 3시 하늘이 뒤집히는 규칙** | 원본 아이디어 그대로면 표절·재사용 콘텐츠 판정 위험. 새 규칙은 반전에서 "아이가 흔든 것"으로 회수됨 |
| 길이 2분 37초 → **약 86초** | 정지 이미지로 2분 넘게 가면 시청 지속률 하락 |
| 구조(규칙 → 금기 → 반전 → 액션 → 확장 엔딩)는 유지 | 검증된 전개 틀 |

## 4. 제작 순서 (체크리스트)
- [ ] 캐릭터 기준 이미지 생성 → 마음에 드는 버전 **확정**
- [ ] 촌장 기준 이미지 생성 → 확정
- [ ] **8, 9, 14번 장면 먼저** 생성해 반전이 제대로 나오는지 확인 (실패 확률 가장 높음)
- [ ] 나머지 장면 생성 (모든 장면에 캐릭터 레퍼런스 사용)
- [ ] 10~12번(액션 구간)에 움직임 넣기 (Kling, Veo 등 이미지→영상 툴). 시간 부족하면 여기만이라도
- [ ] 나레이션 녹음/TTS, 자막, BGM
- [ ] 1번 장면 표지판 글자("DO NOT KNOCK")는 편집 단계에서 따로 넣기 (이미지 툴이 글자를 깨뜨림)

## 5. 캐릭터 기준 이미지 프롬프트
**주인공 (노란 후드)**
```
Character sheet, cute blocky toy-like 3D character, square head, small round body, short stubby limbs, yellow hoodie, big glossy black eyes, simple smile, front / side / back views, plain white background, soft studio lighting, low-poly game style, vibrant colors
```
**촌장**
```
Character sheet, old village chief, cute blocky toy-like 3D character, white beard, green robe, wooden cane, front / side / back views, plain white background, soft studio lighting, low-poly game style, vibrant colors
```

**공통 스타일 (모든 장면 프롬프트 앞에 붙임)**
```
cute blocky toy-like 3D game style, low-poly, vibrant pastel colors, soft lighting, cinematic, vertical 9:16,
```

## 6. 대본 + 장면별 이미지 프롬프트

| # | 시간 | 나레이션 (주인공 1인칭) | 이미지 프롬프트 |
|---|---|---|---|
| 1 | 0–5s | 우리 마을 하늘 끝엔 유리벽이 있어. 그리고 절대, 두드리면 안 돼. | a tiny cozy village under a curved transparent glass sky, a wooden warning sign at the edge where the glass meets the ground, low angle, mysterious mood |
| 2 | 5–11s | 대신 매일 오후 3시엔 꼭 손잡이를 잡아야 해. 하늘이 뒤집히거든. | village square with a clock tower showing 3:00, blocky villagers grabbing metal handles attached to rooftops and walls, the yellow-hoodie character holding a handle, playful mood |
| 3 | 11–17s | 다 뒤집히고 나면 눈이 와. 우린 이걸 '3시 눈'이라고 불러. | the whole village upside down, villagers hanging from handles, white snowflakes swirling upward, magical, dynamic camera angle |
| 4 | 17–22s | 근데 난 궁금했어. 하늘은 왜 매일 뒤집히는 걸까? | the yellow-hoodie character sitting on a rooftop at sunset, staring at the curved glass wall of the sky, curious expression, over-the-shoulder shot |
| 5 | 22–27s | 촌장님은 늘 그랬지. "그 벽 너머엔 아무것도 없단다." | old village chief with white beard and cane, wagging finger, warm interior lighting, the yellow-hoodie character listening |
| 6 | 27–32s | 그래서 어느 밤, 하늘 끝까지 몰래 올라갔어. | night, the yellow-hoodie character climbing a very tall wooden ladder toward the glass sky, stars reflected on the glass, village lights far below |
| 7 | 32–36s | 똑, 똑. | close-up of a tiny blocky hand knocking on a giant glass surface, ripple effect spreading across the glass, night |
| 8 | 36–41s | 그런데… 누가 대답했어. | through the curved glass, a gigantic human child's eye appears filling the whole sky, the tiny yellow-hoodie character frozen in shock in the foreground, dramatic lighting |
| 9 | 41–48s | 우리 마을은… 어떤 아이 책상 위에 놓인 스노우볼이었어. | wide reveal shot, a snow globe sitting on a cluttered child's desk in a bedroom, the tiny village visible inside, a giant child leaning in to look, warm lamp light |
| 10 | 48–53s | 아이가 신이 나서 스노우볼을 번쩍 들었어. 3시도 아닌데. | a giant child's hands lifting the snow globe excitedly, the village inside tilting, snow flying, motion blur |
| 11 | 53–60s | 나는 종을 쳤어. "다들 손잡이 잡아!" | inside the tilting snow globe, the yellow-hoodie character ringing the clock tower bell, villagers running and grabbing handles, chaos, action shot |
| 12 | 60–67s | 스노우볼이 책상 끝에서 미끄러졌고… 아슬아슬하게 아이 손에 걸렸어. | the snow globe sliding off the edge of a desk, the child's hand catching it at the last second, slow-motion, dramatic close-up |
| 13 | 67–73s | 다음 날, 촌장님이 한숨 쉬었어. "그러니까 두드리지 말랬지." | peaceful morning in the village, the chief sighing with hand on forehead, the yellow-hoodie character scratching head and laughing sheepishly |
| 14 | 73–82s | 근데 그날 봤어. 그 아이 방 창문 밖 하늘에도… 유리벽이 있더라. | view through the snow globe glass into the child's bedroom, out of the bedroom window, the sky has a faint curved glass reflection and a giant shadowy eye beyond it, eerie wonder, world within a world |
| 15 | 82–86s | 너희 하늘은, 괜찮아? | extreme close-up of the yellow-hoodie character looking directly at the camera, slightly worried smile, glass sky behind |

## 7. 리스크 / 주의
- **캐릭터 일관성**: 레퍼런스 없이 장면별로 뽑으면 주인공 얼굴이 매번 바뀜. 가장 흔한 실패 원인.
- **반전 장면(8, 9, 14)**: 툴이 "스노우볼 안의 마을"이나 "창문 밖 유리벽"을 잘못 해석할 가능성 높음. 실패 시 해당 장면 프롬프트만 다시 써야 함.
- **스타일 표현**: 프롬프트에 "Roblox" 상표 대신 "blocky toy-like 3D"로 묘사함. 툴에 따라 결과가 덜 로블록스처럼 나올 수 있음.
- **원본과의 유사성**: 구조는 같으므로 썸네일·제목까지 원본과 비슷하게 만들지 말 것.

## 8. 미정 / 다음 작업 후보
- 사용할 이미지 툴 미정 → 정해지면 툴 문법(예: Midjourney `--ar 9:16`)에 맞게 프롬프트 수정
- 2분 30초 버전이 필요하면 9~12번 액션 구간을 장면 추가로 확장
- 자막용 짧은 줄 분리, 업로드용 설명·해시태그 미작성
