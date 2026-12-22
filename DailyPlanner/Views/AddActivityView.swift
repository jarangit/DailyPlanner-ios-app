import SwiftUI

struct AddActivityView: View {
    
    @Environment(\.dismiss)
    private var dismiss
    
    @State private var title = ""
    @State private var note = ""
    
    private enum Field: Hashable {
        case title
        case note
    }
    
    @FocusState private var focusedField: Field?
    
    var body: some View {
        NavigationStack{
            VStack(spacing: AppSpacing.md) {
                Form{
                    
                    Section("Activity"){
                        TextField(
                            "Activity name",
                            text: $title
                        )
                        .focused(
                            $focusedField,
                            equals: .title
                        )
                        .submitLabel(.next)
                        .onSubmit {
                            focusedField = .note
                        }
                        
                        Section("Note (optional)") {
                            TextEditor(
                                text: $note
                            )
                            .frame(minHeight: 100)
                            .focused(
                                $focusedField,
                                equals: .title
                            )
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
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
}

#Preview {
    AddActivityView()
}
#Preview("Dark mode") {
    
    AddActivityView()
        .preferredColorScheme(.dark)
}
