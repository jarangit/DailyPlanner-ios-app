import SwiftUI
import SwiftData

struct SwiftDataDemoView: View {

    let persistence: ActivityPersistence

    @State private var activities: [Activity] = []

    @State private var errorMessage: String?

    var body: some View {

        Form {

            Section("Database") {

                LabeledContent(
                    "Records",
                    value: "\(activities.count)"
                )

                Button("Create sample activity") {
                    createActivity()
                }

                Button("Fetch all activities") {
                    reloadActivities()
                }
            }

            Section("Stored activities") {

                if activities.isEmpty {
                    Text("No activities")
                        .foregroundStyle(.secondary)
                }

                ForEach(activities) { activity in

                    VStack(alignment: .leading, spacing: 8) {

                        Text(activity.title)
                            .font(.headline)

                        Text(activity.id.uuidString)
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        HStack {

                            Button("Update") {
                                updateActivity(activity)
                            }
                            .buttonStyle(.borderless)

                            Spacer()

                            Button("Delete", role: .destructive) {
                                deleteActivity(activity)
                            }
                            .buttonStyle(.borderless)
                        }
                    }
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
        .task {
            reloadActivities()
        }
    }

    private func reloadActivities() {

        do {
            activities = try persistence.fetchAll()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func createActivity() {

        let start = Date()

        let activity = Activity(
            title: "Sample activity",
            startTime: start,
            endTime: start.addingTimeInterval(3600),
            category: .personal
        )

        do {
            try persistence.create(activity)
            reloadActivities()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func updateActivity(_ activity: Activity) {

        var updated = activity

        updated.title = "\(activity.title) (edited)"

        do {
            try persistence.update(updated)
            reloadActivities()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func deleteActivity(_ activity: Activity) {

        do {
            try persistence.delete(id: activity.id)
            reloadActivities()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {

    if let container = try? PersistenceController
        .makeContainer(inMemory: true) {

        NavigationStack {

            SwiftDataDemoView(
                persistence: ActivityPersistence(
                    container: container
                )
            )
        }

    } else {

        Text("Unable to initialize preview storage")
    }
}
