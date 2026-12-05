"""Gera todos os sprites (PNG) e sons (WAV) do jogo VINGANÇA DO PATO.

Uso:  python tools/generate_assets.py
Requer Pillow (pip install pillow). Tudo é desenhado/sintetizado por código:
nenhum asset de terceiros é usado.
"""
import math
import os
import random
import struct
import wave

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(ROOT, "assets", "sprites")
AUD = os.path.join(ROOT, "assets", "audio")
os.makedirs(SPR, exist_ok=True)
os.makedirs(AUD, exist_ok=True)

# --------------------------------------------------------------------------
# Paleta
# --------------------------------------------------------------------------
T = (0, 0, 0, 0)
OUT = (30, 24, 40, 255)
WHITE = (250, 250, 245, 255)
GREEN_HEAD = (40, 150, 80, 255)
GREEN_DARK = (25, 95, 55, 255)
BEAK = (255, 190, 40, 255)
BEAK_DARK = (210, 130, 20, 255)
BODY = (165, 150, 130, 255)
BODY_DARK = (115, 100, 85, 255)
WING = (140, 115, 90, 255)
SPECULUM = (60, 90, 220, 255)
BANDANA = (225, 45, 55, 255)
GUN = (70, 72, 85, 255)
GUN_DARK = (40, 40, 50, 255)
GOLD = (255, 210, 63, 255)
SKIN = (245, 195, 155, 255)
NOSE = (235, 120, 115, 255)
MUSTACHE = (100, 55, 30, 255)
CAP = (255, 120, 30, 255)
CAP_DARK = (200, 80, 20, 255)
CAMO = (95, 115, 55, 255)
CAMO_DARK = (65, 80, 40, 255)
BOOT = (80, 50, 30, 255)
STOCK = (140, 80, 40, 255)
ORANGE = (255, 123, 46, 255)
YELLOW = (255, 225, 80, 255)
CORE = (255, 255, 230, 255)


def sheet(frames):
    w, h = frames[0].size
    img = Image.new("RGBA", (w * len(frames), h), T)
    for i, f in enumerate(frames):
        img.paste(f, (i * w, 0))
    return img


def save(frames, name):
    sheet(frames).save(os.path.join(SPR, name + ".png"))


# --------------------------------------------------------------------------
# Jogador: pato-real visto de cima, bandana vermelha e metralhadora no ombro
# --------------------------------------------------------------------------
def duck_frame(span_l, span_r, tip_y, tail_flip, head_dx=0, flash=False):
    img = Image.new("RGBA", (32, 32), T)
    d = ImageDraw.Draw(img)
    cx = 16 + head_dx
    # asas (atrás do corpo)
    for side, span in ((-1, span_l), (1, span_r)):
        root_x = 16 + side * 4
        tip_x = root_x + side * span
        poly = [(root_x, 13), (tip_x, tip_y - 2), (tip_x - side * 2, tip_y + 3), (root_x, 21)]
        d.polygon(poly, fill=WING, outline=OUT)
        # espelho azul da asa + ponta branca
        mx = root_x + side * max(2, span // 2)
        d.line([(mx, 15), (mx, 18)], fill=SPECULUM)
        d.point((tip_x - side, tip_y), fill=WHITE)
    # cauda
    d.polygon([(13, 25), (19, 25), (16, 30)], fill=BODY_DARK, outline=OUT)
    d.point((16, 29), fill=WHITE)
    # corpo
    d.ellipse([10, 10, 22, 27], fill=BODY, outline=OUT)
    d.ellipse([12, 13, 20, 24], fill=(185, 172, 152, 255))
    # cinto de munição atravessado
    for i in range(5):
        d.point((12 + i * 2, 21 - i), fill=GOLD)
    # metralhadora no ombro direito (cano apontando p/ cima)
    d.rectangle([21, 3, 23, 16], fill=GUN, outline=OUT)
    d.rectangle([21, 1, 23, 3], fill=GUN_DARK)
    d.rectangle([20, 11, 24, 15], fill=GUN_DARK)
    if flash:
        d.point([(22, 0), (21, 0), (23, 0)], fill=YELLOW)
    # pescoço branco + cabeça verde
    d.line([(cx - 3, 11), (cx + 3, 11)], fill=WHITE)
    d.ellipse([cx - 5, 2, cx + 5, 11], fill=GREEN_HEAD, outline=OUT)
    d.point([(cx - 2, 4), (cx - 1, 4)], fill=(90, 200, 120, 255))
    # bico
    d.rounded_rectangle([cx - 2, 0, cx + 2, 3], radius=1, fill=BEAK, outline=BEAK_DARK)
    # olhos bravos
    d.point([(cx - 3, 5), (cx + 3, 5)], fill=OUT)
    d.line([(cx - 4, 4), (cx - 2, 5)], fill=OUT)
    d.line([(cx + 4, 4), (cx + 2, 5)], fill=OUT)
    # bandana + pontas tremulando
    d.line([(cx - 5, 7), (cx + 5, 7)], fill=BANDANA, width=2)
    ty = 1 if tail_flip else 0
    d.line([(cx - 5, 8), (cx - 9, 11 + ty), (cx - 10, 13 - ty)], fill=BANDANA, width=1)
    d.line([(cx - 5, 9), (cx - 8, 13 - ty)], fill=BANDANA, width=1)
    return img


def make_player():
    frames = [
        duck_frame(10, 10, 7, False, flash=False),   # fly: asas para cima
        duck_frame(12, 12, 14, True),               # meio
        duck_frame(9, 9, 21, False),                # para baixo
        duck_frame(12, 12, 14, True),               # meio
        duck_frame(6, 13, 12, False, -1),           # bank_left
        duck_frame(6, 13, 16, True, -1),
    ]
    frames += [f.transpose(Image.FLIP_LEFT_RIGHT) for f in frames[4:6]]  # bank_right
    # a arma fica do lado errado quando espelha: redesenha o pato direito
    frames[6] = duck_frame(13, 6, 12, False, 1)
    frames[7] = duck_frame(13, 6, 16, True, 1)
    save(frames, "player")


# --------------------------------------------------------------------------
# Caçadores caricatos (vistos de frente, vindo de cima da tela)
# --------------------------------------------------------------------------
def hunter_face(d, x, y, mouth_open=False, angry=False, cap=CAP, cap_dark=CAP_DARK):
    """Desenha cabeça 10x10 com canto superior esquerdo em (x, y)."""
    # boné com protetor de orelha
    d.rectangle([x, y + 1, x + 9, y + 3], fill=cap, outline=OUT)
    d.rectangle([x + 1, y, x + 8, y + 1], fill=cap)
    d.rectangle([x - 1, y + 3, x + 10, y + 4], fill=cap_dark)  # aba
    d.rectangle([x - 1, y + 4, x, y + 7], fill=cap_dark)      # orelheiras
    d.rectangle([x + 9, y + 4, x + 10, y + 7], fill=cap_dark)
    # rosto
    d.rectangle([x + 1, y + 4, x + 8, y + 10], fill=SKIN, outline=OUT)
    # olhos
    d.point([(x + 3, y + 6), (x + 6, y + 6)], fill=OUT)
    if angry:
        d.line([(x + 2, y + 5), (x + 4, y + 6)], fill=OUT)
        d.line([(x + 7, y + 5), (x + 5, y + 6)], fill=OUT)
    # narigão vermelho
    d.rectangle([x + 4, y + 6, x + 5, y + 8], fill=NOSE)
    # bigodão
    d.line([(x + 2, y + 9), (x + 7, y + 9)], fill=MUSTACHE, width=1)
    d.point([(x + 1, y + 10), (x + 8, y + 10)], fill=MUSTACHE)
    if mouth_open:
        d.rectangle([x + 4, y + 10, x + 5, y + 11], fill=(120, 20, 30, 255))


def hunter_body(d, x, y, legs=0, arms_up=False):
    """Corpo com colete camuflado e espingarda. (x, y) = ombro esquerdo."""
    d.rectangle([x, y, x + 9, y + 6], fill=CAMO, outline=OUT)
    d.point([(x + 2, y + 2), (x + 6, y + 4), (x + 4, y + 1)], fill=CAMO_DARK)
    # braços
    if arms_up:
        d.line([(x, y + 1), (x - 3, y - 3)], fill=CAMO_DARK, width=2)
        d.line([(x + 9, y + 1), (x + 12, y - 3)], fill=CAMO_DARK, width=2)
        d.point([(x - 3, y - 4), (x + 12, y - 4)], fill=SKIN)
    # espingarda atravessada
    d.line([(x - 2, y + 6), (x + 11, y + 1)], fill=STOCK, width=1)
    d.line([(x + 6, y + 3), (x + 12, y + 1)], fill=GUN_DARK, width=1)
    # pernas
    l1 = 1 if legs == 1 else 0
    l2 = 1 if legs == 2 else 0
    d.line([(x + 2, y + 7), (x + 2 - l1, y + 10 - l1)], fill=BOOT, width=2)
    d.line([(x + 7, y + 7), (x + 7 + l2, y + 10 - l2)], fill=BOOT, width=2)


def make_balloonist():
    frames = []
    for f in range(4):
        img = Image.new("RGBA", (28, 40), T)
        d = ImageDraw.Draw(img)
        bob = 1 if f in (1, 2) else 0
        # balão listrado
        d.ellipse([4, bob, 23, 19 + bob], fill=(225, 60, 60, 255), outline=OUT)
        d.ellipse([10, bob + 1, 17, 18 + bob], fill=WHITE)
        d.ellipse([12, bob + 1, 15, 18 + bob], fill=(225, 60, 60, 255))
        d.point([(8, 5 + bob), (8, 6 + bob), (9, 4 + bob)], fill=(255, 170, 170, 255))
        d.polygon([(12, 19 + bob), (15, 19 + bob), (13, 21 + bob)], fill=(160, 40, 40, 255))
        # cordas
        d.line([(13, 21 + bob), (9, 25)], fill=(200, 190, 170, 255))
        d.line([(14, 21 + bob), (18, 25)], fill=(200, 190, 170, 255))
        hunter_face(d, 9, 22, mouth_open=(f % 2 == 1))
        hunter_body(d, 9, 33 - 0, legs=1 + f % 2, arms_up=False)
        frames.append(img.crop((0, 0, 28, 40)))
    save(frames, "balloonist")


def make_jetpack():
    frames = []
    for f in range(2):
        img = Image.new("RGBA", (24, 30), T)
        d = ImageDraw.Draw(img)
        # mochila a jato (atrás)
        d.rectangle([4, 10, 7, 20], fill=GUN, outline=OUT)
        d.rectangle([16, 10, 19, 20], fill=GUN, outline=OUT)
        hunter_face(d, 7, 1, mouth_open=True, angry=False)
        hunter_body(d, 7, 12, legs=1 + f, arms_up=True)
        # chamas
        fl = 6 if f == 0 else 4
        for x in (5, 17):
            d.rectangle([x, 21, x + 1, 21 + fl], fill=ORANGE)
            d.rectangle([x, 21, x + 1, 21 + fl // 2], fill=YELLOW)
        # gotinhas de suor de desespero
        d.point([(4 + f, 2), (19 - f, 3)], fill=(120, 200, 255, 255))
        frames.append(img)
    save(frames, "jetpack")


def make_blimp():
    frames = []
    for f in range(3):
        img = Image.new("RGBA", (48, 36), T)
        d = ImageDraw.Draw(img)
        # dirigível
        d.ellipse([2, 0, 45, 17], fill=(120, 130, 70, 255), outline=OUT)
        d.ellipse([6, 2, 41, 9], fill=(150, 160, 90, 255))
        d.polygon([(1, 4), (6, 8), (1, 13)], fill=(90, 100, 50, 255), outline=OUT)
        d.polygon([(46, 4), (41, 8), (46, 13)], fill=(90, 100, 50, 255), outline=OUT)
        # faixa "PATO = JANTA" estilizada (listras)
        d.rectangle([14, 10, 33, 13], fill=CAP)
        for i in range(5):
            d.point((16 + i * 4, 11), fill=WHITE)
        # gôndola
        d.rectangle([14, 17, 33, 27], fill=(120, 75, 40, 255), outline=OUT)
        # chefão com chapéu de pele
        hunter_face(d, 19, 15, mouth_open=(f == 2), angry=True,
                    cap=(130, 80, 50, 255), cap_dark=(100, 60, 35, 255))
        # canhão de cano duplo
        d.rectangle([21, 27, 22, 33], fill=GUN_DARK)
        d.rectangle([25, 27, 26, 33], fill=GUN_DARK)
        if f == 2:
            d.rectangle([20, 33, 27, 35], fill=YELLOW)
            d.point([(23, 34), (24, 34)], fill=CORE)
        # hélices
        blade = [(8, 20, 12, 21), (10, 18, 10, 23)][f % 2]
        d.line([(blade[0], blade[1]), (blade[2], blade[3])], fill=OUT, width=1)
        d.line([(blade[0] + 28, blade[1]), (blade[2] + 28, blade[3])], fill=OUT, width=1)
        d.rectangle([12, 20, 14, 21], fill=GUN)
        d.rectangle([33, 20, 35, 21], fill=GUN)
        frames.append(img)
    save(frames, "blimp")


# --------------------------------------------------------------------------
# Efeitos
# --------------------------------------------------------------------------
def star(d, x, y, r, col):
    d.polygon([(x, y - r), (x + r // 3, y - r // 3), (x + r, y), (x + r // 3, y + r // 3),
               (x, y + r), (x - r // 3, y + r // 3), (x - r, y), (x - r // 3, y - r // 3)], fill=col)


def make_poof():
    rnd = random.Random(7)
    puffs = [(rnd.uniform(0, math.tau), rnd.uniform(0.5, 1.0), rnd.uniform(0.7, 1.2)) for _ in range(7)]
    frames = []
    for i in range(8):
        img = Image.new("RGBA", (40, 40), T)
        d = ImageDraw.Draw(img)
        alpha = 255 if i < 5 else int(255 * (8 - i) / 4)
        spread = 2 + i * 1.9
        for a, k, s in puffs:
            r = (3 + i * 0.9) * s if i < 6 else (8 - i) * 3 * s
            x, y = 20 + math.cos(a) * spread * k, 20 + math.sin(a) * spread * k
            d.ellipse([x - r - 1, y - r - 1, x + r + 1, y + r + 1], fill=(150, 140, 160, alpha))
            d.ellipse([x - r, y - r, x + r, y + r], fill=(240, 238, 245, alpha))
        if i < 2:
            d.ellipse([20 - 6 - i * 3, 20 - 6 - i * 3, 20 + 6 + i * 3, 20 + 6 + i * 3], fill=YELLOW)
        if 1 <= i <= 5:
            for j in range(3):
                ang = j * math.tau / 3 + i * 0.4
                star(d, int(20 + math.cos(ang) * (8 + i * 2)), int(20 + math.sin(ang) * (8 + i * 2)), 3, YELLOW)
        frames.append(img)
    save(frames, "poof")


def make_bits():
    # pena (para quando o pato é abatido)
    img = Image.new("RGBA", (8, 8), T)
    d = ImageDraw.Draw(img)
    d.line([(1, 7), (6, 1)], fill=(200, 190, 170, 255))
    d.polygon([(2, 5), (5, 1), (7, 1), (4, 6)], fill=WHITE, outline=(200, 195, 185, 255))
    img.save(os.path.join(SPR, "feather.png"))
    # boné que voa quando o caçador é derrotado
    img = Image.new("RGBA", (12, 8), T)
    d = ImageDraw.Draw(img)
    d.rectangle([2, 1, 9, 4], fill=CAP, outline=OUT)
    d.rectangle([0, 4, 11, 5], fill=CAP_DARK)
    d.rectangle([0, 5, 1, 7], fill=CAP_DARK)
    d.rectangle([10, 5, 11, 7], fill=CAP_DARK)
    img.save(os.path.join(SPR, "hat.png"))


def make_bullets():
    frames = []
    for f in range(2):
        img = Image.new("RGBA", (4, 10), T)
        d = ImageDraw.Draw(img)
        d.rectangle([1, 2, 2, 9], fill=ORANGE if f == 0 else YELLOW)
        d.rectangle([0, 0, 3, 4], fill=YELLOW)
        d.rectangle([1, 0, 2, 3], fill=CORE)
        frames.append(img)
    save(frames, "player_bullet")
    # chumbinho de espingarda (cinza com contorno vermelho p/ ler bem na água)
    frames = []
    for f in range(2):
        img = Image.new("RGBA", (8, 8), T)
        d = ImageDraw.Draw(img)
        d.ellipse([0, 0, 7, 7], fill=(255, 60, 80, 255) if f == 0 else (255, 150, 60, 255))
        d.ellipse([1, 1, 6, 6], fill=(60, 60, 70, 255))
        d.point((2, 2), fill=(200, 200, 210, 255))
        frames.append(img)
    save(frames, "enemy_bullet")


def make_pickups():
    # pão de forma brilhando
    crust, crumb = (185, 115, 45, 255), (252, 225, 165, 255)
    frames = []
    for f in range(4):
        img = Image.new("RGBA", (12, 12), T)
        d = ImageDraw.Draw(img)
        d.rounded_rectangle([1, 1, 10, 4], radius=2, fill=crust)
        d.rectangle([1, 3, 10, 10], fill=crust, outline=OUT)
        d.rounded_rectangle([0, 0, 11, 5], radius=3, outline=OUT)
        d.rectangle([2, 3, 9, 9], fill=crumb)
        d.rounded_rectangle([1, 1, 10, 5], radius=2, fill=crumb)
        sx = [2, 5, 8, -1][f]
        if sx >= 0:
            d.point([(sx, 2), (sx + 1, 3)], fill=WHITE)
        frames.append(img)
    save(frames, "bread")
    # caixa de munição
    frames = []
    for f in range(2):
        img = Image.new("RGBA", (14, 14), T)
        d = ImageDraw.Draw(img)
        d.rectangle([0, 3, 13, 13], fill=(100, 110, 60, 255), outline=WHITE if f == 0 else OUT)
        d.rectangle([1, 4, 12, 5], fill=(80, 90, 45, 255))
        for i in range(3):
            d.rectangle([3 + i * 3, 0, 4 + i * 3, 6], fill=GOLD, outline=None)
            d.point((3 + i * 3, 0), fill=CORE)
        d.rectangle([4, 8, 9, 11], fill=YELLOW)
        frames.append(img)
    save(frames, "pickup_weapon")
    # capacete militar (escudo)
    frames = []
    for f in range(2):
        img = Image.new("RGBA", (14, 14), T)
        d = ImageDraw.Draw(img)
        d.pieslice([1, 2, 12, 16], 180, 360, fill=(80, 120, 60, 255), outline=WHITE if f == 0 else OUT)
        d.rectangle([0, 8, 13, 9], fill=(60, 90, 45, 255), outline=OUT)
        d.point([(4, 4), (5, 4), (4, 5)], fill=(150, 200, 120, 255))
        d.point([(9, 6), (7, 5)], fill=(55, 80, 40, 255))
        frames.append(img)
    save(frames, "pickup_shield")
    # bolha do escudo (capacete ativo)
    frames = []
    for f in range(2):
        img = Image.new("RGBA", (40, 40), T)
        d = ImageDraw.Draw(img)
        d.ellipse([1, 1, 38, 38], outline=(140, 230, 120, 230 if f == 0 else 150), width=2)
        d.arc([5, 5, 34, 34], 200 + f * 40, 260 + f * 40, fill=(235, 255, 225, 230), width=2)
        frames.append(img)
    save(frames, "shield")


# --------------------------------------------------------------------------
# Tiles do brejo
# --------------------------------------------------------------------------
def make_tiles():
    rnd = random.Random(3)
    water, water_d, water_l = (55, 125, 185, 255), (45, 105, 165, 255), (110, 175, 220, 255)
    grass, grass_d, grass_l = (85, 160, 70, 255), (65, 130, 55, 255), (120, 190, 90, 255)
    tiles = []

    def base(col, specks):
        t = Image.new("RGBA", (16, 16), col)
        for _ in range(12):
            t.putpixel((rnd.randrange(16), rnd.randrange(16)), rnd.choice(specks))
        return t

    tiles.append(base(water, [water_d]))                          # 0 água
    t = base(water, [water_d]); d = ImageDraw.Draw(t)              # 1 água com ondinhas
    d.arc([2, 3, 9, 7], 200, 340, fill=water_l); d.arc([7, 9, 14, 13], 200, 340, fill=water_l)
    tiles.append(t)
    t = base(water, [water_d]); d = ImageDraw.Draw(t)              # 2 vitória-régia
    d.pieslice([2, 3, 13, 13], 20, 340, fill=(70, 150, 60, 255), outline=(40, 100, 40, 255))
    d.point([(11, 5), (12, 6)], fill=(250, 150, 200, 255))
    tiles.append(t)
    tiles.append(base(grass, [grass_d, grass_l]))                 # 3 grama
    t = base(grass, [grass_d]); d = ImageDraw.Draw(t)              # 4 grama com flores
    for (x, y) in ((4, 4), (11, 9), (6, 12)):
        d.point([(x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)], fill=WHITE)
        d.point((x, y), fill=GOLD)
    tiles.append(t)
    t = base(grass, [grass_d]); d = ImageDraw.Draw(t)              # 5 taboas (juncos)
    for x in (3, 7, 11, 13):
        d.line([(x, 15), (x, 5)], fill=(60, 110, 40, 255))
        d.rectangle([x - 1, 4, x, 8], fill=(120, 75, 40, 255))
    tiles.append(t)
    tiles.append(base((215, 195, 135, 255), [(195, 175, 120, 255), (230, 215, 160, 255)]))  # 6 areia
    t = base(water, [water_d]); d = ImageDraw.Draw(t)              # 7 pato de madeira (isca!)
    d.ellipse([3, 7, 13, 12], fill=(150, 100, 60, 255), outline=OUT)
    d.ellipse([9, 4, 13, 8], fill=(40, 120, 70, 255), outline=OUT)
    d.point((14, 6), fill=BEAK)
    d.line([(4, 13), (12, 13)], fill=water_l)
    tiles.append(t)
    t = base(grass, [grass_d]); d = ImageDraw.Draw(t)              # 8 cartuchos vazios
    for (x, y, dx) in ((3, 5, 3), (9, 10, -3), (11, 3, 2)):
        d.line([(x, y), (x + dx, y + 1)], fill=(220, 50, 50, 255), width=2)
        d.point((x + dx, y + 1), fill=GOLD)
    tiles.append(t)
    t = base(water, [water_d]); d = ImageDraw.Draw(t)              # 9 pedra
    d.ellipse([3, 4, 12, 12], fill=(130, 130, 140, 255), outline=(80, 80, 90, 255))
    d.point([(6, 6), (7, 6)], fill=(180, 180, 190, 255))
    tiles.append(t)
    save(tiles, "tiles")


# --------------------------------------------------------------------------
# Áudio
# --------------------------------------------------------------------------
RATE = 22050


def write_wav(name, samples):
    with wave.open(os.path.join(AUD, name + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32000)) for s in samples))


def square(phase, duty=0.5):
    return 1.0 if (phase % 1.0) < duty else -1.0


def saw(phase):
    return 2 * (phase % 1.0) - 1


def sine(ph):
    return math.sin(ph * math.tau)


def tri(ph):
    return 4 * abs((ph % 1.0) - 0.5) - 1


def tone(f0, f1, dur, amp, wave_fn=square, decay=3.0):
    out, ph = [], 0.0
    n = int(dur * RATE)
    for i in range(n):
        t = i / n
        ph += (f0 + (f1 - f0) * t) / RATE
        out.append(wave_fn(ph) * amp * math.exp(-decay * t))
    return out


def lowpass_noise(dur, amp, c0, c1, decay, seed=1, env=None):
    rnd = random.Random(seed)
    out, y = [], 0.0
    n = int(dur * RATE)
    for i in range(n):
        t = i / n
        y += (c0 + (c1 - c0) * t) * (rnd.uniform(-1, 1) - y)
        out.append(y * amp * (env(t) if env else math.exp(-decay * t)))
    return out


def quack(dur=0.22, f0=560, f1=380, amp=0.5):
    """Grasnado: dente-de-serra nasal (filtro passa-faixa improvisado)."""
    out, ph, lo, lo2 = [], 0.0, 0.0, 0.0
    n = int(dur * RATE)
    for i in range(n):
        t = i / n
        f = f0 + (f1 - f0) * t + 25 * math.sin(i / RATE * 2 * math.pi * 30)
        ph += f / RATE
        s = saw(ph)
        lo += 0.35 * (s - lo)        # passa-baixa
        lo2 += 0.04 * (lo - lo2)     # remove graves -> som "fanhoso"
        env = min(1.0, t * 25) * (1 - t) ** 0.6
        out.append((lo - lo2) * amp * 2.2 * env)
    return out


def mix(*tracks):
    n = max(len(t) for t in tracks)
    return [sum(t[i] for t in tracks if i < len(t)) for i in range(n)]


def concat(*tracks):
    out = []
    for t in tracks:
        out += t
    return out


def silence(dur):
    return [0.0] * int(dur * RATE)


def make_sfx():
    write_wav("shoot", mix(tone(900, 300, 0.06, 0.16, lambda p: square(p, 0.25), 2.0),
                           lowpass_noise(0.04, 0.25, 0.7, 0.3, 6, seed=11)))
    write_wav("hit", mix(lowpass_noise(0.05, 0.4, 0.6, 0.3, 5), tone(300, 120, 0.05, 0.2)))
    # "poof" cômico + apito descendente (personagem caindo)
    write_wav("explode", mix(lowpass_noise(0.35, 0.9, 0.5, 0.05, 6, seed=2),
                             concat(silence(0.05), tone(1400, 500, 0.35, 0.12, sine, 1.5))))
    write_wav("big_explode", mix(lowpass_noise(1.0, 1.2, 0.35, 0.03, 3.5, seed=3),
                                 tone(90, 30, 1.0, 0.5, sine, 3),
                                 concat(silence(0.1), tone(1600, 300, 0.8, 0.12, sine, 1))))
    write_wav("pickup", concat(tone(1320, 1320, 0.04, 0.16, lambda p: square(p, 0.5), 1),
                               tone(1760, 1760, 0.06, 0.16, lambda p: square(p, 0.5), 2)))
    write_wav("powerup", concat(*[tone(f, f, 0.06, 0.18, tri, 1) for f in (523, 659, 784, 1047, 1319)]))
    # QUÁÁÁ-BOOM: grasnado gigante + estrondo
    write_wav("pulse", mix(concat(quack(0.18, 520, 420, 0.6), quack(0.45, 600, 300, 0.7)),
                           concat(silence(0.12), lowpass_noise(0.7, 0.8, 0.3, 0.02, 3, seed=4)),
                           concat(silence(0.12), tone(160, 40, 0.7, 0.35, sine, 3))))
    write_wav("dash", lowpass_noise(0.2, 0.7, 0.1, 0.5, 0, seed=5, env=lambda t: math.sin(t * math.pi)))
    write_wav("shield", mix(tone(500, 900, 0.1, 0.25, tri, 0.5), lowpass_noise(0.3, 0.4, 0.5, 0.1, 4, seed=6)))
    # buzina de "temporada de caça" (trompa desafinada)
    write_wav("wave", concat(tone(392, 392, 0.18, 0.18, saw, 0.5), tone(370, 370, 0.18, 0.18, saw, 0.5),
                             tone(349, 330, 0.45, 0.2, saw, 2)))
    write_wav("select", tone(880, 1100, 0.05, 0.15, lambda p: square(p, 0.5), 2))
    write_wav("absorb", tone(600, 1500, 0.08, 0.14, tri, 1))
    write_wav("quack", quack())
    # pato abatido: grasnado triste descendo
    write_wav("death", mix(quack(0.7, 520, 160, 0.6), lowpass_noise(0.5, 0.6, 0.4, 0.05, 5, seed=8)))


def note_freq(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def make_music():
    """Polca boba em Dó maior (oom-pah!), 16 compassos em loop."""
    bpm = 150
    eighth = 60 / bpm / 2
    chords = ["C", "G", "G", "C", "C", "F", "G", "C"]
    roots = {"C": 48, "F": 53, "G": 55}
    tri_of = {"C": [60, 64, 67], "F": [60, 65, 69], "G": [59, 62, 67]}
    melody = [
        [72, 76, 79, 76, 72, 76, 79, None],
        [74, 79, 83, 79, 74, 79, 83, None],
        [71, 74, 77, 74, 79, 77, 74, 71],
        [72, None, 79, None, 72, None, None, None],
        [76, 77, 79, 81, 79, 77, 76, 74],
        [77, 81, 84, 81, 77, 76, 74, 72],
        [74, 77, 79, 83, 81, 79, 77, 74],
        [72, 79, 72, None, 67, None, 72, None],
    ]
    bars = 16
    n = int(bars * 8 * eighth * RATE)
    out = [0.0] * n
    rnd = random.Random(9)

    def add(start_s, dur_s, f, amp, fn, decay=2.0):
        i0 = int(start_s * RATE)
        cnt = int(dur_s * RATE)
        ph = 0.0
        for i in range(cnt):
            if i0 + i >= n:
                break
            ph += f / RATE
            out[i0 + i] += fn(ph) * amp * min(1.0, i / 40) * math.exp(-decay * i / cnt)

    for b in range(bars):
        ch = chords[b % 8]
        root = roots[ch]
        for s in range(8):
            t0 = (b * 8 + s) * eighth
            if s % 2 == 0:  # "oom": baixo alternando tônica e quinta
                bn = root - 12 + (7 if s in (2, 6) else 0)
                add(t0, eighth * 0.9, note_freq(bn), 0.22, tri, 3)
                i0 = int(t0 * RATE)  # bumbinho
                for i in range(int(0.05 * RATE)):
                    if i0 + i < n:
                        out[i0 + i] += math.sin(i / RATE * math.tau * (90 - i / 40)) * 0.25 * (1 - i / (0.05 * RATE))
            else:  # "pah": acorde curtinho
                for cn in tri_of[ch]:
                    add(t0, eighth * 0.45, note_freq(cn), 0.045, lambda p: square(p, 0.5), 6)
                i0 = int(t0 * RATE)
                for i in range(int(0.03 * RATE)):
                    if i0 + i < n:
                        out[i0 + i] += rnd.uniform(-1, 1) * 0.06 * (1 - i / (0.03 * RATE))
            m = melody[b % 8][s]
            if m is not None:
                lead_amp = 0.09 if b < 8 else 0.07
                add(t0, eighth * 0.8, note_freq(m), lead_amp, lambda p: square(p, 0.25), 4)
                if b >= 8:  # segunda volta: dobra uma oitava acima com outro timbre
                    add(t0, eighth * 0.6, note_freq(m + 12), 0.04, tri, 5)
    peak = max(abs(x) for x in out) or 1
    write_wav("music", [x / peak * 0.8 for x in out])


if __name__ == "__main__":
    make_player()
    make_balloonist()
    make_jetpack()
    make_blimp()
    make_poof()
    make_bits()
    make_bullets()
    make_pickups()
    make_tiles()
    make_sfx()
    make_music()
    print("Assets gerados em", os.path.join(ROOT, "assets"))
