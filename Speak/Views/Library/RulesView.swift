import SwiftUI

struct RulesView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    ForEach(PlanData.rules) { r in
                        ruleCard(r)
                    }
                    Spacer(minLength: 24)
                }
                .padding(16)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Rules")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Kicker(text: "THE 5 IMMUTABLE RULES", color: Theme.w1)
            Text("What makes this work — or fail")
                .font(.speakTitle).foregroundStyle(.white)
        }
    }

    func ruleCard(_ r: PlanRule) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(String(format: "%02d", r.num))
                .font(.system(size: 36, weight: .black, design: .serif))
                .foregroundStyle(Theme.w1)
                .frame(width: 50, alignment: .leading)
            VStack(alignment: .leading, spacing: 6) {
                Text(r.title).font(.speakHeadline).foregroundStyle(.white)
                Text(r.body).font(.speakBody).foregroundStyle(Theme.muted2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Theme.surface)
        .overlay(RoundedRectangle(cornerRadius: Theme.cardCornerRadius).stroke(Theme.border))
        .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))
    }
}
