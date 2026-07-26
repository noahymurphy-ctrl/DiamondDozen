import SwiftUI

enum Theme {
    static let accent = Color(hex: "C41E3A")            // baseball red
    static let bgTop = Color(hex: "0E1712")
    static let bgBottom = Color(hex: "16221C")
    static let card = Color.white.opacity(0.055)
    static let cardStroke = Color.white.opacity(0.09)
    static let textDim = Color.white.opacity(0.55)

    static var background: some View {
        LinearGradient(colors: [bgTop, bgBottom], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}

struct CardStyle: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.cardStroke))
    }
}

extension View {
    func card(padding: CGFloat = 16) -> some View { modifier(CardStyle(padding: padding)) }
}

/// Small colored circle with a team abbreviation — used as a "logo" everywhere.
struct TeamBadge: View {
    let team: SimTeam
    var size: CGFloat = 30

    var body: some View {
        ZStack {
            Circle()
                .fill(team.color.gradient)
                .overlay(Circle().strokeBorder(.white.opacity(0.25), lineWidth: 1))
            Text(team.abbrev)
                .font(.system(size: size * 0.3, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
    }
}

struct PositionBadge: View {
    let pos: Pos
    var body: some View {
        Text(pos.rawValue)
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .foregroundStyle(.black.opacity(0.8))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Theme.accent, in: Capsule())
    }
}

struct RatingBadge: View {
    let rating: Int
    var body: some View {
        Text("\(rating)")
            .font(.system(size: 14, weight: .heavy, design: .rounded))
            .foregroundStyle(rating >= 96 ? Theme.accent : .white.opacity(0.85))
            .frame(width: 34, height: 24)
            .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
    }
}
