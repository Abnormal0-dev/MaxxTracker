import SwiftUI
import SwiftData

struct DailyTrackerView: View {
    @Environment(\.modelContext) private var context
    @Query private var logs: [DailyLog]
    @State private var showJournal = false
    @State private var selectedHabit: String?

    private let habits = [
        ("Skincare AM", "Complete AM routine"),
        ("Skincare PM", "Complete PM routine"),
        ("Mewing", "Tongue on roof, 24/7"),
        ("Water Intake", "Drink 3L today"),
        ("Gym/Workout", "Train or mobility"),
        ("Sleep", "8+ hours, quality"),
        ("Posture Check", "Shoulders back, chin tucked"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    ForEach(habits, id: \.0) { habit, desc in
                        HabitCard(habit: habit, description: desc, isCompleted: false)
                            .onTapGesture {
                                selectedHabit = habit
                            }
                    }

                    Spacer(minLength: 80)

                    HStack {
                        Text("Streak: \(logs.isEmpty ? 0 : getStreakCount()) days")
                            .font(.headline.weight(.semibold))
                            .foregroundStyle(.white)

                        Spacer()

                        Button {
                            showJournal.toggle()
                        } label: {
                            Text("Journal")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
                .padding()
            }
            .navigationTitle("Daily Tracker")
            .background(Color.black.ignoresSafeArea())
            .sheet(isPresented: $showJournal) {
                JournalView()
            }
        }
    }

    private func getStreakCount() -> Int {
        guard !logs.isEmpty else { return 0 }
        let sortedLogs = logs.sorted { $0.date > $1.date }
        var streak = 1
        for i in 1..<sortedLogs.count {
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())
            let logDay = calendar.startOfDay(for: sortedLogs[i].date)
            let prevDay = calendar.startOfDay(for: sortedLogs[i-1].date)
            if calendar.isDate(logDay, inSameDayAs: today) ||
               calendar.component(.day, from: logDay) == calendar.component(.day, from: prevDay) - 1 {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }
}

struct HabitCard: View {
    let habit: String
    let description: String
    let isCompleted: Bool

    @State private var isChecked = false

    var body: some View {
        HStack {
            Button {
                isChecked.toggle()
            } label: {
                ZStack(alignment: .topTrailing) {
                    HStack(spacing: 16) {
                        Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(isChecked ? .green : .gray)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(habit)
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text(description)
                                .font(.subheadline)
                                .foregroundStyle(.gray)
                        }

                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(isChecked ? Color.green.opacity(0.15) : Color.white.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

                    if isChecked {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.red)
                            .font(.system(size: 12))
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .animation(.spring(response: 0.3), value: isChecked)
    }
}

struct JournalView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var dailyNotes: String = ""
    @State private var weight: String = ""
    @State private var bodyFat: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    TextField("Daily notes / reflections", text: $dailyNotes)
                        .font(.body)
                        .foregroundStyle(.white)
                        .frame(height: 150)
                        .frame(minWidth: 0, maxWidth: .infinity)
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)

                    HStack(spacing: 16) {
                        VStack(alignment: .leading) {
                            Text("Weight (lbs)")
                                .font(.subheadline)
                                .foregroundStyle(.gray)
                            TextField("Enter weight", text: $weight)
                                .font(.headline)
                                .foregroundStyle(.white)
                                .keyboardType(.decimalPad)
                                .frame(height: 44)
                                .frame(minWidth: 100)
                                .background(Color.white.opacity(0.05))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        VStack(alignment: .leading) {
                            Text("Body Fat (%)")
                                .font(.subheadline)
                                .foregroundStyle(.gray)
                            TextField("Enter body fat %", text: $bodyFat)
                                .font(.headline)
                                .foregroundStyle(.white)
                                .keyboardType(.decimalPad)
                                .frame(height: 44)
                                .frame(minWidth: 100)
                                .background(Color.white.opacity(0.05))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                    .padding(.horizontal)

                    Spacer(minLength: 100)
                }
                .padding()
            }
            .navigationTitle("Journal")
            .toolbar(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
