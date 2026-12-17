import SwiftUI

struct SettingsView: View {
    @AppStorage("refreshInterval") private var refreshRaw = RefreshInterval.fifteen.rawValue
    @AppStorage("cautionThreshold") private var caution = 70
    @AppStorage("dangerThreshold") private var danger = 90
    @AppStorage("isDark") private var isDark = true
    @EnvironmentObject private var store: UsageStore

    private var interval: RefreshInterval { RefreshInterval(rawValue: refreshRaw) ?? .fifteen }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NavigationLink {
                        AccountsView()
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("연동 계정 관리").fontWeight(.semibold)
                            Text(summary).font(.caption).foregroundStyle(Theme.secondary)
                        }
                    }
                }

                Section("자동 새로고침 주기") {
                    Picker("주기", selection: $refreshRaw) {
                        ForEach(RefreshInterval.allCases) { Text($0.rawValue).tag($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                    Text(interval == .manual
                         ? "앱에서 ‘지금 확인’을 누를 때만 갱신돼요"
                         : "\(interval.rawValue)마다 앱이 사용량을 새로 확인해요. 위젯은 iOS가 정한 주기에 맞춰 갱신돼요")
                        .font(.caption).foregroundStyle(Theme.secondary)
                }

                Section("한도 알림 기준") {
                    thresholdRow("주의", value: Binding(
                        get: { Double(caution) },
                        set: { caution = min(Int($0), danger - 5) }), range: 10...95, color: Theme.warn)
                    thresholdRow("위험", value: Binding(
                        get: { Double(danger) },
                        set: { danger = max(Int($0), caution + 5) }), range: 15...100, color: Theme.danger)
                    Text("\(caution)% 이상이면 주의, \(danger)% 이상이면 위험 알림을 보내요")
                        .font(.caption).foregroundStyle(Theme.secondary)
                }

                Section("화면") {
                    Toggle(isOn: $isDark) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("다크 모드")
                            Text("앱 전체에 바로 적용돼요").font(.caption).foregroundStyle(Theme.secondary)
                        }
                    }
                    .tint(Theme.ok)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("설정")
        }
    }

    private var summary: String {
        Service.allCases.map { s in
            "\(s.name) \(store.accounts[s]?.status.label ?? "-")"
        }.joined(separator: " · ")
    }

    private func thresholdRow(_ title: String, value: Binding<Double>, range: ClosedRange<Double>, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title).fontWeight(.semibold)
                Spacer()
                Text("\(Int(value.wrappedValue))%").fontWeight(.bold).foregroundStyle(color).monospacedDigit()
            }
            Slider(value: value, in: range, step: 5).tint(color)
        }
    }
}
