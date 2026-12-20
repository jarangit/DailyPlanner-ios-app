import SwiftUI

struct DSCompletionButton: View {
    @Binding var isCompleted: Bool

    var body: some View {
        Button {
            isCompleted.toggle()
        } label: {
            Image(
                systemName: isCompleted
                    ? "checkmark.circle.fill"
                    : "circle"
            )
            .font(.title2)
            .foregroundStyle(
                isCompleted
                    ? AppColors.freeTime
                    : AppColors.textSecondary
            )
            .frame(minWidth: 44, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            isCompleted
                ? "Mark as incomplete"
                : "Mark as complete"
        )
        .accessibilityValue(
            isCompleted ? "Completed" : "Incomplete"
        )
    }
}


