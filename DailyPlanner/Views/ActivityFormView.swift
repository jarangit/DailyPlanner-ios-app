import SwiftUI

struct ActivityFormView: View {
    
    @Environment(\.dismiss)
    private var dismiss
    
    @Environment(PlannerStore.self)
    private var store
    
    @State private var title = ""
    @State private var note = ""
    @State private var startTime: Date
    @State private var endTime: Date
    @State private var category: ActivityCategory = .personal
    
    @State private var hasEditedTitle = false
    @State private var isShowingSaveError = false
    @State private var isShowingDeleteConfirmation = false
    @State private var isShowingDeleteError = false
    
    private let planningDate: Date
    private let mode: ActivityFormMode
    
    init(mode: ActivityFormMode){
        
        self.mode = mode
        
        switch mode {
        case .create(let date):
            self.planningDate = date
            
            let defaults = ActivityTimeDefaults.make(for: date)
            _title = State(initialValue: "")
            _note = State(initialValue: "")
            _category = State(initialValue: .personal)
            
            _startTime = State(
                initialValue: defaults.start
            )
            
            _endTime = State(
                initialValue: defaults.end
            )
        case .edit(activity: let activity):
            self.planningDate = activity.startTime
            
            _title = State(
                initialValue: activity.title
            )
            
            _note = State(
                initialValue: activity.note ?? ""
            )
            
            _category = State(
                initialValue: activity.category
            )
            
            _startTime = State(
                initialValue: activity.startTime
            )
            
            _endTime = State(
                initialValue: activity.endTime
            )
        }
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
    
    // MARK: - Validation
    
    private var isTitleValid: Bool {
        
        ActivityValidation.isTitleValid(title)
    }
    
    private var isTimeRangeValid: Bool {
        
        ActivityValidation.isTimeRangeValid(
            start: startTime,
            end: endTime
        )
    }
    
    private var isWithinPlanningWindow: Bool {
        
        ActivityValidation.isWithinPlanningWindow(
            start: startTime,
            end: endTime,
            dayStart: dayStart,
            dayEnd: dayEnd
        )
    }
    
    private var isFormValid: Bool {
        
        isTitleValid
        && isTimeRangeValid
        && isWithinPlanningWindow
        && conflictingActivity == nil
    }
    
    private var shouldShowTitleError: Bool {
        
        hasEditedTitle
        && focusedField != .title
        && !isTitleValid
    }
    
    private var timeErrorMessage: String? {

        guard endTime > startTime else {
            return "End time must be after start time."
        }

        guard isTimeRangeValid else {
            return "Activity must be at least 1 minute."
        }

        guard isWithinPlanningWindow else {
            return "Choose a time between 08:00 and 23:00."
        }

        if let activity = conflictingActivity {

            let start = activity.startTime.formatted(
                .dateTime.hour().minute()
            )

            let end = activity.endTime.formatted(
                .dateTime.hour().minute()
            )

            return """
            This time overlaps with \(activity.title) (\(start)–\(end)).
            """
        }

        return nil
    }
    private var normalizedTitle: String {
        
        ActivityValidation.normalizedTitle(title)
    }
    
    private var normalizedNote: String? {
        
        let trimmedNote = note.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        return trimmedNote.isEmpty ? nil : trimmedNote
    }
    
    //    Mark: Actions
    
    private func saveActivity(){
        
        guard isFormValid else {
            return
        }
        
        let success: Bool
        
        switch mode {
            
        case .create:
            let activity = Activity(
                title: normalizedTitle,
                startTime: startTime,
                endTime: endTime,
                category: category,
                note: normalizedNote
            )
            
            success = store.addActivity(activity)
        case .edit(let originalActivity):
            
            let activity = Activity(
                id: originalActivity.id,
                title: normalizedTitle,
                startTime: startTime,
                endTime: endTime,
                category: category,
                note: normalizedNote
            )
            
            success = store.updateActivity(activity)
        }
        guard success else {
            isShowingSaveError = true
            return
        }
        
        dismiss()
    }
    
    private func deleteActivity(){
        
        guard let activity = mode.editingActivity else {
            return
        }
        
        guard store.removeActivity(id: activity.id) else {
            isShowingDeleteError = true
            return
        }
        
        dismiss()
    }
    
    private var conflictingActivity: Activity? {
        
        guard isTimeRangeValid,
              isWithinPlanningWindow else {
            return nil
        }
        
        return store.conflictingActivity(
            start: startTime,
            end: endTime,
            excludingID: mode.editingActivity?.id
        )
    }
    
    var body: some View {
        NavigationStack{
            VStack(spacing: AppSpacing.md) {
                Form{
                    
                    Section {
                        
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
                        .onChange(of: title) {
                            hasEditedTitle = true
                        }
                        
                    } header: {
                        
                        Text("Activity")
                        
                    } footer: {
                        
                        if shouldShowTitleError {
                            
                            Text("Enter an activity name.")
                                .foregroundStyle(AppColors.error)
                        }
                    }
                    
                    
                    Section {
                        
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
                                    : AppColors.error
                                )
                        }
                        
                    } header: {
                        
                        Text("Time")
                        
                    } footer: {
                        
                        if let timeErrorMessage {
                            
                            Text(timeErrorMessage)
                                .foregroundStyle(AppColors.error)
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
                    
                    if mode.editingActivity != nil {
                        
                        Section{
                            Button(role: .destructive){
                                isShowingDeleteConfirmation = true
                            } label: {
                                Text("Delete activity")
                                    .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    
                    
                    
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(mode.navigationTitle)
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
                    
                    Button(
                        mode.actionTitle,
                        action: saveActivity
                    )
                    .disabled(!isFormValid)
                }
            }
            
            
        }
        .alert(
            "Couldn't save activity",
            isPresented: $isShowingSaveError
        ) {
            
            Button("OK", role: .cancel) {}
            
        } message: {
            
            Text(
                "Please check your activity details and try again."
            )
        }
        .confirmationDialog(
            "Delete activity?",
            isPresented: $isShowingDeleteConfirmation,
            titleVisibility: .visible
        ){
            Button(
                "Delete activity",
                role: .destructive
            ){
                deleteActivity()
            }
            
            Button(
                "Cancel",
                role: .cancel
            ){}
        } message: {
            
            if let activity = mode.editingActivity {
                
                Text(
                    "“\(activity.title)” will be removed from your day."
                )
            }
        }
        .alert(
            "Couldn't delete activity",
            isPresented: $isShowingDeleteError
        ) {

            Button("OK", role: .cancel) {}

        } message: {

            Text("This activity is no longer available.")
        }
    }
}


#Preview("Edit activity") {
    
    let activity = ActivitySampleData
        .makeActivities()[0]
    
    ActivityFormView(
        mode: .edit(activity: activity)
    )
    .environment(
        PlannerStore(activities: [activity])
    )
}

#Preview("Edit - Dark mode") {
    
    let activity = ActivitySampleData
        .makeActivities()[0]
    
    ActivityFormView(
        mode: .edit(activity: activity)
    )
    .environment(
        PlannerStore(activities: [activity])
    )
    .preferredColorScheme(.dark)
}

#Preview("Create activity") {

    ActivityFormView(
        mode: .create(date: Date())
    )
    .environment(PlannerStore())
}

#Preview("Schedule conflict") {

    let date = Calendar.current.date(
        bySettingHour: 10,
        minute: 0,
        second: 0,
        of: Date()
    )!

    let activity = Activity(
        title: "Team meeting",
        startTime: date,
        endTime: date.addingTimeInterval(3600),
        category: .work
    )

    ActivityFormView(
        mode: .create(date: date)
    )
    .environment(
        PlannerStore(activities: [activity])
    )
}
