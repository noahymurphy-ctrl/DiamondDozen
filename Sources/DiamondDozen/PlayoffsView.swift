import SwiftUI

struct PlayoffsView: View {
    @Environment(AppState.self) private var state
    @State private var expandedSeriesID: String?
    @State private var overlayDismissed = false

    var body: some View {
        VStack(spacing: 16) {
            header
            if let bracket = state.bracket {
                ScrollView([.horizontal, .vertical]) {
                    bracketView(bracket)
                        .padding(24)
                }
            }
        }
        .padding(.top, 22)
        .overlay {
            if let champ = state.champion, !overlayDismissed {
                ChampionOverlay(champion: champ,
                                onRestart: { state.reset() },
                                onViewBracket: { withAnimation { overlayDismissed = true } })
            }
        }
    }

    private var header: some View {
        HStack(spacing: 14) {
            Image(systemName: "trophy.fill")
                .font(.title)
                .foregroundStyle(Theme.accent)
            VStack(alignment: .leading, spacing: 1) {
                Text("MLB Postseason")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text(nextLabel)
                    .font(.subheadline)
                    .foregroundStyle(Theme.textDim)
            }
            Spacer()
            if state.champion == nil {
                Button {
                    withAnimation(.snappy) { state.simulateNextSeries() }
                } label: {
                    Label("Simulate Next Series", systemImage: "forward.fill")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .foregroundStyle(.white)
            }
        }
        .padding(.horizontal, 24)
    }

    private var nextLabel: String {
        guard let b = state.bracket else { return "" }
        if b.isComplete { return "The season is over" }
        if let id = b.nextSeriesID, let s = findSeries(id, in: b) {
            return "Up next: \(s.roundName) — \(s.high.abbrev) vs \(s.low.abbrev)"
        }
        return ""
    }

    private func findSeries(_ id: String, in b: Bracket) -> Series? {
        (b.alWildCard + b.nlWildCard + b.alDivision.compactMap { $0 } + b.nlDivision.compactMap { $0 }
         + [b.alChampionship, b.nlChampionship, b.worldSeries].compactMap { $0 })
            .first { $0.id == id }
    }

    // MARK: - Bracket layout

    private func bracketView(_ b: Bracket) -> some View {
        HStack(alignment: .center, spacing: 26) {
            roundColumn("AL Wild Card", series: b.alWildCard.map(Optional.some), nextID: b.nextSeriesID)
            roundColumn("AL Division Series", series: b.alDivision, nextID: b.nextSeriesID)
            roundColumn("AL Championship", series: [b.alChampionship], nextID: b.nextSeriesID)
            worldSeriesColumn(b)
            roundColumn("NL Championship", series: [b.nlChampionship], nextID: b.nextSeriesID)
            roundColumn("NL Division Series", series: b.nlDivision, nextID: b.nextSeriesID)
            roundColumn("NL Wild Card", series: b.nlWildCard.map(Optional.some), nextID: b.nextSeriesID)
        }
    }

    private func roundColumn(_ title: String, series: [Series?], nextID: String?) -> some View {
        VStack(spacing: 18) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textDim)
            VStack(spacing: 22) {
                ForEach(Array(series.enumerated()), id: \.offset) { _, s in
                    SeriesCard(series: s, isNext: s?.id == nextID,
                               expandedID: $expandedSeriesID)
                }
            }
            .frame(maxHeight: .infinity)
        }
    }

    private func worldSeriesColumn(_ b: Bracket) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 30))
                .foregroundStyle(Theme.accent)
            Text("WORLD SERIES")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.accent)
            SeriesCard(series: b.worldSeries, isNext: b.worldSeries?.id == b.nextSeriesID,
                       expandedID: $expandedSeriesID, wide: true, alwaysShowGames: true)
        }
    }
}

// MARK: - Series card

struct SeriesCard: View {
    let series: Series?
    let isNext: Bool
    @Binding var expandedID: String?
    var wide = false
    var alwaysShowGames = false

    private var isExpanded: Bool {
        alwaysShowGames || (expandedID != nil && expandedID == series?.id)
    }

    var body: some View {
        VStack(spacing: 0) {
            if let s = series {
                teamRow(team: s.high, seed: s.highSeed, wins: s.highWins,
                        isWinner: s.winner == s.high, decided: s.winner != nil)
                Divider().overlay(Theme.cardStroke)
                teamRow(team: s.low, seed: s.lowSeed, wins: s.lowWins,
                        isWinner: s.winner == s.low, decided: s.winner != nil)
                if isExpanded, !s.games.isEmpty {
                    Divider().overlay(Theme.cardStroke)
                    gameList(s)
                }
            } else {
                placeholderRow
                Divider().overlay(Theme.cardStroke)
                placeholderRow
            }
        }
        .frame(width: wide ? 230 : 178)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(isNext ? Theme.accent : Theme.cardStroke,
                              lineWidth: isNext ? 1.8 : 1)
        )
        .shadow(color: isNext ? Theme.accent.opacity(0.35) : .clear, radius: 10)
        .onTapGesture {
            guard !alwaysShowGames, let s = series, !s.games.isEmpty else { return }
            withAnimation(.snappy) {
                expandedID = isExpanded ? nil : s.id
            }
        }
    }

    private func teamRow(team: SimTeam, seed: Int, wins: Int, isWinner: Bool, decided: Bool) -> some View {
        HStack(spacing: 7) {
            Text("\(seed)")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textDim)
                .frame(width: 12)
            TeamBadge(team: team, size: 21)
            Text(team.isUser ? team.name : team.abbrev)
                .font(.system(size: 12.5, weight: isWinner ? .heavy : .semibold, design: .rounded))
                .foregroundStyle(team.isUser ? Theme.accent : .white)
                .lineLimit(1)
            Spacer()
            Text(series?.games.isEmpty == false ? "\(wins)" : "–")
                .font(.system(size: 13, weight: .heavy, design: .rounded).monospacedDigit())
                .foregroundStyle(isWinner ? Theme.accent : (decided ? Theme.textDim : .white))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .opacity(decided && !isWinner ? 0.55 : 1)
    }

    private var placeholderRow: some View {
        HStack(spacing: 7) {
            Circle().fill(.white.opacity(0.07)).frame(width: 21, height: 21)
            Text("TBD")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.textDim)
            Spacer()
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
    }

    private func gameList(_ s: Series) -> some View {
        VStack(spacing: 3) {
            ForEach(Array(s.games.enumerated()), id: \.element.id) { idx, g in
                HStack(spacing: 5) {
                    Text("G\(idx + 1)")
                        .font(.system(size: 9.5, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.textDim)
                        .frame(width: 20, alignment: .leading)
                    Text("\(g.awayTeam.abbrev) \(g.awayRuns) @ \(g.homeTeam.abbrev) \(g.homeRuns)")
                        .font(.system(size: 10.5, design: .rounded).monospacedDigit())
                        .foregroundStyle(.white.opacity(0.8))
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
    }
}

// MARK: - Champion overlay

struct ChampionOverlay: View {
    let champion: SimTeam
    let onRestart: () -> Void
    let onViewBracket: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(Theme.accent.gradient)
                    .shadow(color: Theme.accent.opacity(0.6), radius: 24)
                Text("WORLD SERIES CHAMPIONS")
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.textDim)
                    .tracking(3)
                HStack(spacing: 12) {
                    TeamBadge(team: champion, size: 44)
                    Text(champion.name)
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(champion.isUser ? Theme.accent : .white)
                }
                Text(champion.isUser
                     ? "Your diamond dozen conquered the modern game."
                     : "The league held off your diamond dozen — run it back?")
                    .font(.system(size: 14, design: .rounded))
                    .foregroundStyle(Theme.textDim)
                HStack(spacing: 10) {
                    Button {
                        onViewBracket()
                    } label: {
                        Label("View Bracket", systemImage: "rectangle.grid.1x2")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                    }
                    .buttonStyle(.bordered)
                    Button {
                        onRestart()
                    } label: {
                        Label("Build a New Dozen", systemImage: "arrow.counterclockwise")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                    .foregroundStyle(.white)
                }
                .padding(.top, 6)
            }
            .padding(44)
            .background(Theme.bgTop, in: RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).strokeBorder(Theme.accent.opacity(0.4)))
        }
        .transition(.opacity)
    }
}
