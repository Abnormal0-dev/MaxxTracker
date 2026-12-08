import SwiftUI

struct GuidesView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 25) {
                    // Softmaxxing Section
                    SectionCard(title: "SOFTMAXXING", color: .blue) {
                        VStack(alignment: .leading, spacing: 12) {
                            GuideRow(icon: "drop", title: "Skincare", text: "Double cleanse, retinol at night, SPF 50 AM. Consistency > expensive products.")
                            GuideRow(icon: "leaf", title: "Hair", text: "Clean, trimmed, natural. Avoid over-styling. Matte products, not shiny.")
                            GuideRow(icon: "sun.max", title: "Lighting", text: "Natural light is king. Avoid harsh overhead. Ring light at 45° if indoors.")
                            GuideRow(icon: "tshirt", title: "Fashion", text: "Fit over brand. Darker colors frame the face. V-necks elongate.")
                            GuideRow(icon: "voice.stereo", title: "Voice", text: "Lower timbre. Slow down. Enunciate. Record yourself.")
                        }
                    }

                    // Hardmaxxing Section
                    SectionCard(title: "HARDMAXXING", color: .red) {
                        VStack(alignment: .leading, spacing: 12) {
                            GuideRow(icon: "scalpel", title: "Procedures", text: "Rhinoplasty, jaw implant, chin genioplasty. Research thoroughly. Surgeon vetting critical.")
                            GuideRow(icon: "pill", title: "Supplements", text: "Creatine, Vitamin D, Omega-3. Blood work before starting anything.")
                            GuideRow(icon: "figure.run", title: "Maximizing Genetics", text: "Mewing posture, neck training, grip strength. What's within your control.")
                        }
                    }

                    // Mogging Mechanics Section
                    SectionCard(title: "MOGGING MECHANICS", color: .purple) {
                        VStack(alignment: .leading, spacing: 12) {
                            GuideRow(icon: "hand.raised", title: "Presence", text: "Eye contact that holds. Slow, deliberate movements. Don't fidget.")
                            GuideRow(icon: "person.3", title: "Social Dominance", text: "Take up space. Sit/stand tall. Voice projection. Frame control.")
                            GuideRow(icon: "star", title: "Status Cues", text: "Clothing that fits. Groomed facial hair (or clean shave). Smelling good.")
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Guides & Library")
            .background(Color.black.ignoresSafeArea())
        }
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    let color: Color
    let content: Content

    init(title: String, color: Color, @ViewBuilder content: () -> Content) {
        self.title = title
        self.color = color
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(title)
                    .font(.headline.weight(.black))
                    .foregroundStyle(color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(color.opacity(0.1))
                    .clipShape(Capsule())

                Spacer()
            }

            content
        }
        .padding(.horizontal, 4)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(color.opacity(0.1), lineWidth: 1)
        )
    }
}

struct GuideRow: View {
    let icon: String
    let title: String
    let text: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .black))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                Text(text)
                    .font(.caption)
                    .foregroundStyle(.gray)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding(.vertical, 6)
    }
}
