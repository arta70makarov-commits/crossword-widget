import AppIntents
import SwiftUI
import WidgetKit

private enum Palette {
    static let paper = Color(red: 0.976, green: 0.961, blue: 0.925)
    static let paperDeep = Color(red: 0.937, green: 0.910, blue: 0.851)
    static let ink = Color(red: 0.106, green: 0.125, blue: 0.169)
    static let accent = Color(red: 0.145, green: 0.388, blue: 0.922)
    static let success = Color(red: 0.086, green: 0.569, blue: 0.318)
    static let cellEmpty = Color.white.opacity(0.94)
}

struct CrosswordWidgetView: View {
    let entry: CrosswordEntry

    private static let keyboardRows: [[String]] = [
        ["А", "Б", "В", "Г", "Д", "Е", "Ж", "З"],
        ["И", "Й", "К", "Л", "М", "Н", "О", "П"],
        ["Р", "С", "Т", "У", "Ф", "Х", "Ц", "Ч"],
        ["Ш", "Щ", "Ъ", "Ы", "Ь", "Э", "Ю", "Я"]
    ]

    private var puzzle: Crossword { entry.snapshot.puzzle }
    private var state: GameState { entry.snapshot.state }

    private var isSolved: Bool {
        GameStore.isSolved(state: state, puzzle: puzzle)
    }

    private var solvedWordCount: Int {
        GameStore.solvedWordCount(state: state, puzzle: puzzle)
    }

    private var activeWordCells: Set<Int> {
        guard let clue = puzzle.clue(at: state.selectedCell, direction: state.direction) else { return [] }
        return Set(puzzle.cells(for: clue))
    }

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            // 4×4 and 5×5 widgets keep the roomy original layout; 6×6 and especially
            // 7×7 / 8×8 give the grid more space by tightening chrome and keyboard.
            let gridSize = puzzle.size
            let isCompact = gridSize >= 7
            let isSix = gridSize == 6

            let horizontalPadding: CGFloat = isCompact ? 8 : 12
            let verticalPadding: CGFloat = isCompact ? 8 : 10
            let contentWidth: CGFloat = max(0, size.width - horizontalPadding * 2)
            let contentHeight: CGFloat = max(0, size.height - verticalPadding * 2)

            let rowGap: CGFloat = isCompact ? 3 : (isSix ? 4 : 5)
            let topBarHeight: CGFloat = 22
            let baseClueHeight: CGFloat = min(42, max(38, size.height * 0.108))
            let clueHeight: CGFloat = isCompact ? 32 : (isSix ? 36 : baseClueHeight)
            let keyGap: CGFloat = isCompact ? 2 : 3
            let baseKeyHeight: CGFloat = min(29, max(22, size.height * 0.071))
            let keyHeight: CGFloat = isCompact ? min(24, max(20, size.height * 0.06)) : (isSix ? 25 : baseKeyHeight)
            let keyboardHeight: CGFloat = keyHeight * 4 + keyGap * 3

            let gridCount: CGFloat = CGFloat(max(gridSize, 1))
            let cellSpacing: CGFloat = isCompact ? 1.5 : 2
            let gridSpace: CGFloat = contentHeight - topBarHeight - clueHeight - keyboardHeight - rowGap * 3
            let gridByWidth: CGFloat = (contentWidth - cellSpacing * (gridCount - 1)) / gridCount
            let gridByHeight: CGFloat = (gridSpace - cellSpacing * (gridCount - 1)) / gridCount
            let maxCell: CGFloat = gridSize <= 4 ? 52 : 48
            let minCell: CGFloat = isCompact ? 20 : 18
            let cellSize: CGFloat = max(minCell, min(gridByWidth, gridByHeight, maxCell))
            let gridSide: CGFloat = cellSize * gridCount + cellSpacing * (gridCount - 1)

            let keyWidth: CGFloat = max(18, (contentWidth - keyGap * 7) / 8)

            VStack(spacing: 0) {
                topBar
                    .frame(height: topBarHeight)

                clueBar
                    .frame(height: clueHeight)
                    .padding(.top, rowGap)

                gridView(cellSize: cellSize, spacing: cellSpacing)
                    .frame(width: gridSide, height: gridSide)
                    .padding(.top, rowGap)

                Spacer(minLength: rowGap)

                keyboardView(keyWidth: keyWidth, keyHeight: keyHeight, keyGap: keyGap)
            }
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .frame(width: size.width, height: size.height, alignment: .top)
        }
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [Palette.paper, Palette.paperDeep],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack(spacing: 5) {
            Text("№\(entry.snapshot.puzzleNumber) из \(entry.snapshot.puzzleCount)")
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer(minLength: 4)

            if isSolved {
                Text("Решено!")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(Palette.success)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Palette.success.opacity(0.14), in: Capsule())
            } else {
                Text("\(solvedWordCount)/\(puzzle.clues.count)")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(Palette.ink.opacity(0.55))
                    .lineLimit(1)
            }

            iconButton("lightbulb.fill", intent: HintLetterIntent())
            iconButton("delete.left.fill", intent: BackspaceIntent())
            iconButton("forward.end.fill", intent: NextPuzzleIntent())
        }
    }

    private func iconButton<I: AppIntent>(_ systemName: String, intent: I) -> some View {
        Button(intent: intent) {
            Image(systemName: systemName)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Palette.ink.opacity(0.85))
                .frame(width: 27, height: 22)
                .background(Palette.ink.opacity(0.08), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    // MARK: Clues

    private var clueBar: some View {
        HStack(spacing: 5) {
            clueCard(for: .across)
            clueCard(for: .down)
        }
    }

    private func clueCard(for direction: Direction) -> some View {
        let clue = puzzle.clue(at: state.selectedCell, direction: direction)
        let isActive = state.direction == direction
        let compact = puzzle.size >= 7
        let headerSize: CGFloat = compact ? 7 : 8
        let textSize: CGFloat = compact ? 8 : 9
        let horizontalInset: CGFloat = compact ? 4 : 6
        let verticalInset: CGFloat = compact ? 2 : 3
        return Group {
            if let clue = clue {
                Button(intent: SetDirectionIntent(direction: direction.rawValue)) {
                    VStack(alignment: .leading, spacing: 0.5) {
                        HStack(spacing: 3) {
                            Text("\(clue.number)")
                            Image(systemName: direction == .across ? "arrow.right" : "arrow.down")
                        }
                        .font(.system(size: headerSize, weight: .heavy, design: .rounded))
                        .foregroundStyle(isActive ? Palette.accent : Palette.ink.opacity(0.5))

                        Text(clue.text)
                            .font(.system(size: textSize, weight: isActive ? .semibold : .regular, design: .rounded))
                            .foregroundStyle(Palette.ink.opacity(isActive ? 1 : 0.6))
                            .lineLimit(2)
                            .minimumScaleFactor(0.72)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, horizontalInset)
                    .padding(.vertical, verticalInset)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .background(
                        isActive ? Palette.accent.opacity(0.16) : Palette.ink.opacity(0.055),
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(isActive ? Palette.accent.opacity(0.55) : Color.clear, lineWidth: 1)
                    )
                    .contentShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
            } else {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Palette.ink.opacity(0.04))
                    .overlay(
                        Text("—")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(Palette.ink.opacity(0.3))
                    )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: Grid

    private func gridView(cellSize: CGFloat, spacing: CGFloat) -> some View {
        let activeCells = activeWordCells
        return VStack(spacing: spacing) {
            ForEach(0..<puzzle.size, id: \.self) { row in
                HStack(spacing: spacing) {
                    ForEach(0..<puzzle.size, id: \.self) { col in
                        cellView(
                            index: row * puzzle.size + col,
                            cellSize: cellSize,
                            isSelected: state.selectedCell == row * puzzle.size + col,
                            isInActiveWord: activeCells.contains(row * puzzle.size + col)
                        )
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func cellView(index: Int, cellSize: CGFloat, isSelected: Bool, isInActiveWord: Bool) -> some View {
        let row = index / puzzle.size
        let col = index % puzzle.size
        let cellRadius: CGFloat = min(5, max(3, cellSize * 0.2))
        let isTiny = cellSize < 30
        if puzzle.isBlocked(row: row, col: col) {
            RoundedRectangle(cornerRadius: min(3, cellRadius), style: .continuous)
                .fill(Palette.ink.opacity(0.82))
                .frame(width: cellSize, height: cellSize)
        } else {
            Button(intent: SelectCellIntent(index: index)) {
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: cellRadius, style: .continuous)
                        .fill(cellFill(isSelected: isSelected, isInActiveWord: isInActiveWord))
                    RoundedRectangle(cornerRadius: cellRadius, style: .continuous)
                        .strokeBorder(
                            isSelected ? Palette.accent : Palette.ink.opacity(0.16),
                            lineWidth: isSelected ? 1.5 : 1
                        )
                    if let number = puzzle.startNumber(at: index) {
                        Text("\(number)")
                            .font(.system(size: max(5.5, cellSize * 0.23), weight: .bold, design: .rounded))
                            .foregroundStyle(isSelected ? Color.white.opacity(0.8) : Palette.ink.opacity(0.45))
                            .padding(.top, isTiny ? 1 : 2)
                            .padding(.leading, isTiny ? 1.5 : 3)
                    }
                    Text(letter(at: index))
                        .font(.system(size: cellSize * 0.54, weight: .bold, design: .rounded))
                        .foregroundStyle(isSelected ? Color.white : Palette.ink)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                        .frame(width: cellSize, height: cellSize, alignment: .center)
                }
                .frame(width: cellSize, height: cellSize)
                .contentShape(RoundedRectangle(cornerRadius: cellRadius, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    private func cellFill(isSelected: Bool, isInActiveWord: Bool) -> Color {
        if isSelected { return Palette.accent }
        if isInActiveWord { return Palette.accent.opacity(0.18) }
        return Palette.cellEmpty
    }

    private func letter(at index: Int) -> String {
        guard index >= 0, index < state.guesses.count else { return "" }
        return state.guesses[index]
    }

    // MARK: Keyboard

    private func keyboardView(keyWidth: CGFloat, keyHeight: CGFloat, keyGap: CGFloat) -> some View {
        VStack(spacing: keyGap) {
            ForEach(Self.keyboardRows, id: \.self) { row in
                HStack(spacing: keyGap) {
                    ForEach(row, id: \.self) { letter in
                        Button(intent: EnterLetterIntent(letter: letter)) {
                            Text(letter)
                                .font(.system(size: keyHeight * 0.5, weight: .semibold, design: .rounded))
                                .foregroundStyle(Palette.ink)
                                .frame(width: keyWidth, height: keyHeight)
                                .background(
                                    Palette.ink.opacity(0.09),
                                    in: RoundedRectangle(cornerRadius: 6, style: .continuous)
                                )
                                .contentShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
