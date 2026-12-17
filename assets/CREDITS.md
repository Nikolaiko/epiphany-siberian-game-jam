# Происхождение графики

Подробные сведения о генерации, референсах, запросах и обработке арта проекта находятся в [журнале стайл-теста](art/style-test/CREDITS.md).

Новый набор покрытий от 1 ноября 2026: [terrain-v3](art/style-test/terrain-v3/README.md). Генерация — встроенный OpenAI image_gen; обработка — Aseprite; палитра Resurrect 64 — Kerrie Lake.

4 ноября 2026. [Фон титульного экрана](art/backgrounds/bg_title_lake_peipus.png) создан встроенным OpenAI image_gen. Запрос — зимнее Чудское озеро без людей, рассвет слева, лес на плоском горизонте, заснеженные валуны и сухой камыш справа, свободный центр для меню. В Aseprite изображение уменьшено до 640×360 и переведено в палитру Resurrect 64 (Kerrie Lake) без дизеринга.

4 ноября 2026. [Вариант со студентом и открыткой](art/backgrounds/bg_title_myth_and_lake.png) создан встроенным OpenAI image_gen. [Запрос](art/backgrounds/bg_title_myth_and_lake_prompt.txt). В Aseprite изображение уменьшено до 640×360 и переведено в палитру Resurrect 64 без дизеринга.

4 ноября 2026. [Вариант с кромкой озера](art/backgrounds/bg_title_myth_and_shore.png) создан встроенным OpenAI image_gen на основе предыдущего кадра со студентом и открыткой. [Запрос](art/backgrounds/bg_title_myth_and_shore_prompt.txt). Обработка в Aseprite — 640×360, оттенки Resurrect 64 без дизеринга.

4 ноября 2026. [Логотип «Прозрение» и кнопки меню](ui/) отрисованы средствами Core Graphics и Core Text по утверждённому превью. Для логотипа использован Georgia Bold, для кнопок — Verdana Bold. Цвета взяты из Resurrect 64.

7 ноября 2026. [Диалоговые портреты Глеба](art/portraits/) созданы встроенным OpenAI image_gen по [кадру кофейни](art/backgrounds/bg_cafe_gleb.png) и [портрету студента](art/style-test/portrait_student_calm.png). Усмешка и задумчивость получены правкой нейтрального портрета. Обработка в Aseprite по образцу студенческих портретов — 64×64, палитра Resurrect 64, порог прозрачности 128, без дизеринга и ручной ретуши.

7 ноября 2026. [Разговор в кофейне](art/backgrounds/bg_cafe_gleb_dialogue.png) основан на [кадре с Глебом](art/backgrounds/bg_cafe_gleb.png). OpenAI image_gen изменил поворот головы студента и направление взгляда. Новый фрагмент совмещён с исходным фоном в Aseprite. Итог — 640×360, палитра Resurrect 64.

## Кнопка блокнота — 20 ноября 2026

- Файлы: `art/ui/ui_button_notebook_{active,rollover,pressed,disabled,focus}.png`.
- Источник: макет кнопки «Блокнот · Tab» в чате проекта.
- Инструмент: Aseprite 1.3.18.6, воспроизводимая пиксельная отрисовка через Lua.
- Техническое задание: компактная кнопка 128×32, тёплая бумага, тёмный контур,
  значок блокнота слева, пустая рамка клавиши справа; обычное состояние,
  наведение, нажатие, отключённое состояние и прозрачный слой фокуса.
- Палитра: Resurrect 64, Kerrie Lake; `palette/resurrect-64.gpl`.
- Обработка: целочисленные пиксели, Indexed PNG, прозрачность 0/255,
  проверка палитры и фактических размеров после экспорта.
- Текст в игровые PNG не встроен; пример надписей есть только на превью.
- Значок оригинальный, создан для проекта. Генерация нейросетью не использовалась.
- Исходник, скрипт и превью: [`art/ui/notebook_button/`](art/ui/notebook_button/).

## Интерфейс блокнота — 21 ноября 2026

- Файлы: [`art/ui/notebook/`](art/ui/notebook/) — 39 игровых PNG: обложка,
  разворот, бумажные панели, карточки, состояния вкладок, строк и кнопок,
  пять значков находок и отметки прогресса.
- Источник: согласованный в чате макет блокнота и кнопка «Блокнот · Tab».
- Инструмент: Aseprite 1.3.18.6, воспроизводимая отрисовка через Lua.
- Техническое задание: разворот 480×300 для экрана 640×360; тёмно-зелёный
  переплёт, тёплая бумага, коричневые чернила; список из пяти тезисов слева,
  выбранная запись справа; карточки 96×128, иконки 16×16; независимые
  состояния управления и прозрачные рамки фокуса. Тексты рисует Godot.
- Палитра: Resurrect 64, Kerrie Lake; `palette/resurrect-64.gpl`.
- Обработка: Indexed PNG, целочисленные края, прозрачность 0/255, проверка
  фактических размеров и палитры после экспорта. Увеличения превью — Nearest.
- Все новые формы и значки оригинальные; генерация нейросетью не использовалась.
- Исходники: `art/ui/notebook/source/`; пример сборки и обзор набора:
  `art/ui/notebook/preview/`. Превью содержат демонстрационные подписи и не
  предназначены для использования как игровые текстуры.

## Окно «Как я раньше думал» — 15 декабря 2026

[Сцена Godot](../ui/notebook_menu/sub_views/previous_thought/previous_thought.tscn) использует [портрет студента](art/portraits/portrait_student_calm.png) из [стайл-теста](art/style-test/CREDITS.md) и графику [блокнота](art/ui/notebook/) от 21 ноября. Из набора взяты бумажная панель `ui_epiphany_panel`, значок `icon_notebook_unchecked` и кнопки `ui_notebook_close` и `ui_notebook_action`. Текст из [карточек](../data/cards/) выводится шрифтом MrPixel. Цвета взяты из палитры Resurrect 64 (Kerrie Lake). Новые изображения для окна не создавались.

## Сравнение доспехов в музее — 5 декабря 2026

- [Фон с витринами](art/backgrounds/bg_museum_infantry_comparison.png) создан OpenAI image_gen по образцам кофейни и интерфейса блокнота. Запрос описывал музейные реконструкции рыцаря Ливонского ордена и новгородского воина в двух витринах. Исходник — [изображение генерации](../generated_images/exec-81aa77c9-9790-4a6e-8fe4-e9d332d707fa.png).
- Фон уменьшен до 640×360 и приведён к палитре Resurrect 64 (Kerrie Lake) без дизеринга. [Текстуры интерфейса](art/ui/infantry_comparison/) отрисованы в Core Graphics. Надписи добавлены в [макете](../docs/mockups/museum/armor-comparison.png) через Core Text шрифтом MrPixel.

### Экраны осмотра снаряжения и их интерфейс

- [Фон сравнения шлемов](art/backgrounds/bg_museum_helmet_comparison.png) создан встроенным OpenAI image_gen по [макету двух витрин](../docs/mockups/museum/armor-comparison.png). Новгородский шлем показан на деревянной подставке с открытым лицом. Сохранены [макет с описаниями](../docs/mockups/museum/helmet-comparison.png) и [макет без нижних табличек](../docs/mockups/museum/helmet-comparison-no-captions.png).
- [Фон сравнения защиты корпуса](art/backgrounds/bg_museum_body_armor_comparison.png) создан встроенным OpenAI image_gen по экрану со шлемами. В левой витрине длинная кольчуга рыцаря, в правой — возможный вариант снаряжения дружинника с наручами и пластинчатой защитой корпуса.
- Цвета Resurrect 64 (Kerrie Lake) использованы как ориентир при генерации фонов. Фоны и макеты уменьшены до 640×360 через `sips`.
- [Кнопка возврата в обычном состоянии](art/ui/infantry_comparison/ui_comparison_back_normal.png), [при наведении](art/ui/infantry_comparison/ui_comparison_back_hover.png) и [при нажатии](art/ui/infantry_comparison/ui_comparison_back_pressed.png), а также [лупа](art/ui/infantry_comparison/ui_comparison_magnifier.png) отрисованы попиксельно через Python в палитре Resurrect 64. Кнопки — 88×26, лупа — 32×32. Все текстуры сохранены в PNG с прозрачностью.

13 декабря 2026. [Фон сравнения копий](art/backgrounds/bg_museum_spear_comparison.png) и [фон сравнения щитов](art/backgrounds/bg_museum_shield_comparison.png) созданы встроенным OpenAI image_gen. Раскладка повторяет [экран со шлемами](art/backgrounds/bg_museum_helmet_comparison.png), а экспонаты основаны на [фигурах из общей витрины](art/backgrounds/bg_museum_infantry_comparison.png). В запросах заданы два похожих копья с деревянными древками и железными наконечниками, треугольный щит рыцаря и красный каплевидный щит новгородца. Нижняя часть обоих фонов оставлена под игровой текст. В Aseprite фоны уменьшены до 640×360 и переведены в палитру Resurrect 64 (Kerrie Lake) без дизеринга.

13 декабря 2026. [Фон «Верхняя одежда»](art/backgrounds/bg_museum_clothing_comparison.png) создан встроенным OpenAI image_gen по [экрану со щитами](art/backgrounds/bg_museum_shield_comparison.png) и [общему виду витрин](art/backgrounds/bg_museum_infantry_comparison.png). Запрос описывал разложенные в витринах предметы одежды рыцаря: светлое сюрко без рукавов с чёрным крестом и широкий орденский плащ с застёжкой. Нижняя часть оставлена под игровой текст. В Aseprite фон уменьшен до 640×360 и переведён в палитру Resurrect 64 (Kerrie Lake) без дизеринга.

## Читальный зал архива — 16 декабря 2026

[Встреча у входа](art/backgrounds/bg_archive_entrance.png) открывает диалог. Кадр создан встроенным OpenAI image_gen по [запросу](art/backgrounds/bg_archive_entrance_prompt.txt) с опорой на следующий кадр с летописью. В Aseprite фон уменьшен до 640×360 методом ближайшего соседа и переведён в индексированную палитру Resurrect 64 (Kerrie Lake) без дизеринга. Ручной ретуши не было.

[Фон диалога студента с Лидией Марковной](art/backgrounds/bg_archive_dialogue.png) создан встроенным OpenAI image_gen. Образ студента взят из [сцены у входа в музей](art/backgrounds/bg_museum_entrance.png). По [запросу](art/backgrounds/bg_archive_dialogue_prompt.txt) архивариус показывает студенту разворот Новгородской первой летописи под зелёной лампой. В Aseprite фон уменьшен до 640×360 методом ближайшего соседа и переведён в индексированную палитру Resurrect 64 (Kerrie Lake) без дизеринга. Ручной ретуши не было.

### Портреты Лидии Марковны

[Строгий портрет](art/portraits/portrait_lidia_strict.png) создан встроенным OpenAI image_gen по кадру встречи у входа. Для [ироничного выражения](art/portraits/portrait_lidia_smirk.png) использован тот же портрет с изменённой мимикой. Оба [запроса](art/portraits/portrait_lidia_prompts.txt) сохранены. В Aseprite через Lua портреты уменьшены до 64×64 и переведены в палитру Resurrect 64 (Kerrie Lake) с прозрачным фоном. Контур, очки, серьга и черты лица доработаны по пикселям. Положение головы и плеч совпадает.

### Поиск слов в летописи — 16 декабря 2026

[Набор из 20 игровых PNG](art/ui/archive_word_search/README.md) и две панели StyleBoxTexture собраны по [макету поиска](art/ui/archive_word_search/preview/word_search_layout.png). Фон раскрытой книги создан встроенным OpenAI image_gen по [кадру читального зала](art/backgrounds/bg_archive_dialogue.png) и [запросу](art/ui/archive_word_search/source/bg_archive_chronicle_prompt.txt). В Aseprite фон уменьшен до 640×360 и переведён в Resurrect 64 (Kerrie Lake) без дизеринга. Рамка, клетки, полосы, орнамент, отметки, указатель и шкала нарисованы попиксельно в Aseprite через [Lua](art/ui/archive_word_search/source/generate.lua). В превью использованы MrPixel и демонстрационный шрифт из набора блокнота. В игровых PNG надписей нет.
