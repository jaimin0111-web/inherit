import SwiftUI
import WebKit

/// 앱 안에서 해당 서비스 사이트를 열고 사용자가 직접 로그인하는 화면이에요.
/// - 비밀번호는 앱이 읽거나 저장하지 않아요. 로그인 세션(쿠키)은 WKWebView의 기본 저장소에 남아요.
/// - 알려진 제약(직접 시험해 봐야 해요):
///   · Google 로그인은 앱 안 웹 화면에서 막힐 수 있어요.
///   · 사이트가 자동 접근을 막는 화면을 띄우면 읽기가 실패할 수 있어요.
///   · 사용량을 읽는 주소/화면은 서비스가 바꾸면 깨져요.
struct WebLoginSheet: View {
    let service: Service
    var onConnected: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            WebView(url: service.loginURL)
                .ignoresSafeArea(edges: .bottom)
                .navigationTitle("\(service.name) 로그인")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("취소") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("로그인 완료") {
                            // TODO: 여기서 사용량 페이지를 읽어 값을 확인한 뒤에 연결 완료로 처리하세요.
                            onConnected()
                            dismiss()
                        }
                    }
                }
        }
    }
}

struct WebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()   // 로그인 세션 유지
        let view = WKWebView(frame: .zero, configuration: config)
        view.allowsBackForwardNavigationGestures = true
        view.load(URLRequest(url: url))
        return view
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
