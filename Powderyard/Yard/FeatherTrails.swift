import SwiftUI

struct FeatherTrail {
    let name: String
    let width: Int
    let cells: [Character]
    let par: Int

    init(_ name: String, _ rows: [String], par: Int) {
        self.name = name
        width = rows[0].count
        cells = Array(rows.joined())
        self.par = par
    }

    var start: Int { cells.firstIndex(of: "S")! }
    var feathers: Int { cells.filter { $0 == "F" }.count }

    static let currents: [Character: (dx: Int, dy: Int, symbol: String)] = [
        ">": (1, 0, "arrow.right"), "<": (-1, 0, "arrow.left"),
        "^": (0, -1, "arrow.up"), "v": (0, 1, "arrow.down")
    ]

    var hasWind: Bool { cells.contains { Self.currents[$0] != nil } }
    var hasGate: Bool { cells.contains("G") }

    var chapter: String {
        switch (hasWind, hasGate) {
        case (false, false): "Snowfields"
        case (true, false): "Wind passes"
        case (false, true): "Lantern gates"
        case (true, true): "High country"
        }
    }

    func hasLantern(on path: [Int]) -> Bool { path.contains { cells[$0] == "L" } }

    func canMove(to tile: Int, after path: [Int]) -> Bool {
        guard let last = path.last, cells.indices.contains(tile), !path.contains(tile),
              cells[tile] != "#", cells[last] != "E" else { return false }
        let dx = tile % width - last % width
        let dy = tile / width - last / width
        if let wind = Self.currents[cells[last]], (dx != wind.dx || dy != wind.dy) { return false }
        if cells[tile] == "G", !hasLantern(on: path) { return false }
        let distance = abs(dx) + abs(dy)
        return distance == 1 && (cells[tile] != "E" || collected(on: path) == feathers)
    }

    func collected(on path: [Int]) -> Int { path.filter { cells[$0] == "F" }.count }

    static let all = [
        FeatherTrail("First tracks", ["S.F.", "##..", "..FE"], par: 5),
        FeatherTrail("Birch hollow", [".E.S", "F...", ".F..", ".#.#"], par: 8),
        FeatherTrail("Fox bend", ["EF#.S", "#....", "#F#..", "#..F."], par: 10),
        FeatherTrail("Glacier pass", [".#...", ".#...", "ES.#F", "F....", "###.F"], par: 13),
        FeatherTrail("Silver ridge", [".##E.", ".F..F", "F..#.", "#.S#.", "...F."], par: 16),
        FeatherTrail("Northern lights", ["#..F.#", "FF..#E", "......", "#.#.F#", "...FS."], par: 18),
        FeatherTrail("Downwind", ["..F#", "E..S", ".#Fv", "...."], par: 9),
        FeatherTrail("Crosswind", [".F#.#", ".S>.E", "v...F", "....#"], par: 11),
        FeatherTrail("Wind shelf", [".....", "F.S..", ".#...", ">FF#.", "##^E."], par: 12),
        FeatherTrail("Gale traverse", ["##...", "#>F#.", "#.>F.", "E...F", "...S."], par: 14),
        FeatherTrail("First light", [".FGE", ".F.#", "..L.", ".S#."], par: 7),
        FeatherTrail("Lamp hollow", [".E..F", "#F..G", "S..#.", "#.L.."], par: 13),
        FeatherTrail("Night watch", ["#.F#.", "S.F..", "..G.F", "E#L..", ".#..."], par: 14),
        FeatherTrail("Last beacon", ["L.##E", "F.GFF", ".#.#.", "....S", "#...."], par: 13),
        FeatherTrail("Beacon pass", [".F.#", "F#vE", "...G", "LS.."], par: 10),
        FeatherTrail("Twin gusts", [".#E..", ">>L..", "F.G#.", "S#.F."], par: 13),
        FeatherTrail("Night traverse", ["SL...", "F...#", "E#v##", "...G.", ".F.F^"], par: 14),
        FeatherTrail("Summit patrol", ["#FG.#", ".E.#v", "FF^L.", ".#..S", "....#"], par: 15)
    ]
}

struct FeatherTrails: View {
    let showsAtlas: Bool
    let open: (CoverRoute) -> Void
    @Environment(\.horizontalSizeClass) private var sizeClass
    @AppStorage("powderyard.trails.level") private var level = 0
    @AppStorage("powderyard.trails.path") private var savedPath = ""
    @AppStorage("powderyard.trails.records") private var records = Data()
    @AppStorage("powderyard.trails.savedPaths") private var savedPaths = Data()
    @State private var unlocked: [FieldAward] = []
    @State private var chapter = "Snowfields"
    private let snow = Color(red: 0.67, green: 0.89, blue: 0.97)

    private var board: FeatherTrail { FeatherTrail.all.indices.contains(level) ? FeatherTrail.all[level] : FeatherTrail.all[0] }
    private var best: [String: Int] { (try? JSONDecoder().decode([String: Int].self, from: records)) ?? [:] }
    private var path: [Int] {
        var result = [board.start]
        for part in savedPath.split(separator: ",") {
            guard let tile = Int(part), board.canMove(to: tile, after: result) else { break }
            result.append(tile)
        }
        return result
    }
    private var hasLamp: Bool { board.hasLantern(on: path) }
    private var finished: Bool { path.last.map { board.cells[$0] == "E" } ?? false }

    var body: some View {
        Group {
            if showsAtlas { atlas }
            else { puzzle }
        }.tint(snow)
            .onAppear { chapter = board.chapter }
    }

    private var puzzle: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Button { open(.atlas) } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(LocalizedStringKey(board.chapter)).font(.caption.bold()).foregroundStyle(snow)
                                Text(LocalizedStringKey(board.name)).font(.system(.title2, design: .serif).bold())
                            }
                            Spacer()
                            Label("Trail atlas", systemImage: "map").font(.subheadline.bold())
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityIdentifier("trailAtlas")
                    Text("Collect every feather, then reach the nest. Move one square at a time. Old footprints cannot hold you twice.")
                        .font(.subheadline)
                    if board.hasWind {
                        Label("On a wind tile, your next step must follow its arrow.", systemImage: "wind")
                            .font(.subheadline).foregroundStyle(snow)
                    }
                    if board.hasGate {
                        Label(LocalizedStringKey(hasLamp ? "Lantern lit. The gate is open." : "Pick up the lantern to open the gate."),
                              systemImage: hasLamp ? "lock.open.fill" : "lightbulb.fill")
                            .font(.subheadline).foregroundStyle(.orange)
                    }
                    HStack {
                        Label { Text("\(board.collected(on: path)) / \(board.feathers)") } icon: { TrailPlume().frame(width: 19, height: 22) }
                        Spacer()
                        Text("Moves \(path.count - 1) · Par \(board.par)")
                    }.font(.headline.monospacedDigit())
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: board.width), spacing: 4) {
                        ForEach(board.cells.indices, id: \.self) { tile in cell(tile) }
                    }.environment(\.layoutDirection, .leftToRight)
                    if finished {
                        Label(LocalizedStringKey(path.count - 1 == board.par ? "Perfect trail" : "Trail complete"), systemImage: "rosette")
                            .font(.title2.bold()).accessibilityIdentifier("trailComplete")
                        ForEach(unlocked) { award in
                            Label(LocalizedStringKey(award.title), systemImage: "rosette").foregroundStyle(.orange)
                        }
                        if level + 1 < FeatherTrail.all.count {
                            Button("Next trail") { select(level + 1) }.buttonStyle(.borderedProminent).foregroundStyle(Color.black)
                        }
                    } else if !board.cells.indices.contains(where: { board.canMove(to: $0, after: path) }) {
                        Label("No fresh steps left. Undo a move to find another route.", systemImage: "arrow.uturn.backward")
                    }
                    HStack {
                        Button("Undo", systemImage: "arrow.uturn.backward") { save(Array(path.dropLast())) }
                        Button("Restart", systemImage: "arrow.counterclockwise") { savedPath = "" }
                        Spacer()
                        if let record = best[String(level)] { Text("Best \(record)").font(.subheadline.monospacedDigit()) }
                    }.buttonStyle(.bordered).disabled(path.count <= 1)
                }.padding().frame(maxWidth: sizeClass == .regular ? 610 : 500).frame(maxWidth: .infinity)
            }
            .background(LinearGradient(colors: [Color(red: 0.09, green: 0.17, blue: 0.23), DesignTokens.bg], startPoint: .topLeading, endPoint: .bottomTrailing))
            .navigationTitle("Feather trails")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }

    private var atlas: some View {
        let chapters = ["Snowfields", "Wind passes", "Lantern gates", "High country"]
        let indices = FeatherTrail.all.indices.filter { FeatherTrail.all[$0].chapter == chapter }
        return ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: 8) {
                    ForEach(Array(chapters.enumerated()), id: \.element) { index, title in
                        Button {
                            chapter = title
                        } label: {
                            Label(LocalizedStringKey(title), systemImage: ["snowflake", "wind", "lightbulb", "mountain.2"][index])
                                .font(.subheadline.bold()).frame(maxWidth: .infinity, minHeight: 44)
                                .foregroundStyle(title == chapter ? DesignTokens.bg : snow)
                                .background(title == chapter ? snow : DesignTokens.surface, in: RoundedRectangle(cornerRadius: 12))
                        }.buttonStyle(.plain).accessibilityIdentifier("chapter-\(index)")
                    }
                }
                ForEach(indices, id: \.self) { i in
                    let trail = FeatherTrail.all[i]
                    Button {
                        select(i)
                        open(.trail)
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: best[String(i)] == trail.par ? "rosette" : best[String(i)] == nil ? "signpost.right.fill" : "checkmark.circle.fill")
                                .foregroundStyle(.orange)
                            Text(LocalizedStringKey(trail.name)).font(.headline)
                            Spacer()
                            if let score = best[String(i)] {
                                Text("Moves \(score) · Par \(trail.par)").font(.caption.monospacedDigit())
                            } else { Text("Par \(trail.par)").font(.caption.monospacedDigit()) }
                        }.padding(14).frame(maxWidth: .infinity, minHeight: 54)
                            .background(DesignTokens.surface, in: RoundedRectangle(cornerRadius: 12))
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityIdentifier("route-\(i)")
                }
            }.padding(20).frame(maxWidth: 620).frame(maxWidth: .infinity)
        }.background(DesignTokens.bg).navigationTitle("Trail atlas")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(DesignTokens.bg, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }

    private func select(_ index: Int) {
        guard level != index else { return }
        var paths = (try? JSONDecoder().decode([String: String].self, from: savedPaths)) ?? [:]
        paths[String(level)] = savedPath
        if let data = try? JSONEncoder().encode(paths) { savedPaths = data }
        unlocked = []
        level = index
        savedPath = paths[String(index)] ?? ""
    }

    private func cell(_ tile: Int) -> some View {
        let kind = board.cells[tile]
        let current = tile == path.last
        let visited = path.contains(tile)
        let legal = board.canMove(to: tile, after: path)
        let terrainSymbol = FeatherTrail.currents[kind]?.symbol ?? (kind == "L" ? "lightbulb.fill" : kind == "G" ? (hasLamp ? "lock.open.fill" : "lock.fill") : nil)
        let symbol = visited ? "shoeprints.fill" : kind == "#" ? "mountain.2.fill" : kind == "E" ? "house.fill" : (terrainSymbol ?? "circle.fill")
        let title = current ? "Chicken" : visited ? "Footprints" : kind == "#" ? "Ridge" : kind == "E" ? "Nest" : kind == "F" ? "Feather" : kind == "L" ? "Lantern" : kind == "G" ? "Gate" : windLabel(kind)
        return Button {
            guard legal else { return }
            let next = path + [tile]
            save(next)
            if kind == "E" {
                let previous = FieldAward.trails(best)
                var scores = best
                scores[String(level)] = min(scores[String(level)] ?? Int.max, next.count - 1)
                if let data = try? JSONEncoder().encode(scores) {
                    records = data
                    unlocked = FieldAward.newlyEarned(before: previous, after: FieldAward.trails(scores))
                }
            }
        } label: {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(kind == "#" ? Color.black.opacity(0.32) : snow.opacity(legal ? 0.26 : 0.11))
                if current {
                    Image("SnowHen").resizable().scaledToFit().padding(2)
                } else if kind == "F" && !visited {
                    TrailPlume().padding(9)
                } else {
                    Image(systemName: symbol).font(kind == "." && !visited ? .caption2 : .title3)
                        .foregroundStyle((kind == "L" || kind == "G") && !visited ? Color.orange : snow.opacity(kind == "#" ? 0.38 : 0.86))
                }
            }.aspectRatio(1, contentMode: .fit)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(legal ? snow : .clear, lineWidth: 2))
        }.buttonStyle(.plain).allowsHitTesting(legal).accessibilityAddTraits(legal ? [] : .isStaticText).accessibilityIdentifier("trailTile\(tile)")
            .accessibilityLabel("Row \(tile / board.width + 1), column \(tile % board.width + 1), \(NSLocalizedString(title, comment: ""))")
    }

    private func windLabel(_ kind: Character) -> String {
        switch kind {
        case "^": "Wind up"
        case "v": "Wind down"
        case "<": "Wind left"
        case ">": "Wind right"
        default: "Snow"
        }
    }

    private func save(_ steps: [Int]) {
        savedPath = steps.dropFirst().map(String.init).joined(separator: ",")
    }
}

/// All collectible tiles use the same quill, including on older iOS symbol sets.
struct TrailPlume: View {
    var body: some View {
        Canvas { context, size in
            let scale = min(size.width, size.height) / 40
            context.translateBy(x: (size.width - 40 * scale) / 2, y: (size.height - 40 * scale) / 2)
            context.scaleBy(x: scale, y: scale)
            var vane = Path()
            vane.move(to: CGPoint(x: 7, y: 32))
            vane.addQuadCurve(to: CGPoint(x: 32, y: 3), control: CGPoint(x: 5, y: 10))
            vane.addQuadCurve(to: CGPoint(x: 29, y: 15), control: CGPoint(x: 34, y: 9))
            vane.addLine(to: CGPoint(x: 23, y: 18))
            vane.addLine(to: CGPoint(x: 27, y: 18))
            vane.addQuadCurve(to: CGPoint(x: 7, y: 32), control: CGPoint(x: 20, y: 29))
            vane.closeSubpath()
            context.fill(vane, with: .linearGradient(Gradient(colors: [.white, Color(red: 1, green: 0.75, blue: 0.32)]),
                                                      startPoint: CGPoint(x: 30, y: 4), endPoint: CGPoint(x: 9, y: 32)))
            var shaft = Path()
            shaft.move(to: CGPoint(x: 4, y: 37))
            shaft.addQuadCurve(to: CGPoint(x: 28, y: 8), control: CGPoint(x: 14, y: 21))
            context.stroke(shaft, with: .color(Color(red: 0.85, green: 0.58, blue: 0.22)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }.accessibilityHidden(true)
    }
}
