import SwiftUI

struct SeasonView: View {
    @Environment(AppState.self) private var state

    var body: some View {
        VStack(spacing: 18) {
            header

            HStack(alignment: .top, spacing: 16) {
                standingsColumn(.al)
                standingsColumn(.nl)
                userPanel
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .padding(.top, 22)
    }

    private var header: some View {
        HStack(spacing: 14) {
            Image(systemName: "baseball.fill")
                .font(.title)
                .foregroundStyle(Theme.accent)
            VStack(alignment: .leading, spacing: 1) {
                Text("Regular Season")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text(state.seasonDone
                     ? "Season complete — postseason seeds are locked in"
                     : "Week \(min(state.weekIndex + 1, state.totalWeeks)) of \(state.totalWeeks)")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textDim)
            }
            Spacer()

            if !state.seasonDone {
                ProgressView(value: Double(state.weekIndex), total: Double(state.totalWeeks))
                    .tint(Theme.accent)
                    .frame(width: 180)
                Button {
                    state.simulateSeason()
                } label: {
                    Label(state.isSimulatingSeason ? "Simulating…" : "Simulate Season",
                          systemImage: "forward.fill")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(Theme.accent)
                .foregroundStyle(.white)
                .disabled(state.isSimulatingSeason)
            } else {
                Button {
                    state.startPlayoffs()
                } label: {
                    Label("Go to Postseason", systemImage: "trophy.fill")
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

    private func standingsColumn(_ league: League) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(league.fullName)
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(Theme.textDim)
                .padding(.horizontal, 4)

            VStack(spacing: 3) {
                ForEach(Array(state.standings(league).enumerated()), id: \.element.id) { idx, rec in
                    standingsRow(rank: idx + 1, record: rec)
                }
            }
            .card(padding: 10)
        }
        .frame(maxWidth: .infinity)
    }

    private func standingsRow(rank: Int, record: TeamRecord) -> some View {
        let isUser = record.team.isUser
        let inPlayoffs = rank <= 8
        return HStack(spacing: 9) {
            Text("\(rank)")
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundStyle(inPlayoffs ? Theme.accent : Theme.textDim)
                .frame(width: 18)
            TeamBadge(team: record.team, size: 22)
            Text(record.team.name)
                .font(.system(size: 12.5, weight: isUser ? .bold : .medium, design: .rounded))
                .foregroundStyle(isUser ? Theme.accent : .white)
                .lineLimit(1)
            Spacer()
            Text("\(record.wins)–\(record.losses)")
                .font(.system(size: 12.5, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(isUser ? Theme.accent : .white.opacity(0.85))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4.5)
        .background(isUser ? Theme.accent.opacity(0.13) : .clear,
                    in: RoundedRectangle(cornerRadius: 8))
        .overlay(alignment: .bottom) {
            if rank == 8 {
                Rectangle().fill(Theme.cardStroke).frame(height: 1).offset(y: 2)
            }
        }
    }

    private var userPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let user = state.userTeam, let rec = state.records[user.id] {
                HStack(spacing: 10) {
                    TeamBadge(team: user, size: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(user.name)
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                        Text("\(rec.wins)–\(rec.losses) · \(user.league.rawValue)")
                            .font(.system(size: 13, design: .rounded).monospacedDigit())
                            .foregroundStyle(Theme.textDim)
                    }
                }
                .card(padding: 14)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Starting Twelve")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.textDim)
                    ForEach(Array(RosterSlots.all.enumerated()), id: \.offset) { idx, s in
                        if let legend = state.lineup[idx] {
                            HStack(spacing: 8) {
                                Text(s.id)
                                    .font(.system(size: 9, weight: .bold, design: .rounded))
                                    .foregroundStyle(.black.opacity(0.8))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 1)
                                    .background(Theme.accent, in: Capsule())
                                Text(legend.name)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .lineLimit(1)
                                Spacer()
                                RatingBadge(rating: legend.rating)
                            }
                        }
                    }
                }
                .card(padding: 14)

                VStack(alignment: .leading, spacing: 6) {
                    Text("Recent Games")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Theme.textDim)
                    if state.userRecentGames.isEmpty {
                        Text("No games yet — hit Simulate Season.")
                            .font(.caption)
                            .foregroundStyle(Theme.textDim)
                    }
                    ForEach(state.userRecentGames.suffix(9).reversed()) { game in
                        recentGameRow(game)
                    }
                }
                .card(padding: 14)
            }
            Spacer()
        }
        .frame(width: 300)
    }

    private func recentGameRow(_ game: GameScore) -> some View {
        let user = state.userTeam!
        let userIsHome = game.homeTeam.isUser
        let opp = userIsHome ? game.awayTeam : game.homeTeam
        let userRuns = userIsHome ? game.homeRuns : game.awayRuns
        let oppRuns = userIsHome ? game.awayRuns : game.homeRuns
        let won = game.winner == user
        return HStack(spacing: 8) {
            Text(won ? "W" : "L")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundStyle(won ? .green : .red)
                .frame(width: 14)
            Text("\(userIsHome ? "vs" : "@") \(opp.abbrev)")
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
            Text("\(userRuns)–\(oppRuns)")
                .font(.system(size: 12, design: .rounded).monospacedDigit())
                .foregroundStyle(Theme.textDim)
        }
    }
}
