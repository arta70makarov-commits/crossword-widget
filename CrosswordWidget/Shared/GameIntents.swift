import AppIntents
import Foundation

// These intents are compiled into both the app target and the widget extension
// target, as recommended by Apple. In the widget they run inside the extension
// process, update the shared state, and WidgetKit reloads the timeline afterwards.

struct EnterLetterIntent: AppIntent {
    static var title: LocalizedStringResource = "Ввести букву"

    @Parameter(title: "Буква")
    var letter: String

    init() {}

    init(letter: String) {
        self.letter = letter
    }

    func perform() async throws -> some IntentResult {
        GameStore.enterLetter(letter)
        return .result()
    }
}

struct BackspaceIntent: AppIntent {
    static var title: LocalizedStringResource = "Стереть букву"

    init() {}

    func perform() async throws -> some IntentResult {
        GameStore.backspace()
        return .result()
    }
}

struct HintLetterIntent: AppIntent {
    static var title: LocalizedStringResource = "Подсказать букву"

    init() {}

    func perform() async throws -> some IntentResult {
        GameStore.revealLetter()
        return .result()
    }
}

struct SelectCellIntent: AppIntent {
    static var title: LocalizedStringResource = "Выбрать клетку"

    @Parameter(title: "Клетка")
    var index: Int

    init() {}

    init(index: Int) {
        self.index = index
    }

    func perform() async throws -> some IntentResult {
        GameStore.selectCell(index)
        return .result()
    }
}

struct SetDirectionIntent: AppIntent {
    static var title: LocalizedStringResource = "Выбрать слово"

    @Parameter(title: "Направление")
    var direction: String

    init() {}

    init(direction: String) {
        self.direction = direction
    }

    func perform() async throws -> some IntentResult {
        GameStore.setDirection(direction)
        return .result()
    }
}

struct NextPuzzleIntent: AppIntent {
    static var title: LocalizedStringResource = "Следующий кроссворд"

    init() {}

    func perform() async throws -> some IntentResult {
        GameStore.nextPuzzle()
        return .result()
    }
}
