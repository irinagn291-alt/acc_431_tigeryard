import SwiftUI

struct MainMenu: View {
    let canResume: Bool
    let open: (CoverRoute) -> Void

    private let paper = Color(red: 1, green: 0.96, blue: 0.85)
    private let ember = Color(red: 1, green: 0.68, blue: 0.37)

    var body: some View {
        GeometryReader { geometry in
            let wide = geometry.size.width > geometry.size.height
            ZStack {
                GeometryReader { canvas in
                    Image("AlpineLake").resizable().scaledToFill()
                        .frame(width: canvas.size.width, height: canvas.size.height, alignment: .top)
                        .clipped()
                    LinearGradient(colors: [.clear, DesignTokens.bg.opacity(0.12), DesignTokens.bg],
                                   startPoint: .top, endPoint: .bottom)
                }.ignoresSafeArea().allowsHitTesting(false).accessibilityHidden(true)
                ScrollView {
                    if wide {
                        HStack(alignment: .center, spacing: 30) {
                            titleScene(height: min(135, geometry.size.height * 0.34))
                            actions
                        }.frame(maxWidth: 920).padding(24)
                            .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                    } else {
                        VStack(alignment: .leading, spacing: 24) {
                            Spacer(minLength: 20)
                            titleScene(height: min(geometry.size.height * 0.20, 205))
                            actions
                        }.padding(.horizontal, 24).padding(.vertical, 24)
                            .frame(maxWidth: 520, minHeight: geometry.size.height, alignment: .bottom)
                            .frame(maxWidth: .infinity)
                    }
                }.scrollBounceBehavior(.basedOnSize)
            }
        }.foregroundStyle(paper)
            .navigationTitle("Main menu").toolbar(.hidden, for: .navigationBar)
    }

    private func titleScene(height: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Image("SnowHen").resizable().scaledToFit().frame(height: height)
                .accessibilityHidden(true)
            Text("TigerYard").font(.system(size: 54, weight: .bold, design: .serif))
                .minimumScaleFactor(0.65).lineLimit(1)
                .shadow(color: .black.opacity(0.28), radius: 5, y: 2)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private var actions: some View {
        VStack(spacing: 12) {
            modeButton(canResume ? "Continue crossing" : "Start crossing", symbol: "play.fill", primary: true) { open(.yard) }
                .accessibilityIdentifier("menu-crossing")
            modeButton("Explore 18 trails", symbol: "map", primary: false) { open(.atlas) }
                .accessibilityIdentifier("menu-atlas")
            HStack(alignment: .top, spacing: 6) {
                menuButton("Awards", symbol: "rosette", route: .goals)
                menuButton("Records", symbol: "chart.bar", route: .records)
                menuButton("Controls", symbol: "slider.horizontal.3", route: .settings)
            }.padding(.top, 6)
        }
    }

    private func modeButton(_ title: LocalizedStringKey, symbol: String, primary: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol).frame(width: 26)
                Text(title).font(.headline)
                Spacer()
                Image(systemName: "chevron.forward").font(.subheadline.bold())
            }.padding(.horizontal, 18).frame(minHeight: 58)
                .foregroundStyle(primary ? DesignTokens.bg : paper)
                .background(primary ? ember : DesignTokens.surface, in: RoundedRectangle(cornerRadius: 13))
                .overlay { RoundedRectangle(cornerRadius: 13).strokeBorder(paper.opacity(primary ? 0 : 0.28)) }
                .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }

    private func menuButton(_ title: LocalizedStringKey, symbol: String, route: CoverRoute) -> some View {
        Button { open(route) } label: {
            VStack(spacing: 7) {
                Image(systemName: symbol).font(.title3)
                Text(title).font(.subheadline.weight(.semibold))
            }.frame(maxWidth: .infinity, minHeight: 60).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}
