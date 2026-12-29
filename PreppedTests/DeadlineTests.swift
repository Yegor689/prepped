import Foundation
import Testing
@testable import Prepped

/// The rules that decide what "overdue" means and what the due label says.
/// Dates are built relative to now, so the tests don't expire.
@MainActor
struct DeadlineTests {
    private let cal = Calendar.current

    private func day(_ offset: Int) -> Date {
        cal.date(byAdding: .day, value: offset, to: cal.startOfDay(for: .now))!
    }

    private func list(due: Date, hasTime: Bool = false, done: [Bool] = [false]) -> Checklist {
        let checklist = Checklist(name: "Trip", dueDate: due, hasTime: hasTime)
        checklist.items = done.enumerated().map { index, isDone in
            let item = Item(title: "Item \(index)", order: index)
            item.isDone = isDone
            return item
        }
        return checklist
    }

    /// A date-only list is due "that day". It was once flagged overdue from midnight.
    @Test func dateOnlyListDueTodayIsNotOverdue() {
        let checklist = list(due: day(0))
        #expect(!checklist.isOverdue)
        #expect(checklist.dueDescription == "Due today")
    }

    @Test func dateOnlyListIsOverdueTheNextDay() {
        let checklist = list(due: day(-1))
        #expect(checklist.isOverdue)
        #expect(checklist.dueDescription == "1 day overdue")
    }

    @Test func timedListIsOverdueOnceItsTimePasses() {
        #expect(list(due: .now.addingTimeInterval(-60), hasTime: true).isOverdue)
        #expect(!list(due: .now.addingTimeInterval(60), hasTime: true).isOverdue)
    }

    @Test func finishedListIsNeverOverdue() {
        #expect(!list(due: day(-3), done: [true, true]).isOverdue)
        #expect(list(due: day(-3), done: [true, false]).isOverdue)
    }

    @Test(arguments: [(1, "Due tomorrow"), (5, "Due in 5 days"), (-4, "4 days overdue")])
    func dueLabelCountsCalendarDays(offset: Int, label: String) {
        #expect(list(due: day(offset)).dueDescription == label)
    }

    @Test func progressCountsFinishedItems() {
        #expect(list(due: day(1), done: [true, false, false, true]).progress == 0.5)
        let empty = list(due: day(1), done: [])
        #expect(empty.progress == 0)
        #expect(!empty.allItemsDone)
    }
}
