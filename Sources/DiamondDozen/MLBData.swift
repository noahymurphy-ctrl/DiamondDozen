import SwiftUI

/// The 30 real MLB teams with strength ratings (a run-differential-like scale;
/// 0 = league average, positive = better).
enum MLBData {
    struct TeamDef {
        let name: String
        let abbrev: String
        let league: League
        let strength: Double
        let hex: String
    }

    static let teams: [TeamDef] = [
        // American League
        TeamDef(name: "New York Yankees", abbrev: "NYY", league: .al, strength: 6.0, hex: "0C2340"),
        TeamDef(name: "Houston Astros", abbrev: "HOU", league: .al, strength: 5.0, hex: "002D62"),
        TeamDef(name: "Baltimore Orioles", abbrev: "BAL", league: .al, strength: 4.0, hex: "DF4601"),
        TeamDef(name: "Cleveland Guardians", abbrev: "CLE", league: .al, strength: 3.5, hex: "00385D"),
        TeamDef(name: "Seattle Mariners", abbrev: "SEA", league: .al, strength: 3.0, hex: "0C2C56"),
        TeamDef(name: "Minnesota Twins", abbrev: "MIN", league: .al, strength: 2.0, hex: "002B5C"),
        TeamDef(name: "Texas Rangers", abbrev: "TEX", league: .al, strength: 1.5, hex: "003278"),
        TeamDef(name: "Tampa Bay Rays", abbrev: "TB", league: .al, strength: 1.0, hex: "092C5C"),
        TeamDef(name: "Detroit Tigers", abbrev: "DET", league: .al, strength: 0.5, hex: "0C2340"),
        TeamDef(name: "Boston Red Sox", abbrev: "BOS", league: .al, strength: 0.0, hex: "BD3039"),
        TeamDef(name: "Kansas City Royals", abbrev: "KC", league: .al, strength: -1.0, hex: "004687"),
        TeamDef(name: "Toronto Blue Jays", abbrev: "TOR", league: .al, strength: -1.5, hex: "134A8E"),
        TeamDef(name: "Los Angeles Angels", abbrev: "LAA", league: .al, strength: -3.0, hex: "BA0021"),
        TeamDef(name: "Chicago White Sox", abbrev: "CWS", league: .al, strength: -5.5, hex: "27251F"),
        TeamDef(name: "Oakland Athletics", abbrev: "ATH", league: .al, strength: -6.0, hex: "003831"),
        // National League
        TeamDef(name: "Los Angeles Dodgers", abbrev: "LAD", league: .nl, strength: 7.5, hex: "005A9C"),
        TeamDef(name: "Atlanta Braves", abbrev: "ATL", league: .nl, strength: 5.0, hex: "CE1141"),
        TeamDef(name: "Philadelphia Phillies", abbrev: "PHI", league: .nl, strength: 4.5, hex: "E81828"),
        TeamDef(name: "New York Mets", abbrev: "NYM", league: .nl, strength: 3.5, hex: "002D72"),
        TeamDef(name: "Milwaukee Brewers", abbrev: "MIL", league: .nl, strength: 3.0, hex: "12284B"),
        TeamDef(name: "San Diego Padres", abbrev: "SD", league: .nl, strength: 2.5, hex: "2F241D"),
        TeamDef(name: "Chicago Cubs", abbrev: "CHC", league: .nl, strength: 2.0, hex: "0E3386"),
        TeamDef(name: "Arizona Diamondbacks", abbrev: "ARI", league: .nl, strength: 1.0, hex: "A71930"),
        TeamDef(name: "San Francisco Giants", abbrev: "SF", league: .nl, strength: 0.0, hex: "FD5A1E"),
        TeamDef(name: "St. Louis Cardinals", abbrev: "STL", league: .nl, strength: -0.5, hex: "C41E3A"),
        TeamDef(name: "Cincinnati Reds", abbrev: "CIN", league: .nl, strength: -1.0, hex: "C6011F"),
        TeamDef(name: "Pittsburgh Pirates", abbrev: "PIT", league: .nl, strength: -2.5, hex: "27251F"),
        TeamDef(name: "Washington Nationals", abbrev: "WSH", league: .nl, strength: -4.0, hex: "AB0003"),
        TeamDef(name: "Miami Marlins", abbrev: "MIA", league: .nl, strength: -6.5, hex: "00A3E0"),
        TeamDef(name: "Colorado Rockies", abbrev: "COL", league: .nl, strength: -8.0, hex: "333366"),
    ]

    static func simTeams() -> [SimTeam] {
        teams.map {
            SimTeam(id: $0.abbrev, name: $0.name, abbrev: $0.abbrev,
                    league: $0.league, strength: $0.strength,
                    color: Color(hex: $0.hex), isUser: false)
        }
    }
}

extension Color {
    init(hex: String) {
        var value: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&value)
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}
