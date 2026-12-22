import SwiftUI

struct AddActivityView: View {
    
    @Environment(\.dismiss)
    private var dismiss
    
    var body: some View {
        NavigationStack{
            VStack(spacing: AppSpacing.md) {
                
                Image(systemName: "calendar.badge.plus")
                    .font(.largeTitle)
                    .foregroundStyle(AppColors.accent)
                
                Text("New activity")
                    .font(AppTypography.cardTitle)
                    .foregroundStyle(AppColors.textPrimary)
                
                Text("Plan something for your day.")
                    .font(AppTypography.secondary)
                    .foregroundStyle(AppColors.textSecondary)
            }
            .frame(
                maxWidth: .infinity,
                maxHeight: .infinity
            )
            .background(AppColors.canvas)
            .navigationTitle("New activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(
                    placement: .cancellationAction
                ) {

                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(
                    placement: .confirmationAction
                ) {

                    Button("Add") {
                        // Implement in Part 6.6
                    }
                    .disabled(true)
                }
            }
        }
    }
    
}

#Preview {
    AddActivityView()
}
#Preview("Dark mode") {

    AddActivityView()
        .preferredColorScheme(.dark)
}
