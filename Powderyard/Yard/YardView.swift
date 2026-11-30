import SwiftUI

private let lakeInk = Color(red: 0.035, green: 0.14, blue: 0.16)
private let snow = Color(red: 0.97, green: 0.94, blue: 0.82)
private let flare = Color(red: 1, green: 0.68, blue: 0.36)

struct YardView: View {
    @ObservedObject var session: YardSession
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    let open: (CoverRoute) -> Void
    @State private var awardNotice: FieldAward?
    @State private var flying = false
    private var live: LiveRun? { session.ledger.live }
    private var finished: Bool { live == nil || live?.phase == .sink || live?.reachedShore == true }

    var body: some View {
        GeometryReader { geometry in
            let compact = geometry.size.height < 390
            VStack(spacing: 0) {
                header(compact: compact).zIndex(1)
                ZStack {
                    if let live {
                        lake(live)
                    }
                    if finished {
                        ViewThatFits(in: .vertical) {
                            resultCard.fixedSize(horizontal: false, vertical: true)
                            ScrollView { resultCard }.scrollBounceBehavior(.basedOnSize)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background { lakeBackdrop }
                if !finished { footer(compact: compact) }
            }
            .background(lakeInk.ignoresSafeArea())
        }
        .foregroundStyle(snow)
        .task(id: live?.targetTileID) {
            guard let id = live?.targetTileID, live?.phase == .arc else { return }
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.22)) { flying = true }
            do { try await Task.sleep(for: .milliseconds(reduceMotion ? 60 : 260)) } catch { return }
            guard live?.targetTileID == id else { return }
            let previous = FieldAward.lake(session.ledger)
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.20)) {
                flying = false
                session.land(on: id)
                awardNotice = FieldAward.newlyEarned(before: previous, after: FieldAward.lake(session.ledger)).first
            }
        }
    }

    private var lakeBackdrop: some View {
        GeometryReader { g in
            // Pin the painted shoreline above the stepping stones in either orientation.
            let width = max(g.size.width, g.size.height * 2 / 3)
            let height = width * 1.5
            let shoreline = g.size.height * (g.size.height < 280 ? 0.15 : 0.29)
            let top = min(0, shoreline - height * 0.304)
            Image("AlpineLake").resizable().frame(width: width, height: height)
                .position(x: g.size.width / 2, y: height / 2 + top)
        }.clipped().allowsHitTesting(false).accessibilityHidden(true)
    }

    private func header(compact: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                if !compact {
                    HStack(spacing: 7) {
                        Text("DAILY CROSSING").tracking(1.7)
                        if let live { Text(verbatim: CabinetFormat.day(live.dayStamp)) }
                    }.font(.caption2.bold()).foregroundStyle(flare)
                }
                Text("TigerYard").font(.system(size: compact ? 25 : 34, weight: .bold, design: .serif))
            }
            Spacer()
            Button { open(.today) } label: { Label("Main menu", systemImage: "house.fill").labelStyle(.iconOnly) }
                .accessibilityIdentifier("crossing-menu")
        }
        .buttonStyle(LakeToolStyle())
        .padding(.horizontal, 18).padding(.vertical, compact ? 3 : 9)
        .background(lakeInk.opacity(0.94).ignoresSafeArea(edges: .top))
    }

    private func lake(_ run: LiveRun) -> some View {
        GeometryReader { g in
            let w = min(g.size.width, 690)
            let h = g.size.height
            let compact = h < 280
            let base = compact ? h * 0.85 : h * 0.89
            let step = (base - h * (compact ? 0.24 : 0.36)) / 3
            let visible = run.grid.tiles.filter { (0...3).contains($0.column - run.chickenColumn) }
            let birdTile = flying ? run.targetTileID.flatMap { run.grid.tile($0) } : nil
            let birdRow = (birdTile?.column ?? run.chickenColumn) - run.chickenColumn
            ZStack {
                if !reduceMotion && !compact && scenePhase == .active {
                    LakeSnowfall(density: session.flakes).allowsHitTesting(false).accessibilityHidden(true)
                }
                ForEach(visible) { tile in
                    let row = tile.column - run.chickenColumn
                    let reach = run.canReach(tile)
                    let position = lakePoint(lane: tile.lane, row: row, width: w, base: base, step: step)
                    let width = min(w * (0.255 - CGFloat(row) * 0.028), 128)
                    let height = min(step * 0.68, width * 0.61)
                    Button { session.jump(to: tile) } label: {
                        IceFloe(tile: tile, shore: tile.column == run.shoreColumn,
                                occupied: row == 0 && tile.lane == run.lane)
                            .frame(width: width, height: max(16, height))
                            .frame(minHeight: min(44, step))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!reach)
                    .accessibilityHidden(!reach)
                    .accessibilityLabel(tile.isDrift ? Text("Cracked ice") : Text("Fresh snow"))
                    .accessibilityValue(Text("\(tile.column) · \(tile.lane + 1)"))
                    .accessibilityIdentifier("floe-\(tile.column)-\(tile.lane)-\(tile.isDrift ? "cracked" : "fresh")")
                    .opacity(row == 3 ? 0.78 : 1)
                    .position(x: position.x, y: position.y)
                }
                let perch = lakePoint(lane: birdTile?.lane ?? run.lane, row: birdRow, width: w, base: base, step: step)
                let height = min(w * 0.22, compact ? step * 1.25 : step * 1.12, 110)
                Image("SnowHen").resizable().scaledToFit().frame(height: height)
                    .rotationEffect(.degrees(flying && !reduceMotion ? -9 : 0))
                    .position(x: perch.x, y: perch.y - height * (flying && !reduceMotion ? 0.81 : 0.51))
                    .allowsHitTesting(false).accessibilityHidden(true)
            }
            .frame(width: w, height: h)
            .position(x: g.size.width / 2, y: h / 2)
        }
    }

    private func lakePoint(lane: Int, row: Int, width: CGFloat, base: CGFloat, step: CGFloat) -> CGPoint {
        let spread = width * (0.322 - CGFloat(row) * 0.036)
        return CGPoint(x: width / 2 + CGFloat(lane - 1) * spread, y: base - CGFloat(row) * step)
    }

    private func footer(compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: compact ? 3 : 9) {
            HStack(alignment: .firstTextBaseline) {
                let depth = live?.chickenColumn ?? 0
                let goal = live?.shoreColumn ?? 12
                Text("\(depth) / \(goal)").font(.system(.title2, design: .rounded).bold().monospacedDigit())
                    .accessibilityLabel(String(localized: "Depth \(String(depth))"))
                if let live {
                    Text("Moves \(live.landMarks.count) · Par \(live.par)")
                        .font(.caption.monospacedDigit()).foregroundStyle(snow.opacity(0.82))
                        .accessibilityIdentifier("routeScore")
                }
                Spacer(minLength: 4)
                Button { open(.trail) } label: { Label("Feather trails", systemImage: "map") }
                    .font(.subheadline.bold()).foregroundStyle(flare).frame(minHeight: compact ? 28 : 44)
            }
            ProgressView(value: Double(live?.chickenColumn ?? 0), total: Double(live?.shoreColumn ?? 12)).tint(flare)
            Text("Tap fresh snow in the next row, or jump two rows straight ahead.")
                .font(.subheadline).fixedSize(horizontal: false, vertical: true)
        }.frame(maxWidth: 690).padding(.horizontal, 21).padding(.vertical, compact ? 4 : 10)
            .frame(maxWidth: .infinity).background(lakeInk.ignoresSafeArea(edges: .bottom))
    }

    private var resultCard: some View {
        VStack(spacing: 12) {
            Image(systemName: live?.reachedShore == true ? "flag.checkered" : "snowflake")
                .font(.title).foregroundStyle(flare)
            Text(live?.reachedShore == true ? "Across the lake" : live == nil ? "Fresh tracks" : "The ice cracked")
                .font(.system(.title, design: .serif).bold())
            if let live {
                if live.reachedShore {
                    Text("Moves \(live.landMarks.count) · Par \(live.par)")
                    if let best = session.ledger.finished.filter({ $0.dayStamp == live.dayStamp && $0.sinkMarks.isEmpty }).map({ $0.landMarks.count }).min() {
                        Text("Best today: \(best) hops").font(.caption.bold()).foregroundStyle(flare)
                    }
                } else {
                    Text("\(live.chickenColumn) / \(live.shoreColumn ?? 12)")
                }
            }
            if let awardNotice {
                Button { open(.goals) } label: {
                    Label(LocalizedStringKey(awardNotice.title), systemImage: "rosette").foregroundStyle(flare)
                }.accessibilityHint("Awards")
            }
            Button(live == nil ? "Start a run" : "Try again") { awardNotice = nil; session.startRun() }
                .buttonStyle(.borderedProminent).tint(flare).foregroundStyle(lakeInk).fontWeight(.bold)
            Button { open(.trail) } label: { Label("Feather trails", systemImage: "map") }
        }.padding(18).frame(maxWidth: 330).background(lakeInk, in: RoundedRectangle(cornerRadius: 22))
            .padding(.horizontal, 20)
    }
}

private struct LakeToolStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.system(size: 18, weight: .semibold)).frame(width: 44, height: 44)
            .background(.white.opacity(configuration.isPressed ? 0.22 : 0.09), in: Circle())
    }
}

private struct IceFloe: View {
    let tile: SnowTile
    let shore: Bool
    let occupied: Bool

    var body: some View {
        Canvas { ctx, size in
            let w = size.width, h = size.height
            let edge = CGFloat((tile.column + tile.lane * 2) % 4) * 0.025
            func polygon(_ points: [CGPoint]) -> Path {
                var p = Path()
                p.addLines(points.map { CGPoint(x: $0.x * w, y: $0.y * h) })
                p.closeSubpath()
                return p
            }
            let surface = polygon([.init(x:0.02,y:0.44),.init(x:0.17+edge,y:0.14),.init(x:0.64,y:0.03),
                .init(x:0.92,y:0.18+edge),.init(x:0.99,y:0.52),.init(x:0.72,y:0.76),.init(x:0.24,y:0.72)])
            ctx.fill(surface.offsetBy(dx: 0, dy: h * 0.16), with: .color(Color(red:0.23,green:0.52,blue:0.54)))
            ctx.fill(surface, with: .color(tile.isDrift ? Color(red:0.40,green:0.64,blue:0.64) : snow))
            if tile.isDrift {
                ctx.fill(polygon([.init(x:0.6,y:0.05),.init(x:0.52,y:0.33),.init(x:0.68,y:0.36),
                    .init(x:0.42,y:0.74),.init(x:0.52,y:0.43),.init(x:0.39,y:0.41)]), with:.color(lakeInk))
            } else if !occupied {
                let mark = Image(systemName: shore ? "flag.fill" : "sparkle")
                ctx.draw(mark, in: CGRect(x:w*0.40,y:h*0.19,width:w*0.20,height:h*0.36))
            }
        }.foregroundStyle(lakeInk)
    }
}

private struct LakeSnowfall: View {
    let density: Int
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0/22.0)) { tick in
            Canvas { context, size in
                let time = tick.date.timeIntervalSinceReferenceDate
                for i in 0..<(6 + density * 6) {
                    let y = (time * Double(9 + i % 7) + Double(i * 67)).truncatingRemainder(dividingBy: max(size.height, 1))
                    let x = (Double(i * 97) + sin(time * 0.4 + Double(i)) * 7).truncatingRemainder(dividingBy: max(size.width, 1))
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 2.8, height: 2.8)), with: .color(.white.opacity(0.55)))
                }
            }
        }
    }
}
