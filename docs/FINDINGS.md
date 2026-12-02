# Findings, chokepoints and dead ends (4D 21.2 port of app0133)

Everything below was observed on this port, on macOS (dark mode), with
4D 21.2 LTS build 100695 and the tool4d/4dform tooling bundled with the
`miyako/skills` 4D skills (analyzer build 21R4 / 100224).

## 4D language (21R4 analyzer vs the 21.2 runtime)

| Tried | Result | Fix |
|-------|--------|-----|
| `PICTURE FROM FILE(path)` as a function | "Syntax error" on the 21R4 analyzer | `READ PICTURE FILE(path; var)` — the statement form works everywhere |
| `READ PICTURE FILE(path; Form.backPic)` | runtime error — the target must be a variable | read into a local `Picture`, then `Form.backPic:=$pic` |
| `Random($i-1)` | "too many parameters" — `Random` takes no limit on 21R4 | `Mod(Random; $i)` |
| `trace("...")` | "too many parameters" | `ALERT(...)` (or remove) |
| `collection.swap()` | does not exist | manual temp swap |
| calling a `Function` block of the *same* project method | "Syntax error" | helpers must be separate project methods |
| `Register_ShowCard()` called from a *form* method while the method lived in `Forms/.../ObjectMethods` | "Syntax error" — analyzer cannot resolve it | move the helper to `Project/Sources/Methods/` |

## 4D forms

- **`pages[0]` must be a real page.** `"pages": [{"objects": {}}, …]` — an
  empty `null` page 0 fails `fourdform` ("Page 0 must contain an objects
  map…"). Page 0 is the *shared background* page: objects there show on every
  page (used for the Game screen's chrome).
- **Pure white `#FFFFFF` rectangle fills render as transparent at runtime**
  (21.2, dark mode): the dark window shows through. `fourdform` renders them
  fine, which hides the bug until a runtime capture. `#FEFEFE` paints.
  A red `#FF0000` rectangle on the *same form* painted normally, so it is the
  white value, not rectangles in general.
- **`OBJECT SET COORDINATES` during `On Load` corrupts the whole form render**
  (21.2): the form's capture height blew up to ~12.5k px and almost nothing
  painted — both in a live window capture and in `FORM SCREENSHOT` of the
  live form. One call on one object was enough. The command's signature
  (`left; top; right; bottom` corner coordinates) is correct per the docs;
  the corruption is in calling it at On Load time. Fix: **bake every layout
  into form pages** and switch with `FORM GOTO PAGE` (which works fine in
  On Load). This is also the more idiomatic 4D pattern for per-difficulty
  layouts.
- **Pin `colorScheme: "light"` on every form of a light-only design.** The
  first dark-mode desktop run showed dark system buttons (and dark default
  text) sitting on the hardcoded cream fills: with the form-level
  `colorScheme` unset the form follows the system appearance, so native
  widgets style themselves for dark mode on top of the light design. With
  `"colorScheme": "light"` on all four forms the same buttons render as
  light faces with dark labels (Start button band: 38k dark px → 2.3k,
  measured on captures before/after).
- **`cornerStyle` / `borderStyle` / `lineWidth` / `cornerRadius` are not
  rectangle JSON keys** — the documented key is `borderRadius` (plus
  `strokeWidth`). The schema tolerated the invented keys; the runtime did
  not benefit from them.
- **Static `picture` objects show only `picture` (a path or `var:name`)** —
  a `dataSource` on them validates but is ignored and renders empty. Runtime
  pictures need a picture-type *input* (`dataSourceTypeHint: "picture"`,
  `enterable: false`, `pictureFormat: "proportionalCenter"`).
- **Picture input with `enterable: true`** gains the Import… context menu —
  used for the card-art registration screen instead of a `Select document`
  dance.
- **buttonGrid** is a transparent overlay: cells are numbered row-major from
  1, the value lands in its data source (`Form.gridCell` here). With one grid
  per difficulty page, the clicked cell number *is* the slot number.
- **`SET TIMER(60)` = 1-second ticks** (ticks are 1/60 s), `SET TIMER(0)`
  stops; the form must declare the `onTimer` event.
- Runtime `visibility: "hidden"` in the form JSON hides an object until code
  shows it — fine, but with per-page layouts it became unnecessary.

## Application architecture

- The `4dstartup` hub pattern works well: `Start` method does
  `CALL WORKER(1; Current method name; {})`, checks `WINDOW LIST` for an
  existing window, `SET MENU BAR(1)`, `Open form window(…; Plain form window; …)`,
  then a non-blocking `DIALOG("Start"; $params; *)` so modal children
  (Clear, Register) can open on top with a blocking `DIALOG` +
  `CLOSE WINDOW`. `CANCEL` ends the current dialog and returns to Start.
- Storing `bestSec` (integer seconds) instead of a formatted `bestTime` text
  keeps comparisons trivial; format only at display time (`FormatSeconds`).

## Tooling

- `fourdform form.4DForm -o out.png` — fast static preview; **does not run
  methods or apply runtime data**, so it cannot catch the runtime-only bugs
  above (it rendered the broken forms perfectly).
- `tool4d-lsp-stdio validate --project <ABSOLUTE .4DProject path> <files>` —
  relative `--project` requires `--workspace`; use absolute paths.
- Headless test gate on the **report file contents**, not the exit code.
- The 21R4 analyzer accepts code the 21.2 GUI compiler/runtime then trips
  over at runtime (see the language table) — validate with both.

## Runtime captures on a busy shared desktop

- **macOS TCC blocks 4D launched against a project in `~/Downloads`** — the
  instance starts, never opens a window, never touches the data file and
  eventually dies, with an "4D would like to access files in your Documents
  folder" prompt pending. Running from a copy under `/tmp` (not TCC-protected)
  works immediately. If windows must appear for a capture, copy the project.
- **`$!` after `… &` in a `bash -c` is the subshell, not 4D** — checking
  windows for that PID reports "no windows" while the real 4D child is fine.
  Resolve the real PID with `pgrep -f "MacOS/4D"` or `pgrep -P $subshell`.
- **`FORM SCREENSHOT` of a live form can return a wrong-size image**
  (760×12536, mostly black, real content in the top 620 px). The window-id
  capture (`screencapture -x -o -l<windowid>`) returned the true 1520×1296
  (Retina) buffer. Crop or prefer the window capture; with the screen locked,
  window captures fail but `FORM SCREENSHOT` still works.
- `--user-param "Form:Page:/out.png"` segments survive `:`-splitting verbatim
  (no macOS path mangling), verified by dumping the raw param and the parsed
  segments headlessly.
- Never `killall`/`pkill` on a shared desktop — kill only literal PIDs of
  instances you started, matched by project path.

## Dead ends

- obj003 from the `.fmp12` is unrecoverable (no complete segment set).
- Runtime per-object geometry for the three difficulties (superseded by the
  page-per-difficulty design).
- `Select document`-based card registration (superseded by the enterable
  picture input's Import… menu).
