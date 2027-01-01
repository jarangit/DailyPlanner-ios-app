import Foundation
import SwiftData
import Testing

@testable import DailyPlanner

@MainActor
struct AppBootstrapTests {

    private enum SimulatedError: Error {

        case unavailable
    }

    @Test
    func startsWithEmptyDatabase() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        let bootstrap = AppBootstrap(
            makeContainer: { container }
        )

        bootstrap.start()

        guard case .ready(let dependencies)
                = bootstrap.state else {

            Issue.record("Expected ready state")
            return
        }

        #expect(
            dependencies.store.activities.isEmpty
        )

        let saved = try ActivityPersistence(
            container: container
        ).fetchAll()

        #expect(saved.isEmpty)
    }

    @Test
    func doesNotInitializeTwice() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        var initializationCount = 0

        let bootstrap = AppBootstrap(
            makeContainer: {

                initializationCount += 1

                return container
            }
        )

        bootstrap.start()
        bootstrap.start()
        bootstrap.start()

        #expect(initializationCount == 1)
    }

    @Test
    func canRecoverFromStartupFailure() throws {

        let container = try PersistenceController
            .makeContainer(inMemory: true)

        var shouldFail = true

        let bootstrap = AppBootstrap(
            makeContainer: {

                if shouldFail {

                    throw SimulatedError.unavailable
                }

                return container
            }
        )

        bootstrap.start()

        guard case .failed = bootstrap.state else {

            Issue.record("Expected failed state")
            return
        }

        shouldFail = false

        bootstrap.start()

        guard case .ready = bootstrap.state else {

            Issue.record("Expected recovery")
            return
        }
    }
}
