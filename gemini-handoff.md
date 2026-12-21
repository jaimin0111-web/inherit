# 인수인계: 쇼츠 "10시 손" 영상 제작 (Gemini용)

너는 지금부터 이 쇼츠 영상 제작을 이어받는다. 아래 내용만으로 작업할 수 있게 정리했다.

## 1. 목표

- 세로(9:16) 쇼츠 1편, 약 75초, 한국어 나레이션.
- 아래 장면 10개를 각각 영상 클립으로 만들고, 나레이션을 얹어 이어 붙인다.
- 채널 말투/금지 사항은 3번(voice) 기준을 지킨다.

## 2. 작업 순서

1. 먼저 **5번 장면**(눈 → 서랍 전경)만 테스트로 만든다. 가장 어렵다. 길이, 화질, 소모 횟수를 확인한다.
2. 안 되면 5번을 "눈" / "서랍 전경" 두 컷으로 나눈다. 2번도 "정지+그림자" / "종소리"로 나눌 수 있다. 3번은 소년 컷 / 촌장님 컷으로 나눌 수 있다.
3. 나머지 장면을 만든다. **장면마다 공통 스타일 블록을 프롬프트 맨 앞에 붙인다.**
4. 캐릭터(노란 후드 소년)가 컷마다 달라지면, 첫 컷에서 나온 이미지를 참고 이미지로 계속 넣는다.
5. 나레이션은 영상 프롬프트에 넣지 말고 따로 녹음/TTS로 만들어 얹는다.
6. 제작자는 Google AI Plus 구독 중이다. 길이/횟수 한도는 확인되지 않았으니 테스트하면서 파악한다. 한도가 빠듯하면 장면을 더 합친다.

## 3. voice (채널 말투) 요약

**타깃**: 10~20대 쇼츠 시청자. 한국어. 60~90초 이야기에 빠졌다가 마지막 한 줄로 멈추는 사람.

**말투**
- 반말 구어체, 한 문장 한 호흡, 대부분 10~20자.
- 구조: 이상한 규칙 → 일상 의식(매일 N시) → 이름 붙이기("우린 이걸 ~라고 불러") → "근데 난 궁금했어" → 어른의 금지("촌장님은 늘 그랬지") → 몰래 어김 → 세계의 진실(스케일 반전) → 다음 날 한숨 → 마지막 비틀기 → 시청자에게 되묻는 한 줄("너희 ~는?").
- 설명하지 않는다. 진실은 한 문장으로만 밝힌다. 감정은 디테일로.

**절대 쓰지 않는 것**
- "안녕하세요 여러분", "구독과 좋아요" 같은 인트로/구걸 멘트
- "충격", "소름", "끝까지 보세요" 같은 미끼 문구
- 존댓말 나레이션(~입니다/합니다)
- "혁신적인", "놀라운", "AI의 힘" 같은 광고 어투
- 설교/교훈 마무리 ("~해야 한다", "~를 배웠다", "결국 ~라는 교훈")

**주장하지 않을 것**
- 조회수/수익/구독자 수 등 보여줄 수 없는 숫자
- 사용 도구는 제미나이뿐이다. Veo, Kling, Sora 등 다른 도구는 언급하지 않는다.
- "실화" 암시, "N편" 표기, 후속편 약속

**포맷**: 오프닝 인트로 없이 첫 1초부터 세계관 문장. 얼굴 출연 없음, 욕설 없음, 책상/데스크 노출 없음. 화면 자막은 나레이션을 그대로 따라간다. 업로드는 주 1~2회. 제목/썸네일/시리즈명은 미정.

## 4. 공통 스타일 블록 (모든 장면 프롬프트 앞에 붙임)

```
Vertical 9:16. Miniature block-style diorama world, toy-like blocky figures, tilt-shift macro look, warm window lights, soft night ambience, cozy and slightly mysterious. Main character: a small blocky boy in a yellow hoodie. Village elder: a blocky old man with a long white beard. Consistent characters, colors and materials across all scenes. One continuous shot, slow gentle camera. No text, no subtitles, no spoken dialogue.
```

## 5. 장면 10개 (프롬프트 + 나레이션)

### 장면 1 (약 5초)
프롬프트: A dark village street at night, tiny lit windows, and high above the rooftops a wooden ceiling with a small round hatch. Blocky villagers walk calmly in the street below. Slow tilt up from the street to the ceiling.
나레이션: 우리 마을 위엔 천장이 있어. 그리고 밤 10시엔 절대 움직이면 안 돼.

### 장면 2 (약 9초)
프롬프트: The village square at night. The ceiling hatch opens above, and all blocky villagers freeze mid-step, perfectly still. A huge soft shadow glides slowly across the rooftops, then the hatch closes. A small bell on a tower swings once, and the villagers start moving again. One continuous slow push-in.
나레이션: 매일 밤 10시, 천장이 열려. 그럼 우린 다 멈춰. 숨도 안 쉬어. 잠깐 뒤에 거대한 그림자가 지나가고, 천장은 다시 닫혀. 우린 이걸 10시 손이라고 불러.

### 장면 3 (약 9초)
프롬프트: The yellow-hoodie boy leans on his window sill and looks up at the wooden ceiling, curious. Smooth cut-free move across the room to the white-bearded elder, who raises one finger and speaks calmly while the boy listens skeptically. Warm window light.
나레이션: 근데 난 궁금했어. 그 손은 왜 매일 오는 걸까? 촌장님은 늘 그랬지. 그냥 지나가는 거란다.

### 장면 4 (약 5초)
프롬프트: Night. The boy sneaks across rooftops and climbs the tallest roof near the ceiling hatch, quiet and careful. Low-angle tracking shot.
나레이션: 그래서 어느 밤, 10시에 숨지 않고 지붕 끝까지 올라갔어.

### 장면 5 (약 10초) — 가장 어려움, 먼저 테스트
프롬프트: The ceiling hatch slowly opens above the boy, and a giant human eye appears in the opening, looking down. The boy freezes, wide-eyed. Then the camera slowly pulls back to reveal the whole village sits inside an open wooden desk drawer, with a pencil, eraser and notebook corner visible, and a child's bedroom beyond. One continuous pull-back.
나레이션: 천장이 열렸어. 그리고 눈이 마주쳤어. 서랍이었어. 우리 마을은… 어떤 아이 책상 서랍 안에 있었어.

### 장면 6 (약 9초)
프롬프트: A giant child's hand pulls away from the drawer in surprise, hesitates, then slowly comes back and opens the drawer carefully. Slow push-in to an extreme close-up of the child's mouth whispering softly, shallow depth of field, warm lamp glow.
나레이션: 아이는 놀라서 손을 뗐다가, 다시 조심조심 서랍을 열었어. 아이가 속삭였어. 아직 거기 있어?

### 장면 7 (약 9초)
프롬프트: The boy pulls a rope and rings the tower bell. Window lights in the village turn on one by one across the diorama, warm glow spreading. The camera rises to show the child smiling above, and the drawer left open just a little, with a strip of desk-lamp light falling across the village.
나레이션: 나는 종을 쳤어. 다들 괜찮다고. 아이가 웃었어. 서랍은 아주 조금만 열린 채로 남았어.

### 장면 8 (약 6초)
프롬프트: Daytime in the village. The elder sighs and shakes his head, hand on forehead, while the boy stands beside him looking sheepish. Medium shot.
나레이션: 다음 날 촌장님이 한숨 쉬었어. 그러니까 움직이지 말랬지.

### 장면 9 (약 5초)
프롬프트: The child's bedroom ceiling in soft evening light. A small door in the corner slowly opens by itself. Slow tilt up, quiet and eerie.
나레이션: 근데 그날 봤어. 그 아이 방 천장에도, 작은 문이 하나 있더라.

### 장면 10 (약 4초)
프롬프트: Extreme close-up of the boy in the yellow hoodie smiling slightly at the camera. Slow fade to black.
나레이션: 너희 방 불은, 누가 꺼?

## 6. 전체 나레이션 (TTS/녹음용, 이어서 읽기)

우리 마을 위엔 천장이 있어. 그리고 밤 10시엔 절대 움직이면 안 돼. 매일 밤 10시, 천장이 열려. 그럼 우린 다 멈춰. 숨도 안 쉬어. 잠깐 뒤에 거대한 그림자가 지나가고, 천장은 다시 닫혀. 우린 이걸 10시 손이라고 불러. 근데 난 궁금했어. 그 손은 왜 매일 오는 걸까? 촌장님은 늘 그랬지. 그냥 지나가는 거란다. 그래서 어느 밤, 10시에 숨지 않고 지붕 끝까지 올라갔어. 천장이 열렸어. 그리고 눈이 마주쳤어. 서랍이었어. 우리 마을은… 어떤 아이 책상 서랍 안에 있었어. 아이는 놀라서 손을 뗐다가, 다시 조심조심 서랍을 열었어. 아이가 속삭였어. 아직 거기 있어? 나는 종을 쳤어. 다들 괜찮다고. 아이가 웃었어. 서랍은 아주 조금만 열린 채로 남았어. 다음 날 촌장님이 한숨 쉬었어. 그러니까 움직이지 말랬지. 근데 그날 봤어. 그 아이 방 천장에도, 작은 문이 하나 있더라. 너희 방 불은, 누가 꺼?

톤: 잔잔하고 호기심 어린 어린 화자(1인칭 "나"). 마지막 질문은 시청자에게 살짝 웃으며 던지듯.

## 7. 음악/효과음

앰비언트 오케스트라풍 배경음 + 종소리, 천장 여닫히는 소리. 나레이션을 가리지 않는 작은 볼륨.

## 8. 알려 둘 것

- 장면 9(방 천장)와 10(소년)은 장소가 달라서 일부러 합치지 않았다.
- 이 대본의 구조는 기존 두 편(유리 벽, 기차)과 거의 같다. 다음 편에서는 한 단계를 바꿔 보는 걸 권한다(예: 촌장님이 먼저 어김).
- 이 파일에 없는 정보(제목, 썸네일, 업로드 일정)는 정해지지 않았다. 추측해서 만들지 말고 제작자에게 물어본다.
