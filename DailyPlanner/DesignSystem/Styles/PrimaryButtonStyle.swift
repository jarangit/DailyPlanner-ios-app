import SwiftUI

struct PrimaryButtonStyle: ButtonStyle{
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(
        configuration:Configuration
    ) -> some View {
        configuration.label
            .font(AppTypography.sectionTitle)
            .foregroundStyle(AppColors.accentContent)
            .padding(.horizontal, AppSpacing.lg)
            .padding(.vertical, AppSpacing.md)
            .frame(
                minHeight: 44
            )
            .background(
                AppColors.accent,
                in: RoundedRectangle(
                    cornerRadius: AppRadius.button,
                    style: .continuous
                )
            )
            .opacity(
                !isEnabled ? 0.4 :
                    configuration.isPressed ? 0.75 : 1
            )
    }
}
