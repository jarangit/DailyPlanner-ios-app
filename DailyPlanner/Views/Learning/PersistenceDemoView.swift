import SwiftUI

struct PersistenceDemoView: View {
    
    @State private var memoryCount = 0
    
    @AppStorage("learning.persistence.count")
    private var persistentCount = 0
    
    var body: some View {
        
        Form{
            
            Section("Memory"){
                
                LabeledContent(
                    "Count",
                    value:"\(memoryCount)"
                )
                
                Button("Increase memory count"){
                    memoryCount += 1
                }
            }
            
            Section("Persistent storage") {
                
                LabeledContent(
                    "Count",
                    value: "\(persistentCount)"
                )
                
                Button("Increase persistent count") {
                    persistentCount += 1
                }
            }
            
            Section {
                
                Button("Reset", role: .destructive) {
                    memoryCount = 0
                    persistentCount = 0
                }
            }
        }
        .navigationTitle("Storage Demo")
        
    }
}

#Preview {
    NavigationStack {
        PersistenceDemoView()
    }
}
