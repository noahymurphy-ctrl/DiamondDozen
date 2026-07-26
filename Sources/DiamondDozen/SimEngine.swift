import Foundation

enum SimEngine {

    /// Convert a 12-man lineup into a team strength on the same run-differential scale as real teams.
    static func strength(for lineup: [Legend]) -> Double {
        guard !lineup.isEmpty else { return 0 }
        let avg = lineup.map { Double($0.rating) }.reduce(0, +) / Double(lineup.count)
        return (avg - 90.0) * 2.2
    }

    /// Simulate one game. Returns (homeRuns, awayRuns), never a tie.
    static func simGame(home: SimTeam, away: SimTeam) -> (Int, Int) {
        let expectedMargin = (home.strength - away.strength) * 0.32 + 0.3
        let margin = gaussian(mean: expectedMargin, sd: 3.6)
        let total = gaussian(mean: 9.0, sd: 3.0)
        var homeRuns = Int(((total + margin) / 2).rounded())
        var awayRuns = Int(((total - margin) / 2).rounded())
        homeRuns = max(homeRuns, 0)
        awayRuns = max(awayRuns, 0)
        if homeRuns == awayRuns {
            if margin >= 0 { homeRuns += 1 } else { awayRuns += 1 }  // walk-off / extra innings
        }
        return (homeRuns, awayRuns)
    }

    /// Build a full-season schedule (~162 games per team) as (home, away) pairs.
    static func buildSchedule(teams: [SimTeam]) -> [(SimTeam, SimTeam)] {
        let targetGames = 162
        var schedule: [(SimTeam, SimTeam)] = []
        var gameCount: [String: Int] = [:]
        func add(_ a: SimTeam, _ b: SimTeam) {
            schedule.append(Bool.random() ? (a, b) : (b, a))
            gameCount[a.id, default: 0] += 1
            gameCount[b.id, default: 0] += 1
        }
        // Every pair twice (home and away).
        for i in teams.indices {
            for j in (i + 1)..<teams.count {
                schedule.append((teams[i], teams[j]))
                schedule.append((teams[j], teams[i]))
                gameCount[teams[i].id, default: 0] += 2
                gameCount[teams[j].id, default: 0] += 2
            }
        }
        // Extra intra-league games until everyone reaches the target.
        for league in League.allCases {
            while true {
                let under = teams
                    .filter { $0.league == league && gameCount[$0.id, default: 0] < targetGames }
                    .sorted { gameCount[$0.id, default: 0] < gameCount[$1.id, default: 0] }
                guard let first = under.first else { break }
                if under.count >= 2 {
                    add(first, under[1])
                } else {
                    let partner = teams.filter { $0.league == league && $0 != first }.randomElement()!
                    add(first, partner)
                }
            }
        }
        return schedule.shuffled()
    }

    /// Simulate a best-of-N series. The higher seed gets home field advantage:
    /// bo7 = 2-2-1-1-1, bo5 = 2-2-1, bo3 = all games at the higher seed's park.
    static func simSeries(_ series: inout Series) {
        let homePattern: [Bool]
        switch series.bestOf {
        case 3: homePattern = [true, true, true]
        case 5: homePattern = [true, true, false, false, true]
        default: homePattern = [true, true, false, false, true, false, true]
        }
        var game = 0
        while series.winner == nil && game < series.bestOf {
            let highIsHome = homePattern[game]
            let home = highIsHome ? series.high : series.low
            let away = highIsHome ? series.low : series.high
            let (h, a) = simGame(home: home, away: away)
            series.games.append(GameScore(homeTeam: home, awayTeam: away, homeRuns: h, awayRuns: a))
            game += 1
        }
    }

    private static func gaussian(mean: Double, sd: Double) -> Double {
        let u1 = Double.random(in: 0.0001...0.9999)
        let u2 = Double.random(in: 0.0001...0.9999)
        let z = (-2 * log(u1)).squareRoot() * cos(2 * .pi * u2)
        return mean + z * sd
    }
}
