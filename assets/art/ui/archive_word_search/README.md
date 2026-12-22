# Архив · Поиск слов в летописи

[Начало](preview/word_search_initial.png) · [Выделение ×2](preview/word_search_layout_2x.png) · [Итог](preview/word_search_result.png) · [Обзор деталей](preview/word_search_asset_sheet_2x.png) · [Манифест](manifest.json)

![Поиск двух слов и выделение третьего](preview/word_search_layout.png)

Макет рассчитан на **640×360**. [Фон раскрытой книги](../../backgrounds/bg_archive_chronicle.png) лежит в `res://assets/art/backgrounds/`, остальные 19 игровых PNG — в подпапках `res://assets/art/ui/archive_word_search/`. В них нет надписей. Текст выводят узлы Godot со шрифтом [MrPixel.ttf](../../../fonts/MrPixel.ttf). В папке `preview/` лежат только примеры сборки.

## 1. Собери экран в Godot

Для сборки подойдёт отдельная сцена с корнем `Control`. Можно поставить её рядом с [прототипом](../../../../minigames/letters_minigame/letter_mini_game.tscn) и сначала воспроизвести статичный кадр. У прототипа клетки 60×60 и список шириной 400 px. При сборке по этому макету создай элементы с размерами из таблиц ниже.

```text
ArchiveWordSearch (Control, Full Rect)
├── Book (TextureRect)
├── ChronicleTitle (Label)
├── ChronicleOrnament (TextureRect)
├── Frame (TextureRect)
├── Board (Control)
│   ├── Cells (GridContainer, 36 × TextureRect)
│   ├── FoundBands (Control, по одному Panel на слово)
│   ├── Selection (Panel)
│   └── Letters (GridContainer, 36 × Label)
├── MouseIcon (TextureRect)
├── Hint (Label)
├── ListTitle (Label)
├── ListOrnament (TextureRect)
├── Words (VBoxContainer, 7 × WordRow)
│   └── WordRow (Control)
│       ├── Mark (TextureRect)
│       ├── Word (Label)
│       ├── Strike (TextureRect)
│       └── Divider (TextureRect)
├── Progress (HBoxContainer, 7 × TextureRect)
└── Counter (Label)
```

- У корня выбери `Layout → Full Rect` и `Texture Filter → Nearest`. Базовый размер проекта уже 640×360. Масштаб узлов оставь (1, 1).
- Для прямых детей корня используй якоря `Top Left`. В таблице координаты указаны в пикселях от левого верхнего угла экрана. Внутри контейнеров размер задавай через `Custom Minimum Size`.
- У декоративных элементов и надписей выставь `Mouse → Filter = Ignore`. У `Board` оставь `Stop`. Так всю область сетки можно будет использовать для протягивания мышью. Слои `Cells`, `FoundBands`, `Letters` и их дети тоже должны пропускать мышь.
- У всех надписей выключи перенос, поставь вертикальное выравнивание по центру. Горизонтальное выравнивание по центру, кроме `Hint` и `Word`, которые выравниваются влево.

| Узел | X, Y | Размер | Ресурс или текст |
|---|---|---|---|
| Book | 0, 0 | 640×360 | `../../backgrounds/bg_archive_chronicle.png` |
| ChronicleTitle | 90, 29 | 216×26 | Летопись 1242 года |
| ChronicleOrnament | 106, 55 | 185×9 | `panels/ui_archive_ornament.png` |
| Frame | 97, 67 | 203×203 | `panels/ui_archive_grid_frame.png` |
| Board | 102, 72 | 192×192 | Сетка 6×6 |
| MouseIcon | 110, 282 | 16×16 | `icons/icon_archive_mouse.png` |
| Hint | 135, 279 | 170×20 | Выделяй слова мышью |
| ListTitle | 335, 29 | 216×26 | Список слов |
| ListOrnament | 351, 55 | 185×9 | `panels/ui_archive_ornament.png` |
| Words | 363, 71 | 161×189 | Семь строк по 27 px |
| Progress | 391, 266 | 102×6 | Семь сегментов |
| Counter | 335, 279 | 216×20 | Найдено 0 из 7 |

### Шрифт и цвета

В `Theme Overrides → Fonts → Font` укажи `res://assets/fonts/MrPixel.ttf`. Размеры задай в `Font Sizes → Font Size`. У шрифта при 16 px высота строки в Godot составляет 26 px, при 12 px — 20 px.

| Элемент | Размер шрифта | Цвет |
|---|---|---|
| Оба заголовка | 16 | `#6e2727` |
| Буква на бумаге и на золотом выделении | 16 | `#2e222f` |
| Буква на зелёной полосе | 16 | `#fdcbb0` |
| Слово в списке | 16 | Обычное `#2e222f`, найденное `#165a4c`, отсутствующее `#9e4539` |
| Подсказка с мышью | 12 | `#2e222f` |
| Счётчик и итоговая подпись | 12 | `#374e4a` и `#6e2727` соответственно |

## 2. Разложи клетки и буквы

1. Установи `Cells`, `FoundBands` и `Letters` в `Full Rect` относительно `Board`. У обоих `GridContainer` задай `Columns = 6`. В `Theme Overrides → Constants` выставь `H Separation = 0` и `V Separation = 0`.
2. В `Cells` добавь 36 узлов `TextureRect` размером 32×32 с `cells/ui_archive_cell_normal.png`. Верхняя и левая линии нарисованы на клетках. Правую и нижнюю границы замыкает `Frame`, который выступает за сетку на 5–6 px.
3. В `Letters` добавь 36 узлов `Label` с минимальным размером 32×32. В каждом одна буква. Порядок в обоих контейнерах одинаковый, слева направо и сверху вниз.
4. Для проверки скопируй раскладку из примера. Каждая строка соответствует шести надписям.

```text
А Л Ё Д У Р
С Е Ч А З П
В И Т Р М О
Ч У Д Ь Е Л
О Р А Т Н К
С В И Н Ь Я
```

### Одиночная клетка

Все четыре варианта в `cells/` имеют размер 32×32. У обычной клетки суффикс `_normal`, при наведении — `_hover`. Для выделения одной буквы есть `_selected`, для одиночной найденной клетки — `_found`.

### Цельная полоса на несколько букв

Для эффекта из макета оставь под полосой обычные клетки. Добавь `Panel` поверх клеток и под буквами. Для найденных слов используй детей `FoundBands`, а для текущего выделения — `Selection`. В `Theme Overrides → Styles → Panel` назначь один из ресурсов.

| Состояние | Ресурс |
|---|---|
| Мышь ещё зажата | [ui_archive_band_selected.tres](panels/ui_archive_band_selected.tres) |
| Слово найдено | [ui_archive_band_found.tres](panels/ui_archive_band_found.tres) |

В обоих ресурсах уже заданы поля 9-slice по **4 px**. Если используешь `NinePatchRect`, назначь одноимённый PNG 27×27 и задай четыре `Patch Margin` по 4 px. Включи `Draw Center`.

Для полосы из **N** клеток длина равна **32 × N − 5**, ширина — **27**. Отступ от верхнего левого угла первой клетки равен **(3, 3)**. При движении в обратную сторону отсчитывай от самой левой или самой верхней клетки. Локальные координаты внутри `Board` для [среднего кадра](preview/word_search_layout.png) такие.

| Слово | X, Y | Размер | Слой |
|---|---|---|---|
| СЕЧА | 3, 35 | 123×27 | FoundBands |
| ПОЛК | 163, 35 | 27×123 | FoundBands |
| ЧУД, пока мышь зажата | 3, 99 | 91×27 | Selection |

Чтобы повторить скриншот, у первых четырёх букв второй строки и у четырёх букв последнего столбца со второй по пятую строку задай светлый цвет. На пересечении двух найденных слов достаточно одной буквы. Золотая полоса рисуется поверх зелёных, а буквы — поверх всех полос.

Курсор `icons/icon_archive_cursor.png` имеет размер 16×16 и активную точку (0, 0). Для статичного макета его позиция на экране (190, 188). В игре используй один указатель, системный или пользовательский.

## 3. Собери список и счётчик

У `Words` выставь `Separation = 0`. Собери одну строку `WordRow` с минимальным размером 161×27, растяни по ширине и продублируй до семи. Координаты ниже **внутри строки**.

| Узел | X, Y | Размер | Настройка |
|---|---|---|---|
| Mark | 2, 5 | 16×16 | `icons/icon_archive_empty.png` |
| Word | 32, 0 | 129×26 | MrPixel, 16 px, слева |
| Strike | 30, 13 | По ширине слова × 1 | Сначала скрыт |
| Divider | 0, 27 | 161×1 | `panels/ui_archive_line_divider.png`, скрыть у седьмой строки |

Для `Divider` оставь `Clip Contents` у строки выключенным. Для разрядки букв в `Word` создай общий `FontVariation` с `Base Font = MrPixel.ttf` и `Spacing → Glyph = 2`. У `Strike` включи `Expand Mode → Ignore Size` и `Stretch Mode → Scale`, чтобы сокращать линию под конкретное слово.

| № | Слово | Ширина зачёркивания в макете |
|---|---|---|
| 1 | СВИНЬЯ | 85 px |
| 2 | УЗМЕНЬ | 85 px |
| 3 | СЕЧА | 59 px |
| 4 | ЧУДЬ | 57 px |
| 5 | ЛЁД | 45 px |
| 6 | ПОЛК | 59 px |
| 7 | УТОНУЛИ | 101 px |

В `Progress` добавь семь узлов `TextureRect` по 12×6. У контейнера `Separation = 3`. Сегменты заполняются слева направо по количеству найденных слов. В списке меняются конкретные строки.

| Состояние | Значок в icons/ | Линия в panels/ | Сегмент в progress/ |
|---|---|---|---|
| Ещё ищем | `icon_archive_empty` | Скрыта | `ui_archive_progress_empty` |
| Нашли | `icon_archive_found` | `ui_archive_line_found` | `ui_archive_progress_found` |
| В летописи нет | `icon_archive_missing` | `ui_archive_line_missing` | `ui_archive_progress_missing` |

## 4. Сверь три состояния

- [В начале](preview/word_search_initial.png) все клетки обычные, полосы скрыты, внизу «Найдено 0 из 7».
- [Во время поиска](preview/word_search_layout.png) отмечены строки 3 и 6, заполнены первые два сегмента. Выделение «ЧУД» пока не засчитано.
- [В финале](preview/word_search_result.png) шесть слов зелёные. У «УТОНУЛИ» красный крестик и зачёркивание, последний сегмент красный. В этом варианте макета `Counter` меняет текст на «УТОНУЛИ: в летописи нет». Сценарий описан в [разделе об архиве](../../../../docs/story.md#2-архив).

## Исходники и повторный экспорт

[manifest.json](manifest.json) содержит относительные пути, размеры, состояния и поля 9-slice. Импорт PNG в Godot — Lossless, без mipmaps. Размеры превью 640×360 и 1280×720. Увеличение целочисленное, методом ближайшего соседа.

[chronicle.aseprite](source/chronicle.aseprite) — фон без надписей. [preview_text.aseprite](source/preview_text.aseprite) — три кадра с демонстрационным текстом MrPixel. Остальные документы Aseprite сгруппированы по типам элементов и содержат теги состояний.

Из корня проекта можно повторить экспорт. Команда перезапишет фон в `assets/art/backgrounds/`, а также PNG, манифест и производные документы Aseprite в этой папке. Для постоянных изменений правь [generate.lua](source/generate.lua) или два входных документа выше. Для подписей на обзорном листе используется [демонстрационный шрифт блокнота](../notebook/source/preview_font.lua).

```sh
/Applications/Aseprite.app/Contents/MacOS/aseprite --batch \
  --script-param root="$PWD" \
  --script assets/art/ui/archive_word_search/source/generate.lua
```

После экспорта скрипт заново открывает игровые PNG, сравнивает каждый пиксель с исходником, проверяет размер, палитру Resurrect 64 и прозрачность 0/255.
