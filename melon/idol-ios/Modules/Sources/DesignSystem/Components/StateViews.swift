import SwiftUI

/// Состояние загрузки экрана: логотип и тонкий индикатор.
public struct LoadingStateView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: 20) {
            IdolLogo().frame(height: 22).foregroundStyle(Color.idolInk)
            ProgressView().tint(.idolInk)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.idolPaper)
    }
}

/// Ошибка с повтором. Текст ошибки приходит из фичи, кнопки — по контексту.
public struct ErrorStateView: View {
    private let title: String
    private let message: String
    private let retryTitle: String?
    private let retry: (() -> Void)?

    public init(title: String, message: String, retryTitle: String? = "Повторить", retry: (() -> Void)? = nil) {
        self.title = title
        self.message = message
        self.retryTitle = retryTitle
        self.retry = retry
    }

    public var body: some View {
        VStack(spacing: 16) {
            Text(title).textRole(.section).multilineTextAlignment(.center)
            Text(message).textRole(.body).foregroundStyle(Color.idolMuted).multilineTextAlignment(.center)
            if let retryTitle, let retry {
                Button(retryTitle, action: retry)
                    .buttonStyle(IdolButtonStyle(.outline))
                    .padding(.top, 8)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.idolPaper)
    }
}

/// Плашка уведомления снизу экрана: «Добавлено в корзину».
public struct ToastView: View {
    private let text: String
    private let systemImage: String

    public init(_ text: String, systemImage: String = "checkmark") {
        self.text = text
        self.systemImage = systemImage
    }

    public var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage).font(.system(size: 13, weight: .semibold))
            Text(text).font(.idol(.medium, 13))
        }
        .foregroundStyle(Color.idolPaper)
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Color.idolInk)
        .accessibilityElement(children: .combine)
    }
}
