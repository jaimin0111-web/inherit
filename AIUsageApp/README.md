# AI 사용량 앱 (SwiftUI 시작 프로젝트)

Muse · Claude · Gemini의 한도 사용량을 보는 iPhone 앱 시안을 SwiftUI로 옮긴 시작 코드예요.
디자인 시안(벤토 대시보드, 이중 링 게이지, 다크/라이트)과 같은 구성이에요.

> 이 코드는 Linux 환경에서 작성해서 **Xcode로 빌드해 보지 못했어요.**
> 처음 열면 작은 컴파일 오류가 날 수 있어요. 오류 메시지를 그대로 알려 주시면 고칠게요.

## 들어 있는 것

| 화면 | 파일 |
| --- | --- |
| 홈 (카드 3개 + 상세 시트) | `HomeView.swift`, `DetailSheet.swift` |
| 분석 (전체/서비스별, 7일/30일) | `AnalyticsView.swift` (Swift Charts) |
| 위젯 안내 | `WidgetGuideView.swift` |
| 설정 / 연동 계정 | `SettingsView.swift`, `AccountsView.swift`, `WebLoginSheet.swift` |
| 홈 화면 위젯 | `UsageWidget/UsageWidget.swift` (WidgetKit) |

## 실행 방법 (Mac + Xcode 15 이상 필요)

1. Xcode → File → New → Project → iOS **App** (Interface: SwiftUI, 이름 `AIUsage`, 최소 iOS 17).
2. 자동 생성된 `AIUsageApp.swift`, `ContentView.swift`를 지우고, 이 폴더의 `AIUsage/` 안 파일을 모두 프로젝트에 끌어다 넣어요.
3. `Shared/SharedSnapshot.swift`도 프로젝트에 추가해요.
4. 실행하면 샘플 데이터로 동작해요.

## 홈 화면 위젯 붙이기 (선택)

1. File → New → Target → **Widget Extension** (이름 `UsageWidget`, "Include Live Activity/Configuration" 체크 해제).
2. 자동 생성된 위젯 파일을 지우고 `UsageWidget/UsageWidget.swift`를 넣어요.
3. `Shared/SharedSnapshot.swift`의 Target Membership에서 **앱과 위젯 둘 다** 체크해요.
4. 앱·위젯 두 타깃 모두 Signing & Capabilities → **App Groups** 추가, 같은 그룹 이름을 만들어요.
5. `SharedSnapshot.swift`의 `groupID`를 그 이름으로 바꿔요.

## 아직 안 된 것 (중요)

- **실제 한도 가져오기는 없어요.** 지금은 `SampleProvider`가 샘플 값을 돌려줘요. (`UsageStore.swift`)
- 세 서비스 모두 개인 구독 한도를 읽는 공식 API를 확인하지 못했어요.
  - Claude: 공식 API 없음. 설정 페이지가 쓰는 비공식 주소를 로그인 세션으로 호출하는 방식이 알려져 있지만 약관·안정성 위험이 있어요.
  - Gemini / Muse: 읽을 수 있는 주소를 아직 확인하지 못했어요.
- `WebLoginSheet`는 로그인 화면만 열어 줘요. 로그인 후 사용량 페이지를 읽는 부분은 `TODO`예요.
  - Google 로그인은 앱 안 웹 화면에서 막힐 수 있어요. 서비스별로 직접 시험해 봐야 해요.
- 직접 입력 / 스크린샷 연동 화면은 아직 없어요. (연결 버튼은 연결된 척만 해요.)
- Muse의 로그인 주소(`Service.loginURL`)는 임시 값이에요.
- 위젯은 iOS가 갱신 주기를 정해서 실시간이 아니에요.
- 알림(한도 70%/90% 푸시)은 설정 값만 있고 발송 기능은 없어요.
