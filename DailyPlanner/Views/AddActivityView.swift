import SwiftUI

struct AddActivityView: View {
    
    @Environment(\.dismiss)
    private var dismiss
    
    @State private var title = ""
    @State private var note = ""
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var category: ActivityCategory = .personal
    
    private let planningDate: Date
    
    init(date:Date = Date()){
        
        self.planningDate = date
        
        let defaults = ActivityTimeDefaults.make(for: date)
        
        _startTime = State(initialValue: defaults.start)
        _endTime = State(initialValue: defaults.end)
        
    }
    
    private enum Field: Hashable {
        case title
        case note
    }
    
    @FocusState private var focusedField: Field?
    
    private var dayStart: Date {
        
        Calendar.current.date(
            bySettingHour: 8,
            minute: 0,
            second: 0,
            of: planningDate
        ) ?? planningDate
    }
    
    private var dayEnd: Date {
        
        Calendar.current.date(
            bySettingHour: 23,
            minute: 0,
            second: 0,
            of: planningDate
        ) ?? planningDate
    }
    
    private var durationMinutes: Int {
        
        Int(
            endTime.timeIntervalSince(startTime) / 60
        )
    }
    
    private var durationText: String {
        
        guard durationMinutes > 0 else {
            return "Invalid time range"
        }
        
        let hours = durationMinutes / 60
        let minutes = durationMinutes % 60
        
        if hours == 0 {
            return "\(minutes) min"
        }
        
        if minutes == 0 {
            return "\(hours) hr"
        }
        
        return "\(hours) hr \(minutes) min"
    }
    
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
                    }
                    
                    
                    Section("Time"){
                        
                        DatePicker(
                            "Starts",
                            selection: $startTime,
                            in:dayStart...dayEnd.addingTimeInterval(-60),
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.compact)
                        .onChange(of: startTime) { oldValue, newValue in
                                
                                let previousDuration = endTime
                                    .timeIntervalSince(oldValue)
                                
                                let duration = previousDuration > 0
                                ? previousDuration
                                : 3600
                                
                                endTime = min(
                                    newValue.addingTimeInterval(duration),
                                    dayEnd
                                )
                            }
                        
                        DatePicker(
                            "Ends",
                            selection: $endTime,
                            in: dayStart.addingTimeInterval(60)...dayEnd,
                            displayedComponents: .hourAndMinute
                        )                    .datePickerStyle(.compact)
                        
                        HStack {
                            
                            Text("Duration")
                                .foregroundStyle(AppColors.textSecondary)
                            
                            Spacer()
                            
                            Text(durationText)
                                .foregroundStyle(
                                    durationMinutes > 0
                                    ? AppColors.textPrimary
                                    : Color.red
                                )
                        }
                        
                        
                        
                        
                    }
                    
                    
                    
                    Section("Category"){
                        
                        Picker(
                            "Category",
                            selection: $category
                        ){
                            ForEach(ActivityCategory.allCases){ item in
                                
                                Label(
                                    item.displayName,
                                    systemImage: item.iconName
                                )
                                .tag(item)
                                
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    
                    Section("Note (optional)") {
                        TextEditor(
                            text: $note
                        )
                        .frame(minHeight: 100)
                        .focused(
                            $focusedField,
                            equals: .note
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


#Preview("Default time") {
    
    let date = Calendar.current.date(
        bySettingHour: 10,
        minute: 23,
        second: 0,
        of: Date()
    ) ?? Date()
    
    AddActivityView(date: date)
}

#Preview("Dark mode") {
    
    AddActivityView()
        .preferredColorScheme(.dark)
}
