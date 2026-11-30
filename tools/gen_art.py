#!/usr/bin/env python3
"""Genera el arte provisional de MicroFarmer.

Cada sprite se dibuja en 16x16 con la paleta fija y se escala x2 (vecino
mas cercano) a 32x32. Para usar arte propio basta con reemplazar los PNG de
assets/sprites/ conservando los nombres.
"""
import os
import random
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from palette import PALETTE  # noqa: E402

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sprites")
N = 16


def blank():
    return [["." for _ in range(N)] for _ in range(N)]


def from_ascii(rows):
    assert len(rows) == N, f"se esperaban {N} filas, hay {len(rows)}"
    grid = []
    for r in rows:
        assert len(r) == N, f"fila de largo {len(r)}: {r!r}"
        grid.append(list(r))
    return grid


def put(grid, x, y, c):
    if 0 <= x < N and 0 <= y < N:
        grid[y][x] = c


def save(name, grid):
    img = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    for y in range(N):
        for x in range(N):
            c = grid[y][x]
            if c != ".":
                img.putpixel((x, y), PALETTE[c] + (255,))
    img = img.resize((32, 32), Image.NEAREST)
    img.save(os.path.join(OUT, name + ".png"))


# ---------------------------------------------------------------- gato
CAT_HEAD = [
    "................",
    "..K........K....",
    "..KK......KK....",
    "..KKKKKKKKKK....",
    ".KKKKKKKKKKKK...",
    ".KKEEKKKKEEKK...",
    ".KKEKKKKKKEKK...",
    ".KKKKKKrrKKKK...",
    "..KKKKKKKKKK....",
    "..RRRRRRRRRR....",
]


def cat_frame(kind, i):
    g = blank()
    bob = 1 if (kind == "walk" and i % 2 == 1) else 0
    for y, row in enumerate(CAT_HEAD):
        for x, c in enumerate(row):
            if c != ".":
                put(g, x, y + bob, c)
    # bufanda: cola colgando, mueve segun el cuadro
    sway = {0: 0, 1: 1, 2: 0, 3: -1}[i] if kind == "walk" else (1 if i in (1, 2) else 0)
    for x in range(2, 12):
        put(g, x, 10 + bob, "R")
    put(g, 3, 10 + bob, "r")
    put(g, 8, 10 + bob, "r")
    put(g, 11 + sway, 10 + bob, "R")
    put(g, 12 + sway, 10 + bob, "R")
    put(g, 12 + sway, 11 + bob, "R")
    put(g, 12 + sway, 12 + bob, "r")
    # cuerpo
    for y in range(11, 14):
        for x in range(3, 11):
            put(g, x, y + bob, "K")
    put(g, 4, 12 + bob, "k")
    put(g, 9, 12 + bob, "k")
    # cola del gato
    put(g, 11, 13 + bob, "K")
    put(g, 12, 12 + bob, "K") if kind == "idle" and i % 2 else put(g, 12, 13 + bob, "K")
    # patas
    if kind == "idle":
        legs = [(3, 4), (8, 9)]
        for a, b in legs:
            for y in (14, 15):
                put(g, a, y, "K")
                put(g, b, y, "K")
    else:
        step = i % 4
        left = [(3, 4), (3, 4), (4, 5), (3, 4)][step]
        right = [(8, 9), (9, 10), (8, 9), (7, 8)][step]
        for xs in (left, right):
            for x in xs:
                put(g, x, 14, "K")
        lift = 1 if step in (1, 3) else 0
        for x in left:
            put(g, x, 15 - lift, "K")
        for x in right:
            put(g, x, 15 - (1 - lift), "K")
    return g


# --------------------------------------------------------------- tiles
def tile_grass(rng):
    g = blank()
    for y in range(N):
        for x in range(N):
            g[y][x] = "G"
    for _ in range(14):
        put(g, rng.randrange(N), rng.randrange(N), "g")
    for _ in range(3):
        x, y = rng.randrange(1, N - 1), rng.randrange(1, N - 1)
        put(g, x, y, "g")
        put(g, x, y - 1, "g")
    return g


def tile_dirt(rng):
    g = blank()
    for y in range(N):
        for x in range(N):
            g[y][x] = "D"
    for _ in range(16):
        put(g, rng.randrange(N), rng.randrange(N), "d")
    return g


def tile_tilled(rng):
    g = tile_dirt(rng)
    for y in (3, 7, 11, 15):
        for x in range(N):
            put(g, x, y, "d")
    for y in (2, 6, 10, 14):
        for x in range(0, N, 3):
            put(g, x, y, "D")
    return g


def tile_path(rng):
    g = tile_dirt(rng)
    for _ in range(5):
        x, y = rng.randrange(1, N - 2), rng.randrange(1, N - 2)
        put(g, x, y, "S")
        put(g, x + 1, y, "S")
    return g


def tile_fence_h(_):
    g = blank()
    for x in range(N):
        put(g, x, 6, "W")
        put(g, x, 7, "W")
        put(g, x, 8, "w")
        put(g, x, 10, "W")
        put(g, x, 11, "W")
        put(g, x, 12, "w")
    for px in (1, 7, 13):
        for y in range(3, 15):
            put(g, px, y, "W")
            put(g, px + 1, y, "w")
        put(g, px, 3, "W")
    return g


def tile_fence_v(_):
    g = blank()
    for y in range(N):
        for x in (6, 7):
            put(g, x, y, "W")
        put(g, 8, y, "w")
        for x in (10, 11):
            put(g, x, y, "W")
        put(g, 12, y, "w")
    for y in (1, 8):
        for x in range(4, 13):
            put(g, x, y, "W")
            put(g, x, y + 1, "w")
    return g


def tile_gate(_):
    g = blank()
    for y in range(2, 15):
        put(g, 1, y, "W")
        put(g, 2, y, "w")
        put(g, 13, y, "W")
        put(g, 14, y, "w")
    for x in range(1, 15):
        put(g, x, 2, "W")
        put(g, x, 3, "w")
    for x in range(3, 13):
        put(g, x, 8, "W")
        put(g, x, 9, "w")
    for y in range(4, 15):
        put(g, 7, y, "w")
    put(g, 10, 6, "Y")
    return g


# ------------------------------------------------------------- cultivos
CROP_COLOR = {"carrot": "O", "potato": "Y", "pumpkin": "O", "beet": "P", "corn": "Y"}


def crop_frame(kind, stage):
    g = blank()
    if stage == 0:
        for x in (6, 7, 8, 9):
            put(g, x, 12, "d")
        put(g, 7, 11, "D")
        put(g, 8, 11, "D")
        return g
    height = {1: 3, 2: 6, 3: 8}[stage]
    base = 13
    for y in range(base - height, base):
        put(g, 8, y, "g")
    leaf_rows = {1: [(11, 1)], 2: [(10, 2), (8, 1)], 3: [(9, 3), (7, 2)]}[stage]
    for y, w in leaf_rows:
        for d in range(1, w + 1):
            put(g, 8 - d, y, "G")
            put(g, 8 + d, y - 1, "G")
    if stage == 3:
        c = CROP_COLOR[kind]
        if kind == "carrot":
            for y in (12, 13, 14):
                put(g, 8, y, c)
            put(g, 7, 12, c)
            put(g, 9, 12, c)
        elif kind == "potato":
            for x in (6, 7, 9, 10):
                put(g, x, 6, "H")
            for x in (7, 9):
                put(g, x, 13, "D")
        elif kind == "pumpkin":
            for y in range(10, 14):
                for x in range(5, 12):
                    put(g, x, y, c)
            put(g, 8, 9, "g")
            put(g, 7, 11, "r")
            put(g, 9, 11, "r")
        elif kind == "beet":
            for y in range(11, 14):
                for x in (7, 8, 9):
                    put(g, x, y, c)
            put(g, 8, 14, "P")
        elif kind == "corn":
            for y in (5, 6, 7, 8):
                put(g, 9, y, c)
                put(g, 10, y, c)
            put(g, 9, 4, "G")
    return g


# ------------------------------------------------------------ enemigos
ENEMIES = {
    "slime": [
        "................",
        "................",
        "................",
        "................",
        "......PPPP......",
        "....PPPPPPPP....",
        "...PPPPPPPPPP...",
        "..PPPEEPPEEPPP..",
        "..PPPEKPPKEPPP..",
        "..PPPPPPPPPPPP..",
        "..PPPPPPPPPPPP..",
        ".PPPPPPPPPPPPPP.",
        ".PPPPPPPPPPPPPP.",
        "..KKKKKKKKKKKK..",
        "................",
        "................",
    ],
    "wolf": [
        "................",
        "...S.......S....",
        "...SS.....SS....",
        "...SSSSSSSSS....",
        "..SSSSSSSSSSS...",
        "..SSEKSSSEKSS...",
        "..SSSSSSSSSSS...",
        "...SSSKKKSSS....",
        "....SSKKKSS.....",
        "...SSSSSSSSSS...",
        "..SSSSSSSSSSSS..",
        "..SSSSSSSSSSSSS.",
        "..SS.SS..SS.SS..",
        "..SS.SS..SS.SS..",
        "..KK.KK..KK.KK..",
        "................",
    ],
    "mushroom": [
        "................",
        "................",
        "....RRRRRRRR....",
        "...RRHHRRRRRR...",
        "..RRRHHRRRHHRR..",
        ".RRRRRRRRRHHRRR.",
        ".RRRRRRRRRRRRRR.",
        "..RRRRRRRRRRRR..",
        "......HHHH......",
        ".....HEHHEH.....",
        ".....HKHHKH.....",
        ".....HHHHHH.....",
        ".....HHHHHH.....",
        "....HHH..HHH....",
        "................",
        "................",
    ],
    "scorpion": [
        "................",
        "..........OO....",
        ".........O..O...",
        ".........O..O...",
        "..........O.O...",
        "...OOOOOO..OO...",
        "..OOOOOOOOO.....",
        ".OOEKOOOOOOO....",
        ".OOOOOOOOOOO....",
        "OO.OOOOOOOO.....",
        "O..O.O.O.O......",
        "...O.O.O.O......",
        "................",
        "................",
        "................",
        "................",
    ],
    "ember": [
        "................",
        ".......Y........",
        "......YOY.......",
        ".....YOOOY......",
        "....YOOOOOY.....",
        "...YOOYYOOOY....",
        "...YOYYYYOOY....",
        "..YOOEKYYKEOY...",
        "..YOOOYYYYOOY...",
        "..YOOOOYYOOOY...",
        "...YOOOOOOOY....",
        "...YYOOOOOYY....",
        "....YYYYYYY.....",
        ".....K...K......",
        "................",
        "................",
    ],
}

# --------------------------------------------------------------- objetos
ITEMS = {
    "shell": [
        "................", "................", "................", "................",
        "................", "....RRRRRR......", "...RRRRRRRR.....", "...RRRRRRRR.....",
        "...RRRRRRRR.....", "...YYYYYYYY.....", "...YYYYYYYY.....", "................",
        "................", "................", "................", "................",
    ],
    "wood": [
        "................", "................", "................", "................",
        "................", "..WWWWWWWWWW....", ".WwWWWWWWWWwW...", ".wDWWWWWWWWDw...",
        ".WwWWWWWWWWwW...", "..wwwwwwwwww....", "................", "................",
        "................", "................", "................", "................",
    ],
    "stone": [
        "................", "................", "................", "................",
        "................", "................", "....SSSSSS......", "...SSSSHSSS.....",
        "..SSSSSSSSSS....", "..SSSSSSSSSSS...", "...dddddddd.....", "................",
        "................", "................", "................", "................",
    ],
    "herb": [
        "................", "................", "................", "................",
        "......G.........", ".....GGG..G.....", "....GGGGGGG.....", ".....gGGGg......",
        "......gGg.......", "......ggg.......", "......g.........", "................",
        "................", "................", "................", "................",
    ],
    "crystal": [
        "................", "................", "................", "................",
        "......P.........", ".....PHP........", ".....PPP........", "....PPHPP.......",
        "....PPPPP.......", "....PPPPP.......", ".....PPP........", "................",
        "................", "................", "................", "................",
    ],
}


OBSTACLES = {
    "obstacle_rock": [
        "................", "................", "................", "................",
        "......SSSS......", "....SSSSHHS.....", "...SSSSSSHSSS...", "..SSSSSSSSSSSS..",
        ".SSSSSSSSSSSSSS.", ".SSSSSSSSSSSSdS.", ".SSSSSSSSSSSdd..", "..SSSSSSSSSddd..",
        "...dddddddddd...", "................", "................", "................",
    ],
    "obstacle_tree": [
        "................", "....ggggggg.....", "...gggGggggg....", "..gggGGgggggg...",
        "..ggggggggGgg...", ".ggggggggggggg..", ".gggGgggggggggg.", "..ggggggGgggg...",
        "...gggggggggg...", ".....gggggg.....", ".......WW.......", ".......Ww.......",
        ".......Ww.......", "......WWww......", "................", "................",
    ],
}


def pellet():
    g = blank()
    for x, y in [(7, 7), (8, 7), (7, 8), (8, 8)]:
        put(g, x, y, "Y")
    put(g, 7, 7, "H")
    return g


def save_big(name, rows):
    """Sprite de 32x32 de rejilla, escalado x2 a 64x64 (casa)."""
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != ".":
                img.putpixel((x, y), PALETTE[c] + (255,))
    img.resize((64, 64), Image.NEAREST).save(os.path.join(OUT, name + ".png"))


def house():
    g = [["."] * 32 for _ in range(32)]

    def p(x, y, c):
        if 0 <= x < 32 and 0 <= y < 32:
            g[y][x] = c

    for y in range(3, 14):  # tejado
        half = 5 + int((y - 3) * 1.1)
        for x in range(16 - half, 16 + half):
            p(x, y, "r" if (y % 3 == 0) else "R")
    for y in range(1, 8):  # chimenea
        for x in (22, 23, 24):
            p(x, y, "S")
    for y in range(14, 31):  # paredes
        for x in range(4, 28):
            p(x, y, "w" if x % 5 == 0 else "W")
    for x in range(4, 28):
        p(x, 30, "d")
    for y in range(21, 31):  # puerta
        for x in range(13, 19):
            p(x, y, "d" if x in (13, 18) or y == 21 else "w")
    p(17, 26, "Y")
    for wx in (6, 21):  # ventanas
        for y in range(18, 23):
            for x in range(wx, wx + 5):
                p(x, y, "d" if x in (wx, wx + 4) or y in (18, 22) else "E")
    return ["".join(r) for r in g]


def crate(lid, band):
    g = blank()
    for y in range(5, 15):
        for x in range(2, 14):
            put(g, x, y, "W")
    for x in range(2, 14):
        put(g, x, 5, lid)
        put(g, x, 6, lid)
        put(g, x, 14, "w")
    for y in range(5, 15):
        put(g, 2, y, "w")
        put(g, 13, y, "w")
        put(g, 7, y, band)
        put(g, 8, y, band)
    return g


def main():
    os.makedirs(OUT, exist_ok=True)
    rng = random.Random(7)
    for kind in ("idle", "walk"):
        for i in range(4):
            save(f"cat_{kind}_{i}", cat_frame(kind, i))
    save("tile_grass", tile_grass(rng))
    save("tile_dirt", tile_dirt(rng))
    save("tile_tilled", tile_tilled(rng))
    save("tile_path", tile_path(rng))
    save("tile_fence_h", tile_fence_h(rng))
    save("tile_fence_v", tile_fence_v(rng))
    save("tile_gate", tile_gate(rng))
    for crop in CROP_COLOR:
        for stage in range(4):
            save(f"crop_{crop}_{stage}", crop_frame(crop, stage))
    for name, rows in ENEMIES.items():
        save(f"enemy_{name}", from_ascii(rows))
    for name, rows in ITEMS.items():
        save(f"item_{name}", from_ascii(rows))
    save("fx_pellet", pellet())
    for name, rows in OBSTACLES.items():
        save(name, from_ascii(rows))
    save_big("prop_house", house())
    save("prop_box", crate("R", "r"))
    save("prop_chest", crate("w", "Y"))
    print("sprites generados en", os.path.abspath(OUT))


if __name__ == "__main__":
    main()
