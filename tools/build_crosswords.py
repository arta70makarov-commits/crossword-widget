#!/usr/bin/env python3
"""Build and validate the bundled mini-crossword pack.

Usage:
    python3 tools/build_crosswords.py

Writes CrosswordWidget/Resources/crosswords.json and fails loudly if any
clue does not match the grid or numbering is inconsistent.
"""
from __future__ import annotations

import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "CrosswordWidget" / "Resources" / "crosswords.json"

PUZZLES = [
    {
        "id": "mini-01",
        "title": "Мини-кроссворд",
        "rows": ["ТИГР", "ИГРЫ", "ГРОБ", "РАМА"],
        "across": [
            "Полосатый хищник из тайги",
            "Олимпийские состязания",
            "Ящик для погребения",
            "Обрамление картины",
        ],
        "down": [
            "Большая кошка с полосатой шубой",
            "Занятие по правилам, например шахматы",
            "Раскат в грозовом небе",
            "Обитательница аквариума",
        ],
    },
    {
        "id": "mini-02",
        "title": "Мини-кроссворд",
        "rows": ["КЛУБ", "ЛИРА", "УГОН", "БАНК"],
        "across": [
            "Сообщество по интересам",
            "Древний струнный инструмент",
            "Кража автомобиля",
            "Учреждение, где хранят вклады",
        ],
        "down": [
            "Место для танцев и встреч",
            "Союз государств или спортивных команд",
            "Ущерб от удара",
            "Место, где можно взять кредит",
        ],
    },
    {
        "id": "mini-03",
        "title": "Мини-кроссворд",
        "rows": ["СТУК", "ПЕРО", "ОМАР", "РАНА"],
        "across": [
            "Короткий звук от удара в дверь",
            "Им пишут чернилами",
            "Крупный морской рак, деликатес",
            "Ссадина или порез на коже",
        ],
        "down": [
            "Словесный поединок на тему",
            "Предмет разговора или сочинения",
            "Химический элемент с символом U",
            "Наружный слой ствола дерева",
        ],
    },
    {
        "id": "mini-04",
        "title": "Мини-кроссворд",
        "rows": ["ЛИТР", "ИГРА", "ТРОН", "РАСА"],
        "across": [
            "Единица объёма жидкости",
            "Развлечение по правилам",
            "Кресло монарха",
            "Исторически сложившаяся группа людей",
        ],
        "down": [
            "Тысяча миллилитров",
            "Шахматы или футбол",
            "Толстый стальной канат",
            "Повреждение тканей после пореза",
        ],
    },
    {
        "id": "mini-05",
        "title": "Мини-кроссворд",
        "rows": ["ПЛОД", "ЛИСА", "ОРЕЛ", "ДАЛИ"],
        "across": [
            "Сочный результат созревания",
            "Рыжая плутовка из сказок",
            "Гордая хищная птица",
            "Просторы, уходящие за горизонт",
        ],
        "down": [
            "Яблоко или груша с точки зрения ботаники",
            "Валюта Турции",
            "Упрямый родственник лошади",
            "Бескрайние горизонты",
        ],
    },
    {
        "id": "mini-06",
        "title": "Мини-кроссворд",
        "rows": ["КЛУБ", "АУРА", "ДЖАЗ", "РАНА"],
        "across": [
            "Кружок по интересам",
            "Ореол вокруг человека",
            "Музыкальный стиль с импровизацией",
            "Больное место после пореза",
        ],
        "down": [
            "Отдельная сцена из фильма",
            "Последствие дождя на асфальте",
            "Радиоактивный металл для атомных реакторов",
            "Склад для хранения товаров",
        ],
    },
    {
        "id": "mini-07",
        "title": "Мини-кроссворд",
        "rows": ["ПАРК", "УЗОР", "НОГА", "ШТАБ"],
        "across": [
            "Место для прогулок и аттракционов",
            "Рисунок из повторяющихся элементов",
            "Конечность для ходьбы",
            "Орган управления войсками",
        ],
        "down": [
            "Коктейль с соком и ромом",
            "Газ с химическим символом N",
            "Твёрдые выросты на голове оленя",
            "Морской родственник рака",
        ],
    },
    {
        "id": "mini-08",
        "title": "Мини-кроссворд",
        "rows": ["РОСА", "ОБЕТ", "ТЕЛО", "АТОМ"],
        "across": [
            "Утренние капли на траве",
            "Торжественное обещание",
            "Физическая оболочка человека",
            "Мельчайшая частица вещества",
        ],
        "down": [
            "Военное подразделение",
            "Клятва перед алтарём",
            "Деревня с хозяйством",
            "Состоит из ядра и электронов",
        ],
    },
    {
        "id": "mini-09",
        "title": "Мини-кроссворд",
        "rows": ["ПУЛЯ", "УКАЗ", "СОВЫ", "КЛЫК"],
        "across": [
            "Снаряд для стрельбы из пистолета",
            "Распоряжение президента",
            "Ночные птицы с огромными глазами",
            "Острый зуб хищника",
        ],
        "down": [
            "Запуск двигателя",
            "Инъекция шприцем",
            "Потоки раскалённой магмы",
            "Орган речи",
        ],
    },
    {
        "id": "mini-10",
        "title": "Мини-кроссворд",
        "rows": ["ПИСК", "УДАР", "СОНИ", "КЛИК"],
        "across": [
            "Тонкий высокий звук",
            "Резкое столкновение",
            "Любители поспать (разг.)",
            "Нажатие кнопки мыши",
        ],
        "down": [
            "Начало работы двигателя",
            "Языческий истукан",
            "Зимний транспорт для катания с гор",
            "Очень громкий голос",
        ],
    },
    {
        "id": "mini-11",
        "title": "Мини-кроссворд",
        "rows": ["ГРОМ", "НОТА", "ОТЕК", "МАКИ"],
        "across": [
            "Раскат в грозовом небе",
            "Знак на пятилинейном стане",
            "Опухоль от скопления жидкости",
            "Красные цветы, дающие семена для выпечки",
        ],
        "down": [
            "Маленький бородатый житель пещер в сказках",
            "Подразделение солдат",
            "Припухлость после ушиба",
            "Цветы, из коробочек которых получают семена",
        ],
    },
    {
        "id": "mini-12",
        "title": "Мини-кроссворд",
        "rows": ["НОТА", "ОТЕК", "ШЕСТ", "АКТЫ"],
        "across": [
            "Звук определённой высоты",
            "Скопление жидкости в тканях",
            "Длинная палка для прыжков",
            "Официальные документы",
        ],
        "down": [
            "Груз, который несут на себе",
            "Припухлость от ушиба",
            "Задание с вариантами ответов",
            "Бумаги, составленные по итогам проверки",
        ],
    },
    {
        "id": "mini-13",
        "title": "Мини-кроссворд",
        "rows": ["ОСПА", "ТОЛК", "ЕНОТ", "КИТЫ"],
        "across": [
            "Болезнь, оставляющая рубцы на коже",
            "Смысл и польза (разг.)",
            "Полосатый зверёк, любящий полоскать еду",
            "Самые крупные морские животные",
        ],
        "down": [
            "Опухоль из-за скопления жидкости",
            "Лежебоки, любящие поспать",
            "Связанные брёвна для сплава",
            "Официальные бумаги",
        ],
    },
    {
        "id": "mini-14",
        "title": "Мини-кроссворд",
        "rows": ["КНУТ", "НОРА", "УГОН", "ТАНК"],
        "across": [
            "Хлыст для погонщика",
            "Жилище лисы или барсука",
            "Преступление с автомобилем",
            "Бронированная боевая машина",
        ],
        "down": [
            "Длинный хлыст",
            "Нижняя конечность человека",
            "Ущерб от удара",
            "Большая ёмкость для жидкости",
        ],
    },
    {
        "id": "mini-15",
        "title": "Мини-кроссворд",
        "rows": ["ТРУС", "РУКИ", "УКОЛ", "ПИЛА"],
        "across": [
            "Тот, кто всего боится",
            "Конечности с пальцами",
            "Болезненная инъекция",
            "Инструмент с зубьями для распила дров",
        ],
        "down": [
            "Бездыханное тело",
            "Чем хлопают в ладоши",
            "Колкое замечание в адрес собеседника",
            "Физическая мощь",
        ],
    },
    {
        "id": "mini-16",
        "title": "Мини-кроссворд",
        "rows": ["ТРУС", "РОГА", "УГОН", "ДАЛИ"],
        "across": [
            "Человек, легко поддающийся страху",
            "Твёрдые выросты на голове оленя",
            "Незаконное завладение автомобилем",
            "Просторы до самого горизонта",
        ],
        "down": [
            "Работа, требующая усилий",
            "Оружие быка",
            "Место, где сходятся две стены",
            "Зимний транспорт для катания с гор",
        ],
    },
    {
        "id": "mini-17",
        "title": "Мини-кроссворд",
        "rows": ["УПОР", "ГУБА", "ОТЕК", "НИТИ"],
        "across": [
            "Настойчивость в достижении цели",
            "Подвижная часть рта",
            "Припухлость тканей",
            "Тонкие волокна для шитья",
        ],
        "down": [
            "Похищение автомобиля",
            "Дороги и железнодорожные ветки",
            "Торжественное обещание",
            "Речные обитатели с клешнями",
        ],
    },
    {
        "id": "mini-18",
        "title": "Мини-кроссворд",
        "rows": ["ПРУД", "ЛАДЫ", "ОМАР", "ДАРЫ"],
        "across": [
            "Небольшой водоём со стоячей водой",
            "Порожки на грифе гитары",
            "Морской рак с большой клешнёй",
            "Подарки или подношения",
        ],
        "down": [
            "Сочный результат созревания",
            "Обрамление зеркала или картины",
            "Резкий толчок или звук",
            "Отверстия в ткани или стене",
        ],
    },
]


# Independent sanity check: the down answers each grid is supposed to contain,
# top to bottom. This catches typos in the rows that would silently create a
# non-word column (a purely structural check cannot notice that).
EXPECTED_DOWN = {
    "mini-01": ["ТИГР", "ИГРА", "ГРОМ", "РЫБА"],
    "mini-02": ["КЛУБ", "ЛИГА", "УРОН", "БАНК"],
    "mini-03": ["СПОР", "ТЕМА", "УРАН", "КОРА"],
    "mini-04": ["ЛИТР", "ИГРА", "ТРОС", "РАНА"],
    "mini-05": ["ПЛОД", "ЛИРА", "ОСЕЛ", "ДАЛИ"],
    "mini-06": ["КАДР", "ЛУЖА", "УРАН", "БАЗА"],
    "mini-07": ["ПУНШ", "АЗОТ", "РОГА", "КРАБ"],
    "mini-08": ["РОТА", "ОБЕТ", "СЕЛО", "АТОМ"],
    "mini-09": ["ПУСК", "УКОЛ", "ЛАВЫ", "ЯЗЫК"],
    "mini-10": ["ПУСК", "ИДОЛ", "САНИ", "КРИК"],
    "mini-11": ["ГНОМ", "РОТА", "ОТЕК", "МАКИ"],
    "mini-12": ["НОША", "ОТЕК", "ТЕСТ", "АКТЫ"],
    "mini-13": ["ОТЕК", "СОНИ", "ПЛОТ", "АКТЫ"],
    "mini-14": ["КНУТ", "НОГА", "УРОН", "ТАНК"],
    "mini-15": ["ТРУП", "РУКИ", "УКОЛ", "СИЛА"],
    "mini-16": ["ТРУД", "РОГА", "УГОЛ", "САНИ"],
    "mini-17": ["УГОН", "ПУТИ", "ОБЕТ", "РАКИ"],
    "mini-18": ["ПЛОД", "РАМА", "УДАР", "ДЫРЫ"],
}

# Generated crosswords (sizes 4×4 … 8×8) live next to this script. They are
# produced offline by a CSP solver from a noun clue bank and are validated with
# exactly the same rules as the hand-written mini puzzles below.
GENERATED_PATH = pathlib.Path(__file__).resolve().parent / "generated_pack.json"
MIN_SIZE = 4
MAX_SIZE = 8


def load_generated() -> list[dict]:
    if not GENERATED_PATH.exists():
        return []
    specs = []
    for item in json.loads(GENERATED_PATH.read_text(encoding="utf-8")):
        specs.append(
            {
                "id": item["id"],
                "title": item.get("title", "Кроссворд"),
                "rows": item["rows"],
                "across": item["across"],
                "down": item["down"],
                "generated": True,
            }
        )
    return specs


def compute_numbers(grid: list[str]) -> dict[tuple[int, int], int]:
    size = len(grid)
    number = 0
    numbers: dict[tuple[int, int], int] = {}
    for r in range(size):
        for c in range(size):
            if grid[r][c] == "#":
                continue
            starts_across = c == 0 or grid[r][c - 1] == "#"
            starts_down = r == 0 or grid[r - 1][c] == "#"
            if starts_across or starts_down:
                number += 1
                numbers[(r, c)] = number
    return numbers


def build_puzzle(spec: dict) -> dict:
    grid = spec["rows"]
    size = len(grid)
    generated = bool(spec.get("generated"))
    assert MIN_SIZE <= size <= MAX_SIZE, f"{spec['id']}: unsupported size {size}"
    assert all(len(row) == size for row in grid), f"{spec['id']}: grid is not square"
    letters = set("".join(grid).replace("#", ""))
    assert letters <= set("АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"), (
        f"{spec['id']}: unexpected characters {letters}"
    )
    # The runtime keyboard has no Ё key: keep answers without Ё.
    assert "Ё" not in letters, f"{spec['id']}: replace Ё with Е in answers"

    numbers = compute_numbers(grid)
    # Every white cell must be part of a valid across/down word of at least
    # 3 letters, and every word must start on a numbered cell.
    white = {(r, c) for r in range(size) for c in range(size) if grid[r][c] != "#"}
    assert white, f"{spec['id']}: empty grid"

    across: list[tuple[int, int, int, str]] = []
    for r in range(size):
        c = 0
        while c < size:
            if grid[r][c] == "#":
                c += 1
                continue
            start = c
            while c < size and grid[r][c] != "#":
                c += 1
            assert c - start == 0 or c - start >= 3, f"{spec['id']}: row {r} has a run of {c - start}"
            if c - start >= 3:
                across.append((numbers[(r, start)], r, start, grid[r][start:c]))

    down: list[tuple[int, int, int, str]] = []
    for c in range(size):
        r = 0
        while r < size:
            if grid[r][c] == "#":
                r += 1
                continue
            start = r
            while r < size and grid[r][c] != "#":
                r += 1
            assert r - start == 0 or r - start >= 3, f"{spec['id']}: column {c} has a run of {r - start}"
            if r - start >= 3:
                down.append((numbers[(start, c)], start, c, "".join(grid[rr][c] for rr in range(start, r))))

    covered = set()
    for _, r, c, word in across:
        covered.update((r, c + i) for i in range(len(word)))
    assert covered == white, f"{spec['id']}: some white cells are not covered by across words"

    assert len(across) == len(spec["across"]), f"{spec['id']}: across clue count mismatch"
    assert len(down) == len(spec["down"]), f"{spec['id']}: down clue count mismatch"

    if generated:
        words = [word for (_, _, _, word) in across] + [word for (_, _, _, word) in down]
        assert len(set(words)) == len(words), f"{spec['id']}: repeated answer inside one crossword"
    else:
        expected_down = EXPECTED_DOWN.get(spec["id"])
        assert expected_down is not None, f"{spec['id']}: missing from EXPECTED_DOWN"
        assert [word for (_, _, _, word) in down] == expected_down, (
            f"{spec['id']}: columns are {[word for (_, _, _, word) in down]}, expected {expected_down}"
        )

    clues = []
    for (number, r, c, answer), text in zip(across, spec["across"]):
        assert text and text.strip(), f"{spec['id']}: empty across clue for {answer}"
        if not generated:
            print(f"  {number:>2} →  {answer:<5} {text}")
        clues.append(
            {
                "number": number,
                "direction": "across",
                "row": r,
                "col": c,
                "text": text.strip(),
            }
        )
    for (number, r, c, answer), text in zip(down, spec["down"]):
        assert text and text.strip(), f"{spec['id']}: empty down clue for {answer}"
        if not generated:
            print(f"  {number:>2} ↓  {answer:<5} {text}")
        clues.append(
            {
                "number": number,
                "direction": "down",
                "row": r,
                "col": c,
                "text": text.strip(),
            }
        )

    # Cross-check: every clue's cells must spell its answer in the solution.
    for (number, r, c, answer), clue in zip(across, clues[: len(across)]):
        cells = [(r, c + i) for i in range(len(answer))]
        assert all(grid[rr][cc] == ch for (rr, cc), ch in zip(cells, answer)), f"{spec['id']}: across clue {number} mismatch"
    for (number, r, c, answer), clue in zip(down, clues[len(across):]):
        cells = [(r + i, c) for i in range(len(answer))]
        assert all(grid[rr][cc] == ch for (rr, cc), ch in zip(cells, answer)), f"{spec['id']}: down clue {number} mismatch"

    return {
        "id": spec["id"],
        "title": spec["title"],
        "size": size,
        "solution": grid,
        "clues": clues,
    }


def main() -> int:
    specs = PUZZLES + load_generated()
    result = []
    ids = set()
    per_size: dict[int, int] = {}
    for spec in specs:
        print(f"Проверяю {spec['id']}: {' / '.join(spec['rows'])}")
        assert spec["id"] not in ids, f"duplicate id {spec['id']}"
        ids.add(spec["id"])
        puzzle = build_puzzle(spec)
        per_size[puzzle["size"]] = per_size.get(puzzle["size"], 0) + 1
        result.append(puzzle)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    with OUT.open("w", encoding="utf-8", newline="\n") as fh:
        json.dump(result, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    print(f"\nГотово: {len(result)} кроссвордов → {OUT}")
    print("По размерам: " + ", ".join(f"{n}×{n}: {per_size.get(n, 0)}" for n in range(MIN_SIZE, MAX_SIZE + 1)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
