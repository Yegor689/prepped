import Foundation
import SwiftData
import Testing
@testable import Prepped

/// Writes a store to disk, closes it, and reads it back with a new container,
/// which is what quitting and reopening the app does.
@MainActor
struct PersistenceTests {
    private func open(_ url: URL) throws -> ModelContainer {
        let schema = Schema([Checklist.self, Item.self, ListTemplate.self, TemplateItem.self])
        return try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: url))
    }

    /// Runs `body` with a store URL in a temporary folder that is removed afterwards.
    private func withStore(_ body: (URL) throws -> Void) throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "Prepped-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try body(folder.appending(path: "test.store"))
    }

    private func addTrip(to context: ModelContext, due: Date) {
        let trip = Checklist(name: "Trip", notes: "Window seat", dueDate: due, hasTime: true,
                             colorName: ListColor.teal.rawValue,
                             reminderLeadDays: ReminderLead.threeDays.rawValue)
        context.insert(trip)
        for (order, title) in ["Passport", "Charger"].enumerated() {
            let item = Item(title: title, order: order, checklist: trip)
            item.isDone = order == 0
            context.insert(item)
        }
    }

    @Test func listAndItemsSurviveReopening() throws {
        try withStore { url in
            let due = Date(timeIntervalSinceReferenceDate: 900_000_000)
            do {
                let context = try open(url).mainContext
                addTrip(to: context, due: due)
                try context.save()
            }

            let context = try open(url).mainContext
            let trip = try #require(try context.fetch(FetchDescriptor<Checklist>()).first)
            #expect(trip.name == "Trip")
            #expect(trip.notes == "Window seat")
            #expect(trip.dueDate == due)
            #expect(trip.hasTime)
            #expect(trip.color == .teal)
            #expect(trip.reminderLead == .threeDays)
            let items = trip.items.sorted { $0.order < $1.order }
            #expect(items.map(\.title) == ["Passport", "Charger"])
            #expect(items.map(\.isDone) == [true, false])
        }
    }

    @Test func deletingAListDeletesItsItems() throws {
        try withStore { url in
            let container = try open(url)
            let context = container.mainContext
            addTrip(to: context, due: .now)
            try context.save()
            #expect(try context.fetchCount(FetchDescriptor<Item>()) == 2)

            context.delete(try #require(try context.fetch(FetchDescriptor<Checklist>()).first))
            try context.save()
            #expect(try context.fetchCount(FetchDescriptor<Item>()) == 0)
        }
    }
}
