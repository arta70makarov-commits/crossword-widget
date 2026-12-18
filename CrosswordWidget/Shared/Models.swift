import Foundation

// MARK: - Crossword model

enum Direction: String, Codable, CaseIterable {
    case across
    case down
}

struct Clue: Codable, Identifiable, Equatable {
    let number: Int
    let direction: Direction
    let row: Int
    let col: Int
    let text: String

    var id: String { "\(number)-\(direction.rawValue)-\(row)-\(col)" }
}

struct Crossword: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let size: Int
    /// Rows of the solved grid. "#" marks a blocked cell; answers use uppercase Cyrillic without Ё.
    let solution: [String]
    let clues: [Clue]
}

extension Crossword {
    func isBlocked(row: Int, col: Int) -> Bool {
        guard row >= 0, row < size, col >= 0, col < size else { return true }
        let rowCharacters = Array(solution[row])
        guard col < rowCharacters.count else { return true }
        return rowCharacters[col] == "#"
    }

    /// Solution letter for a linear cell index (row * size + col), or "" for a blocked cell.
    func solutionLetter(at index: Int) -> String {
        guard index >= 0, index < size * size else { return "" }
        let row = index / size
        let col = index % size
        let rowCharacters = Array(solution[row])
        guard col < rowCharacters.count else { return "" }
        let character = rowCharacters[col]
        return character == "#" ? "" : String(character)
    }

    /// Cell indices belonging to a clue, in reading order.
    func cells(for clue: Clue) -> [Int] {
        var result: [Int] = []
        var row = clue.row
        var col = clue.col
        while row >= 0, row < size, col >= 0, col < size, !isBlocked(row: row, col: col) {
            result.append(row * size + col)
            switch clue.direction {
            case .across:
                col += 1
            case .down:
                row += 1
            }
        }
        return result
    }

    /// The clue that contains `cell` in the requested direction, if any.
    func clue(at cell: Int, direction: Direction) -> Clue? {
        guard cell >= 0, cell < size * size else { return nil }
        let row = cell / size
        let col = cell % size
        guard !isBlocked(row: row, col: col) else { return nil }

        var startRow = row
        var startCol = col
        switch direction {
        case .across:
            while startCol > 0, !isBlocked(row: row, col: startCol - 1) {
                startCol -= 1
            }
        case .down:
            while startRow > 0, !isBlocked(row: startRow - 1, col: col) {
                startRow -= 1
            }
        }

        return clues.first { clue in
            clue.direction == direction && clue.row == startRow && clue.col == startCol
        }
    }

    /// The number shown in the top-left corner of a cell, if a word starts there.
    func startNumber(at index: Int) -> Int? {
        guard index >= 0, index < size * size else { return nil }
        let row = index / size
        let col = index % size
        return clues.first { $0.row == row && $0.col == col }?.number
    }

    func answerIsCorrect(_ clue: Clue, guesses: [String]) -> Bool {
        let clueCells = cells(for: clue)
        guard !clueCells.isEmpty else { return false }
        return clueCells.allSatisfy { index in
            index < guesses.count && guesses[index] == solutionLetter(at: index)
        }
    }
}

// MARK: - Game state

struct GameState: Codable, Equatable {
    var puzzleIndex: Int
    /// One entry per grid cell. Empty string means "not filled in".
    var guesses: [String]
    var selectedCell: Int
    var direction: Direction
}

struct GameSnapshot {
    let puzzle: Crossword
    let state: GameState
    let puzzleNumber: Int
    let puzzleCount: Int
}
