import SwiftUI

struct DayDetailView: View {
    let day: PlanDay
    @Environment(ProgressStore.self) private var store
    @Environment(AppRouter.self) private var router
    @Environment(\.dismiss) private var dismiss

    private var color: Color { Theme.dayTypeColor(day.type) }
    private var weekColor: Color { Theme.weekColor(day.weekNum) }
    private var weekBg: Color { Theme.weekBg(day.weekNum) }

    private var progress: Double { store.progress(in: day) }
    private var done: Int { store.doneCount(in: day) }
    private var total: Int { day.exercises.count }
    private var totalMin: Int { day.exercises.reduce(0) { $0 + $1.minutes } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                progressBar
                if store.isCompleted(day) {
                    completionBadge
                }
                whyCard
                ForEach(Array(day.exercises.enumerated()), id: \.element.id) { idx, ex in
                    ExerciseCard(exercise: ex, index: idx + 1, color: color)
                }
                finishDayButton
                Spacer(minLength: 24)
            }
            .padding(16)
        }
        .background(
            LinearGradient(colors: [weekBg.opacity(0.5), Theme.bg],
                           startPoint: .top, endPoint: .center)
            .ignoresSafeArea()
        )
        .navigationTitle("Day \(day.num)")
        .navigationBarTitleDisplayMode(.inline)
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Kicker(text: "DAY \(String(format: "%02d", day.num)) · WEEK \(day.weekNum)", color: weekColor)
                Spacer()
                Text("\(totalMin) min").font(.speakMono).foregroundStyle(Theme.muted2)
            }
            Text(day.name).font(.speakTitle).foregroundStyle(.white)
            if !day.focus.isEmpty {
                FocusPill(text: day.focus, fg: color, bg: weekBg)
            }
        }
    }

    var progressBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("\(done) / \(total) done")
                    .font(.speakMono).foregroundStyle(Theme.muted2)
                Spacer()
                Text("\(Int(progress * 100))%").font(.speakMonoBig).foregroundStyle(color)
            }
            LinearProgressBar(progress: progress, height: 6, color: color)
        }
        .speakCard()
    }

    var completionBadge: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.seal.fill").foregroundStyle(color)
            Text("This day counts toward your progress 🎉")
                .font(.speakCaption)
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(color.opacity(0.12))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(color.opacity(0.4)))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    var whyCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Kicker(text: "WHY THIS MATTERS")
            Text(day.why).font(.speakBody).foregroundStyle(Theme.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .speakCard()
    }

    @ViewBuilder var finishDayButton: some View {
        let isFinished = store.isFinished(day)
        VStack(spacing: 8) {
            Button {
                if isFinished {
                    store.unfinishDay(day)
                } else {
                    store.finishDay(day)
                    // Switch to the dashboard and pop this detail off.
                    router.selectedTab = .today
                    dismiss()
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: isFinished ? "checkmark.seal.fill" : "flag.checkered")
                    Text(isFinished ? "Day finished ✓  Tap to undo" : "Finish day")
                        .font(.speakHeadline)
                }
                .foregroundStyle(isFinished ? color : Theme.bg)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(isFinished ? color.opacity(0.18) : color)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(color.opacity(isFinished ? 0.5 : 0), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(PressableButtonStyle())

            if !isFinished {
                Text("Tap when you're done with this day — you'll return to your dashboard.")
                    .font(.speakCaption).foregroundStyle(Theme.muted2)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 8)
    }
}

struct ExerciseCard: View {
    let exercise: PlanExercise
    let index: Int
    let color: Color
    @Environment(ProgressStore.self) private var store
    @State private var isExpanded = true

    private var isDone: Bool { store.isChecked(exercise.id) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Button {
                    store.toggle(exercise.id)
                } label: {
                    ExCheckbox(isOn: isDone, color: color, size: 30)
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top, spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(String(format: "%02d", index))
                                .font(.speakMono).foregroundStyle(Theme.muted)
                            Text("\(exercise.minutes) MIN")
                                .font(.speakMono).foregroundStyle(color)
                        }
                        .frame(width: 50, alignment: .leading)

                        VStack(alignment: .leading, spacing: 6) {
                            HStack(alignment: .top) {
                                Text(exercise.name)
                                    .font(.speakHeadline)
                                    .foregroundStyle(isDone ? Theme.muted2 : Theme.text)
                                    .strikethrough(isDone, color: Theme.muted2)
                                Spacer()
                                Button {
                                    withAnimation(.easeOut(duration: 0.15)) { isExpanded.toggle() }
                                } label: {
                                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                        .foregroundStyle(Theme.muted2)
                                        .frame(width: 28, height: 28)
                                }
                                .buttonStyle(.plain)
                            }
                            if !exercise.tag.isEmpty {
                                FocusPill(text: exercise.tag, fg: color, bg: color.opacity(0.12))
                            }
                        }
                    }
                }
            }

            if isExpanded {
                expandedContent
            }
        }
        .padding(14)
        .background(Theme.surface)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                .stroke(isDone ? color.opacity(0.4) : Theme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
    }

    @ViewBuilder var expandedContent: some View {
        if !exercise.desc.isEmpty {
            Text(exercise.desc)
                .font(.speakBody)
                .foregroundStyle(Theme.text)
                .padding(.leading, 42)
        }
        if !exercise.steps.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(exercise.steps.enumerated()), id: \.offset) { i, step in
                    HStack(alignment: .top, spacing: 10) {
                        Circle().fill(color).frame(width: 5, height: 5).padding(.top, 7)
                        Text(step)
                            .font(.speakCaption)
                            .foregroundStyle(Theme.text)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.leading, 42)
        }
        if !exercise.tip.isEmpty {
            Text(exercise.tip)
                .font(.speakCaption)
                .foregroundStyle(color)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(color.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(color.opacity(0.25)))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .padding(.leading, 42)
        }
    }
}
