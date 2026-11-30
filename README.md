# FMP_CardMatch — 4D port of the FileMaker sample 「絵合わせ」(app0133)

A 4D (v21) project port of the Claris FileMaker sample app
[絵合わせ](https://content.claris.com/jpapps/0133) — a Japanese card-matching
(concentration) game for iPad — rebuilt as a native 4D project application.

The original `.fmp12` file was unpacked with the `4dfmp12` skill tooling, its
layout and logic were read from the extracted XML/media, and the app was
rebuilt with 4D project forms, project methods and an ORDA data model.

## The app

- **Start** — title screen with the extracted logo/title artwork, best-time
  list and three difficulty buttons (EASY 3 pairs / NORMAL 5 pairs / HARD 9
  pairs), plus a card-art registration dialog.
- **Game** — the board. One form *page* per difficulty (`FORM GOTO PAGE`),
  18 card slots max, cards dealt face down from a shuffled `Choice` table
  (Fisher–Yates). Click a card (button grid overlay) to flip it; match two
  equal master cards to keep them face up; a 1-second form timer drives the
  clock and the mismatch flip-back.
- **Clear** — modal result dialog with the time and best-time update.
- **Register** — modal dialog to replace a card master's artwork via the
  picture input's Import… context menu.

## Repository layout

| Path | Contents |
|------|----------|
| `Project/` | 4D project: catalog, forms, methods, database methods |
| `Resources/images/` | artwork extracted from the `.fmp12` (cards, back, logo, title, icons) |
| `fm/` | the original FileMaker file (gitignored, upstream author's) |
| `docs/EXTRACTION.md` | how the `.fmp12` was unpacked (segment reassembly, zlib tails) |
| `docs/FINDINGS.md` | chokepoints, dead ends and findings from the port |
| `docs/shots/` | runtime screenshots captured from 4D 21.2 (verified by OCR/pixel checks) |
| `docs/ref/` | reference screenshots of the original FileMaker app (gitignored) |
| `tools/gen_forms.py` | generator for all four `.4DForm` files |
| `tools/4d*` | skill-provided validation tools (gitignored) |

## Data model (`Project/Sources/catalog.4DCatalog`)

- `Memory` — one row per difficulty: `difficultyNo`, `pairs`, `difficulty`
  (EASY/NORMAL/HARD), `playCount`, `bestSec` (longint seconds; the FileMaker
  original stored a formatted `bestTime` text — the port stores seconds and
  formats with `FormatSeconds`).
- `CardMaster` — the 9 card faces: `masterNo`, `cardPicture` (picture field).
- `Choice` — one row per board slot per round: `sortNo` (1..N = slot order),
  `masterNo`, `isMatched`, `pushed`.
- `GameLog` — one row per finished round: `difficultyNo`, `sec`, `playedAt`.

## Running

Open `Project/FMP_CardMatch.4DProject` with 4D 21.x. `onStartup` seeds the
sample data (`SeedIfNeeded`) and opens the Start screen. Headless smoke test:

```sh
tool4d --project "$PWD/Project/FMP_CardMatch.4DProject" \
  --data "$PWD/Data/FMP_CardMatch.4DD" --create-data \
  --startup-method Test_CardMatch \
  --user-param '{"report":"/tmp/report.txt"}'
```

`Test_CardMatch` runs 15 assertions (seed rows, difficulty flag sets, board
build, permutation/pair invariants, `FormatSeconds`) and writes a report;
gate on the report contents, not on the exit code.

## Verification status

- All four forms pass the 4dform schema validation (`boon`) and render with
  `fourdform`.
- All project methods pass the bundled 4D language analyzer (21R4) with zero
  diagnostics.
- Headless test: **0 failures / 15 checks**.
- Runtime captures from 4D 21.2 (LTS 100695) via the `4dcli` screenshot
  chain: Start, Game (EASY/NORMAL/HARD + a mid-game flipped pair), Clear and
  Register all verified by OCR + pixel checks — see `docs/shots/`.

## Screenshots

| Screen | Capture |
|--------|---------|
| Start | ![Start](docs/shots/start.png) |
| Game (HARD, opening board) | ![Game HARD](docs/shots/game_full.png) |
| Game (mid-game, one pair flipped) | ![Game flip](docs/shots/game_flip.png) |
| Game (EASY) | ![Game EASY](docs/shots/game_easy.png) |
| Game (NORMAL) | ![Game NORMAL](docs/shots/game_normal.png) |
| Clear | ![Clear](docs/shots/clear.png) |
| Register | ![Register](docs/shots/register.png) |
