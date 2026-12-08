import SwiftUI
import SwiftData

struct AnalysisView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DailyLog.date, order: .reverse) private var logs: [DailyLog]
    @State private var showRatingInput = false
    @State private var manualRating = 5

    private let brutallyHonestFeedback = [
        (trait: "Jawline", benchmarks: ["Nonexistent", "Weak", "Average", "Visible", "Sharp", "Razor"], feedback: [
            "Non-existent. Mew or get surgery.",
            "Weak. Chin tucked 24/7 or it's over.",
            "Average. Forgettable. Do better.",
            "Visible. Decent foundation. Keep leaning.",
            "Sharp. This is what gets attention.",
            "Razor. You're mogging 99% of men."
        ]),
        (trait: "Eye Area", benchmarks: ["Dead", "Tired", "Normal", "Alert", "Hunter", "Predator"], feedback: [
            "Dead eyes. Fix sleep and screen time.",
            "Tired. You look sick. Hydrate.",
            "Normal. Nothing special. Bland.",
            "Alert. Good. People notice.",
            "Hunter. Intense. Commands respect.",
            "Predator. You don't blink first."
        ]),
        (trait: "Skin", benchmarks: ["Disaster", "Bad", "Okay", "Clear", "Glowing", "Poreless"], feedback: [
            "Disaster. Wash your pillowcase.",
            "Bad. Routine is non-existent.",
            "Okay. Barely passing. Upgrade products.",
            "Clear. Solid. Keep it consistent.",
            "Glowing. Healthy. Women notice this.",
            "Poreless. Filter IRL. Elite tier."
        ]),
        (trait: "Posture", benchmarks: ["Hunched", "Slouched", "Neutral", "Good", "Commanding", "Royal"], feedback: [
            "Hunched. You look defeated.",
            "Slouched. Weak energy. Fix it.",
            "Neutral. Invisible. Average.",
            "Good. Present. Respectable.",
            "Commanding. Room shifts when you enter.",
            "Royal. You own every space."
        ]),
        (trait: "Hair/Grooming", benchmarks: ["Neglected", "Messy", "Basic", "Styled", "Sharp", "Immaculate"], feedback: [
            "Neglected. Embarrassing.",
            "Messy. Not the good kind.",
            "Basic. NPC tier. Get a cut.",
            "Styled. Intentional. Attractive.",
            "Sharp. Barber knows your name.",
            "Immaculate. Model status."
        ])
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Overall Rating Card
                        VStack(spacing: 12) {
                            Text("CURRENT AURA RATING")
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundStyle(.gray)
                                .tracking(2)

                            Text("\(currentRating)/10")
                                .font(.system(size: 72, weight: .black, design: .rounded))
                                .foregroundStyle(ratingColor)

                            Text(ratingDescription)
                                .font(.headline)
                                .foregroundStyle(.white)

                            Button {
                                showRatingInput = true
                            } label: {
                                Text("Update Rating")
                                    .font(.subheadline.weight(.semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(Color.white.opacity(0.1))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        .padding()
                        .background(Color.white.opacity(0.05))
                        .clipShape(RoundedRectangle(cornerRadius: 20))

                        // Brutally Honest Breakdown
                        Text("BRUTAL BREAKDOWN")
                            .font(.caption)
                            .fontWeight(.black)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal)
                            .tracking(1)

                        ForEach(brutallyHonestFeedback, id: \.trait) { item in
                            BrutalTraitCard(item: item)
                        }

                        // Progress Chart
                        if logs.count > 1 {
                            ProgressChartView(logs: logs)
                        }

                        Spacer(minLength: 100)
                    }
                    .padding()
                }
            }
            .navigationTitle("Analysis")
            .alert("Rate Yourself (1-10)", isPresented: $showRatingInput) {
                TextField("Rating", value: $manualRating, formatter: NumberFormatter())
                Button("Save") {
                    saveRating()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Be honest. No one sees this but you.")
            }
        }
    }

    private var currentRating: Int {
        logs.first?.rating ?? 0
    }

    private var ratingColor: Color {
        switch currentRating {
        case 0..<3: return .red
        case 3..<5: return .orange
        case 5..<7: return .yellow
        case 7..<9: return .green
        default: return .cyan
        }
    }

    private var ratingDescription: String {
        switch currentRating {
        case 0: return "UNRATED. Get your baseline."
        case 1..<3: return "BRUTAL. You have work to do."
        case 3..<5: return "BELOW AVERAGE. Stop coping."
        case 5..<6: return "AVERAGE. Invisible. Mediocre."
        case 6..<7: return "DECENT. Visible effort."
        case 7..<8: return "GOOD. You're mogging normies."
        case 8..<9: return "ELITE. Top 5%."
        case 9..<10: return "NEAR PERFECTION."
        default: return "GOD TIER. Statistically impossible."
        }
    }

    private func saveRating() {
        if let latest = logs.first {
            latest.rating = manualRating
        } else {
            let log = DailyLog(date: Date(), rating: manualRating, notes: "manual_rating", weight: 0, habitsCompleted: [])
            context.insert(log)
        }
    }
}

struct BrutalTraitCard: View {
    let item: (trait: String, benchmarks: [String], feedback: [String])
    @State private var selectedIndex = 2

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(item.trait.uppercased())
                .font(.caption)
                .fontWeight(.black)
                .foregroundStyle(.gray)
                .tracking(1)

            Picker("", selection: $selectedIndex) {
                ForEach(0..<item.benchmarks.count, id: \.self) { index in
                    Text(item.benchmarks[index]).tag(index)
                }
            }
            .pickerStyle(.segmented)
            .background(Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(item.feedback[selectedIndex])
                .font(.subheadline)
                .foregroundStyle(feedbackColor(for: selectedIndex))
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.white.opacity(0.05), lineWidth: 1)
        )
    }

    private func feedbackColor(for index: Int) -> Color {
        switch index {
        case 0, 1: return .red
        case 2: return .orange
        case 3: return .yellow
        case 4: return .green
        default: return .cyan
        }
    }
}

struct ProgressChartView: View {
    let logs: [DailyLog]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("PROGRESSION")
                .font(.caption)
                .fontWeight(.black)
                .foregroundStyle(.gray)
                .tracking(1)

            GeometryReader { geo in
                let maxRating = 10
                let points = logs.reversed().enumerated().map { index, log in
                    CGPoint(
                        x: geo.size.width * CGFloat(index) / CGFloat(max(logs.count - 1, 1)),
                        y: geo.size.height * (1 - CGFloat(log.rating) / CGFloat(maxRating))
                    )
                }

                Path { path in
                    guard let first = points.first else { return }
                    path.move(to: first)
                    for point in points.dropFirst() {
                        path.addLine(to: point)
                    }
                }
                .stroke(
                    LinearGradient(colors: [.red, .orange, .yellow, .green, .cyan], startPoint: .leading, endPoint: .trailing),
                    style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round)
                )

                ForEach(points.indices, id: \.self) { i in
                    Circle()
                        .fill(ratingColor(for: logs.reversed()[i].rating))
                        .frame(width: 10, height: 10)
                        .position(points[i])
                }
            }
            .frame(height: 150)
        }
        .padding()
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func ratingColor(for rating: Int) -> Color {
        switch rating {
        case 0..<3: return .red
        case 3..<5: return .orange
        case 5..<7: return .yellow
        case 7..<9: return .green
        default: return .cyan
        }
    }
}
