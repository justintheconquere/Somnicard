# UI style

All UI components live in `scripts/ui/style.gd`; new pages use these functions directly instead of writing their own font sizes and colors.

## Text hierarchy

| Function | Size | Color | Use |
| --- | --- | --- | --- |
| `UI.title()` | 28 | Text color | Large title for a page or main card, at most one per screen |
| `UI.heading()` | 21 | Gold | Section heading |
| `UI.body()` | 19 | Text color | Body text |
| `UI.caption()` | 15 | Gray | Notes, captions, secondary information |

All of these wrap automatically.

## Color use

- Text color `TEXT`: the content itself.
- Gray `MUTED`: supporting notes.
- Gold `GOLD`: only for section headings and the single most important number in a card, not for emphasizing ordinary text.
- Green `GREEN`: only for the one main action button per screen.
- Ratings: good choice `SUCCESS` (green), acceptable (gold), diverges from advice `DANGER` (red).

## Cards

`UI.card(kind)`:

- `"hero"`: the main card of a screen (the start card on Home, "Today · 5 questions" in the Training Room).
- `"card"`: ordinary group.
- `"inset"`: content block nested inside another card, no shadow.

## Buttons and entries

- Hierarchy:
  - `UI.primary()`: main action, solid green, only one per screen.
  - `UI.secondary()` / `UI.button(label, callback, color)`: solid secondary action. Light fills (such as gold for Raise) automatically get dark text.
  - `UI.outline()`: transparent with a thin border, for Back, Collapse and Cancel.
  - `UI.link()`: text only (green), for inline entries such as "Full analysis ›".
  - `UI.icon_button(glyph, name, callback)`: square icon button drawn in code; glyphs are `pause`, `play`, `more`, `close`, `back`; `text` keeps the name for tooltips and tests.
- Sizes: any height snaps to the 44 / 50 / 58 tiers (except table action buttons at 64 and above); corner radius is always 12.
- Feel: solid buttons have a 3-pixel darker bottom edge; on press it becomes 1 pixel and the text moves down 2 pixels; when disabled they blend with the background and fade.
- Focus ring: all buttons share one gold focus ring; it shows only after keyboard or gamepad input and hides after touch or mouse click (`UI.show_focus()`).
- Table action colors: Fold is outlined; Call uses `ACTION_CALL` (bright green), Raise `ACTION_RAISE` (light gold with dark text), All-in `ACTION_ALL_IN` (red).
- `UI.entry(title, caption, callback, icon name, vertical)`: navigation entry. Icon on the left, large title plus one gray caption line on the right, and an arrow on the far right in horizontal mode. The button's `text` keeps plain "title + newline + caption" for accessibility and tests; use `set_lines()` to update the content. Text inside entries does not wrap automatically; add newline characters in the caption to break lines, and long captions end with an ellipsis; entry height grows automatically with line count and progress bar.

## Choices and switches

- Use `scripts/ui/segmented.gd` (side-by-side segmented buttons) for two or three short options instead of a dropdown. It provides the same `add_item`, `select`, `selected`, `item_selected` as a dropdown.
- Switches use `CheckButton` with `UI.switch_icon(on/off)`, placed to the right of the label so they never wrap in portrait.
- Settings still save on "Save": changes such as opponent difficulty affect the table in progress, and saving all at once ensures opponent changes are recorded only once in the hand record.

## Display size

"Appearance & Sound → Display size" works by scaling the window content: Small 590×1049, Standard 540×960, Large 510×907 logical canvas. The whole UI scales up or down; layout code does not need to know the font size. Tables have at most 6 players, so the community cards are not hidden by seats at the Large size.

## Motion

`UI.motion` controls UI motion; it follows the "Table animations" setting and is off in Battery Saver, headless tests and screenshots.

- `UI.button()` and entry rows shrink to 96% on press (`UI.press_feedback()`).
- Settings, Review, Training Room, Learning Path, Help and New Table fade in when opened (`UI.fade_in()`).
- When the pot grows or the pot is won at showdown, the pot number and the winner's seat bounce lightly (`UI.pop()`).
- Table chips: new bets slide from the seat to the bet marker, collect into the pot on the next street, and fly to the winner at the end (`table_motion.gd`). Review plays them only on step forward and autoplay; dragging, jumping and stepping back switch instantly.

## Data display

- `UI.stat(value, label, color)`: one big number with a small caption line.
- `UI.stat_row([[value, label, color?], ...])`: a row of equal-width numbers inside an inset card. Used for the Training Room overview, set summary, review history stats, Learning Path progress and key numbers on the result card.
- `UI.progress(ratio)`: thin progress bar with green fill. Entry rows can show it below the caption with `set_progress(ratio)`; hidden when the ratio is negative.
- Result tags: colored text with a matching 14% fill and 45% thin border, placed on the right of the card (the per-question result in the training set summary).
- Coach hand reading: one row per opponent, with the share of "Strong / Medium / Draw / Air" plus the three most common starting hands; before the flop it changes to "Range is concentrated in about X% of starting hands".
- Colors: profit and good choices use `SUCCESS`; losses, divergences and due reviews use `DANGER`; the most important number in each row is gold.

## Explanatory text

- Help lives in one place only, "Help & About", grouped into seven topics, each with expandable Q&A cards. "Help with play" in the table menu opens "Table & Controls" directly.
- Accuracy notes on advice are written only in "Help → Coach & Review"; other pages point there in one sentence instead of repeating the whole disclaimer.
- Style: state the conclusion first, then give an example; one answer answers one question.

## First-run onboarding

`scripts/ui/onboarding.gd`: on a fresh install, a three-page introduction shows above Home; it can be skipped, and the Back button also skips it. Finishing or skipping writes `user://onboarded`, and it never shows again; this marker file is not in preferences or backups. Existing users with hand records or preferences are treated as already onboarded at startup. Automated tests and screenshots hide it by default; screenshots can pass `--onboarding --onboarding-page=N` to view a given page.

## Icons

Icons live in `assets/icons/<name>.png`, 128×128 with a transparent background (512-pixel originals in `assets/icons/source/`). `UI.icon(name, size)` returns empty when the file is missing, so entries just show no icon; icons can therefore be added in batches. Names currently used:

| Name | Location |
| --- | --- |
| `learn`, `train`, `review` | Learning Path, Training Room and Hand Review on Home |
| `topic-preflop`, `topic-facing`, `topic-betting`, `topic-river` | The Training Room's four topics |
| `history` | Training Room practice history |
| `settings-table`, `settings-look`, `settings-coach`, `settings-opponents`, `settings-data` | Settings' five categories |
| `review-mistakes`, `lesson`, `lesson-done` | Learning Path mistake review, unfinished lesson, completed lesson |
| `help` | Question list in Help & About (fallback when a topic icon is missing) |
| `help-start`, `help-table`, `help-coach`, `help-opponents`, `help-privacy`, `help-install`, `help-about` | Help's seven topics |
| `home` | "Back to Home" in the table menu (pending generation) |

## Computer opponent avatars

`scripts/ui/seat_avatar.gd`: seats 1–8 read `xiaoxia`, `alan`, `milo`, `qinghe`, `noah`, `chengzi`, `ache`, `xingye` (.png) from `assets/art/avatars/` in order, drawn inside a ring of their theme color (44 pixels at a 2-player table, 28 pixels at multiplayer tables); the ring turns gold on that seat's turn. If the file is missing, the first letter of the name shows. Runtime images are generated from the 512-pixel originals by `tools/prepare_round3_art.py`. Prompts are in `assets/art/source/round-3-prompts.md`.
