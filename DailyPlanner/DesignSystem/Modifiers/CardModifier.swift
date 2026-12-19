import SwiftUI

struct CardModifier: ViewModifier {
    let backhground: Color
    
    func body(content:Content) -> some View {
        content
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .padding(AppSpacing.cardPadding)
            .background(
                backhground,
                in: RoundedRectangle(
                    cornerRadius: AppRadius.card,
                    style: .continuous)
            )
    }
}

extension View {
    func cardStyle(
        background: Color = AppColors.cardSurface
    ) -> some View {
        modifier(
            CardModifier(backhground: background)
        )
    }
}
