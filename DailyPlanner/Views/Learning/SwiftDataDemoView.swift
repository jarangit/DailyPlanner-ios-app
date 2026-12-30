import SwiftUI
import SwiftData


struct SwiftDataDemoView: View {
    
    @Environment(\.modelContext)
    private var modelContext
    
    @Query
    private var records: [ActivityRecord]
    
    @State private var errorMessage: String?
    
    var body: some View {
        
        Form {
            
            Section("Database") {
                
                LabeledContent(
                    "Records",
                    value: "\(records.count)"
                )
                
                Button("Insert sample record") {
                    insertRecord()
                }
            }
            Section("Stored activities") {
                
                ForEach(records) { record in
                    
                    Text(record.title)
                }
            }
            
            if let errorMessage {
                
                Section("Error") {
                    
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .navigationTitle("SwiftData Demo")
        
    }
    
    private func insertRecord() {
        
        let start = Date()
        
        let activity = Activity(
            title: "Sample activity",
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            category: .personal
        )
        
        
        do {
            
            let record = try ActivityMapper
                .makeRecord(from: activity)
            
            modelContext.insert(record)
            
            try modelContext.save()
            
            errorMessage = nil
            
        } catch {
            
            modelContext.rollback()
            
            errorMessage = error.localizedDescription
        }
    }
}


#Preview {
    
    if let container = try? PersistenceController
        .makeContainer(inMemory: true) {
        
        NavigationStack {
            
            SwiftDataDemoView()
        }
        .modelContainer(container)
        
    } else {
        
        Text("Unable to initialize preview storage")
    }
}
