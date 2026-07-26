import Foundation

/// Full postseason bracket. Series are simulated one at a time in a fixed order:
/// Wild Card (bo3), Division Series (bo5), Championship Series (bo7), then the World Series (bo7).
struct Bracket {
    var alWildCard: [Series]
    var nlWildCard: [Series]
    var alDivision: [Series?] = [nil, nil]
    var nlDivision: [Series?] = [nil, nil]
    var alChampionship: Series?
    var nlChampionship: Series?
    var worldSeries: Series?

    /// Seeds retained so later rounds keep correct home field advantage.
    private var seeds: [String: Int] = [:]

    init(al: [SimTeam], nl: [SimTeam]) {
        func wildCardRound(_ t: [SimTeam], prefix: String) -> [Series] {
            // 1v8, 4v5, 3v6, 2v7 — winners of adjacent pairs meet in the Division Series.
            let pairs = [(0, 7), (3, 4), (2, 5), (1, 6)]
            return pairs.enumerated().map { idx, p in
                Series(id: "\(prefix)WC-\(idx)", roundName: "\(prefix) Wild Card Series", bestOf: 3,
                       high: t[p.0], low: t[p.1], highSeed: p.0 + 1, lowSeed: p.1 + 1)
            }
        }
        alWildCard = wildCardRound(al, prefix: "AL")
        nlWildCard = wildCardRound(nl, prefix: "NL")
        for (i, t) in al.enumerated() { seeds[t.id] = i + 1 }
        for (i, t) in nl.enumerated() { seeds[t.id] = i + 1 }
    }

    /// The series that will be simulated on the next click, if any.
    var nextSeriesID: String? { nextSlot()?.id }

    var isComplete: Bool { worldSeries?.winner != nil }

    /// Simulate the next pending series. Returns the champion if the World Series just finished.
    mutating func simulateNext() -> SimTeam? {
        guard var series = nextSlot() else { return nil }
        SimEngine.simSeries(&series)
        store(series)
        advanceWinners()
        if series.id == "WS", let champ = series.winner { return champ }
        return nil
    }

    private func nextSlot() -> Series? {
        for s in alWildCard + nlWildCard where s.winner == nil { return s }
        for s in (alDivision + nlDivision).compactMap({ $0 }) where s.winner == nil { return s }
        if let s = alChampionship, s.winner == nil { return s }
        if let s = nlChampionship, s.winner == nil { return s }
        if let s = worldSeries, s.winner == nil { return s }
        return nil
    }

    private mutating func store(_ series: Series) {
        if let i = alWildCard.firstIndex(where: { $0.id == series.id }) { alWildCard[i] = series; return }
        if let i = nlWildCard.firstIndex(where: { $0.id == series.id }) { nlWildCard[i] = series; return }
        if let i = alDivision.firstIndex(where: { $0?.id == series.id }) { alDivision[i] = series; return }
        if let i = nlDivision.firstIndex(where: { $0?.id == series.id }) { nlDivision[i] = series; return }
        if alChampionship?.id == series.id { alChampionship = series; return }
        if nlChampionship?.id == series.id { nlChampionship = series; return }
        if worldSeries?.id == series.id { worldSeries = series }
    }

    private mutating func advanceWinners() {
        func makeSeries(id: String, round: String, bestOf: Int, _ a: SimTeam, _ b: SimTeam) -> Series {
            let sa = seeds[a.id] ?? 9, sb = seeds[b.id] ?? 9
            let high = sa <= sb ? a : b
            let low = sa <= sb ? b : a
            return Series(id: id, roundName: round, bestOf: bestOf, high: high, low: low,
                          highSeed: min(sa, sb), lowSeed: max(sa, sb))
        }
        for (prefix, wc, division) in [("AL", alWildCard, alDivision), ("NL", nlWildCard, nlDivision)] {
            var newDivision = division
            for pair in 0..<2 {
                if newDivision[pair] == nil,
                   let w1 = wc[pair * 2].winner, let w2 = wc[pair * 2 + 1].winner {
                    let round = "\(prefix) Division Series"
                    newDivision[pair] = makeSeries(id: "\(prefix)DS-\(pair)", round: round, bestOf: 5, w1, w2)
                }
            }
            if prefix == "AL" { alDivision = newDivision } else { nlDivision = newDivision }
        }
        if alChampionship == nil, let a = alDivision[0]?.winner, let b = alDivision[1]?.winner {
            alChampionship = makeSeries(id: "ALCS", round: "AL Championship Series", bestOf: 7, a, b)
        }
        if nlChampionship == nil, let a = nlDivision[0]?.winner, let b = nlDivision[1]?.winner {
            nlChampionship = makeSeries(id: "NLCS", round: "NL Championship Series", bestOf: 7, a, b)
        }
        if worldSeries == nil, let al = alChampionship?.winner, let nl = nlChampionship?.winner {
            var s = Series(id: "WS", roundName: "World Series", bestOf: 7, high: al, low: nl,
                           highSeed: seeds[al.id] ?? 1, lowSeed: seeds[nl.id] ?? 1)
            if (seeds[nl.id] ?? 9) < (seeds[al.id] ?? 9) {
                s = Series(id: "WS", roundName: "World Series", bestOf: 7, high: nl, low: al,
                           highSeed: seeds[nl.id] ?? 1, lowSeed: seeds[al.id] ?? 1)
            }
            worldSeries = s
        }
    }
}
