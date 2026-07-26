import SwiftUI

struct TeamBuilderView: View {
    @Environment(AppState.self) private var state
    @State private var search = ""
    @State private var selectedSlot = 0

    private var slot: RosterSlot { RosterSlots.all[selectedSlot] }

    private var pool: [Legend] {
        LegendsData.all.filter { $0.pos == slot.pos }
    }

    private var filtered: [Legend] {
        pool.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }
    }

    /// A legend already occupies a *different* slot (relevant for the two SP slots).
    private func usedElsewhere(_ legend: Legend) -> Bool {
        for (i, l) in state.lineup.enumerated() where i != selectedSlot {
            if l == legend { return true }
        }
        return false
    }

    var body: some View {
        HStack(spacing: 0) {
            playerList
            Divider().overlay(Theme.cardStroke)
            rosterPanel
                .frame(width: 360)
        }
    }

    // MARK: - Left: player pool

    private var playerList: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "baseball.fill")
                    .font(.title)
                    .foregroundStyle(Theme.accent)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Build Your Diamond Dozen")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    Text("Pick 12 from the greatest players ever, 15 deep at every spot")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textDim)
                }
            }

            HStack(spacing: 10) {
                HStack(spacing: 6) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Theme.textDim)
                    TextField("Search players", text: $search)
                        .textFieldStyle(.plain)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 9))
                .frame(maxWidth: 260)
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(RosterSlots.all.enumerated()), id: \.offset) { idx, s in
                        let selected = selectedSlot == idx
                        let filled = state.lineup[idx] != nil
                        Button {
                            withAnimation(.snappy) { selectedSlot = idx }
                        } label: {
                            VStack(spacing: 2) {
                                Text(s.id)
                                    .font(.system(size: 12, weight: .bold, design: .rounded))
                                if filled {
                                    Circle().fill(Theme.accent).frame(width: 4, height: 4)
                                } else {
                                    Circle().fill(.clear).frame(width: 4, height: 4)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(selected ? Theme.accent : .white.opacity(0.07), in: Capsule())
                        .foregroundStyle(selected ? .black : .white)
                    }
                }
            }

            Text(slot.label)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.textDim)

            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 235), spacing: 12)], spacing: 12) {
                    ForEach(filtered) { legend in
                        PlayerCard(legend: legend,
                                   isSelected: state.lineup[selectedSlot] == legend,
                                   isDisabled: usedElsewhere(legend)) {
                            toggle(legend)
                        }
                    }
                }
                .padding(.bottom, 20)
            }
        }
        .padding(24)
    }

    private func toggle(_ legend: Legend) {
        withAnimation(.snappy) {
            if state.lineup[selectedSlot] == legend {
                state.lineup[selectedSlot] = nil
            } else {
                state.lineup[selectedSlot] = legend
            }
        }
    }

    // MARK: - Right: roster

    private var rosterPanel: some View {
        @Bindable var state = state
        return VStack(alignment: .leading, spacing: 16) {
            Text("Your Roster")
                .font(.system(size: 19, weight: .bold, design: .rounded))

            TextField("Team name", text: $state.teamName)
                .textFieldStyle(.plain)
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .padding(10)
                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 9))

            Picker("League", selection: $state.teamLeague) {
                ForEach(League.allCases) { Text($0.fullName).tag($0) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            ScrollView {
                VStack(spacing: 6) {
                    ForEach(Array(RosterSlots.all.enumerated()), id: \.offset) { idx, s in
                        if let legend = state.lineup[idx] {
                            rosterRow(slot: s, legend: legend, idx: idx)
                        } else {
                            emptySlot(s, idx: idx)
                        }
                    }
                }
            }
            .frame(maxHeight: 360)

            if state.isLineupComplete {
                let s = state.lineupStrength
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Team Strength")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.textDim)
                        Spacer()
                        Text(String(format: "%+.1f run diff/gm", s))
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(Theme.accent)
                    }
                    ProgressView(value: min(max(s, 0), 20), total: 20)
                        .tint(Theme.accent)
                    Text(s > 11 ? "All-time juggernaut — the league doesn't stand a chance."
                         : s > 7 ? "World Series favorite from opening day."
                         : "Contender — but October is unforgiving.")
                        .font(.caption)
                        .foregroundStyle(Theme.textDim)
                }
                .card(padding: 12)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            Spacer()

            Button {
                state.startSeason()
            } label: {
                Label("Start the Season", systemImage: "play.fill")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.accent)
            .foregroundStyle(.white)
            .disabled(!state.isLineupComplete)
        }
        .padding(22)
        .background(.black.opacity(0.22))
    }

    private func rosterRow(slot s: RosterSlot, legend: Legend, idx: Int) -> some View {
        Button {
            withAnimation(.snappy) { selectedSlot = idx }
        } label: {
            HStack(spacing: 10) {
                Text(s.id)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.black.opacity(0.8))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Theme.accent, in: Capsule())
                Text(legend.name)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .foregroundStyle(.white)
                Spacer()
                RatingBadge(rating: legend.rating)
                Button {
                    withAnimation(.snappy) { state.lineup[idx] = nil }
                } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.textDim)
                }
                .buttonStyle(.plain)
            }
        }
        .buttonStyle(.plain)
        .padding(10)
        .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
    }

    private func emptySlot(_ s: RosterSlot, idx: Int) -> some View {
        Button {
            withAnimation(.snappy) { selectedSlot = idx }
        } label: {
            HStack {
                Text(s.id)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.textDim)
                    .frame(width: 26, alignment: .leading)
                Image(systemName: "person.fill.badge.plus").foregroundStyle(Theme.textDim)
                Text("Pick a \(s.label.lowercased())")
                    .font(.system(size: 13, design: .rounded))
                    .foregroundStyle(Theme.textDim)
                Spacer()
            }
        }
        .buttonStyle(.plain)
        .padding(12)
        .background(selectedSlot == idx ? Theme.accent.opacity(0.1) : .white.opacity(0.02),
                    in: RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(selectedSlot == idx ? Theme.accent.opacity(0.6) : Theme.cardStroke,
                              style: StrokeStyle(lineWidth: 1, dash: [5]))
        )
    }
}

struct PlayerCard: View {
    let legend: Legend
    let isSelected: Bool
    let isDisabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().fill(
                        isSelected ? Theme.accent.gradient : Color.white.opacity(0.09).gradient)
                    Text(legend.initials)
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundStyle(isSelected ? .black : .white)
                }
                .frame(width: 42, height: 42)

                VStack(alignment: .leading, spacing: 3) {
                    Text(legend.name)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .lineLimit(1)
                    Text(legend.accolade)
                        .font(.system(size: 10.5))
                        .foregroundStyle(Theme.textDim)
                        .lineLimit(1)
                    HStack(spacing: 6) {
                        PositionBadge(pos: legend.pos)
                        Text(legend.era)
                            .font(.system(size: 10))
                            .foregroundStyle(Theme.textDim)
                    }
                }
                Spacer()
                RatingBadge(rating: legend.rating)
            }
            .padding(12)
            .background(
                isSelected ? Theme.accent.opacity(0.14) : Theme.card,
                in: RoundedRectangle(cornerRadius: 13))
            .overlay(
                RoundedRectangle(cornerRadius: 13)
                    .strokeBorder(isSelected ? Theme.accent.opacity(0.7) : Theme.cardStroke))
            .opacity(isDisabled ? 0.4 : 1)
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}
