import SwiftUI

struct WarmupView: View {
    @Environment(ProgressStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    todayCard
                    ForEach(Array(PlanData.warmupSteps.enumerated()), id: \.element.id) { _, step in
                        stepRow(step)
                    }
                    nonNegotiable
                    Spacer(minLength: 20)
                }
                .padding(16)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Daily Ritual")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if store.warmupDoneCount > 0 {
                        Button {
                            store.resetWarmupToday()
                        } label: {
                            Image(systemName: "arrow.counterclockwise")
                        }
                    }
                }
            }
        }
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Kicker(text: "DAILY NON-NEGOTIABLE", color: Theme.w1)
            Text("The 3-Minute Vocal Warmup")
                .font(.speakTitle).foregroundStyle(.white)
            Text("Every single session begins here. No exceptions. It primes your instrument (voice), resets your nerves, and forces you to think before you speak.")
                .font(.speakBody).foregroundStyle(Theme.muted2)
        }
    }

    var todayCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Kicker(text: "TODAY")
                Spacer()
                Text("\(store.warmupDoneCount) / \(store.warmupTotal)")
                    .font(.speakMonoBig).foregroundStyle(Theme.w1)
            }
            LinearProgressBar(progress: store.warmupProgress, height: 6, color: Theme.w1)
            if store.isWarmupCompleteToday {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.w3)
                    Text("Warmup complete — your voice is ready ✨")
                        .font(.speakCaption).foregroundStyle(Theme.w3)
                }
            } else {
                Text("Tap each step as you complete it. Resets each new day.")
                    .font(.speakCaption).foregroundStyle(Theme.muted2)
            }
        }
        .speakCard()
    }

    func stepRow(_ step: WarmupStep) -> some View {
        let isDone = store.isWarmupChecked(step.num)
        return HStack(alignment: .top, spacing: 14) {
            Button {
                store.toggleWarmup(step.num)
            } label: {
                ExCheckbox(isOn: isDone, color: Theme.w1, size: 30)
            }
            .buttonStyle(.plain)

            Text(step.num)
                .font(.system(size: 28, weight: .black, design: .serif))
                .foregroundStyle(Theme.w1)
                .frame(width: 36, alignment: .leading)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(step.name)
                        .font(.speakHeadline)
                        .foregroundStyle(isDone ? Theme.muted2 : Theme.text)
                        .strikethrough(isDone, color: Theme.muted2)
                    Spacer()
                    Text(step.time).font(.speakMono).foregroundStyle(Theme.w1)
                }
                Text(step.how)
                    .font(.speakCaption)
                    .foregroundStyle(isDone ? Theme.muted : Theme.text)
            }
        }
        .padding(14)
        .background(Theme.surface)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                .stroke(isDone ? Theme.w1.opacity(0.4) : Theme.border)
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
    }

    var nonNegotiable: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.circle.fill").foregroundStyle(Theme.w1)
            Text("On days you have nothing else — do just the warmup. The ritual is the practice.")
                .font(.speakCaption)
                .foregroundStyle(Theme.w1)
        }
        .padding(14)
        .background(Theme.w1Bg)
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.w1.opacity(0.4)))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
