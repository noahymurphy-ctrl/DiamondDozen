import SwiftUI

enum Pos: String, CaseIterable, Identifiable {
    case c = "C", b1 = "1B", b2 = "2B", b3 = "3B", ss = "SS"
    case lf = "LF", cf = "CF", rf = "RF", dh = "DH"
    case sp = "SP", cl = "CL"
    var id: String { rawValue }
    var fullName: String {
        switch self {
        case .c: "Catcher"
        case .b1: "First Base"
        case .b2: "Second Base"
        case .b3: "Third Base"
        case .ss: "Shortstop"
        case .lf: "Left Field"
        case .cf: "Center Field"
        case .rf: "Right Field"
        case .dh: "Designated Hitter"
        case .sp: "Starting Pitcher"
        case .cl: "Closer"
        }
    }
}

/// A fixed slot in the 12-man roster. Two slots share the SP pool.
struct RosterSlot: Identifiable {
    let id: String
    let label: String
    let pos: Pos
}

enum RosterSlots {
    static let all: [RosterSlot] = [
        RosterSlot(id: "C", label: "Catcher", pos: .c),
        RosterSlot(id: "1B", label: "First Base", pos: .b1),
        RosterSlot(id: "2B", label: "Second Base", pos: .b2),
        RosterSlot(id: "3B", label: "Third Base", pos: .b3),
        RosterSlot(id: "SS", label: "Shortstop", pos: .ss),
        RosterSlot(id: "LF", label: "Left Field", pos: .lf),
        RosterSlot(id: "CF", label: "Center Field", pos: .cf),
        RosterSlot(id: "RF", label: "Right Field", pos: .rf),
        RosterSlot(id: "DH", label: "Designated Hitter", pos: .dh),
        RosterSlot(id: "SP1", label: "Starting Pitcher", pos: .sp),
        RosterSlot(id: "SP2", label: "Starting Pitcher", pos: .sp),
        RosterSlot(id: "CL", label: "Closer", pos: .cl),
    ]
}

enum League: String, CaseIterable, Identifiable {
    case al = "AL", nl = "NL"
    var id: String { rawValue }
    var fullName: String {
        self == .al ? "American League" : "National League"
    }
}

struct Legend: Identifiable, Hashable {
    let name: String
    let pos: Pos
    let rating: Int
    let era: String
    let accolade: String
    var id: String { name }
    var initials: String {
        let parts = name.split(separator: " ")
        guard let f = parts.first?.first else { return "?" }
        if parts.count > 1, let l = parts.last?.first { return "\(f)\(l)" }
        return String(f)
    }
}

struct SimTeam: Identifiable, Hashable {
    let id: String
    let name: String
    let abbrev: String
    let league: League
    let strength: Double
    let color: Color
    let isUser: Bool

    static func == (lhs: SimTeam, rhs: SimTeam) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

struct TeamRecord: Identifiable {
    let team: SimTeam
    var wins: Int = 0
    var losses: Int = 0
    var id: String { team.id }
    var winPct: Double {
        let g = wins + losses
        return g == 0 ? 0 : Double(wins) / Double(g)
    }
}

struct GameScore: Identifiable {
    let id = UUID()
    let homeTeam: SimTeam
    let awayTeam: SimTeam
    let homeRuns: Int
    let awayRuns: Int
    var winner: SimTeam { homeRuns > awayRuns ? homeTeam : awayTeam }
}

struct Series: Identifiable {
    let id: String
    let roundName: String
    let bestOf: Int          // 3, 5, or 7
    let high: SimTeam        // better seed, has home field advantage
    let low: SimTeam
    let highSeed: Int
    let lowSeed: Int
    var games: [GameScore] = []

    var winsNeeded: Int { bestOf / 2 + 1 }
    var highWins: Int { games.filter { $0.winner == high }.count }
    var lowWins: Int { games.filter { $0.winner == low }.count }
    var winner: SimTeam? {
        if highWins >= winsNeeded { return high }
        if lowWins >= winsNeeded { return low }
        return nil
    }
}
