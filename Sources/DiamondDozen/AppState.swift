import SwiftUI
import Observation

enum AppPhase {
    case builder, season, playoffs
}

@Observable
@MainActor
final class AppState {
    var phase: AppPhase = .builder

    // Team builder — one optional legend per roster slot (RosterSlots.all order).
    var lineup: [Legend?] = Array(repeating: nil, count: RosterSlots.all.count)
    var teamName: String = "Diamond Dozen"
    var teamLeague: League = .al

    var filledLineup: [Legend] { lineup.compactMap { $0 } }
    var isLineupComplete: Bool { filledLineup.count == RosterSlots.all.count }

    // League
    var teams: [SimTeam] = []
    var records: [String: TeamRecord] = [:]
    var schedule: [(SimTeam, SimTeam)] = []
    var weekIndex = 0          // 0..<totalWeeks
    var seasonDone = false
    var isSimulatingSeason = false
    var userRecentGames: [GameScore] = []

    // Postseason
    var bracket: Bracket?
    var champion: SimTeam?

    let totalWeeks = 26

    var userTeam: SimTeam? { teams.first(where: \.isUser) }

    var lineupStrength: Double { SimEngine.strength(for: filledLineup) }

    func standings(_ league: League) -> [TeamRecord] {
        teams.filter { $0.league == league }
            .compactMap { records[$0.id] }
            .sorted { ($0.winPct, $0.wins) > ($1.winPct, $1.wins) }
    }

    // MARK: - Season

    func startSeason() {
        let user = SimTeam(
            id: "USR", name: teamName.isEmpty ? "Diamond Dozen" : teamName,
            abbrev: "YOU", league: teamLeague,
            strength: lineupStrength, color: Color(hex: "C41E3A"), isUser: true)
        teams = MLBData.simTeams() + [user]
        records = Dictionary(uniqueKeysWithValues: teams.map { ($0.id, TeamRecord(team: $0)) })
        schedule = SimEngine.buildSchedule(teams: teams)
        weekIndex = 0
        seasonDone = false
        userRecentGames = []
        bracket = nil
        champion = nil
        phase = .season
    }

    /// Simulate the whole season with a light animation, one "week" at a time.
    func simulateSeason() {
        guard !isSimulatingSeason, !seasonDone else { return }
        isSimulatingSeason = true
        Task { @MainActor in
            while weekIndex < totalWeeks {
                simulateWeek()
                try? await Task.sleep(for: .milliseconds(120))
            }
            seasonDone = true
            isSimulatingSeason = false
        }
    }

    private func simulateWeek() {
        let perWeek = Int(ceil(Double(schedule.count) / Double(totalWeeks)))
        let start = weekIndex * perWeek
        let end = min(start + perWeek, schedule.count)
        guard start < end else { weekIndex = totalWeeks; return }
        for (home, away) in schedule[start..<end] {
            let (h, a) = SimEngine.simGame(home: home, away: away)
            let winner = h > a ? home : away
            let loser = h > a ? away : home
            records[winner.id]?.wins += 1
            records[loser.id]?.losses += 1
            if home.isUser || away.isUser {
                userRecentGames.append(GameScore(homeTeam: home, awayTeam: away, homeRuns: h, awayRuns: a))
            }
        }
        weekIndex += 1
    }

    // MARK: - Postseason

    func startPlayoffs() {
        bracket = Bracket(al: Array(standings(.al).prefix(8).map(\.team)),
                          nl: Array(standings(.nl).prefix(8).map(\.team)))
        phase = .playoffs
    }

    func simulateNextSeries() {
        guard var b = bracket, champion == nil else { return }
        if let winner = b.simulateNext() {
            champion = winner
        }
        bracket = b
    }

    func reset() {
        phase = .builder
        lineup = Array(repeating: nil, count: RosterSlots.all.count)
        champion = nil
        bracket = nil
    }
}
