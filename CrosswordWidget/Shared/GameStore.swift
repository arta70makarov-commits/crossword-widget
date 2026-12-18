import Foundation

// MARK: - Bundled puzzles

enum CrosswordBank {
    static let all: [Crossword] = load()

    private static func load() -> [Crossword] {
        guard let url = Bundle.main.url(forResource: "crosswords", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let puzzles = try? JSONDecoder().decode([Crossword].self, from: data),
              !puzzles.isEmpty else {
            return [fallback]
        }
        return puzzles
    }

    /// Used only if the bundled JSON is missing or cannot be decoded.
    static let fallback = Crossword(
        id: "fallback",
        title: "Мини-кроссворд",
        size: 4,
        solution: ["ТИГР", "ИГРЫ", "ГРОБ", "РАМА"],
        clues: [
            Clue(number: 1, direction: .across, row: 0, col: 0, text: "Полосатый хищник из тайги"),
            Clue(number: 5, direction: .across, row: 1, col: 0, text: "Олимпийские состязания"),
            Clue(number: 6, direction: .across, row: 2, col: 0, text: "Ящик для погребения"),
            Clue(number: 7, direction: .across, row: 3, col: 0, text: "Обрамление картины"),
            Clue(number: 1, direction: .down, row: 0, col: 0, text: "Большая кошка с полосатой шубой"),
            Clue(number: 2, direction: .down, row: 0, col: 1, text: "Занятие по правилам, например шахматы"),
            Clue(number: 3, direction: .down, row: 0, col: 2, text: "Раскат в грозовом небе"),
            Clue(number: 4, direction: .down, row: 0, col: 3, text: "Обитательница аквариума")
        ]
    )
}

// MARK: - Shared widget state (stored in the widget extension's own container)

enum GameStore {
    static let stateKey = "crossword.widget.gameState.v2"

    /// Everything the widget remembers between interactions: which puzzle is
    /// open and the progress for every puzzle the person has touched.
    private struct SavedGame: Codable {
        var currentPuzzleID: String
        var states: [String: GameState]
    }

    // MARK: Loading and saving

    static func freshState(puzzleIndex: Int, puzzle: Crossword) -> GameState {
        let firstClue = puzzle.clues.first(where: { $0.direction == .across }) ?? puzzle.clues.first
        let firstCell = firstClue.flatMap { puzzle.cells(for: $0).first } ?? 0
        return GameState(
            puzzleIndex: puzzleIndex,
            guesses: Array(repeating: "", count: puzzle.size * puzzle.size),
            selectedCell: firstCell,
            direction: firstClue?.direction ?? .across
        )
    }

    static func normalize(_ state: GameState, bank: [Crossword]) -> GameState {
        guard !bank.isEmpty else { return state }
        let clampedIndex = min(max(state.puzzleIndex, 0), bank.count - 1)
        let puzzle = bank[clampedIndex]
        var fixed = state
        fixed.puzzleIndex = clampedIndex

        let cellCount = puzzle.size * puzzle.size
        guard fixed.guesses.count == cellCount else {
            return freshState(puzzleIndex: clampedIndex, puzzle: puzzle)
        }

        for index in 0..<cellCount {
            let row = index / puzzle.size
            let col = index % puzzle.size
            if puzzle.isBlocked(row: row, col: col) {
                fixed.guesses[index] = ""
            } else {
                fixed.guesses[index] = String(fixed.guesses[index].prefix(1)).uppercased()
            }
        }

        let size = puzzle.size
        let isOpenCell = fixed.selectedCell >= 0
            && fixed.selectedCell < cellCount
            && !puzzle.isBlocked(row: fixed.selectedCell / size, col: fixed.selectedCell % size)
        if !isOpenCell {
            let fresh = freshState(puzzleIndex: clampedIndex, puzzle: puzzle)
            fixed.selectedCell = fresh.selectedCell
            fixed.direction = fresh.direction
        } else if puzzle.clue(at: fixed.selectedCell, direction: fixed.direction) == nil {
            if puzzle.clue(at: fixed.selectedCell, direction: .across) != nil {
                fixed.direction = .across
            } else if puzzle.clue(at: fixed.selectedCell, direction: .down) != nil {
                fixed.direction = .down
            }
        }
        return fixed
    }

    private static func loadSaved(bank: [Crossword]) -> SavedGame {
        guard let first = bank.first else {
            return SavedGame(currentPuzzleID: "", states: [:])
        }
        guard let data = UserDefaults.standard.data(forKey: stateKey),
              let decoded = try? JSONDecoder().decode(SavedGame.self, from: data) else {
            return SavedGame(
                currentPuzzleID: first.id,
                states: [first.id: freshState(puzzleIndex: 0, puzzle: first)]
            )
        }

        // Drop progress for puzzles that no longer exist and repair any state
        // that no longer matches its grid (for example after an app update).
        var cleaned = SavedGame(currentPuzzleID: decoded.currentPuzzleID, states: [:])
        for (id, storedState) in decoded.states {
            guard let index = bank.firstIndex(where: { $0.id == id }) else { continue }
            var state = storedState
            state.puzzleIndex = index
            cleaned.states[id] = normalize(state, bank: bank)
        }
        if cleaned.states[cleaned.currentPuzzleID] == nil {
            cleaned.currentPuzzleID = first.id
            if cleaned.states[first.id] == nil {
                cleaned.states[first.id] = freshState(puzzleIndex: 0, puzzle: first)
            }
        }
        return cleaned
    }

    private static func saveSaved(_ saved: SavedGame) {
        guard let data = try? JSONEncoder().encode(saved) else { return }
        UserDefaults.standard.set(data, forKey: stateKey)
    }

    static func loadState(bank: [Crossword] = CrosswordBank.all) -> GameState {
        guard let first = bank.first else {
            return freshState(puzzleIndex: 0, puzzle: CrosswordBank.fallback)
        }
        let saved = loadSaved(bank: bank)
        let index = bank.firstIndex(where: { $0.id == saved.currentPuzzleID }) ?? 0
        let puzzle = bank[index]
        var state = saved.states[puzzle.id] ?? freshState(puzzleIndex: index, puzzle: puzzle)
        state.puzzleIndex = index
        return normalize(state, bank: bank)
    }

    /// Applies `body` to the state of the currently open puzzle and saves it.
    static func update(_ body: (inout GameState, Crossword) -> Void) {
        let bank = CrosswordBank.all
        guard !bank.isEmpty else { return }
        var saved = loadSaved(bank: bank)
        guard let index = bank.firstIndex(where: { $0.id == saved.currentPuzzleID }) else { return }
        let puzzle = bank[index]
        var state = saved.states[puzzle.id] ?? freshState(puzzleIndex: index, puzzle: puzzle)
        state.puzzleIndex = index
        body(&state, puzzle)
        saved.states[puzzle.id] = state
        saveSaved(saved)
    }

    static func snapshot(bank: [Crossword] = CrosswordBank.all) -> GameSnapshot {
        let state = loadState(bank: bank)
        let puzzle = bank.isEmpty ? CrosswordBank.fallback : bank[state.puzzleIndex]
        return GameSnapshot(
            puzzle: puzzle,
            state: state,
            puzzleNumber: state.puzzleIndex + 1,
            puzzleCount: max(bank.count, 1)
        )
    }

    static func placeholderSnapshot() -> GameSnapshot {
        let bank = CrosswordBank.all
        let puzzle = bank.first ?? CrosswordBank.fallback
        return GameSnapshot(
            puzzle: puzzle,
            state: freshState(puzzleIndex: 0, puzzle: puzzle),
            puzzleNumber: 1,
            puzzleCount: max(bank.count, 1)
        )
    }

    // MARK: Progress

    static func isSolved(state: GameState, puzzle: Crossword) -> Bool {
        let total = puzzle.size * puzzle.size
        guard state.guesses.count == total else { return false }
        for index in 0..<total {
            let row = index / puzzle.size
            let col = index % puzzle.size
            if puzzle.isBlocked(row: row, col: col) { continue }
            if state.guesses[index] != puzzle.solutionLetter(at: index) {
                return false
            }
        }
        return true
    }

    static func solvedWordCount(state: GameState, puzzle: Crossword) -> Int {
        puzzle.clues.reduce(0) { partial, clue in
            partial + (puzzle.answerIsCorrect(clue, guesses: state.guesses) ? 1 : 0)
        }
    }

    // MARK: Actions (called from AppIntents)

    static func enterLetter(_ letter: String) {
        let normalized = String(letter.prefix(1)).uppercased()
        guard !normalized.isEmpty else { return }
        update { state, puzzle in
            let cell = state.selectedCell
            guard cell >= 0, cell < state.guesses.count else { return }
            let row = cell / puzzle.size
            let col = cell % puzzle.size
            guard !puzzle.isBlocked(row: row, col: col) else { return }
            state.guesses[cell] = normalized
            advanceSelection(state: &state, puzzle: puzzle, from: cell)
        }
    }

    static func backspace() {
        update { state, puzzle in
            let cell = state.selectedCell
            guard cell >= 0, cell < state.guesses.count else { return }
            if !state.guesses[cell].isEmpty {
                state.guesses[cell] = ""
                return
            }
            if let clue = puzzle.clue(at: cell, direction: state.direction) {
                let clueCells = puzzle.cells(for: clue)
                if let position = clueCells.firstIndex(of: cell), position > 0 {
                    let previousCell = clueCells[position - 1]
                    state.guesses[previousCell] = ""
                    state.selectedCell = previousCell
                }
            }
        }
    }

    static func revealLetter() {
        update { state, puzzle in
            let cell = state.selectedCell
            guard cell >= 0, cell < state.guesses.count else { return }
            let letter = puzzle.solutionLetter(at: cell)
            guard !letter.isEmpty else { return }
            state.guesses[cell] = letter
            advanceSelection(state: &state, puzzle: puzzle, from: cell)
        }
    }

    static func selectCell(_ index: Int) {
        update { state, puzzle in
            let cellCount = puzzle.size * puzzle.size
            guard index >= 0, index < cellCount else { return }
            let row = index / puzzle.size
            let col = index % puzzle.size
            guard !puzzle.isBlocked(row: row, col: col) else { return }

            let hasAcross = puzzle.clue(at: index, direction: .across) != nil
            let hasDown = puzzle.clue(at: index, direction: .down) != nil

            if state.selectedCell == index {
                // Tapping the already selected cell toggles the direction.
                if state.direction == .across, hasDown {
                    state.direction = .down
                } else if state.direction == .down, hasAcross {
                    state.direction = .across
                } else if hasAcross {
                    state.direction = .across
                } else if hasDown {
                    state.direction = .down
                }
            } else {
                state.selectedCell = index
                if puzzle.clue(at: index, direction: state.direction) == nil {
                    if hasAcross {
                        state.direction = .across
                    } else if hasDown {
                        state.direction = .down
                    }
                }
            }
        }
    }

    static func setDirection(_ rawDirection: String) {
        guard let direction = Direction(rawValue: rawDirection) else { return }
        update { state, puzzle in
            if puzzle.clue(at: state.selectedCell, direction: direction) != nil {
                state.direction = direction
            }
        }
    }

    /// Switches to the next puzzle, keeping the progress of the current one so
    /// that cycling back to it resumes where the person left off.
    static func nextPuzzle() {
        let bank = CrosswordBank.all
        guard !bank.isEmpty else { return }
        var saved = loadSaved(bank: bank)
        let currentIndex = bank.firstIndex(where: { $0.id == saved.currentPuzzleID }) ?? 0
        let nextIndex = (currentIndex + 1) % bank.count
        let nextPuzzle = bank[nextIndex]
        saved.currentPuzzleID = nextPuzzle.id
        if saved.states[nextPuzzle.id] == nil {
            saved.states[nextPuzzle.id] = freshState(puzzleIndex: nextIndex, puzzle: nextPuzzle)
        }
        saveSaved(saved)
    }

    // MARK: Cursor movement

    /// After a letter is entered, move to the next empty cell of the same word.
    /// If the word is complete, jump to the next incomplete clue in list order.
    private static func advanceSelection(state: inout GameState, puzzle: Crossword, from cell: Int) {
        let currentClue = puzzle.clue(at: cell, direction: state.direction)
        if let clue = currentClue {
            let clueCells = puzzle.cells(for: clue)
            if let position = clueCells.firstIndex(of: cell), position + 1 < clueCells.count {
                for nextCell in clueCells[(position + 1)...] where state.guesses[nextCell].isEmpty {
                    state.selectedCell = nextCell
                    state.direction = clue.direction
                    return
                }
            }
        }

        let ordered = puzzle.clues
        guard !ordered.isEmpty else { return }
        let startIndex: Int
        if let clue = currentClue, let clueIndex = ordered.firstIndex(where: { $0.id == clue.id }) {
            startIndex = clueIndex + 1
        } else {
            startIndex = 0
        }
        for offset in 0..<ordered.count {
            let candidate = ordered[(startIndex + offset) % ordered.count]
            if let emptyCell = puzzle.cells(for: candidate).first(where: { state.guesses[$0].isEmpty }) {
                state.selectedCell = emptyCell
                state.direction = candidate.direction
                return
            }
        }
    }
}
