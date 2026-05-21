import SwiftUI

struct TodayView: View {
    @Environment(ProgressStore.self) private var store

    private var today: PlanDay { store.todayDay }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    progressTopCard
                    warmupCard
                    todayCard
                    statsRow
                    weekStrip
                    fiveRulesPreview
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("SpeakUp'P!")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Header

    var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Kicker(text: "DAY \(String(format: "%02d", today.num)) / 28", color: Theme.w1)
                Spacer()
                if !store.userName.isEmpty {
                    Text("Hi, \(store.userName)")
                        .font(.speakCaption)
                        .foregroundStyle(Theme.muted2)
                }
            }
            Text(greeting)
                .font(.speakTitle)
                .foregroundStyle(.white)
        }
        .padding(.top, 4)
    }

    var greeting: String {
        let h = Calendar.current.component(.hour, from: .now)
        switch h {
        case 5..<12:  return "Good morning."
        case 12..<17: return "Good afternoon."
        case 17..<22: return "Good evening."
        default:       return "Late night practice."
        }
    }

    // MARK: - Progress top card

    var progressTopCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Kicker(text: "OVERALL PROGRESS")
                Spacer()
                Text("\(Int(store.overallProgress * 100))%")
                    .font(.speakMonoBig)
                    .foregroundStyle(Theme.w1)
            }
            LinearProgressBar(progress: store.overallProgress, height: 8, color: Theme.w1)
            HStack {
                Text("\(store.totalChecked) of \(store.totalExercises) exercises")
                    .font(.speakCaption).foregroundStyle(Theme.muted2)
                Spacer()
                Text("\(store.completedDaysCount)/28 days")
                    .font(.speakCaption).foregroundStyle(Theme.muted2)
            }
        }
        .speakCard()
    }

    // MARK: - Warmup card

    var warmupCard: some View {
        NavigationLink {
            WarmupView()
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle().fill(Theme.w1.opacity(0.12)).frame(width: 44, height: 44)
                    Image(systemName: store.isWarmupCompleteToday ? "checkmark" : "wind")
                        .foregroundStyle(Theme.w1)
                        .font(.system(size: 18, weight: .bold))
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(store.isWarmupCompleteToday ? "Warmup complete ✨" : "Today's vocal warmup")
                        .font(.speakHeadline).foregroundStyle(.white)
                    Text("\(store.warmupDoneCount) / \(store.warmupTotal) steps · 3 min ritual")
                        .font(.speakCaption).foregroundStyle(Theme.muted2)
                }
                Spacer()
                if store.isWarmupCompleteToday {
                    Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.w3)
                } else {
                    Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
                }
            }
            .padding(14)
            .background(Theme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                    .stroke(store.isWarmupCompleteToday ? Theme.w3.opacity(0.4) : Theme.border)
            )
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Today card

    var todayCard: some View {
        NavigationLink {
            DayDetailView(day: today)
        } label: {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Kicker(text: "TODAY'S SESSION", color: Theme.weekColor(today.weekNum))
                        Text(today.displayTitle)
                            .font(.speakTitle)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer()
                    RingProgress(progress: store.progress(in: today),
                                 color: Theme.dayTypeColor(today.type))
                        .frame(width: 56, height: 56)
                        .overlay {
                            Text("\(Int(store.progress(in: today) * 100))%")
                                .font(.speakMono)
                                .foregroundStyle(Theme.text)
                        }
                }

                if !today.focus.isEmpty {
                    FocusPill(text: today.focus,
                              fg: Theme.dayTypeColor(today.type),
                              bg: Theme.weekBg(today.weekNum))
                }

                Text(today.why)
                    .font(.speakBody)
                    .foregroundStyle(Theme.muted2)
                    .lineLimit(3)

                HStack {
                    Image(systemName: "play.fill")
                    Text(store.progress(in: today) > 0 ? "Continue session" : "Start session")
                        .font(.speakHeadline)
                    Spacer()
                    Text("\(today.exercises.reduce(0) { $0 + $1.minutes }) min")
                        .font(.speakMono)
                        .foregroundStyle(Theme.muted2)
                    Image(systemName: "arrow.right")
                }
                .foregroundStyle(Theme.bg)
                .padding(.vertical, 12).padding(.horizontal, 14)
                .background(Theme.dayTypeColor(today.type))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .padding(20)
            .background(
                LinearGradient(
                    colors: [Theme.weekBg(today.weekNum).opacity(0.9), Theme.surface],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                    .stroke(Theme.dayTypeColor(today.type).opacity(0.4), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Stats row

    var statsRow: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(store.currentStreak)",
                     label: "current streak", color: Theme.w1, icon: "flame.fill")
            StatTile(value: "\(store.bestStreak)",
                     label: "best streak", color: Theme.w3, icon: "crown.fill")
        }
    }

    // MARK: - Week strip

    var weekStrip: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Kicker(text: "4 WEEKS")
                Spacer()
                NavigationLink {
                    WeeksView()
                } label: {
                    Text("See all")
                        .font(.speakCaption)
                        .foregroundStyle(Theme.w1)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(PlanData.weeks) { week in
                        NavigationLink {
                            WeekDetailView(week: week)
                        } label: {
                            weekCard(week)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.top, 4)
    }

    func weekCard(_ week: WeekInfo) -> some View {
        let color = Theme.weekColor(week.num)
        let bg = Theme.weekBg(week.num)
        let daysInWeek = PlanData.days.filter { $0.weekNum == week.num }
        let completed = daysInWeek.filter { store.isCompleted($0) }.count
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("W\(week.num)").font(.system(size: 28, weight: .black, design: .serif)).foregroundStyle(color)
                Spacer()
                Text("\(completed)/7")
                    .font(.speakMono).foregroundStyle(color)
            }
            Text(week.title).font(.speakHeadline).foregroundStyle(.white)
            Text(week.theme)
                .font(.speakCaption)
                .foregroundStyle(Theme.muted2)
                .lineLimit(3)
            LinearProgressBar(progress: Double(completed) / 7, height: 4, color: color)
        }
        .frame(width: 230, alignment: .leading)
        .padding(16)
        .background(LinearGradient(colors: [bg, Theme.surface], startPoint: .topLeading, endPoint: .bottomTrailing))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardCornerRadius).stroke(color.opacity(0.4), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
    }

    // MARK: - Five rules preview

    var fiveRulesPreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Kicker(text: "THE 5 IMMUTABLE RULES")
                Spacer()
                NavigationLink {
                    RulesView()
                } label: {
                    Text("Read all").font(.speakCaption).foregroundStyle(Theme.w1)
                }
            }
            ForEach(PlanData.rules.prefix(2)) { r in
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(String(format: "%02d", r.num))
                        .font(.speakMonoBig).foregroundStyle(Theme.w1)
                        .frame(width: 30, alignment: .leading)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(r.title).font(.speakHeadline).foregroundStyle(.white)
                        Text(r.body).font(.speakCaption).foregroundStyle(Theme.muted2).lineLimit(2)
                    }
                }
                .padding(.vertical, 8)
                if r.id != PlanData.rules.prefix(2).last?.id {
                    Divider().background(Theme.border)
                }
            }
        }
        .speakCard()
    }
}
