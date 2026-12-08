import Foundation
import SwiftData

@Model
final class DailyLog {
    var date: Date
    var rating: Int // 1-10
    var notes: String
    var weight: Double
    var habitsCompleted: [String]

    init(date: Date, rating: Int, notes: String, weight: Double, habitsCompleted: [String]) {
        self.date = date
        self.rating = rating
        self.notes = notes
        self.weight = weight
        self.habitsCompleted = habitsCompleted
    }
}
