import SwiftUI

struct WeeksView: View {
    @Environment(ProgressStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("28-day program")
                        .font(.speakTitle).foregroundStyle(.white)
                        .padding(.horizontal, 16)
                    Text("Tap any week to see its 7 days. Each day is around 20 minutes.")
                        .font(.speakCaption).foregroundStyle(Theme.muted2)
                        .padding(.horizontal, 16)

                    ForEach(PlanData.weeks) { week in
                        NavigationLink {
                            WeekDetailView(week: week)
                        } label: {
                            weekCard(week)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.vertical, 12)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("28 Days")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    func weekCard(_ week: WeekInfo) -> some View {
        let color = Theme.weekColor(week.num)
        let bg = Theme.weekBg(week.num)
        let daysInWeek = PlanData.days.filter { $0.weekNum == week.num }
        let completed = daysInWeek.filter { store.isCompleted($0) }.count

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("W\(week.num)")
                        .font(.system(size: 44, weight: .black, design: .serif))
                        .foregroundStyle(color)
                    Text("Week \(week.num)")
                        .font(.speakMono).foregroundStyle(Theme.muted2)
                }
                Spacer()
                RingProgress(progress: Double(completed) / 7, color: color)
                    .frame(width: 50, height: 50)
                    .overlay {
                        Text("\(completed)/7").font(.speakMono).foregroundStyle(color)
                    }
            }
            Text(week.title).font(.speakHeadline).foregroundStyle(.white)
            Text(week.theme)
                .font(.speakCaption)
                .foregroundStyle(Theme.muted2)
            HStack(spacing: 6) {
                ForEach(week.focusTags, id: \.self) { tag in
                    WeekTag(text: tag, color: color)
                }
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: [bg, Theme.surface], startPoint: .topLeading, endPoint: .bottomTrailing))
        .overlay(RoundedRectangle(cornerRadius: Theme.cardCornerRadius).stroke(color.opacity(0.5), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
    }
}

struct WeekDetailView: View {
    let week: WeekInfo
    @Environment(ProgressStore.self) private var store

    private var days: [PlanDay] { PlanData.days.filter { $0.weekNum == week.num } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                weekHeader
                ForEach(days) { day in
                    NavigationLink {
                        DayDetailView(day: day)
                    } label: {
                        dayRow(day)
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 16)
            }
            .padding(16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .navigationTitle("Week \(week.num)")
        .navigationBarTitleDisplayMode(.inline)
    }

    var weekHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("W\(week.num)").font(.system(size: 56, weight: .black, design: .serif)).foregroundStyle(Theme.weekColor(week.num))
            Text(week.title).font(.speakTitle).foregroundStyle(.white)
            Text(week.theme).font(.speakBody).foregroundStyle(Theme.muted2)
            HStack(spacing: 6) {
                ForEach(week.focusTags, id: \.self) { WeekTag(text: $0, color: Theme.weekColor(week.num)) }
            }
        }
        .padding(.bottom, 4)
    }

    func dayRow(_ day: PlanDay) -> some View {
        let color = Theme.dayTypeColor(day.type)
        let done = store.doneCount(in: day)
        let total = day.exercises.count
        let isComplete = store.isCompleted(day)

        return HStack(spacing: 12) {
            Text(String(format: "%02d", day.num))
                .font(.system(size: 36, weight: .black, design: .serif))
                .foregroundStyle(isComplete ? color : Theme.muted)
                .frame(width: 56, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(day.name).font(.speakHeadline).foregroundStyle(.white)
                if !day.focus.isEmpty {
                    Text(day.focus)
                        .font(.speakMono)
                        .tracking(1)
                        .foregroundStyle(color)
                }
                Text("\(done)/\(total) exercises · \(day.exercises.reduce(0) { $0 + $1.minutes }) min")
                    .font(.speakCaption).foregroundStyle(Theme.muted2)
            }
            Spacer()
            if isComplete {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(color)
            } else {
                Image(systemName: "chevron.right").foregroundStyle(Theme.muted)
            }
        }
        .padding(14)
        .background(Theme.surface)
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cardCornerRadius)
                .stroke(isComplete ? color.opacity(0.5) : Theme.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
    }
}
