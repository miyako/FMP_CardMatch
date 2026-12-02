#!/usr/bin/env python3
"""Generate the 4D forms for FMP_CardMatch (port of FileMaker 絵合わせ app0133).

Run from the repo root:  python3 tools/gen_forms.py
Writes Project/Sources/Forms/{Start,Game,Clear,Register}/form.4DForm.
Object methods and form methods are hand-written .4dm files.
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FORMS = os.path.join(ROOT, "Project", "Sources", "Forms")

CREAM = "#FBFAF2"
INK = "#4A4034"
MUTED = "#8A8070"
LINE = "#D8D2C0"

# card grid geometry: cell 110x92, gap 10, card area top 120
CELL_W, CELL_H, GAP, AREA_TOP, FORM_W = 110, 92, 10, 120, 760
LAYOUTS = {  # difficultyNo -> (cols, rows, pairs)
    1: (3, 2, 3),
    2: (5, 2, 5),
    3: (6, 3, 9),
}


def area(cols, rows):
    w = cols * CELL_W + (cols - 1) * GAP
    h = rows * CELL_H + (rows - 1) * GAP
    left = (FORM_W - w) // 2
    return left, AREA_TOP, w, h


def positions(cols, rows):
    left0, top0, _, _ = area(cols, rows)
    out = []
    for i in range(cols * rows):
        row, col = divmod(i, cols)
        out.append((left0 + col * (CELL_W + GAP), top0 + row * (CELL_H + GAP)))
    return out


def base_form(title, w, h, events, page_objects):
    return {
        "$4d": {"version": "1", "kind": "form"},
        "windowSizingX": "fixed",
        "windowSizingY": "fixed",
        "windowMinWidth": w,
        "windowMinHeight": h,
        "windowMaxWidth": w,
        "windowMaxHeight": h,
        "rightMargin": 0,
        "bottomMargin": 0,
        "events": events,
        "windowTitle": title,
        "destination": "detailScreen",
        # light-only design: without this pin the form follows the system
        # appearance and native widgets (buttons, dropdowns, uncoloured text)
        # render dark-appearance on top of the light fills on a dark desktop
        "colorScheme": "light",
        "method": "method.4dm",
        "pages": [{"objects": {}}, {"objects": page_objects}],
    }


def write_form(name, form):
    d = os.path.join(FORMS, name)
    os.makedirs(os.path.join(d, "ObjectMethods"), exist_ok=True)
    with open(os.path.join(d, "form.4DForm"), "w", encoding="utf-8") as fh:
        json.dump(form, fh, ensure_ascii=False, indent=1)
        fh.write("\n")
    print("wrote", d)


# ---------------------------------------------------------------- Start form
start_objects = {
    "bgRect": {
        "type": "rectangle", "top": 0, "left": 0, "width": FORM_W, "height": 600,
        "fill": CREAM, "stroke": CREAM, "sizingX": "grow", "sizingY": "grow",
    },
    "logo": {
        "type": "picture", "picture": "/RESOURCES/Images/logo.png",
        "pictureFormat": "scaled", "top": 24, "left": 230, "width": 300, "height": 94,
    },
    "titleArt": {
        "type": "picture", "picture": "/RESOURCES/Images/title.png",
        "pictureFormat": "scaled", "top": 140, "left": 220, "width": 320, "height": 266,
    },
    "bestText": {
        "type": "input", "dataSource": "Form.bestText", "dataSourceTypeHint": "text",
        "enterable": False, "focusable": False, "borderStyle": "none",
        "top": 540, "left": 40, "width": 680, "height": 24, "fontSize": 13,
        "textAlign": "center", "stroke": MUTED,
    },
    "btnEasy": {
        "type": "button", "text": "EASY", "style": "flat",
        "top": 430, "left": 40, "width": 200, "height": 72, "fontSize": 24,
        "fontWeight": "bold", "method": "ObjectMethods/btnEasy.4dm", "events": ["onClick"],
    },
    "btnNormal": {
        "type": "button", "text": "NORMAL", "style": "flat",
        "top": 430, "left": 280, "width": 200, "height": 72, "fontSize": 24,
        "fontWeight": "bold", "method": "ObjectMethods/btnNormal.4dm", "events": ["onClick"],
    },
    "btnHard": {
        "type": "button", "text": "HARD", "style": "flat",
        "top": 430, "left": 520, "width": 200, "height": 72, "fontSize": 24,
        "fontWeight": "bold", "method": "ObjectMethods/btnHard.4dm", "events": ["onClick"],
    },
    "btnRegister": {
        "type": "button", "text": "カードの絵柄登録", "style": "flat",
        "top": 24, "left": 560, "width": 180, "height": 32, "fontSize": 13,
        "method": "ObjectMethods/btnRegister.4dm", "events": ["onClick"],
    },
}
write_form("Start", base_form("memory 絵あわせ", FORM_W, 600, ["onLoad"], start_objects))

# ----------------------------------------------------------------- Game form
# The Game screen uses one form PAGE per difficulty (FORM GOTO PAGE in
# Game_Layout) instead of moving objects at runtime: OBJECT SET COORDINATES
# during On Load corrupted the whole form render on 4D 21.2 (the form height
# blew up to ~12.5k px and almost nothing painted). Page 0 holds the shared
# chrome shown on every page.
game_shared = {
    "bgRect": {
        "type": "rectangle", "top": 0, "left": 0, "width": FORM_W, "height": 620,
        "fill": CREAM, "stroke": CREAM, "sizingX": "grow", "sizingY": "grow",
    },
    "logo": {
        "type": "picture", "picture": "/RESOURCES/Images/logo.png",
        "pictureFormat": "scaled", "top": 16, "left": 20, "width": 180, "height": 56,
    },
    "timerText": {
        "type": "input", "dataSource": "Form.timerText", "dataSourceTypeHint": "text",
        "enterable": False, "focusable": False, "borderStyle": "none",
        "top": 24, "left": 620, "width": 120, "height": 40, "fontSize": 26,
        "fontWeight": "bold", "textAlign": "right", "stroke": INK,
    },
    "messageText": {
        "type": "input", "dataSource": "Form.messageText", "dataSourceTypeHint": "text",
        "enterable": False, "focusable": False, "borderStyle": "none",
        "top": 28, "left": 230, "width": 380, "height": 32, "fontSize": 18,
        "textAlign": "center", "stroke": "#C0392B",
    },
    "btnBack": {
        "type": "button", "text": "もどる", "style": "flat",
        "top": 566, "left": 20, "width": 120, "height": 40, "fontSize": 15,
        "method": "ObjectMethods/btnBack.4dm", "events": ["onClick"],
    },
    "btnRestart": {
        "type": "button", "text": "はじめから", "style": "flat",
        "top": 566, "left": 620, "width": 120, "height": 40, "fontSize": 15,
        "method": "ObjectMethods/btnRestart.4dm", "events": ["onClick"],
    },
}


def game_page(difficulty):
    cols, rows, _pairs = LAYOUTS[difficulty]
    page = {"objects": {}}
    for slot in range(cols * rows):
        l, t = positions(cols, rows)[slot]
        page["objects"]["cardBg%d" % (slot + 1)] = {
            "type": "rectangle", "top": t, "left": l, "width": CELL_W, "height": CELL_H,
            # #FEFEFE, not #FFFFFF: the 21.2 runtime paints a pure-white
            # rectangle fill as transparent (the dark-mode window shows through)
            "fill": "#FEFEFE", "stroke": LINE, "borderRadius": 8,
        }
        page["objects"]["card%d" % (slot + 1)] = {
            "type": "input", "dataSource": "Form.card%d" % (slot + 1),
            "dataSourceTypeHint": "picture", "enterable": False, "focusable": False,
            "pictureFormat": "proportionalCenter",
            "top": t, "left": l, "width": CELL_W, "height": CELL_H,
        }
    l, t, w, h = area(cols, rows)
    page["objects"]["grid%d" % difficulty] = {
        "type": "buttonGrid", "top": t, "left": l, "width": w, "height": h,
        "rowCount": rows, "columnCount": cols, "dataSource": "Form.gridCell",
        "method": "ObjectMethods/grid.4dm", "events": ["onClick"],
    }
    return page


game_form = {
    "$4d": {"version": "1", "kind": "form"},
    "windowSizingX": "fixed",
    "windowSizingY": "fixed",
    "windowMinWidth": FORM_W,
    "windowMinHeight": 620,
    "windowMaxWidth": FORM_W,
    "windowMaxHeight": 620,
    "rightMargin": 0,
    "bottomMargin": 0,
    "events": ["onLoad", "onUnload", "onTimer"],
    "windowTitle": "絵あわせ",
    "destination": "detailScreen",
    # light-only design: see the note in base_form()
    "colorScheme": "light",
    "method": "method.4dm",
    "pages": [
        {"objects": game_shared},  # page 0: shared chrome, shown on every page
        game_page(1),              # page 1: EASY
        game_page(2),              # page 2: NORMAL
        game_page(3),              # page 3: HARD
    ],
}
write_form("Game", game_form)

# ---------------------------------------------------------------- Clear form
clear_objects = {
    "bgRect": {
        "type": "rectangle", "top": 0, "left": 0, "width": 420, "height": 280,
        "fill": CREAM, "stroke": CREAM,
    },
    "clearText": {
        "type": "text", "text": "クリア！", "top": 28, "left": 60, "width": 300,
        "height": 44, "fontSize": 28, "fontWeight": "bold", "textAlign": "center",
        "stroke": INK,
    },
    "timeText": {
        "type": "input", "dataSource": "Form.clearTime", "dataSourceTypeHint": "text",
        "enterable": False, "focusable": False, "borderStyle": "none",
        "top": 84, "left": 60, "width": 300, "height": 56, "fontSize": 44,
        "fontWeight": "bold", "textAlign": "center", "stroke": INK,
    },
    "bestText": {
        "type": "input", "dataSource": "Form.bestMessage", "dataSourceTypeHint": "text",
        "enterable": False, "focusable": False, "borderStyle": "none",
        "top": 156, "left": 40, "width": 340, "height": 28, "fontSize": 15,
        "textAlign": "center", "stroke": MUTED,
    },
    "btnOK": {
        "type": "button", "text": "OK", "style": "flat", "defaultButton": True,
        "action": "accept", "top": 204, "left": 140, "width": 140, "height": 44,
        "fontSize": 18, "fontWeight": "bold",
    },
}
write_form("Clear", base_form("クリア", 420, 280, [], clear_objects))

# ------------------------------------------------------------- Register form
register_objects = {
    "bgRect": {
        "type": "rectangle", "top": 0, "left": 0, "width": 560, "height": 430,
        "fill": CREAM, "stroke": CREAM,
    },
    "titleText": {
        "type": "text", "text": "カードの絵柄登録", "top": 20, "left": 40, "width": 480,
        "height": 32, "fontSize": 20, "fontWeight": "bold", "stroke": INK,
    },
    "lblCard": {
        "type": "text", "text": "カード", "top": 76, "left": 40, "width": 70,
        "height": 24, "fontSize": 14, "textAlign": "right", "stroke": INK,
    },
    "cardDrop": {
        "type": "dropdown", "dataSource": "Form.cardDrop", "dataSourceTypeHint": "object",
        "top": 74, "left": 120, "width": 160, "height": 26, "events": [],
    },
    "regPicture": {
        "type": "input", "dataSource": "Form.regPicture", "dataSourceTypeHint": "picture",
        "pictureFormat": "proportionalCenter",
        "top": 120, "left": 120, "width": 200, "height": 200,
    },
    "hintText": {
        "type": "text", "text": "絵柄の上で右クリック→「読み込む…」で画像を選択", "top": 330, "left": 60,
        "width": 460, "height": 22, "fontSize": 12, "stroke": MUTED,
    },
    "btnSave": {
        "type": "button", "text": "ほぞんする", "style": "flat", "defaultButton": True,
        "top": 340, "left": 340, "width": 140, "height": 36, "fontSize": 14,
        "fontWeight": "bold", "method": "ObjectMethods/btnSave.4dm", "events": ["onClick"],
    },
    "btnClose": {
        "type": "button", "text": "とじる", "style": "flat", "action": "accept",
        "top": 388, "left": 440, "width": 100, "height": 32, "fontSize": 13,
    },
}
write_form("Register", base_form("カードの絵柄登録", 560, 430, ["onLoad"], register_objects))
