import SwiftUI

struct AccountsView: View {
    @EnvironmentObject private var store: UsageStore
    @State private var loginService: Service?

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Card(padding: 14) {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "checkmark.shield").font(.title3)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("비밀번호는 저장하지 않아요").font(.subheadline.weight(.semibold))
                            Text("로그인 세션만 이 기기에 보관해요. 웹 로그인은 비공식 방식이라 사이트가 바뀌면 멈출 수 있어요.")
                                .font(.caption).foregroundStyle(Theme.secondary)
                        }
                    }
                }
                ForEach(Service.allCases) { service in
                    accountCard(service)
                }
            }
            .padding(20)
        }
        .background(Theme.background)
        .navigationTitle("연동 계정")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $loginService) { service in
            WebLoginSheet(service: service) {
                store.markConnected(service)
            }
        }
    }

    private func accountCard(_ service: Service) -> some View {
        let state = store.accounts[service] ?? AccountState(status: .disconnected, method: .manual)
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Text(service.initial).font(.headline.weight(.heavy)).foregroundStyle(Theme.background)
                        .frame(width: 36, height: 36)
                        .background(service.color, in: RoundedRectangle(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 0) {
                        Text(service.name).font(.headline)
                        Text(service.plan).font(.caption).foregroundStyle(Theme.secondary)
                    }
                    Spacer()
                    Text(state.status.label).font(.caption.weight(.semibold))
                        .foregroundStyle(state.status.color)
                        .padding(.horizontal, 10).frame(height: 24)
                        .background(state.status.color.opacity(0.15), in: Capsule())
                }

                Text(detail(for: service, state))
                    .font(.footnote)
                    .foregroundStyle(state.status == .error ? Theme.danger : Theme.secondary)

                Picker("연동 방식", selection: Binding(
                    get: { state.method },
                    set: { store.setMethod($0, for: service) })) {
                    ForEach(LinkMethod.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)

                Text(service == .muse && state.method == .web
                     ? "Muse는 읽을 수 있는 사용량 주소가 아직 확인되지 않았어요 · 직접 입력을 권해요"
                     : state.method.detail)
                    .font(.caption).foregroundStyle(Theme.secondary)

                Button { action(service, state) } label: {
                    Text(actionTitle(state.status)).fontWeight(.bold)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .foregroundStyle(actionForeground(state.status))
                        .background(actionBackground(state.status), in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(PressableStyle())
                .disabled(state.status == .connecting)
            }
        }
    }

    private func detail(for service: Service, _ s: AccountState) -> String {
        switch s.status {
        case .connected: return (s.method == .web ? "마지막 확인 " : "마지막 입력 ")
            + store.lastUpdated.formatted(date: .omitted, time: .shortened) + " · " + s.method.title
        case .error: return "세션이 만료됐어요. 다시 로그인해 주세요"
        case .connecting: return "연결하는 중이에요…"
        case .disconnected: return service == .muse ? "연결하면 주간 한도와 추가 토큰을 가져와요"
                                                    : "연결하면 5시간·주간 한도를 가져와요"
        }
    }

    private func action(_ service: Service, _ s: AccountState) {
        switch s.status {
        case .connected:
            store.disconnect(service)
        case .error, .disconnected:
            if s.method == .web { loginService = service }
            else { Task { await store.simulateConnect(service) } }   // TODO: 입력/스크린샷 화면으로 연결
        case .connecting:
            break
        }
    }

    private func actionTitle(_ s: ConnectionStatus) -> String {
        switch s {
        case .connected: return "연결 해제"
        case .error: return "다시 연결"
        case .disconnected: return "연결하기"
        case .connecting: return "연결 중…"
        }
    }

    private func actionBackground(_ s: ConnectionStatus) -> Color {
        switch s {
        case .connected, .connecting: return Theme.chip
        case .error: return Theme.danger
        case .disconnected: return Theme.primary
        }
    }

    private func actionForeground(_ s: ConnectionStatus) -> Color {
        switch s {
        case .connected: return Theme.primary
        case .connecting: return Theme.secondary
        case .error, .disconnected: return Theme.background
        }
    }
}
