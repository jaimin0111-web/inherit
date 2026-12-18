import SwiftUI

/// 로그인 화면. 서버가 없어서 인증은 가짜(스텁)예요: `FakeAuth`를 실제 API 호출로 바꾸기 전까지는 보안 기능이 아니에요.
enum FakeAuth {
    // STUB: 데모용 고정 계정. 실제 서버 연동 시 삭제하고 서버 응답으로 대체.
    static let demoEmail = "demo@example.com"
    static let demoPassword = "password123"

    enum Failure: String, Error {
        case invalidEmail = "이메일 형식이 올바르지 않아요"
        case emptyPassword = "비밀번호를 입력해 주세요"
        case mismatch = "이메일 또는 비밀번호가 맞지 않아요"
    }

    static func login(email: String, password: String) -> Result<Void, Failure> {
        let mail = email.trimmingCharacters(in: .whitespaces)
        let parts = mail.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty, parts[1].contains("."), !mail.contains(" ")
        else { return .failure(.invalidEmail) }
        guard !password.isEmpty else { return .failure(.emptyPassword) }
        return mail.lowercased() == demoEmail && password == demoPassword
            ? .success(()) : .failure(.mismatch)
    }
}

struct LoginView: View {
    /// 로그인 성공 시 호출. 아직 앱 어디에도 연결하지 않았어요(기존 파일 무수정 원칙).
    var onSuccess: () -> Void = {}

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @FocusState private var focus: Field?
    private enum Field { case email, password }

    var body: some View {
        VStack(spacing: 16) {
            Text("로그인").font(.title.bold()).frame(maxWidth: .infinity, alignment: .leading)

            TextField("이메일", text: $email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focus, equals: .email)
                .submitLabel(.next)
                .onSubmit { focus = .password }
                .fieldStyle()

            SecureField("비밀번호", text: $password)
                .textContentType(.password)
                .focused($focus, equals: .password)
                .submitLabel(.go)
                .onSubmit(submit)
                .fieldStyle()

            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(Theme.danger)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel("오류: \(errorMessage)")
            }

            Button(action: submit) {
                Text("로그인").fontWeight(.semibold).foregroundStyle(Theme.background).frame(maxWidth: .infinity).padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.primary)

            Text("데모용 가짜 로그인이에요 (서버 없음)")
                .font(.caption).foregroundStyle(Theme.secondary)
        }
        .padding(24)
        .frame(maxHeight: .infinity, alignment: .center)
        .background(Theme.background)
        .onChange(of: email) { errorMessage = nil }
        .onChange(of: password) { if !password.isEmpty { errorMessage = nil } }
    }

    private func submit() {
        switch FakeAuth.login(email: email, password: password) {
        case .success:
            errorMessage = nil
            password = ""
            onSuccess()
        case .failure(let failure):
            errorMessage = failure.rawValue
            password = ""
        }
    }
}

private extension View {
    func fieldStyle() -> some View {
        padding(12)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border))
    }
}

#Preview { LoginView() }
