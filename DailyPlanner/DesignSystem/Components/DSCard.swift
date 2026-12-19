import SwiftUI

struct DSCard<Content: View>: View {
    let background: Color
    let content: Content
    
    init(
        background: Color = AppColors.cardSurface,
        @ViewBuilder content: () -> Content
    ) {
        self.background = background
        self.content = content()
    }
    
    var body: some View {
        content
            .cardStyle(
                background: background
            )
    }
}
