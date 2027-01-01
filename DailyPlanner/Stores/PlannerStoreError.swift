import Foundation

enum PlannerStoreError: LocalizedError, Equatable {

    case invalidActivity
    case duplicateActivity
    case overlappingActivity
    case activityNotFound
    case persistenceFailure
    case outsideLoadedDay
    case activitiesUnavailable

    var errorDescription: String? {

        switch self {

        case .invalidActivity:
            return "Please check the activity details."

        case .duplicateActivity:
            return "This activity already exists."

        case .overlappingActivity:
            return "This time overlaps with another activity."

        case .activityNotFound:
            return "This activity could not be found."

        case .persistenceFailure:
            return "Your changes couldn't be saved. Please try again."

        case .outsideLoadedDay:
            return "This activity is outside the currently loaded day."

        case .activitiesUnavailable:
            return "Your activities couldn't be loaded. Please try again."
        }
    }
}
