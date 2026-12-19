import SwiftUI

struct ActivityCompletionDemo: View {
    @State private var isCompleted = false
    
    var body: some View {
        DSCard{
            HStack{
                DSCompletionButton(
                    isCompleted: $isCompleted
                )
                
                Text("Learn Swift")
                    .font(AppTypography.body)
                    .strikethrough(isCompleted)
                
                Spacer()
            }
        }
    }
}
#Preview {
    ActivityCompletionDemo()
        .padding()
}
