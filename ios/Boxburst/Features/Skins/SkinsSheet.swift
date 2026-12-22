import SwiftUI

/// Four cards, one per skin, each drawn with the same code as the board.
struct SkinsSheet: View {
    @Environment(AppModel.self) private var model

    private let columns = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(Copy.skinsSubtitle)
                .font(Theme.font(16, .bold))
                .foregroundStyle(Theme.white.color.opacity(0.7))
            LazyVGrid(columns: columns, spacing: 14) {
                ForEach(BlockSkin.allCases) { skin in
                    TapButton(action: { model.choose(skin) }) {
                        SkinCard(skin: skin, isChosen: skin == model.skin)
                    }
                    .accessibilityLabel(skin.title)
                    .accessibilityAddTraits(skin == model.skin ? .isSelected : [])
                }
            }
        }
    }
}

private struct SkinCard: View {
    let skin: BlockSkin
    let isChosen: Bool

    var body: some View {
        VStack(spacing: 10) {
            SkinSample(skin: skin)
            HStack(spacing: 6) {
                Text(skin.title)
                    .font(Theme.font(18))
                if isChosen {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Theme.gold.color)
                }
            }
            .foregroundStyle(Theme.white.color)
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(Theme.white.color.opacity(0.08), in: RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .strokeBorder(isChosen ? Theme.gold.color : Color.clear, lineWidth: 3)
        }
    }
}

/// A small corner of a board in this skin.
private struct SkinSample: View {
    let skin: BlockSkin

    private let rows: [[BlockColor?]] = [
        [.red, .orange, nil],
        [.blue, .yellow, .green],
        [nil, .teal, .purple]
    ]
    private let side: CGFloat = 34

    var body: some View {
        VStack(spacing: 3) {
            ForEach(rows.indices, id: \.self) { row in
                HStack(spacing: 3) {
                    ForEach(rows[row].indices, id: \.self) { col in
                        tile(rows[row][col])
                    }
                }
            }
        }
        .padding(8)
        .background(skin.panel.color, in: RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(skin.panelGlow.color, lineWidth: 2)
        }
    }

    @ViewBuilder
    private func tile(_ color: BlockColor?) -> some View {
        if let color {
            Image(uiImage: skin.blockImage(skin.tone(color), side: side))
        } else {
            RoundedRectangle(cornerRadius: 7)
                .fill(skin.emptyCell.color)
                .frame(width: side, height: side)
        }
    }
}
