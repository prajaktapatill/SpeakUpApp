import SwiftUI

struct OnboardingView: View {
    @Environment(ProgressStore.self) private var store
    @State private var name: String = ""
    @State private var step: Int = 0

    var body: some View {
        ZStack {
            // Background — gradient & subtle glow
            LinearGradient(
                colors: [Theme.bg, Color(hex: "#1a1206").opacity(0.6)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    Spacer(minLength: 60)

                    Text("Speaker Mastery Protocol")
                        .font(.speakMono)
                        .tracking(2)
                        .padding(.horizontal, 12).padding(.vertical, 6)
                        .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.w1.opacity(0.5)))
                        .foregroundStyle(Theme.w1)

                    if step == 0 {
                        Text("From\n")
                            .font(.speakDisplay) +
                        Text("Comfortable")
                            .font(.speakDisplay).italic().foregroundColor(Theme.w1) +
                        Text("\nto Compelling.")
                            .font(.speakDisplay)
                    } else {
                        Text("What should we\ncall you?")
                            .font(.speakDisplay)
                    }

                    if step == 0 {
                        Text("A strict 28-day daily routine — 20 minutes a day — built to eliminate rambling, sharpen your voice, build compelling stories, and own any room you walk into.")
                            .font(.speakBody)
                            .foregroundStyle(Theme.muted2)

                        VStack(spacing: 10) {
                            featureRow(icon: "01", label: "Foundation week",  color: Theme.w1)
                            featureRow(icon: "02", label: "Depth week",       color: Theme.w2)
                            featureRow(icon: "03", label: "Integration week", color: Theme.w3)
                            featureRow(icon: "04", label: "Performance week", color: Theme.w4)
                        }
                        .padding(.top, 8)
                    } else {
                        TextField("Your name", text: $name)
                            .textFieldStyle(.plain)
                            .font(.speakHeadline)
                            .padding(14)
                            .background(Theme.surface)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.border2))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        Text("This is optional — you'll see it in the welcome screen.")
                            .font(.speakCaption).foregroundStyle(Theme.muted)
                    }

                    Spacer(minLength: 20)

                    Button {
                        if step == 0 {
                            withAnimation { step = 1 }
                        } else {
                            store.setOnboarded(name: name.trimmingCharacters(in: .whitespaces))
                        }
                    } label: {
                        HStack {
                            Text(step == 0 ? "Continue" : "Begin")
                            Image(systemName: "arrow.right")
                        }
                        .font(.speakHeadline)
                        .foregroundStyle(Theme.bg)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Theme.w1)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(PressableButtonStyle())

                    if step > 0 {
                        Button("Back") { withAnimation { step = 0 } }
                            .foregroundStyle(Theme.muted2)
                            .font(.speakCaption)
                            .frame(maxWidth: .infinity)
                    }
                }
                .padding(28)
            }
        }
    }

    func featureRow(icon: String, label: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Text(icon)
                .font(.speakMonoBig)
                .tracking(1)
                .foregroundStyle(color)
                .frame(width: 30, alignment: .leading)
            Text(label)
                .font(.speakBody)
                .foregroundStyle(Theme.text)
            Spacer()
        }
    }
}
