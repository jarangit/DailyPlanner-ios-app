import SwiftUI

struct DSSectionHeader: View {
    let title: String
    
    var body: some View {
        Text(title)
            .font(AppTypography.sectionTitle)
            .foregroundStyle(AppColors.textPrimary)
            .frame(
                maxWidth: .infinity,
                alignment: .leading
            )
            .accessibilityAddTraits(.isHeader)
    }
}
