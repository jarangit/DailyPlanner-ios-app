import SwiftUI

struct ActivityFormView: View {
    
    @Environment(\.dismiss)
    private var dismiss
    
    @Environment(PlannerStore.self)
    private var store
    
    @State private var draft: ActivityDraft
    @State private var initialDraft: ActivityDraft
    
    @State private var hasEditedTitle = false
    @State private var isShowingSaveError = false
    @State private var isShowingDeleteConfirmation = false
    @State private var isShowingDeleteError = false
    @State private var isShowingDiscardConfirmation = false
    
    private let planningDate: Date
    private let mode: ActivityFormMode
    
    private var hasUnsavedChanges: Bool {
        draft != initialDraft
    }
    
    init(mode: ActivityFormMode){
        
        self.mode = mode
        
        switch mode {
        case .create(let date):
            self.planningDate = date
            
        case .edit(activity: let activity):
            self.planningDate = activity.startTime
        }
        
        let initial = ActivityDraft(
            mode:mode
        )
        
        _draft = State(initialValue: initial)
        
        _initialDraft = State(initialValue: initial)
    }
    
    private func cancelEditing() {
        
        if hasUnsavedChanges {
            isShowingDiscardConfirmation = true
        } else {
            dismiss()
        }
    }
    
    private enum Field: Hashable {
        case title
        case note
    }
    
    @FocusState private var focusedField: Field?
    
    private var planningWindow: PlanningWindow {
        PlanningWindow(for: planningDate)
    }
    
    private var dayStart: Date {
        planningWindow.start
    }
    
    private var dayEnd: Date {
        planningWindow.end
    }
    
    private var durationMinutes: Int {
        
        Int(
            draft.endTime.timeIntervalSince(draft.startTime) / 60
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
        
        ActivityValidation.isTitleValid(draft.title)
    }
    
    private var isTimeRangeValid: Bool {
        
        ActivityValidation.isTimeRangeValid(
            start: draft.startTime,
            end: draft.endTime
        )
    }
    
    private var isWithinPlanningWindow: Bool {
        
        ActivityValidation.isWithinPlanningWindow(
            start: draft.startTime,
            end: draft.endTime,
            dayStart: dayStart,
            dayEnd: dayEnd
        )
    }
    
    private var isLoadedDayAvailable: Bool {
        
        guard store.loadingError == nil else {
            return false
        }
        
        guard let loadedDay = store.loadedDay else {
            return true
        }
        
        return loadedDay.contains(draft.startTime)
        && draft.endTime <= loadedDay.end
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
        
        guard draft.endTime > draft.startTime else {
            return "End time must be after start time."
        }
        
        guard isTimeRangeValid else {
            return "Activity must be at least 1 minute."
        }
        
        guard isWithinPlanningWindow else {
            let start = dayStart.formatted(
                .dateTime.hour().minute()
            )
            
            let end = dayEnd.formatted(
                .dateTime.hour().minute()
            )
            
            return "Choose a time between \(start) and \(end)."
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
    
    //    Mark: Actions
    
    private func saveActivity(){
        
        guard isFormValid else {
            return
        }
        
        let success: Bool
        
        switch mode {
            
        case .create:
            
            success = store.addActivity(draft.makeActivity())
            
        case .edit(let originalActivity):
            
            success = store.updateActivity(
                draft.makeActivity(
                    id: originalActivity.id
                )
            )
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
        
        guard isLoadedDayAvailable else {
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
            start: draft.startTime,
            end: draft.endTime,
            excludingID: mode.editingActivity?.id
        )
    }
    
    private var activitySection: some View {
        
        Section {
            
            TextField(
                "Activity name",
                text: $draft.title
            )
            .focused(
                $focusedField,
                equals: .title
            )
            .submitLabel(.next)
            .onSubmit {
                focusedField = .note
            }
            .onChange(of: draft.title) {
                hasEditedTitle = true
            }
            
        } header: {
            
            Text("Activity")
            
        } footer: {
            
            if shouldShowTitleError {
                
                Text("Enter an activity name.")
                    .foregroundStyle(AppColors.error)
            }
            
            if !isLoadedDayAvailable {

                Section {

                    Label(
                        "This activity is unavailable for the currently loaded day. Your draft is still here.",
                        systemImage: "calendar.badge.exclamationmark"
                    )
                    .foregroundStyle(AppColors.error)
                    .font(.footnote)
                }
            }
        }
        
    }
    
    private var timeSection: some View {
        Section {
            DatePicker(
                "Starts",
                selection: $draft.startTime,
                in: dayStart...dayEnd.addingTimeInterval(-60),
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.compact)
            .onChange(of: draft.startTime) { oldValue, newValue in
                let previousDuration = draft.endTime
                    .timeIntervalSince(oldValue)
                
                let duration = previousDuration >= 60
                ? previousDuration
                : 3600
                
                draft.endTime = min(
                    newValue.addingTimeInterval(duration),
                    dayEnd
                )
            }
            
            DatePicker(
                "Ends",
                selection: $draft.endTime,
                in: dayStart.addingTimeInterval(60)...dayEnd,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.compact)
            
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
    }
    
    private var categorySection: some View {
        Section("Category") {
            Picker(
                "Category",
                selection: $draft.category
            ) {
                ForEach(ActivityCategory.allCases) { item in
                    Label(
                        item.displayName,
                        systemImage: item.iconName
                    )
                    .tag(item)
                }
            }
            .pickerStyle(.menu)
        }
    }
    
    private var noteSection: some View {
        Section("Note (optional)") {
            TextEditor(text: $draft.note)
                .frame(minHeight: 100)
                .focused(
                    $focusedField,
                    equals: .note
                )
        }
    }
    
    @ViewBuilder
    private var deleteSection: some View {
        
        if mode.editingActivity != nil {
            
            Section {
                
                Button(role: .destructive) {
                    
                    isShowingDeleteConfirmation = true
                    
                } label: {
                    
                    Text("Delete activity")
                        .frame(maxWidth: .infinity)
                }
                .disabled(!isLoadedDayAvailable)
            }
        }
    }
    
    var body: some View {
        NavigationStack{
            VStack(spacing: AppSpacing.md) {
                Form {
                    activitySection
                    timeSection
                    categorySection
                    noteSection
                    deleteSection
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(mode.navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(
                    placement: .cancellationAction
                ) {
                    
                    Button(
                        "Cancel",
                        action: cancelEditing
                    )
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
        .interactiveDismissDisabled(
            hasUnsavedChanges
        )
        .alert(
            "Couldn't save activity",
            isPresented: $isShowingSaveError
        ) {
            
            Button("OK", role: .cancel) {}
            
        } message: {
            
            Text(
                store.lastError?.localizedDescription
                ?? "Please try again."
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
            
            Text(
                store.lastError?.localizedDescription
                ?? "Please try again."
            )
        }
        .confirmationDialog(
            "Discard changes?",
            isPresented: $isShowingDiscardConfirmation,
            titleVisibility: .visible
        ) {
            
            Button(
                "Discard changes",
                role: .destructive
            ) {
                dismiss()
            }
            
            Button(
                "Keep editing",
                role: .cancel
            ) {}
            
        } message: {
            
            Text("Your changes won't be saved.")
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
