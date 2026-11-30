import SwiftUI

struct FieldAward: Identifiable {
    let id: String
    let title: String
    let detail: String
    let symbol: String
    let progress: Int
    let target: Int
    var earned: Bool { progress >= target }

    init(_ id: String, _ title: String, _ detail: String, _ symbol: String, _ progress: Int, _ target: Int) {
        self.id = id
        self.title = title
        self.detail = detail
        self.symbol = symbol
        self.progress = min(progress, target)
        self.target = target
    }

    static func lake(_ ledger: RunLedger) -> [Self] {
        let wins = ledger.finished.filter { $0.sinkMarks.isEmpty && !$0.landMarks.isEmpty }
        let doubles = wins.map { run in run.hopMarks.filter { $0.toColumn - $0.fromColumn == 2 }.count }.max() ?? 0
        let perfect = wins.contains { run in run.coursePar == run.landMarks.count }
        return [
            Self("shore", "Far shore", "Finish a crossing without breaking the ice.", "flag.checkered", wins.count, 1),
            Self("stride", "Long stride", "Finish one crossing with three double jumps.", "hare.fill", doubles, 3),
            Self("survey", "Surveyor", "Finish a daily crossing in the fewest possible hops.", "scope", perfect ? 1 : 0, 1),
            Self("return", "Season ticket", "Finish daily crossings on three different dates.", "calendar", Set(wins.map(\.dayStamp)).count, 3)
        ]
    }

    static func trails(_ records: [String: Int]) -> [Self] {
        let cleared = FeatherTrail.all.indices.filter { (records[String($0)] ?? 0) > 0 }
        let perfect = cleared.filter { records[String($0)] == FeatherTrail.all[$0].par }
        let wind = cleared.filter { FeatherTrail.all[$0].chapter == "Wind passes" }
        let gates = cleared.filter { FeatherTrail.all[$0].chapter == "Lantern gates" }
        let summits = cleared.filter { FeatherTrail.all[$0].chapter == "High country" }
        return [
            Self("nest", "Homeward", "Collect every feather and reach your first nest.", "house.fill", cleared.count, 1),
            Self("wind", "Wind reader", "Finish all four wind passes.", "wind", wind.count, 4),
            Self("lamps", "Lamplighter", "Finish all four lantern gate routes.", "lightbulb.fill", gates.count, 4),
            Self("summit", "Summit guide", "Finish all four combined high-country routes.", "mountain.2.fill", summits.count, 4),
            Self("par", "Light footprint", "Match par on six different trails.", "shoeprints.fill", perfect.count, 6),
            Self("atlas", "Cartographer", "Complete every route in the atlas.", "map.fill", cleared.count, FeatherTrail.all.count)
        ]
    }

    static func newlyEarned(before: [Self], after: [Self]) -> [Self] {
        let owned = Set(before.filter(\.earned).map(\.id))
        return after.filter { $0.earned && !owned.contains($0.id) }
    }
}

struct GoalsScreen: View {
    @ObservedObject var session: YardSession
    @AppStorage("powderyard.trails.records") private var records = Data()

    var body: some View {
        let lake = FieldAward.lake(session.ledger)
        let trails = FieldAward.trails((try? JSONDecoder().decode([String: Int].self, from: records)) ?? [:])
        let earned = (lake + trails).filter(\.earned).count
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "rosette").font(.largeTitle).foregroundStyle(DesignTokens.accent)
                    Text("Awards earned: \(earned) / \(lake.count + trails.count)")
                        .font(.system(.title3, design: .serif).bold())
                }
                awardSection("Daily crossing", awards: lake)
                awardSection("Feather trails", awards: trails)
            }.padding(20).frame(maxWidth: 640).frame(maxWidth: .infinity)
        }.background(DesignTokens.bg.ignoresSafeArea())
    }

    private func awardSection(_ title: LocalizedStringKey, awards: [FieldAward]) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(title).font(.headline)
            ForEach(awards) { item in
                HStack(spacing: 14) {
                    Image(systemName: item.symbol).font(.title3.bold()).frame(width: 42, height: 42)
                        .foregroundStyle(item.earned ? DesignTokens.bg : DesignTokens.muted)
                        .background(item.earned ? DesignTokens.accent : DesignTokens.bg, in: Circle())
                    VStack(alignment: .leading, spacing: 4) {
                        Text(LocalizedStringKey(item.title)).font(.headline)
                        Text(LocalizedStringKey(item.detail)).font(.caption).foregroundStyle(DesignTokens.muted)
                    }
                    Spacer(minLength: 2)
                    if item.earned { Image(systemName: "checkmark.seal.fill").foregroundStyle(DesignTokens.accent).accessibilityLabel("Earned") }
                    else { Text("\(item.progress)/\(item.target)").font(.caption.monospacedDigit()) }
                }.padding(12).background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: 14))
                    .accessibilityElement(children: .combine).accessibilityIdentifier("award-\(item.id)-\(item.earned ? "earned" : "open")")
            }
        }
    }
}
