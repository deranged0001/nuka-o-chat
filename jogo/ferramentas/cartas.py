"""Desenha a arte das cartas de poder, em 64x36. Uso: uv run --with pillow python ferramentas/cartas.py cartas"""
import math, os, sys
from PIL import Image, ImageDraw

L, A = 64, 36
ESCURO, BRANCO, OURO, ACO, MADEIRA, PELE = "#120d18", "#fff6e0", "#ffd05a", "#b9c6d8", "#7a4a2c", "#dba27c"
VERDE, CLARO_V, VERM, CLARO_F, ROXO, CLARO_M = "#2fae62", "#a4f5b4", "#e0452c", "#ffb35c", "#8a3fe0", "#ff9df2"
FUNDO = {"defesa": ("#0e3a2a", "#17543a", "#1f7049"), "fisico": ("#46160f", "#692313", "#8f3617"), "magico": ("#2a1150", "#431a75", "#64279b"), "fusao": ("#4a3408", "#7a5a12", "#a8801c")}


def reta(d, a, b, cor, g=3):
    d.line([a, b], fill=cor, width=g)


def poli(d, cor, *pts):
    d.polygon(pts, fill=cor)


def disco(d, x, y, r, cor):
    d.ellipse([x - r, y - r, x + r, y + r], fill=cor)


def anel(d, x, y, r, cor, g=2, de=0, ate=360):
    d.arc([x - r, y - r, x + r, y + r], de, ate, fill=cor, width=g)


def cx(d, x, y, l, a, cor):
    d.rectangle([x, y, x + l - 1, y + a - 1], fill=cor)


def coracao(d, x, y, r, cor="#ff5a6e"):
    disco(d, x - r // 2, y, r // 2 + 1, cor)
    disco(d, x + r // 2, y, r // 2 + 1, cor)
    poli(d, cor, (x - r - 1, y + 1), (x + r + 1, y + 1), (x, y + r + 3))
    cx(d, x - r // 2 - 1, y - 1, 2, 2, BRANCO)


def mais(d, x, y, r, cor=CLARO_V):
    cx(d, x - r, y - 1, 2 * r + 1, 3, cor)
    cx(d, x - 1, y - r, 3, 2 * r + 1, cor)


def estrela(d, x, y, r, cor=OURO, pontas=5, dentro=.45):
    poli(d, cor, *[(x + (r if i % 2 == 0 else r * dentro) * math.sin(i * math.pi / pontas), y - (r if i % 2 == 0 else r * dentro) * math.cos(i * math.pi / pontas)) for i in range(2 * pontas)])


def brilho(d, x, y, r=3):
    estrela(d, x, y, r, BRANCO, 4, .25)


def relogio(d, x, y, r=7):
    disco(d, x, y, r, OURO)
    disco(d, x, y, r - 2, BRANCO)
    reta(d, (x, y), (x, y - r + 3), ESCURO, 1)
    reta(d, (x, y), (x + r - 4, y), ESCURO, 1)


def giro(d, x, y, r, cor=CLARO_M):
    """Seta circular: recarrega mais rápido."""
    anel(d, x, y, r, cor, 3, -40, 250)
    poli(d, cor, (x + r - 6, y - r + 1), (x + r + 3, y - r - 1), (x + r + 1, y - r + 8))


def seta(d, x, y, r, cor):
    poli(d, cor, (x, y - r), (x + r, y), (x - r, y))
    cx(d, x - r // 2 + 1, y, r - 1, r, cor)


def pessoa(d, x, y, cor, pele=PELE):
    poli(d, cor, (x - 7, y + 17), (x - 6, y + 7), (x - 3, y + 4), (x + 3, y + 4), (x + 6, y + 7), (x + 7, y + 17))
    disco(d, x, y, 4, pele)
    cx(d, x - 4, y - 5, 9, 3, "#2a1c17")


def escudo(d, x, y, r, cor, borda=OURO):
    for q, c in ((r, borda), (r - 2, cor)):
        poli(d, c, (x - q, y - q), (x + q, y - q), (x + q, y + q // 3), (x, y + q + 2), (x - q, y + q // 3))


def foice(d, x, y):
    reta(d, (x - 14, y + 14), (x + 6, y - 12), MADEIRA, 3)
    poli(d, ACO, (x + 8, y - 14), (x + 20, y - 8), (x + 25, y + 8), (x + 16, y - 1), (x + 4, y - 7))
    reta(d, (x + 20, y - 7), (x + 25, y + 7), BRANCO, 1)


def espada(d, x, y, t, cor=ACO):
    """Ponta em cima, à direita."""
    reta(d, (x - t // 2, y + t // 2), (x + t, y - t), cor, 5)
    reta(d, (x - t // 2, y + t // 2 - 1), (x + t, y - t), BRANCO, 1)
    reta(d, (x - t // 2 - 5, y + t // 2 - 5), (x - t // 2 + 5, y + t // 2 + 5), OURO, 3)
    reta(d, (x - t // 2 - 5, y + t // 2 + 5), (x - t // 2 - 1, y + t // 2 + 1), MADEIRA, 3)


def folha(d, x, y, giro_=0, cor=BRANCO):
    c, s = math.cos(math.radians(giro_)), math.sin(math.radians(giro_))
    p = lambda a, b: (x + a * c - b * s, y + a * s + b * c)
    poli(d, cor, p(-7, -10), p(7, -10), p(7, 10), p(-7, 10))
    for k in (-6, -2, 2, 6):
        reta(d, p(-4, k), p(4, k), "#8d83a8", 1)


def livro(d, x, y):
    cx(d, x - 11, y - 13, 23, 27, "#4d2590")
    cx(d, x - 8, y - 13, 20, 24, ROXO)
    cx(d, x - 9, y + 11, 21, 2, BRANCO)
    cx(d, x - 4, y - 8, 12, 3, OURO)
    cx(d, x - 4, y - 3, 8, 2, OURO)


def joinha(d, x, y):
    cx(d, x - 11, y - 1, 6, 13, "#cfd0d4")
    cx(d, x - 5, y - 1, 14, 13, PELE)
    poli(d, PELE, (x - 5, y), (x - 1, y - 11), (x + 3, y - 11), (x + 3, y))
    for k in (3, 7):
        reta(d, (x + 2, y + k - 1), (x + 8, y + k - 1), "#a5694a", 1)


def nota(d, x, y, cor=CLARO_M):
    disco(d, x, y + 8, 4, cor)
    cx(d, x + 2, y - 9, 3, 17, cor)
    poli(d, cor, (x + 4, y - 9), (x + 11, y - 4), (x + 11, y + 1), (x + 4, y - 4))


def osso(d, x, y, t):
    reta(d, (x - t, y + t // 2), (x + t, y - t // 2), BRANCO, 7)
    for s in (-1, 1):
        disco(d, x + s * t - 2, y - s * t // 2 - 4, 5, BRANCO)
        disco(d, x + s * t + 2, y - s * t // 2 + 4, 5, BRANCO)
    for k in (-6, 0, 6):
        reta(d, (x + k, y - k // 2 - 1), (x + k + 1, y - k // 2 + 2), "#b9a988", 1)


# ---- Iuri
def afiada(d): foice(d, 26, 19); brilho(d, 50, 10, 6); brilho(d, 14, 9, 3); brilho(d, 54, 27, 3)
def colheita(d): foice(d, 18, 18); coracao(d, 50, 16, 8); mais(d, 50, 18, 3, BRANCO)
def portao(d):
    for x in range(12, 43, 6): cx(d, x, 5, 3, 27, ACO); poli(d, ACO, (x - 1, 6), (x + 1, 2), (x + 3, 6))
    cx(d, 10, 10, 35, 3, "#7d8aa0"); cx(d, 10, 26, 35, 3, "#7d8aa0")
    anel(d, 28, 16, 5, OURO, 2, 180, 360); cx(d, 22, 17, 13, 9, OURO); cx(d, 27, 20, 3, 4, ESCURO); relogio(d, 52, 18, 8)
def barrado(d):
    cx(d, 18, 2, 24, 32, "#4a2c1c"); cx(d, 20, 4, 20, 30, MADEIRA); disco(d, 36, 21, 2, OURO)
    estrela(d, 44, 18, 15, CLARO_M, 8, .6); disco(d, 44, 18, 8, "#e0303c"); cx(d, 39, 17, 11, 3, BRANCO)
def gangue(d):
    pessoa(d, 16, 13, VERDE); pessoa(d, 48, 13, "#3f7dff"); pessoa(d, 32, 10, "#e8574a"); coracao(d, 32, 23, 6); mais(d, 57, 7, 3); mais(d, 7, 7, 3)
def costas(d):
    poli(d, "#26252d", (13, 33), (12, 16), (22, 11), (42, 11), (52, 16), (51, 33)); poli(d, "#3a3944", (31, 13), (33, 13), (33, 33), (31, 33))
    disco(d, 32, 7, 6, "#1b1217"); escudo(d, 32, 23, 8, VERDE)
    for x, y in ((18, 20), (47, 18)): reta(d, (x, y), (x + (-9 if x < 32 else 9), y - 9), MADEIRA, 2); poli(d, VERM, (x + (-11 if x < 32 else 11), y - 13), (x + (-6 if x < 32 else 6), y - 9), (x + (-12 if x < 32 else 12), y - 7))


# ---- Bampa
def paizao(d):
    espada(d, 26, 20, 15); brilho(d, 45, 7, 5)
    for s in (-1, 1): poli(d, "#3a241a", (48, 23), (48 + s * 5, 21), (48 + s * 11, 26), (48 + s * 5, 27), (48, 26))
def escudada(d): estrela(d, 43, 18, 18, CLARO_F, 9, .55); estrela(d, 43, 18, 11, BRANCO, 9, .55); disco(d, 24, 18, 14, OURO); disco(d, 24, 18, 11, "#a3211f"); estrela(d, 24, 18, 7, BRANCO)
def topamais(d): joinha(d, 24, 17); relogio(d, 48, 13, 8); mais(d, 48, 28, 4, CLARO_M)
def topaja(d): giro(d, 32, 18, 15); joinha(d, 32, 17)
def familia(d):
    cx(d, 16, 16, 30, 18, "#e9dfc3"); poli(d, "#b8452c", (11, 17), (31, 3), (51, 17)); cx(d, 21, 22, 7, 12, MADEIRA); cx(d, 34, 21, 8, 7, "#ffe58a")
    coracao(d, 52, 12, 6); mais(d, 10, 9, 3)
def bora(d):
    poli(d, BRANCO, (22, 10), (33, 10), (37, 17), (52, 21), (54, 27), (22, 27)); cx(d, 21, 27, 34, 4, "#e8574a"); poli(d, VERDE, (28, 25), (33, 16), (37, 18), (34, 25))
    for y, l in ((12, 10), (18, 14), (24, 9)): cx(d, 17 - l, y, l, 2, CLARO_V)


# ---- Dantas
def pagina(d): folha(d, 17, 20, -22, "#d9cff0"); folha(d, 47, 20, 22, "#d9cff0"); folha(d, 32, 17); mais(d, 55, 7, 4, CLARO_M)
def edicao(d): livro(d, 26, 18); reta(d, (38, 26), (52, 8), OURO, 4); poli(d, PELE, (36, 24), (40, 27), (35, 30)); reta(d, (51, 10), (53, 7), "#ff7a8a", 4); brilho(d, 46, 29, 4)
def recurso(d): giro(d, 32, 18, 15); reta(d, (32, 18), (43, 28), MADEIRA, 3); poli(d, "#a8683c", (20, 15), (30, 6), (36, 13), (26, 22)); reta(d, (22, 13), (28, 20), OURO, 2)
def liminar(d):
    folha(d, 23, 18); escudo(d, 43, 17, 11, VERDE); reta(d, (37, 16), (41, 20), BRANCO, 3); reta(d, (41, 20), (49, 11), BRANCO, 3)
def buff(d): folha(d, 22, 18, -8); seta(d, 45, 17, 12, CLARO_F); d.rectangle([20, 11, 25, 13], fill=VERM); d.rectangle([24, 13, 25, 17], fill=VERM); d.rectangle([22, 17, 24, 19], fill=VERM); d.rectangle([22, 22, 24, 24], fill=VERM)
def hotfix(d):
    poli(d, VERM, (32, 1), (42, 12), (46, 22), (41, 33), (23, 33), (18, 22), (24, 14), (27, 17)); poli(d, CLARO_F, (32, 12), (39, 22), (37, 32), (27, 32), (24, 23), (29, 20))
    reta(d, (22, 30), (42, 12), ACO, 5); disco(d, 44, 10, 6, ACO); poli(d, "#8f3617", (44, 9), (52, 1), (54, 8)); disco(d, 21, 31, 4, ACO)


# ---- Aboema
def distorcao(d):
    poli(d, "#e0303c", (6, 12), (20, 12), (13, 27))
    for r in (13, 21, 29, 37): anel(d, 13, 18, r, CLARO_M, 3, -38, 38)
def volume(d):
    disco(d, 32, 20, 14, "#3b3547"); disco(d, 32, 20, 10, "#6b6280"); reta(d, (32, 20), (41, 13), BRANCO, 3)
    for k in range(9): g = math.radians(150 + k * 30); disco(d, 32 + 17 * math.cos(g), 20 + 17 * math.sin(g), 1, CLARO_M if k < 7 else "#ff4a5a")
    for x in (52, 57): cx(d, x, 4, 3, 11, OURO); cx(d, x - 1, 5, 2, 2, OURO)
def bis(d): nota(d, 17, 17, CLARO_V); coracao(d, 41, 14, 10); mais(d, 41, 17, 4, BRANCO)
def microfonia(d):
    reta(d, (18, 32), (30, 17), "#3b3547", 6); disco(d, 34, 12, 8, ACO); reta(d, (29, 9), (38, 17), "#7d8aa0", 1); reta(d, (32, 5), (40, 13), "#7d8aa0", 1)
    for x, y in ((46, 4), (50, 17), (8, 6)): poli(d, OURO, (x + 5, y), (x, y + 8), (x + 4, y + 8), (x + 1, y + 15), (x + 9, y + 6), (x + 5, y + 6), (x + 8, y))
def turne(d):
    cx(d, 8, 9, 46, 18, VERDE); cx(d, 8, 20, 46, 3, OURO)
    for x in (12, 21, 30): cx(d, x, 12, 7, 6, "#bfe9ff")
    cx(d, 44, 12, 9, 8, "#bfe9ff")
    for x in (18, 44): disco(d, x, 28, 5, "#24212c"); disco(d, x, 28, 2, ACO)
    coracao(d, 58, 6, 4)
def afinacao(d):
    for x in (25, 36): cx(d, x, 3, 4, 16, ACO)
    cx(d, 25, 17, 15, 4, ACO); cx(d, 31, 20, 4, 13, ACO)
    for r in (17, 24): anel(d, 32, 11, r, CLARO_M, 2, -30, 30); anel(d, 32, 11, r, CLARO_M, 2, 150, 210)


# ---- Junin
def fossil(d): osso(d, 32, 18, 17); brilho(d, 49, 27, 4); brilho(d, 14, 8, 4); brilho(d, 32, 6, 3)
def cratera(d):
    d.ellipse([6, 20, 58, 35], fill=MADEIRA); d.ellipse([14, 23, 50, 33], fill="#2b1710"); estrela(d, 32, 18, 16, CLARO_F, 8, .5); estrela(d, 32, 18, 9, BRANCO, 8, .5)
    for x, y in ((9, 10), (54, 9), (16, 3), (48, 3)): cx(d, x, y, 4, 4, "#a8683c")
def monologo(d):
    poli(d, "#ffe9a8", (28, 0), (36, 0), (47, 35), (17, 35)); pessoa(d, 32, 15, "#f2c21c")
    d.rounded_rectangle([40, 3, 61, 16], 4, fill=BRANCO); poli(d, BRANCO, (43, 15), (49, 15), (41, 21))
    for x in (44, 49, 54): cx(d, x, 9, 3, 3, ROXO)
def close(d):
    cx(d, 12, 10, 36, 21, "#3b3547"); cx(d, 17, 6, 10, 5, "#3b3547"); cx(d, 12, 14, 36, 3, CLARO_M); disco(d, 31, 21, 10, ACO); disco(d, 31, 21, 7, "#2350a8"); disco(d, 28, 18, 2, BRANCO)
    estrela(d, 50, 8, 9, BRANCO, 8, .35)
def coadjuvantes(d): pessoa(d, 14, 16, "#7d8aa0"); pessoa(d, 50, 16, "#7d8aa0"); pessoa(d, 32, 16, "#f2c21c"); estrela(d, 32, 6, 6); reta(d, (22, 27), (22, 7), ACO, 3); reta(d, (42, 27), (42, 7), ACO, 3); cx(d, 19, 23, 7, 2, OURO); cx(d, 39, 23, 7, 2, OURO)
def cargo(d):
    poli(d, OURO, (14, 27), (11, 8), (21, 16), (30, 4), (39, 16), (49, 8), (46, 27)); cx(d, 14, 27, 33, 5, "#d99a2c")
    for x, c in ((21, VERM), (30, VERDE), (39, "#3f7dff")): disco(d, x, 25, 2, c)
    coracao(d, 54, 24, 5)


# --- Segunda leva: 6 por pessoa ---
def raio(d, x, y, t, cor=OURO): poli(d, cor, (x + t // 3, y - t), (x - t // 2, y + 2), (x, y + 2), (x - t // 3, y + t), (x + t // 2, y - 2), (x, y - 2))
def chama(d, x, y, r):
    for q, c in ((r, VERM), (r * 2 // 3, "#ff9a3c"), (r // 3, "#fff3a0")):
        disco(d, x, y + r - q, q, c); poli(d, c, (x - q, y + r - q), (x + q, y + r - q), (x + q // 3, y + r - q - 2 * q))
def orbita_(d): d.ellipse([10, 8, 54, 32], outline=OURO, width=2)
def bicho(d, x, y, cor="#6b7a5a"):
    disco(d, x, y, 7, cor); cx(d, x - 4, y - 3, 3, 3, "#ffe27a"); cx(d, x + 2, y - 3, 3, 3, "#ffe27a"); cx(d, x - 4, y + 3, 9, 2, ESCURO)
def esquivar(d, cor):
    for k, c in ((14, "#1f7049"), (24, "#2fae62")): pessoa(d, k, 15, c, c)
    pessoa(d, 38, 15, cor); reta(d, (46, 8), (60, 4), ACO, 2); reta(d, (48, 18), (61, 18), ACO, 2)
def marcado(d, x, y): anel(d, x, y, 11, VERM, 3); reta(d, (x - 7, y - 7), (x + 7, y + 7), VERM, 3)
def caveirinha(d, x, y): disco(d, x, y, 8, BRANCO); cx(d, x - 4, y + 5, 9, 6, BRANCO); disco(d, x - 3, y, 2, ESCURO); disco(d, x + 3, y, 2, ESCURO); cx(d, x - 1, y + 7, 1, 4, ESCURO); cx(d, x + 2, y + 7, 1, 4, ESCURO)

def chicote(d):
    d.line([(8, 30), (16, 24), (20, 12), (32, 6), (42, 14), (50, 22), (58, 16)], fill="#a8683c", width=3); cx(d, 4, 28, 9, 5, MADEIRA); estrela(d, 55, 15, 8, CLARO_F, 7, .4)
def lista(d): folha(d, 24, 18); reta(d, (17, 16), (31, 16), VERM, 2); bicho(d, 47, 18); marcado(d, 47, 18)
def foices(d): orbita_(d); foice(d, 26, 19); pessoa(d, 14, 14, VERDE)
def reptil(d):
    disco(d, 32, 18, 14, "#4fbf55"); poli(d, OURO, (18, 18), (32, 8), (46, 18), (32, 28)); poli(d, ESCURO, (32, 9), (35, 18), (32, 27), (29, 18))
    for x, y in ((14, 8), (50, 8), (14, 28), (50, 28)): disco(d, x, y, 3, "#2f8a3a")
def folego(d):
    for x, c in ((18, "#4fd6a0"), (34, CLARO_V)): poli(d, c, (x - 8, 6), (x, 6), (x + 12, 18), (x, 30), (x - 8, 30), (x + 4, 18))
    for y, l in ((12, 8), (18, 11), (24, 8)): cx(d, 13 - l // 2, y, l, 2, BRANCO)
def plantao(d): relogio(d, 18, 18, 12); escudo(d, 45, 16, 11, VERDE)
def playlist(d):
    anel(d, 28, 17, 13, ROXO, 4, 180, 360); cx(d, 12, 16, 7, 13, CLARO_M); cx(d, 38, 16, 7, 13, CLARO_M); nota(d, 53, 16)
def churrasco(d):
    chama(d, 32, 20, 10); reta(d, (8, 12), (56, 12), ACO, 2)
    for x, c in ((16, "#8a4a2c"), (28, VERDE), (38, "#8a4a2c")): cx(d, x, 7, 9, 11, c)
def cartao(d): estrela(d, 32, 18, 18, "#ff9a3c", 9, .6); cx(d, 17, 9, 31, 19, "#3f7dff"); cx(d, 17, 13, 31, 4, ESCURO); cx(d, 21, 21, 8, 4, OURO); reta(d, (34, 8), (29, 18), ESCURO, 2); reta(d, (29, 18), (35, 28), ESCURO, 2)
def prego(d):
    for g in range(0, 360, 45): c, s = math.cos(math.radians(g)), math.sin(math.radians(g)); poli(d, ACO, (32 + 17 * c, 18 + 17 * s), (32 + 10 * c - 4 * s, 18 + 10 * s + 4 * c), (32 + 10 * c + 4 * s, 18 + 10 * s - 4 * c))
    disco(d, 32, 18, 11, OURO); disco(d, 32, 18, 8, VERM); estrela(d, 32, 18, 6, BRANCO)
def barrigada(d): disco(d, 28, 21, 12, BRANCO); disco(d, 32, 21, 9, PELE); disco(d, 36, 22, 1, ESCURO); disco(d, 26, 6, 5, PELE); estrela(d, 51, 20, 11, CLARO_F, 8, .45); reta(d, (4, 12), (13, 12), OURO, 2); reta(d, (3, 22), (12, 22), OURO, 2)
def exgordo(d): cx(d, 8, 23, 24, 6, ACO); cx(d, 12, 29, 16, 3, "#7d8aa0"); relogio(d, 20, 15, 8); coracao(d, 46, 14, 11); mais(d, 46, 18, 5, BRANCO)
def marmita(d): cx(d, 10, 14, 32, 17, ACO); cx(d, 12, 16, 14, 13, BRANCO); cx(d, 28, 16, 12, 6, "#5a2f1c"); cx(d, 28, 24, 12, 5, VERDE); escudo(d, 52, 14, 8, VERDE); reta(d, (18, 10), (20, 4), BRANCO, 2); reta(d, (30, 10), (32, 4), BRANCO, 2)
def clausula(d): folha(d, 20, 18, -10); cx(d, 36, 14, 22, 15, "#7d8aa0"); anel(d, 47, 12, 6, ACO, 3, 180, 360); cx(d, 41, 20, 12, 3, BRANCO)
def processo(d):
    for x, y in ((10, 24), (32, 9), (54, 24)): folha(d, x, y)
    raio(d, 21, 17, 10); raio(d, 43, 17, 10)
def vademecum(d): orbita_(d); livro(d, 40, 18); pessoa(d, 16, 14, "#2c3a6a")
def habeas(d): anel(d, 20, 18, 9, ACO, 3); anel(d, 44, 18, 9, ACO, 3); reta(d, (28, 16), (31, 11), ACO, 2); reta(d, (36, 24), (34, 19), ACO, 2); brilho(d, 32, 15, 8)
def multa(d): folha(d, 22, 18, -6, "#ffe27a"); d.text((19, 11), "$", fill=VERM); relogio(d, 47, 19, 11)
def acordo(d): poli(d, "#2c3a6a", (3, 14), (16, 11), (20, 24), (3, 27)); poli(d, "#6a2c2c", (61, 14), (48, 11), (44, 24), (61, 27)); cx(d, 17, 13, 30, 10, PELE); reta(d, (32, 13), (28, 22), "#a5694a", 1); reta(d, (37, 14), (33, 22), "#a5694a", 1)
def amplificador(d): cx(d, 8, 5, 27, 27, "#2a2535"); disco(d, 21, 20, 9, "#7d8aa0"); disco(d, 21, 20, 4, ESCURO); cx(d, 11, 7, 21, 3, OURO); raio(d, 48, 18, 15)
def palheta(d): poli(d, "#ff7aa8", (18, 6), (42, 6), (30, 32)); poli(d, "#ffc0d6", (22, 8), (31, 8), (26, 17)); brilho(d, 45, 24, 8); brilho(d, 51, 9, 4)
def chifrada(d): disco(d, 26, 21, 11, "#7a4a2c"); cx(d, 20, 23, 13, 8, "#dba27c"); poli(d, BRANCO, (15, 16), (6, 3), (22, 12)); poli(d, BRANCO, (37, 16), (46, 3), (30, 12)); cx(d, 21, 18, 3, 3, VERM); cx(d, 29, 18, 3, 3, VERM); estrela(d, 53, 9, 9, CLARO_F, 7, .4)
def palidez(d): disco(d, 24, 16, 12, "#e9eef5"); cx(d, 13, 3, 23, 7, "#2a1c17"); cx(d, 18, 14, 3, 3, VERM); cx(d, 27, 14, 3, 3, VERM); poli(d, BRANCO, (20, 21), (23, 21), (21, 28)); poli(d, BRANCO, (27, 21), (30, 21), (28, 28)); coracao(d, 49, 17, 8)
def sugaalma(d): poli(d, "#1c1530", (12, 34), (16, 10), (24, 2), (32, 10), (36, 34)); disco(d, 24, 13, 5, ESCURO); cx(d, 21, 12, 2, 2, CLARO_M); cx(d, 26, 12, 2, 2, CLARO_M); anel(d, 38, 18, 6, CLARO_M, 2, 0, 200); disco(d, 51, 13, 5, "#d9cff0"); poli(d, "#d9cff0", (46, 14), (56, 14), (53, 25), (50, 20), (47, 25))
def camarim(d):
    cx(d, 13, 3, 28, 30, OURO); cx(d, 18, 8, 18, 20, "#9fd8e8"); reta(d, (21, 22), (31, 11), BRANCO, 2)
    for y in (6, 17, 28): disco(d, 15, y, 2, BRANCO); disco(d, 38, y, 2, BRANCO)
    coracao(d, 52, 16, 7)
def brasa(d): osso(d, 32, 23, 16); chama(d, 22, 9, 7); chama(d, 34, 7, 8); chama(d, 45, 5, 6)
def extincao(d): disco(d, 40, 14, 9, "#6b4a3a"); disco(d, 37, 12, 2, "#4a3026"); poli(d, "#ff9a3c", (46, 7), (62, 0), (49, 14)); poli(d, "#fff3a0", (44, 6), (56, 0), (47, 11)); caveirinha(d, 16, 19)
def ossada(d): orbita_(d); osso(d, 38, 14, 12); pessoa(d, 14, 15, "#f2c21c")
def raivajorge(d): disco(d, 28, 18, 13, "#e8745a"); cx(d, 16, 4, 25, 6, "#3a2418"); reta(d, (19, 12), (26, 16), ESCURO, 2); reta(d, (38, 12), (31, 16), ESCURO, 2); cx(d, 22, 24, 13, 4, BRANCO); chama(d, 52, 15, 7)
def duble(d): esquivar(d, "#f2c21c")
def apoio(d):
    for x, c in ((12, "#7d8aa0"), (28, "#f2c21c"), (44, "#7d8aa0")): pessoa(d, x, 15, c)
    mais(d, 56, 10, 5)


def gelo(d, x, y, r, cor="#8fe3ff"):
    for a in (0, 60, 120):
        c, s = math.cos(math.radians(a)), math.sin(math.radians(a)); reta(d, (x - r * c, y - r * s), (x + r * c, y + r * s), cor, 2)
    disco(d, x, y, max(1, r // 3), BRANCO)
def gota(d, x, y, r, cor="#7ed957"): disco(d, x, y, r, cor); poli(d, cor, (x - r, y - 1), (x + r, y - 1), (x, y - 2 * r - 2)); cx(d, x - r // 2, y, 2, 2, BRANCO)
def espiral(d, x, y, r, cor="#ff9df2"):
    for k in range(3): anel(d, x, y, max(1, r - k * r // 3), cor, 2, 90 * k, 90 * k + 280)

def foguinho(d): foice(d, 26, 21); chama(d, 48, 24, 8); chama(d, 38, 7, 5)
def azeda(d): cx(d, 16, 16, 32, 16, ACO); cx(d, 14, 13, 36, 4, BRANCO); gota(d, 24, 26, 4); gota(d, 40, 26, 4); reta(d, (24, 9), (27, 3), "#7ed957", 2); reta(d, (38, 9), (41, 3), "#7ed957", 2)
def cafe(d): cx(d, 22, 10, 18, 22, BRANCO); cx(d, 22, 15, 18, 13, MADEIRA); cx(d, 20, 7, 22, 3, ACO); reta(d, (34, 7), (39, 0), VERM, 2); gelo(d, 52, 20, 8); cx(d, 25, 16, 5, 5, "#8fe3ff")
def cantiga(d): espiral(d, 24, 18, 14); nota(d, 48, 17)
def mofo(d): osso(d, 32, 19, 16); disco(d, 26, 20, 4, "#5ea83f"); disco(d, 38, 15, 3, "#5ea83f"); gota(d, 32, 31, 3)
def inferno(d):
    for k, c in ((15, VERM), (11, "#ff9a3c"), (7, "#fff3a0")): d.ellipse([32 - 2 * k, 20 - k, 32 + 2 * k, 20 + k], outline=c, width=3)
    foice(d, 26, 19); chama(d, 8, 10, 7); chama(d, 56, 24, 7)
def estocolmo(d): d.ellipse([10, 8, 54, 32], outline="#8fe3ff", width=2); foice(d, 26, 19); gelo(d, 11, 11, 7); gelo(d, 53, 27, 7)
def churrascao(d): escudo(d, 32, 14, 12, "#2350a8"); chama(d, 12, 22, 9); chama(d, 52, 22, 9); chama(d, 32, 27, 6)
def intoxicacao(d):
    for x, y, r in ((14, 22, 9), (50, 22, 9), (32, 25, 10)): disco(d, x, y, r, "#5ea83f")
    escudo(d, 32, 14, 11, "#2350a8"); gota(d, 12, 24, 4); gota(d, 52, 24, 4)
def geladeira(d): livro(d, 26, 18); gelo(d, 49, 11, 9); gelo(d, 47, 28, 6)
def supremo(d):
    raio(d, 14, 18, 14); raio(d, 50, 18, 14); reta(d, (32, 5), (32, 30), OURO, 3); reta(d, (20, 9), (44, 9), OURO, 3); cx(d, 24, 30, 17, 3, OURO)
    for x in (21, 43): poli(d, OURO, (x - 5, 19), (x + 5, 19), (x, 24)); reta(d, (x, 10), (x, 19), BRANCO, 1)
def boiada(d): espiral(d, 15, 18, 12); poli(d, "#8a5a3a", (36, 12), (54, 12), (50, 32), (40, 32)); reta(d, (36, 13), (30, 5), BRANCO, 3); reta(d, (54, 13), (60, 5), BRANCO, 3); cx(d, 40, 17, 3, 3, ESCURO); cx(d, 48, 17, 3, 3, ESCURO); cx(d, 41, 26, 9, 4, "#dba27c")
def beijo(d): poli(d, VERM, (14, 17), (25, 8), (32, 12), (39, 8), (50, 17), (39, 28), (25, 28)); reta(d, (16, 17), (48, 17), ESCURO, 2); poli(d, BRANCO, (25, 18), (29, 18), (27, 24)); poli(d, BRANCO, (35, 18), (39, 18), (37, 24)); gelo(d, 9, 9, 6); gelo(d, 55, 27, 6)
def meteoro(d): poli(d, VERM, (30, 14), (62, 0), (44, 28)); poli(d, "#ff9a3c", (32, 16), (56, 4), (42, 26)); osso(d, 28, 21, 12); chama(d, 10, 28, 6); chama(d, 48, 30, 5)
def radioativo(d):
    disco(d, 32, 18, 16, "#7ed957")
    for a in (-90, 30, 150): d.pieslice([19, 5, 45, 31], a - 30, a + 30, fill=ESCURO)
    disco(d, 32, 18, 4, "#7ed957"); disco(d, 32, 18, 2, ESCURO); osso(d, 32, 31, 14)


def selo(d, escuro, cor, claro):
    """Fundo redondo dos efeitos: a cor já diz qual é, de longe."""
    d.ellipse((1, 1, 21, 21), fill=escuro)
    d.ellipse((2, 2, 20, 20), fill=claro)
    d.ellipse((3, 4, 20, 20), fill=cor)


def st_fogo(d):
    selo(d, "#5a1206", "#c8320e", "#ff7a2a")
    d.polygon([(11, 3), (15, 8), (16, 12), (15, 16), (12, 18), (9, 18), (6, 16), (5, 12), (7, 9), (8, 11), (10, 8)], fill="#ffb52e")
    d.polygon([(11, 9), (13, 13), (13, 16), (11, 17), (9, 16), (8, 14), (10, 12)], fill="#fff3b0")


def st_gelo(d):
    selo(d, "#0b2b5c", "#1f6fc4", "#6cc4ff")
    for l in ((11, 4, 11, 18), (4, 11, 18, 11), (6, 6, 16, 16), (6, 16, 16, 6)):
        d.line(l, fill="#f2fbff", width=1)
    for p in ((10, 5), (12, 5), (10, 17), (12, 17), (5, 10), (5, 12), (17, 10), (17, 12)):
        d.point(p, fill="#f2fbff")
    d.rectangle((10, 10, 12, 12), fill="#bfeaff")


def st_veneno(d):
    selo(d, "#0f3a12", "#2f8f2a", "#86e04a")
    d.ellipse((5, 4, 17, 14), fill="#f0ffd8")
    d.rectangle((8, 13, 14, 17), fill="#f0ffd8")
    for x in (7, 12):
        d.rectangle((x, 8, x + 2, 11), fill="#143d14")
    d.point((11, 13), fill="#143d14")
    for x in (10, 12):
        d.line((x, 15, x, 17), fill="#143d14")


def st_hipnose(d):
    selo(d, "#3d0b52", "#9a2fc0", "#f08bff")
    d.line([(11, 11), (12, 11), (12, 9), (9, 9), (9, 13), (14, 13), (14, 7), (7, 7), (7, 15), (16, 15), (16, 9)], fill="#ffe6ff")


STATUS = {"fogo": st_fogo, "gelo": st_gelo, "veneno": st_veneno, "hipnose": st_hipnose}

# Peças dos oito que entraram depois.
def calc_(d, x, y):
    cx(d, x - 9, y - 14, 19, 28, "#39424f"); cx(d, x - 6, y - 11, 13, 6, "#a9f0c0")
    for i in range(9): cx(d, x - 6 + i % 3 * 5, y - 2 + i // 3 * 5, 3, 3, "#ff8a2e" if i % 3 == 2 else BRANCO)
def num_(d, x, y, t, cor=BRANCO): d.text((x, y), t, fill=cor)
def micro_(d, x, y): reta(d, (x - 12, y + 13), (x + 2, y - 1), "#3a3844", 5); disco(d, x + 6, y - 6, 8, ACO); reta(d, (x, y - 11), (x + 11, y), "#6b7488", 1); reta(d, (x - 2, y - 3), (x + 4, y + 3), OURO, 3)
def grito_(d, x, y, n=3, cor=CLARO_F):
    for i in range(n): anel(d, x, y, 6 + i * 6, cor, 2, -45, 45)
def espat_(d, x, y): reta(d, (x - 13, y + 13), (x + 1, y - 1), MADEIRA, 4); poli(d, ACO, (x - 2, y - 4), (x + 5, y + 3), (x + 16, y - 6), (x + 5, y - 16)); reta(d, (x + 3, y - 7), (x + 9, y - 11), ESCURO, 1); reta(d, (x + 6, y - 3), (x + 12, y - 8), ESCURO, 1)
def burger_(d, x, y, r=11):
    d.pieslice([x - r, y - r, x + r, y + r], 180, 360, fill="#e09a45"); cx(d, x - r, y, 2 * r + 1, 3, "#7ed957"); cx(d, x - r, y + 3, 2 * r + 1, 4, "#6b3520"); cx(d, x - r, y + 7, 2 * r + 1, 4, "#e09a45")
    for k in (-5, 0, 5): cx(d, x + k, y - 6 + abs(k) // 3, 2, 1, BRANCO)
def ficha_(d, x, y, r=10, cor="#c9282d"):
    disco(d, x, y, r, cor)
    for g in range(0, 360, 60): disco(d, x + (r - 1) * math.cos(math.radians(g)), y + (r - 1) * math.sin(math.radians(g)), max(r // 5, 1), BRANCO)
    disco(d, x, y, r * .6, BRANCO); disco(d, x, y, r * .4, cor)
def dado_(d, x, y, t=20, n=6, cor=BRANCO):
    d.rounded_rectangle([x - t // 2, y - t // 2, x + t // 2, y + t // 2], 3, fill=cor); k = t // 4
    for a, b in {1: ((0, 0),), 5: ((-1, -1), (1, -1), (0, 0), (-1, 1), (1, 1)), 6: ((-1, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (1, 1))}[n]: cx(d, x + a * k - 1, y + b * k - 1, 3, 3, VERM)
def bolac_(d, x, y, r=11): disco(d, x, y, r, "#ff8a2e"); cx(d, x - r, y - 2, 2 * r + 1, 4, "#2b2f3a"); poli(d, "#8ff0ff", (x, y - 5), (x + 5, y), (x, y + 5), (x - 5, y)); cx(d, x - r // 2, y - r // 2 - 2, 3, 2, BRANCO)
def bichinho_(d, x, y, r=9, cor="#ff9a5a"): poli(d, cor, (x - r, y - 1), (x - r + 1, y - r - 5), (x - 1, y - r + 2)); poli(d, cor, (x + r, y - 1), (x + r - 1, y - r - 5), (x + 1, y - r + 2)); disco(d, x, y, r, cor); cx(d, x - 5, y - 2, 3, 4, ESCURO); cx(d, x + 3, y - 2, 3, 4, ESCURO); cx(d, x - 1, y + 4, 3, 1, ESCURO)
def nuvem_(d, x, y, r=8, cor="#ffb8dc"): disco(d, x - r, y + 2, r * .7, cor); disco(d, x, y - 2, r, cor); disco(d, x + r, y + 2, r * .8, cor)
def vape_(d, x, y, cor="#ff7ac0"): cx(d, x - 5, y - 9, 11, 23, cor); cx(d, x - 5, y + 5, 11, 9, "#7fe0c8"); cx(d, x - 2, y - 14, 5, 5, BRANCO); cx(d, x - 2, y - 4, 5, 7, ESCURO); cx(d, x - 1, y - 2, 3, 2, "#8cff6b")
def pincel_(d, x, y, cor="#ff5fa8"): reta(d, (x - 14, y + 14), (x + 3, y - 3), "#d8a05a", 3); reta(d, (x + 1, y - 1), (x + 5, y - 5), ACO, 6); poli(d, cor, (x + 3, y - 8), (x + 9, y - 2), (x + 16, y - 10), (x + 15, y - 16))
def tinta_(d, x, y, r, cor):
    disco(d, x, y, r, cor)
    for g in (20, 100, 170, 250, 320): disco(d, x + r * 1.15 * math.cos(math.radians(g)), y + r * .95 * math.sin(math.radians(g)), max(r // 3, 1), cor)
def punho_(d, x, y, cor="#e07a2a"):
    d.rounded_rectangle([x - 9, y - 8, x + 9, y + 8], 4, fill=cor); cx(d, x - 18, y - 5, 10, 11, BRANCO)
    for k in (-6, -2, 2, 6): cx(d, x + 6, y + k - 1, 5, 3, "#ffb06a")
def moto_(d, x, y): anel(d, x - 12, y + 7, 6, BRANCO, 2); anel(d, x + 12, y + 7, 6, BRANCO, 2); poli(d, "#ff8a2e", (x - 13, y + 5), (x - 8, y - 4), (x + 8, y - 5), (x + 12, y + 5), (x, y + 7)); reta(d, (x + 8, y - 4), (x + 5, y - 12), ACO, 2); reta(d, (x + 2, y - 12), (x + 7, y - 12), ACO, 2); cx(d, x - 18, y - 13, 12, 10, OURO)
def fone_(d, x, y, cor="#7d8aa0"): anel(d, x, y, 11, cor, 3, 180, 360); cx(d, x - 14, y - 1, 6, 11, cor); cx(d, x + 9, y - 1, 6, 11, cor)
def nucleo_(d, x, y, r=12):
    disco(d, x, y, r, OURO)
    for g in (30, 150, 270): d.pieslice([x - r + 1, y - r + 1, x + r - 1, y + r - 1], g, g + 60, fill=ESCURO)
    disco(d, x, y, r // 3 + 1, OURO); disco(d, x, y, r // 4, ESCURO)

# Crusi
def bandejao(d): cx(d, 8, 10, 38, 19, ACO); cx(d, 11, 13, 14, 7, BRANCO); cx(d, 28, 13, 15, 7, "#8a4a2c"); cx(d, 11, 22, 32, 5, "#7ed957"); coracao(d, 53, 14, 6)
def brisa(d): folha_c(d, 22, 20, 14); nuvem_(d, 48, 14, 7, "#d6ffe0"); nuvem_(d, 44, 27, 5, BRANCO)
def folha_c(d, x, y, r, cor="#5fd36a"):
    for g in (-70, -35, 0, 35, 70):
        a = math.radians(g); c = r * (1 if g == 0 else .85); poli(d, cor, (x, y + 7), (x + c * .5 * math.sin(a) - 3 * math.cos(a), y + 7 - c * .7 * math.cos(a)), (x + 1.3 * c * math.sin(a), y + 7 - 1.4 * c * math.cos(a)), (x + c * .5 * math.sin(a) + 3 * math.cos(a), y + 7 - c * .7 * math.cos(a)))
    reta(d, (x, y + 7), (x, y + 14), "#2f8f45", 2)
def moletom(d): poli(d, "#2c3a6a", (20, 6), (44, 6), (57, 17), (51, 24), (45, 19), (45, 33), (19, 33), (19, 19), (13, 24), (7, 17)); poli(d, ESCURO, (26, 6), (38, 6), (32, 12)); num_(d, 23, 17, "USP", OURO)
def gabarito(d):
    folha(d, 24, 18)
    for i in range(4): disco(d, 19, 8 + i * 6, 2, VERDE); cx(d, 24, 7 + i * 6, 8, 2, "#7d8aa0")
    reta(d, (42, 20), (47, 26), CLARO_V, 4); reta(d, (47, 26), (57, 9), CLARO_V, 4)
def expoente(d): calc_(d, 20, 18); d.text((36, 12), "x", fill=BRANCO); d.text((45, 4), "2", fill=OURO); cx(d, 36, 27, 20, 3, CLARO_F)
def porcentagem(d): disco(d, 22, 10, 7, OURO); disco(d, 22, 10, 3, VERM); disco(d, 43, 26, 7, OURO); disco(d, 43, 26, 3, VERM); reta(d, (18, 32), (46, 4), BRANCO, 4)
def restozero(d): caveirinha(d, 18, 16); cx(d, 31, 14, 9, 3, BRANCO); cx(d, 31, 20, 9, 3, BRANCO); anel(d, 51, 18, 9, OURO, 4)
def derivada(d): reta(d, (8, 31), (57, 31), BRANCO, 2); reta(d, (10, 4), (10, 33), BRANCO, 2); d.line([(11, 29), (24, 27), (34, 20), (42, 6)], fill=OURO, width=3); reta(d, (20, 32), (52, 3), CLARO_F, 2)
def parcela(d): calc_(d, 16, 18); mais(d, 34, 18, 6, OURO); calc_(d, 51, 18)
def raizcubica(d): d.line([(8, 19), (14, 17), (21, 31), (29, 6), (56, 6)], fill=CLARO_M, width=4); num_(d, 9, 3, "3", OURO); num_(d, 38, 13, "x", BRANCO); brilho(d, 53, 26, 5)
def prova(d): folha(d, 22, 18, -8); num_(d, 17, 11, "10", VERM); relogio(d, 47, 18, 11)
def fumace(d): nuvem_(d, 20, 23, 9, "#7ed957"); nuvem_(d, 40, 15, 11, "#a6e87a"); folha_c(d, 41, 14, 8, "#2f8f45"); gota(d, 55, 28, 4)
def teorema(d): poli(d, "#5a3aa8", (8, 32), (8, 7), (42, 32)); poli(d, ESCURO, (13, 27), (13, 18), (25, 27)); raio(d, 48, 16, 14)
def fractal(d):
    for x, y, r in ((32, 24, 17), (14, 25, 9), (50, 25, 9), (32, 5, 6)): poli(d, OURO, (x, y - r), (x + r, y + r // 2), (x - r, y + r // 2)); poli(d, VERM, (x - r // 2, y - r // 4), (x + r // 2, y - r // 4), (x, y + r // 2))
def hotbox(d): cx(d, 7, 4, 50, 29, "#5a4a3a"); nuvem_(d, 20, 24, 9, "#a6e87a"); nuvem_(d, 44, 23, 9, "#7ed957"); cx(d, 24, 7, 16, 9, "#8fe3ff"); nuvem_(d, 33, 17, 6, "#d6ffe0")
# Zurui
def dominio(d): poli(d, OURO, (12, 26), (9, 8), (21, 17), (32, 4), (43, 17), (55, 8), (52, 26)); cx(d, 12, 27, 41, 5, "#d9a020"); disco(d, 32, 20, 3, VERM)
def fiorestante(d):
    disco(d, 26, 22, 12, PELE); d.arc([24, -4, 44, 18], 110, 260, fill="#d9b05a", width=2); cx(d, 21, 21, 3, 3, ESCURO); cx(d, 30, 21, 3, 3, ESCURO); cx(d, 23, 28, 8, 2, VERM); brilho(d, 20, 14, 4)
    for y in (12, 20, 28): reta(d, (45, y), (57, y), CLARO_V, 2)
def puffer(d):
    for y in range(4, 32, 7): d.rounded_rectangle([14, y, 30, y + 6], 3, fill="#3a3a48"); d.rounded_rectangle([34, y, 50, y + 6], 3, fill="#3a3a48"); d.rounded_rectangle([5, y, 12, y + 6], 3, fill="#2a2a36"); d.rounded_rectangle([52, y, 59, y + 6], 3, fill="#2a2a36")
    cx(d, 31, 4, 3, 28, "#8a3535")
def silenciar(d): micro_(d, 24, 19); reta(d, (8, 5), (40, 32), VERM, 4); relogio(d, 52, 13, 8)
def berro(d): micro_(d, 18, 20); grito_(d, 29, 14, 4)
def empolgado(d): pessoa(d, 18, 13, "#24242c"); cx(d, 14, 8, 9, 3, "#d9b05a"); [poli(d, CLARO_F, (32 + k, 31), (40 + k, 4), (43 + k, 9), (37 + k, 32)) for k in (0, 9, 18)]
def treta(d): punho_(d, 20, 18, "#c4332a"); d.rounded_rectangle([48, 9, 62, 27], 4, fill="#2350a8"); estrela(d, 39, 18, 12, OURO, 8, .5)
def caixona(d): cx(d, 8, 3, 24, 31, "#2a2535"); disco(d, 20, 10, 4, ACO); disco(d, 20, 23, 8, ACO); disco(d, 20, 23, 3, ESCURO); grito_(d, 32, 18, 4)
def atrasado(d): relogio(d, 14, 18, 11); [cx(d, 29, y, 10, 2, BRANCO) for y in (11, 18, 25)]; pessoa(d, 49, 14, "#24242c"); cx(d, 45, 9, 9, 3, "#d9b05a")
def banimento(d): poli(d, MADEIRA, (28, 17), (32, 13), (52, 30), (48, 34)); poli(d, "#c9a0ff", (12, 13), (24, 1), (36, 13), (24, 25)); poli(d, ROXO, (16, 13), (24, 5), (32, 13), (24, 21)); estrela(d, 10, 28, 7, CLARO_M, 8)
def eco(d): fone_(d, 18, 17); raio(d, 47, 17, 14); grito_(d, 18, 20, 3, CLARO_M)
def gelonacall(d): fone_(d, 24, 18, "#8fe3ff"); gelo(d, 48, 13, 10); gelo(d, 48, 29, 5)
def vacuo(d): micro_(d, 18, 20); espiral(d, 45, 17, 13)
def estrondo(d): cx(d, 23, 5, 18, 27, "#2a2535"); disco(d, 32, 21, 7, ACO); raio(d, 12, 17, 14); raio(d, 53, 17, 14); disco(d, 32, 10, 3, OURO)
def modolento(d): micro_(d, 20, 20); gelo(d, 45, 12, 10); relogio(d, 50, 27, 6)
# Markin
def avental(d): poli(d, "#3a3844", (24, 3), (40, 3), (42, 14), (50, 17), (52, 34), (12, 34), (14, 17), (22, 14)); burger_(d, 32, 20, 7)
def capacete(d): d.pieslice([12, 3, 50, 41], 180, 360, fill=BRANCO); cx(d, 12, 22, 27, 9, BRANCO); cx(d, 29, 13, 24, 9, "#3a6ea8"); cx(d, 28, 3, 6, 9, "#ff8a2e")
def combofamilia(d): burger_(d, 15, 20, 9); cx(d, 29, 17, 13, 15, VERM); [cx(d, 30 + k * 3, 7 + k % 2 * 3, 2, 13, OURO) for k in range(4)]; poli(d, BRANCO, (46, 12), (59, 12), (56, 32), (49, 32)); reta(d, (53, 12), (56, 3), VERM, 2)
def lanchinho(d): moto_(d, 24, 19); coracao(d, 51, 13, 8)
def espatula(d): espat_(d, 28, 19); brilho(d, 52, 10, 6); brilho(d, 14, 10, 4)
def motor(d): cx(d, 12, 12, 26, 17, "#7d8aa0"); [cx(d, 12, y, 26, 2, ACO) for y in (14, 19, 24)]; cx(d, 18, 5, 13, 7, "#ff8a2e"); cx(d, 38, 21, 14, 5, ACO); chama(d, 56, 21, 6)
def buzina(d): poli(d, OURO, (20, 14), (42, 4), (42, 32), (20, 22)); disco(d, 13, 18, 8, ESCURO); disco(d, 13, 18, 6, "#3a3844"); grito_(d, 42, 18, 3)
def malpassado(d): d.ellipse([10, 7, 48, 31], fill="#7a2a20"); d.ellipse([15, 11, 43, 27], fill="#e0505a"); osso(d, 47, 11, 7); caveirinha(d, 28, 18)
def duplo(d): burger_(d, 32, 14, 12); cx(d, 20, 24, 25, 3, "#7ed957"); cx(d, 20, 27, 25, 3, "#6b3520"); cx(d, 20, 30, 25, 3, "#e09a45"); estrela(d, 53, 10, 6); estrela(d, 11, 10, 6)
def entregaexpressa(d): moto_(d, 38, 19); [cx(d, 3, y, l, 2, CLARO_M) for y, l in ((10, 12), (17, 9), (24, 14))]
def pimenta(d): poli(d, VERM, (14, 14), (28, 10), (42, 17), (53, 30), (36, 28), (20, 25)); reta(d, (18, 13), (11, 5), VERDE, 3); chama(d, 45, 10, 8)
def maionese(d): poli(d, "#e8e6b0", (22, 12), (38, 12), (41, 33), (19, 33)); poli(d, "#7ed957", (27, 12), (33, 12), (30, 3)); gota(d, 48, 14, 5); gota(d, 53, 27, 4); caveirinha(d, 30, 22)
def chapaeletrica(d): cx(d, 7, 20, 38, 6, "#4a4f5a"); cx(d, 11, 26, 4, 7, ACO); cx(d, 37, 26, 4, 7, ACO); burger_(d, 25, 10, 9); raio(d, 53, 16, 14)
def flambado(d): chama(d, 14, 20, 11); chama(d, 50, 20, 11); chama(d, 32, 8, 9); burger_(d, 32, 22, 11)
def escapamento(d): cx(d, 5, 16, 26, 9, ACO); disco(d, 31, 20, 5, ESCURO); nuvem_(d, 47, 21, 7, "#7ed957"); nuvem_(d, 52, 9, 5, "#a6e87a")
# Naka
def sorteio(d): [poli(d, c, (x, y), (x + 17, y - 4), (x + 19, y + 7), (x + 2, y + 11)) for x, y, c in ((8, 9, "#ffe27a"), (18, 20, OURO))]; coracao(d, 49, 16, 9)
def segurancas(d): [pessoa(d, x, 13, "#1c1a24") for x in (14, 50)]; [cx(d, x - 4, 12, 9, 2, ESCURO) for x in (14, 50)]; escudo(d, 32, 16, 11, "#4f7fd0")
def cofre(d): cx(d, 14, 3, 36, 28, "#5d6a7d"); d.rectangle([18, 7, 45, 27], outline=ACO, width=2); anel(d, 32, 17, 6, OURO, 3); cx(d, 18, 31, 5, 3, ACO); cx(d, 42, 31, 5, 3, ACO)
def carta_(d, x, y, t, cor): d.rounded_rectangle([x, y, x + 15, y + 22], 2, fill=BRANCO); d.text((x + 5, y + 4), t, fill=cor)
def blefe(d): carta_(d, 12, 8, "A", VERM); carta_(d, 30, 5, "?", ESCURO); d.ellipse([46, 11, 60, 21], fill=BRANCO); disco(d, 53, 16, 3, ESCURO)
def fichaalta(d): ficha_(d, 26, 18, 15); brilho(d, 50, 9, 6); brilho(d, 52, 27, 4)
def dadoviciado(d): dado_(d, 22, 18, 22); dado_(d, 47, 22, 16); brilho(d, 48, 7, 5)
def allin(d): [ficha_(d, x, y, 7, c) for x, y, c in ((14, 28, "#c9282d"), (28, 28, "#2f6fe0"), (42, 28, "#2f8f45"), (21, 18, "#c9282d"), (35, 18, "#2f6fe0"), (28, 8, OURO))]; seta(d, 54, 14, 7, CLARO_F)
def cobrador(d): pessoa(d, 18, 13, "#1c1a24"); cx(d, 13, 11, 11, 3, ESCURO); reta(d, (30, 31), (50, 7), "#c08a4a", 5); caveirinha(d, 51, 25)
def pilha(d): [ficha_(d, 20, 28 - k * 5, 8, ("#c9282d", "#2f6fe0")[k % 2]) for k in range(4)]; mais(d, 36, 18, 4, OURO); ficha_(d, 51, 18, 9)
def roda_(d, x, y, r): [d.pieslice([x - r, y - r, x + r, y + r], g, g + 45, fill=(VERM, "#2a2535")[g // 45 % 2]) for g in range(0, 360, 45)]; anel(d, x, y, r, OURO, 2); disco(d, x, y, r // 3, OURO)
def girodasorte(d): roda_(d, 23, 18, 15); relogio(d, 50, 18, 9)
def bancaquebra(d): cx(d, 9, 19, 38, 8, "#2f8f45"); reta(d, (13, 27), (11, 34), MADEIRA, 3); reta(d, (43, 27), (45, 34), MADEIRA, 3); poli(d, ESCURO, (25, 17), (31, 17), (27, 23), (31, 28), (24, 28), (27, 22)); estrela(d, 28, 11, 11, CLARO_M, 9); ficha_(d, 54, 12, 6)
def uranio(d): ficha_(d, 25, 18, 15, "#4fa83a"); nucleo_(d, 25, 18, 9); gota(d, 51, 20, 6)
def cacaniquel(d): cx(d, 9, 4, 36, 28, "#8a3fe0"); [cx(d, 12 + k * 11, 11, 9, 12, BRANCO) for k in range(3)]; [d.text((14 + k * 11, 11), "7", fill=VERM) for k in range(3)]; reta(d, (48, 20), (48, 8), ACO, 2); disco(d, 48, 7, 3, VERM); raio(d, 57, 20, 10)
def cassino(d): roda_(d, 32, 18, 15); dado_(d, 10, 22, 14); dado_(d, 54, 22, 14, 5); estrela(d, 32, 18, 7)
def chuvaacida(d): nuvem_(d, 32, 9, 9, "#6b7a5a"); nucleo_(d, 32, 26, 8); [gota(d, x, y, 3) for x, y in ((13, 24), (20, 30), (45, 29), (52, 23))]
# Ítalos
def cafepreto(d): cx(d, 16, 12, 22, 19, BRANCO); d.ellipse([16, 9, 37, 16], fill="#2b1710"); anel(d, 41, 21, 6, BRANCO, 3); [reta(d, (x, 7), (x + 2, 1), "#d6ffe0", 2) for x in (21, 29)]; coracao(d, 55, 13, 5)
def folga(d): reta(d, (10, 5), (10, 33), MADEIRA, 3); reta(d, (54, 5), (54, 33), MADEIRA, 3); d.chord([8, 0, 56, 30], 0, 180, fill=CLARO_V); disco(d, 22, 14, 5, PELE); cx(d, 17, 9, 11, 3, "#b89a6e"); cx(d, 27, 13, 20, 6, "#29282d")
def bonedasorte(d): d.pieslice([12, 6, 42, 36], 180, 360, fill="#c4a578"); cx(d, 38, 19, 18, 4, "#957a52"); [disco(d, 27 + a, 14 + b, 3, "#4fcf62") for a, b in ((-3, -3), (3, -3), (-3, 3), (3, 3))]
def saladetreino(d): bichinho_(d, 15, 21, 8); bichinho_(d, 49, 21, 8, "#8fe3ff"); escudo(d, 32, 15, 10, VERDE)
def bolapesada(d): bolac_(d, 28, 17, 14); cx(d, 48, 14, 4, 9, ACO); cx(d, 52, 9, 6, 19, "#7d8aa0")
def contraataque(d): bolac_(d, 32, 18, 9); [poli(d, CLARO_F, (32 + 11 * math.cos(a - .25), 18 + 11 * math.sin(a - .25)), (32 + 11 * math.cos(a + .25), 18 + 11 * math.sin(a + .25)), (32 + 21 * math.cos(a), 18 + 16 * math.sin(a))) for a in [math.radians(g) for g in range(0, 360, 45)]]
def pressa(d): pessoa(d, 44, 13, "#29282d"); cx(d, 39, 7, 11, 4, "#c4a578"); [reta(d, (8, y), (30, y), CLARO_F, 3) for y in (11, 19, 27)]
def captura(d): bicho(d, 47, 19); bolac_(d, 19, 18, 11); [reta(d, (30, y), (38, y), OURO, 2) for y in (13, 23)]
def bolaefeito(d): bolac_(d, 42, 16, 10); d.arc([6, 6, 42, 40], 190, 300, fill=OURO, width=3); d.arc([12, 12, 42, 40], 190, 290, fill=BRANCO, width=2); estrela(d, 55, 29, 5)
def bichoforte(d): bichinho_(d, 26, 19, 12); cx(d, 13, 9, 27, 3, VERM); relogio(d, 52, 17, 9)
def evolucao(d): bichinho_(d, 11, 25, 6); poli(d, CLARO_M, (21, 15), (28, 15), (28, 11), (35, 18), (28, 25), (28, 21), (21, 21)); bichinho_(d, 49, 20, 12, "#c06aff")
def tipogelo(d): bichinho_(d, 22, 20, 11, "#8fe3ff"); gelo(d, 48, 17, 11)
def tipotrovao(d): bichinho_(d, 22, 20, 11, "#ffe27a"); raio(d, 49, 17, 14)
def timelendario(d): bichinho_(d, 17, 21, 11); bichinho_(d, 47, 21, 11, "#c06aff"); estrela(d, 32, 8, 7)
def nevasca(d): nuvem_(d, 32, 11, 10, BRANCO); [gelo(d, x, y, 5) for x, y in ((13, 27), (26, 29), (39, 27), (52, 29))]
# Gian
def podnovo(d): vape_(d, 19, 19); brilho(d, 33, 8, 5); coracao(d, 48, 17, 8)
def cortina(d): nuvem_(d, 18, 24, 10, "#d6fff2"); nuvem_(d, 45, 24, 10, "#a8ead8"); nuvem_(d, 32, 13, 9, BRANCO); cx(d, 27, 18, 3, 3, ESCURO); cx(d, 34, 18, 3, 3, ESCURO)
def wifi(d): [anel(d, 26, 30, r, CLARO_V, 3, 225, 315) for r in (10, 17, 24)]; disco(d, 26, 29, 3, CLARO_V); escudo(d, 52, 17, 9, "#4f7fd0")
def prompt(d): d.rounded_rectangle([6, 5, 48, 31], 3, fill="#1a2430"); num_(d, 10, 8, ">_", CLARO_V); cx(d, 11, 22, 22, 2, ACO); cx(d, 11, 26, 15, 2, ACO); escudo(d, 52, 22, 9, VERDE)
def bateria(d): cx(d, 10, 10, 38, 18, ACO); cx(d, 48, 15, 4, 8, ACO); [cx(d, 13 + k * 9, 13, 7, 12, "#8cff6b") for k in range(4)]; raio(d, 30, 18, 9, BRANCO)
def tragoduplo(d): vape_(d, 11, 19); vape_(d, 26, 19, "#c06aff"); nuvem_(d, 47, 11, 7); nuvem_(d, 48, 26, 7, BRANCO)
def fiado(d): folha(d, 20, 18, -6, "#ffe27a"); cx(d, 13, 11, 14, 2, VERM); cx(d, 13, 17, 11, 2, VERM); cx(d, 13, 23, 14, 2, VERM); disco(d, 47, 18, 11, "#e8745a"); cx(d, 41, 15, 4, 3, ESCURO); cx(d, 49, 15, 4, 3, ESCURO); cx(d, 43, 23, 8, 2, ESCURO)
def golpebaixo(d): cx(d, 8, 8, 25, 21, "#2a2f3a"); cx(d, 10, 10, 21, 15, "#5ac8ff"); num_(d, 17, 11, "$", BRANCO); caveirinha(d, 47, 15); reta(d, (33, 27), (57, 31), OURO, 2)
def boleto(d): cx(d, 7, 6, 42, 24, BRANCO); [cx(d, 11 + k * 3, 17, 1 + k % 2, 10, ESCURO) for k in range(11)]; cx(d, 11, 9, 20, 3, VERM); caveirinha(d, 52, 21)
def juros(d): [cx(d, 9 + k * 9, 27 - k * 6, 7, 6 + k * 6, CLARO_M) for k in range(4)]; num_(d, 46, 6, "%", OURO); num_(d, 47, 18, "$", BRANCO)
def parcelado(d): d.rounded_rectangle([7, 8, 41, 29], 3, fill="#8a3fe0"); cx(d, 7, 13, 35, 4, ESCURO); num_(d, 13, 17, "12x", BRANCO); relogio(d, 51, 18, 9)
def mentolado(d): vape_(d, 16, 19, "#8fe3ff"); nuvem_(d, 36, 13, 7, "#d6f6ff"); gelo(d, 51, 22, 9)
def essencia(d): cx(d, 18, 12, 18, 21, "#7ed957"); cx(d, 22, 4, 10, 8, BRANCO); cx(d, 20, 18, 14, 9, BRANCO); disco(d, 27, 22, 3, VERM); gota(d, 47, 15, 5); gota(d, 53, 27, 4)
def vapegelo(d): vape_(d, 32, 19, "#8fe3ff"); gelo(d, 13, 14, 10); gelo(d, 51, 14, 10); gelo(d, 14, 30, 4); gelo(d, 50, 30, 4)
def narguile(d): cx(d, 23, 27, 14, 6, "#7ed957"); poli(d, "#8a3fe0", (22, 27), (38, 27), (33, 17), (27, 17)); cx(d, 28, 8, 4, 10, OURO); cx(d, 25, 5, 10, 4, VERM); d.arc([32, 12, 56, 34], 180, 60, fill="#c9a0ff", width=2); nuvem_(d, 13, 11, 6, "#a6e87a")
# Nico
def caderno(d): cx(d, 11, 4, 30, 28, BRANCO); [disco(d, 11, y, 2, ACO) for y in range(7, 32, 6)]; pessoa(d, 27, 12, "#ff9fd0"); escudo(d, 50, 20, 9, VERDE)
def abraco(d): pessoa(d, 24, 14, "#ff9fd0"); pessoa(d, 35, 14, VERDE); reta(d, (21, 23), (38, 24), PELE, 3); coracao(d, 51, 10, 6)
def lanchedatarde(d): poli(d, "#e09a45", (8, 30), (22, 8), (38, 30)); cx(d, 10, 26, 27, 3, "#7ed957"); cx(d, 43, 14, 13, 17, "#ff9fd0"); reta(d, (50, 14), (54, 4), BRANCO, 2)
def elogio(d): d.rounded_rectangle([8, 4, 48, 25], 5, fill=BRANCO); poli(d, BRANCO, (15, 23), (25, 23), (14, 33)); coracao(d, 20, 12, 6); coracao(d, 36, 12, 6); brilho(d, 55, 25, 5)
def pincelao(d): pincel_(d, 28, 19, VERM); brilho(d, 53, 24, 5); brilho(d, 14, 9, 4)
def tracofirme(d): d.line([(6, 27), (20, 14), (33, 24), (52, 8)], fill=VERM, width=5); estrela(d, 52, 9, 8); disco(d, 6, 27, 2, VERM)
def telona(d): reta(d, (14, 34), (24, 4), MADEIRA, 3); reta(d, (50, 34), (40, 4), MADEIRA, 3); cx(d, 9, 5, 46, 22, BRANCO); cx(d, 11, 18, 42, 7, "#5ea83f"); disco(d, 44, 12, 4, OURO); poli(d, "#4db8ff", (13, 18), (22, 9), (31, 18))
def prazo(d): cx(d, 8, 6, 26, 26, BRANCO); cx(d, 8, 6, 26, 7, VERM); anel(d, 21, 22, 6, VERM, 2); [poli(d, CLARO_F, (38 + k, 31), (45 + k, 6), (48 + k, 11), (42 + k, 32)) for k in (0, 9)]
def borracha(d): poli(d, "#ff9fd0", (12, 21), (30, 6), (44, 16), (26, 32)); poli(d, "#4db8ff", (23, 12), (30, 6), (44, 16), (37, 22)); caveirinha(d, 52, 25)
def encomenda(d): cx(d, 11, 11, 30, 21, "#c08a4a"); cx(d, 23, 11, 6, 21, "#e8d0a0"); num_(d, 13, 17, "$", BRANCO); pincel_(d, 45, 17, CLARO_M)
def guache(d): cx(d, 10, 14, 19, 18, "#4db8ff"); cx(d, 8, 9, 23, 5, BRANCO); tinta_(d, 40, 25, 6, "#8fe3ff"); gelo(d, 50, 11, 8)
def neon(d): anel(d, 24, 18, 13, "#ff5fe0", 4); anel(d, 24, 18, 13, BRANCO, 1); raio(d, 24, 18, 9, "#8ff0ff"); raio(d, 51, 17, 13)
def moldura(d): orbita_(d); cx(d, 21, 7, 23, 23, "#c08a2a"); cx(d, 24, 10, 17, 17, "#8fe3ff"); coracao(d, 32, 17, 5); pincel_(d, 10, 22)
def aquarela(d): tinta_(d, 17, 14, 9, VERM); tinta_(d, 46, 14, 9, "#4db8ff"); tinta_(d, 32, 26, 8, OURO)
def galeria(d): [cx(d, x, 7, 15, 18, "#c08a2a") or cx(d, x + 2, 9, 11, 14, c) for x, c in ((5, "#8fe3ff"), (25, "#ff9fd0"), (45, "#8fe3ff"))]; gelo(d, 32, 28, 6)
# Kaik
def garrafa(d): cx(d, 20, 9, 14, 24, "#7d9440"); cx(d, 22, 3, 10, 6, ACO); cx(d, 20, 16, 14, 4, OURO); coracao(d, 48, 17, 8)
def valetransporte(d): d.rounded_rectangle([7, 7, 45, 29], 3, fill="#2f6fe0"); cx(d, 12, 12, 20, 10, BRANCO); [cx(d, 13 + k * 5, 13, 4, 4, "#2f6fe0") for k in range(4)]; disco(d, 16, 23, 3, ESCURO); disco(d, 28, 23, 3, ESCURO); [poli(d, CLARO_V, (x, 11), (x + 6, 18), (x, 25)) for x in (48, 55)]
def luva(d): punho_(d, 26, 18); escudo(d, 50, 17, 10, VERDE)
def feriado(d): disco(d, 45, 11, 8, OURO); cx(d, 6, 27, 52, 6, "#e8d090"); reta(d, (20, 28), (24, 9), MADEIRA, 3); [poli(d, "#4fcf62", (24, 9), (24 + a, 5 + b), (24 + a, 11 + b)) for a, b in ((-13, 0), (12, 0), (-8, -4), (8, 7))]; coracao(d, 46, 24, 5)
def soqueira(d): d.rounded_rectangle([9, 11, 47, 28], 6, fill=OURO); [disco(d, 16 + k * 8, 17, 3, ESCURO) for k in range(4)]; [poli(d, ACO, (12 + k * 8, 11), (20 + k * 8, 11), (16 + k * 8, 3)) for k in range(4)]; brilho(d, 55, 20, 5)
def metabatida(d): [anel(d, 24, 18, r, c, 4) for r, c in ((15, VERM), (8, VERM))]; disco(d, 24, 18, 3, VERM); punho_(d, 46, 18)
def horista(d): relogio(d, 18, 18, 13); punho_(d, 50, 12); punho_(d, 48, 27, "#c4332a")
def bateponto(d): cx(d, 9, 3, 26, 30, "#5d6a7d"); relogio(d, 22, 12, 7); cx(d, 14, 23, 16, 7, BRANCO); caveirinha(d, 49, 17)
def cotovelada(d): reta(d, (10, 30), (32, 12), PELE, 9); reta(d, (32, 12), (22, 5), "#7d9440", 9); estrela(d, 45, 14, 14, CLARO_F, 9, .5)
def bancohoras(d): poli(d, "#c9a0ff", (32, 2), (55, 12), (9, 12)); [cx(d, x, 13, 5, 14, BRANCO) for x in (13, 46)]; cx(d, 9, 28, 46, 5, "#c9a0ff"); relogio(d, 32, 20, 7)
def estresse(d): disco(d, 32, 22, 12, PELE); cx(d, 25, 19, 5, 3, ESCURO); cx(d, 35, 19, 5, 3, ESCURO); cx(d, 27, 28, 11, 2, VERM); raio(d, 12, 12, 10, CLARO_M); raio(d, 53, 12, 10, CLARO_M); nuvem_(d, 32, 7, 5, ACO)
def fritando(d): cx(d, 10, 23, 34, 5, "#3a3844"); cx(d, 44, 23, 14, 3, MADEIRA); punho_(d, 29, 15); chama(d, 16, 30, 5); chama(d, 28, 31, 5); chama(d, 39, 30, 5)
def arcondicionado(d): d.rounded_rectangle([8, 4, 56, 17], 3, fill=BRANCO); cx(d, 12, 13, 40, 2, "#7d8aa0"); num_(d, 40, 2, "16", "#2f6fe0"); [gelo(d, x, 26, 5) for x in (16, 32, 48)]
def burnout(d): chama(d, 14, 21, 12); chama(d, 50, 21, 12); punho_(d, 34, 18, VERM); chama(d, 32, 6, 6)
def friocorp(d): cx(d, 9, 5, 19, 28, "#5d6a7d"); [cx(d, 12 + a * 7, 8 + b * 7, 4, 4, "#8fe3ff") for a in range(2) for b in range(3)]; punho_(d, 46, 14, "#4db8ff"); gelo(d, 45, 29, 6)


CLASSES = {
    "defesa": (folego, colheita, gangue, costas, familia, bora, liminar, bis, turne, cargo, portao, reptil, plantao, exgordo, marmita, habeas, acordo, palidez, camarim, duble, apoio,
        bandejao, brisa, moletom, gabarito, dominio, fiorestante, puffer, silenciar, avental, capacete, combofamilia, lanchinho, sorteio, segurancas, cofre, blefe, cafepreto, folga, bonedasorte, saladetreino, podnovo, cortina, wifi, prompt, caderno, abraco, lanchedatarde, elogio, garrafa, valetransporte, luva, feriado),
    "fisico": (afiada, paizao, escudada, buff, hotfix, fossil, cratera, coadjuvantes, topamais, topaja, chicote, foices, prego, barrigada, clausula, multa, palheta, chifrada, ossada, raivajorge, foguinho, azeda, mofo,
        expoente, porcentagem, restozero, derivada, parcela, berro, empolgado, treta, caixona, atrasado, espatula, motor, buzina, malpassado, duplo, fichaalta, dadoviciado, allin, cobrador, pilha, bolapesada, contraataque, pressa, captura, bolaefeito, bateria, tragoduplo, fiado, golpebaixo, boleto, pincelao, tracofirme, telona, prazo, borracha, soqueira, metabatida, horista, bateponto, cotovelada),
    "magico": (barrado, pagina, edicao, recurso, distorcao, volume, microfonia, afinacao, monologo, close, lista, playlist, churrasco, cartao, processo, vademecum, amplificador, sugaalma, brasa, extincao, cafe, cantiga,
        raizcubica, prova, fumace, teorema, banimento, eco, gelonacall, vacuo, entregaexpressa, pimenta, maionese, chapaeletrica, girodasorte, bancaquebra, uranio, cacaniquel, bichoforte, evolucao, tipogelo, tipotrovao, juros, parcelado, mentolado, essencia, encomenda, guache, neon, moldura, bancohoras, estresse, fritando, arcondicionado),
    "fusao": (inferno, estocolmo, churrascao, intoxicacao, geladeira, supremo, boiada, beijo, meteoro, radioativo,
        fractal, hotbox, estrondo, modolento, flambado, escapamento, cassino, chuvaacida, timelendario, nevasca, vapegelo, narguile, aquarela, galeria, burnout, friocorp),
}


# Ícones das ults: um símbolo grande por pessoa, em 36x36.
def ult_iuri(d):
    for i in range(3):
        anel(d, 18, 18, 15 - i * 4, ("#1f7a4c", "#4fbf85", "#c9ffdf")[i], 3, i * 70, i * 70 + 250)
    reta(d, (6, 31), (23, 11), MADEIRA, 3); poli(d, ACO, (18, 9), (27, 5), (33, 13), (32, 23), (27, 14), (21, 13)); reta(d, (28, 7), (32, 21), BRANCO, 1)
def ult_bampa(d):
    for y, x, c in ((8, 2, "#ffb35c"), (15, 0, "#ff7a35"), (22, 3, "#ffb35c"), (29, 1, "#ff7a35")): reta(d, (x, y), (x + 13, y), c, 2)
    poli(d, "#2350a8", (6, 14), (18, 12), (20, 20), (8, 24)); poli(d, "#c4332a", (17, 9), (24, 8), (25, 20), (34, 21), (34, 27), (18, 27)); cx(d, 18, 27, 17, 3, BRANCO); estrela(d, 31, 11, 6)
def ult_dantas(d):
    poli(d, "#a4602f", (6, 12), (18, 3), (25, 12), (13, 21)); poli(d, OURO, (4, 13), (7, 11), (15, 21), (12, 23)); poli(d, OURO, (17, 3), (20, 1), (28, 11), (25, 13))
    reta(d, (18, 15), (32, 30), MADEIRA, 4); cx(d, 2, 29, 20, 4, "#6b3a1e"); cx(d, 4, 26, 16, 3, OURO); brilho(d, 30, 5, 5)
def ult_aboema(d):
    poli(d, "#5a2a6e", (0, 0), (8, 0), (20, 35), (6, 35)); poli(d, "#2f5f9e", (28, 0), (36, 0), (30, 35), (16, 35))
    poli(d, "#ff4f7b", (6, 24), (12, 18), (17, 21), (21, 25), (18, 32), (11, 34), (6, 31)); disco(d, 13, 27, 3, ESCURO); reta(d, (15, 23), (29, 7), MADEIRA, 3); cx(d, 27, 3, 6, 6, BRANCO); estrela(d, 9, 9, 5); estrela(d, 29, 20, 4, "#6fd8ff")
def ult_junin(d):
    for a in range(-60, 61, 30): reta(d, (18, 31), (18 + 20 * math.sin(math.radians(a)), 31 - 14 * math.cos(math.radians(a))), "#ff8a2e", 2)
    d.ellipse([2, 26, 33, 35], fill="#6b4a30"); d.ellipse([8, 28, 27, 34], fill="#2b1710")
    cx(d, 15, 6, 7, 20, BRANCO); disco(d, 14, 5, 4, BRANCO); disco(d, 22, 5, 4, BRANCO); disco(d, 14, 26, 4, BRANCO); disco(d, 22, 26, 4, BRANCO); cx(d, 19, 8, 2, 16, "#cbbf9d")


def ult_crusi(d):
    reta(d, (3, 32), (34, 32), "#5a7a88", 2); reta(d, (4, 2), (4, 34), "#5a7a88", 2)
    poli(d, "#3f8fb0", (6, 31), (10, 22), (16, 17), (22, 18), (28, 10), (32, 6), (32, 31))
    d.line([(6, 28), (10, 21), (16, 16), (22, 17), (28, 9), (32, 5)], fill="#9fd8e8", width=2); d.arc([15, 1, 23, 11], 170, 360, fill=BRANCO, width=2); reta(d, (15, 7), (15, 28), BRANCO, 2); d.arc([7, 23, 15, 33], 0, 180, fill=BRANCO, width=2)
def ult_zurui(d):
    disco(d, 5, 18, 8, PELE); cx(d, 0, 8, 11, 4, "#d9b05a"); d.ellipse([5, 16, 12, 24], fill=ESCURO)
    for i, r in enumerate((8, 15, 22)): anel(d, 10, 19, r, ("#ffe27a", "#ffb35c", VERM)[i], 4, -48, 48)
def ult_markin(d): anel(d, 18, 18, 16, "#ffb35c", 2, 20, 330); moto_(d, 19, 18)
def ult_naka(d):
    d.ellipse([10, 2, 26, 26], fill="#4a5a3a"); poli(d, "#6b7a5a", (8, 34), (13, 23), (23, 23), (28, 34)); cx(d, 10, 11, 17, 4, OURO); nucleo_(d, 18, 13, 5); reta(d, (4, 4), (4, 16), BRANCO, 2); reta(d, (32, 4), (32, 16), BRANCO, 2)
def ult_italos(d):
    for g in range(0, 360, 60): bolac_(d, round(18 + 12 * math.sin(math.radians(g))), round(18 - 12 * math.cos(math.radians(g))), 5)
    bichinho_(d, 18, 19, 6, "#ffd05a")
def ult_gian(d): nuvem_(d, 18, 13, 11, "#ff9fd0"); nuvem_(d, 18, 24, 9, "#ffd0e8"); poli(d, VERM, (12, 14), (24, 14), (18, 25)); poli(d, "#4fcf62", (11, 14), (25, 14), (18, 9)); [cx(d, x, y, 1, 1, BRANCO) for x, y in ((16, 17), (20, 17), (18, 20))]
def ult_nico(d): [d.arc([18 - r, 18 - r, 18 + r, 18 + r], g, g + 230, fill=c, width=5) for r, g, c in ((17, 0, "#ff4d4d"), (12, 120, "#4db8ff"), (7, 240, "#ffd84d"))]; pincel_(d, 18, 18, "#ff5fa8")
def ult_kaik(d): estrela(d, 18, 18, 18, "#a8c86a", 10, .6); [punho_(d, x, y, c) for x, y, c in ((23, 8, "#b85a18"), (18, 27, "#b85a18"), (25, 18, "#e07a2a"))]


ULTS = {ult_iuri: "#123a28", ult_bampa: "#4a1512", ult_dantas: "#2f1a52", ult_aboema: "#3a1230", ult_junin: "#4a2c0c",
        ult_crusi: "#0f2c3a", ult_zurui: "#3a2c0c", ult_markin: "#3a1a12", ult_naka: "#4a1010", ult_italos: "#3a1f12", ult_gian: "#12382f", ult_nico: "#2a1430", ult_kaik: "#2a3412"}


def loja_vida(d): coracao(d, 18, 13, 11); mais(d, 18, 17, 5, BRANCO)
def loja_dano(d):
    for s in (1, -1):
        X = lambda x: 18 + s * (x - 18)
        reta(d, (X(9), 26), (X(29), 5), ACO, 4); reta(d, (X(5), 21), (X(14), 30), OURO, 3); reta(d, (X(9), 26), (X(4), 32), MADEIRA, 4)
def loja_dinheiro(d):
    for x, y, c in ((7, 6, "#2f8f45"), (4, 11, "#46b358"), (1, 16, "#6fdc7c")):
        cx(d, x, y, 27, 15, c); d.rectangle([x + 2, y + 2, x + 24, y + 12], outline="#1c6b33")
    disco(d, 14, 23, 4, OURO)
def loja_xp(d):
    d.rounded_rectangle([2, 4, 33, 25], 4, fill="#4f9dff"); poli(d, "#4f9dff", (7, 24), (16, 24), (7, 33))
    poli(d, BRANCO, (17, 7), (25, 15), (20, 15), (20, 22), (14, 22), (14, 15), (9, 15))
def loja_ima(d):
    anel(d, 18, 16, 13, VERM, 8, 180, 360); cx(d, 5, 16, 8, 10, VERM); cx(d, 24, 16, 8, 10, VERM); cx(d, 5, 24, 8, 6, BRANCO); cx(d, 24, 24, 8, 6, BRANCO)
    reta(d, (18, 22), (18, 26), OURO, 2); reta(d, (18, 30), (18, 33), OURO, 2)

def loja_armadura(d): escudo(d, 18, 15, 13, "#4f7fd0"); mais(d, 18, 16, 6, BRANCO)
def loja_recuperacao(d): coracao(d, 14, 12, 10); relogio(d, 26, 25, 8)
def loja_recarga(d): giro(d, 17, 19, 12); estrela(d, 17, 19, 6)
def loja_area(d): anel(d, 18, 18, 15, CLARO_V, 2); anel(d, 18, 18, 9, CLARO_V, 2); disco(d, 18, 18, 4, BRANCO)
def loja_cadencia(d):
    for k in (0, 9, 18): poli(d, CLARO_F, (5 + k, 31), (13 + k, 4), (15 + k, 8), (10 + k, 32))
def loja_duracao(d):
    cx(d, 7, 3, 22, 4, MADEIRA); cx(d, 7, 29, 22, 4, MADEIRA); poli(d, BRANCO, (9, 7), (27, 7), (19, 18), (27, 29), (9, 29), (17, 18))
    poli(d, OURO, (13, 11), (23, 11), (18, 17)); poli(d, OURO, (18, 22), (25, 28), (11, 28))
def loja_velocidade(d):
    for x in (3, 13, 23): poli(d, "#6fd8ff", (x, 6), (x + 4, 6), (x + 11, 18), (x + 4, 30), (x, 30), (x + 6, 18))
def loja_sorte(d):
    reta(d, (18, 18), (23, 33), "#2a7d3c", 3)
    for x, y in ((12, 10), (24, 10), (12, 21), (24, 21)): disco(d, x, y, 6, "#4fcf62")
    disco(d, 18, 16, 3, CLARO_V)
def loja_maldicao(d):
    disco(d, 18, 15, 12, "#efe9ff"); cx(d, 12, 24, 13, 8, "#efe9ff"); disco(d, 13, 16, 3, ROXO); disco(d, 23, 16, 3, ROXO); cx(d, 17, 20, 3, 3, ESCURO)
    for x in (15, 18, 21): cx(d, x, 27, 1, 5, ESCURO)
def loja_reviver(d): d.ellipse([9, 1, 27, 8], outline=OURO, width=2); pessoa(d, 18, 16, "#ffe9a8"); brilho(d, 6, 14, 3); brilho(d, 30, 14, 3)
def loja_trocar(d): folha(d, 12, 15, -12, "#d9cff0"); folha(d, 23, 21, 12); poli(d, "#5ac8c8", (24, 2), (33, 7), (24, 12)); poli(d, "#5ac8c8", (11, 24), (2, 29), (11, 34))
def loja_banir(d): folha(d, 18, 18, 0); anel(d, 18, 18, 15, VERM, 4); reta(d, (8, 8), (28, 28), VERM, 4)
def loja_banguela(d):
    d.ellipse([2, 6, 33, 31], fill="#c43a5a"); d.ellipse([5, 10, 30, 28], fill="#3a0f1c"); d.ellipse([10, 20, 25, 29], fill="#ff8fa8")
    cx(d, 9, 10, 5, 6, BRANCO); cx(d, 23, 10, 5, 6, BRANCO); cx(d, 11, 23, 4, 5, BRANCO)


LOJA = {loja_vida: "#123a28", loja_dano: "#4a1c10", loja_dinheiro: "#2c3a10", loja_xp: "#12264a", loja_ima: "#451230",
        loja_armadura: "#14264a", loja_recuperacao: "#4a1522", loja_recarga: "#2f1a52", loja_area: "#16381c", loja_cadencia: "#4a2c0c", loja_duracao: "#3f3510",
        loja_velocidade: "#123548", loja_sorte: "#12331c", loja_maldicao: "#32104a", loja_reviver: "#43350e", loja_trocar: "#10383c", loja_banir: "#451512", loja_banguela: "#4a1c30"}


# Fotos e GIFs que passam no chat da abertura. GIF tem dois quadros: _1 e _2.
def chao_(d, y, cor): cx(d, 0, y, L, A - y, cor)
def cavalo_(d, x, y, q, cor="#8a5a34"):
    d.ellipse([x - 10, y - 5, x + 9, y + 5], fill=cor); poli(d, cor, (x + 5, y - 2), (x + 11, y - 12), (x + 16, y - 11), (x + 19, y - 6), (x + 13, y - 5), (x + 9, y + 3)); reta(d, (x - 10, y - 2), (x - 16, y + 3 - q * 4), "#3a2114", 3)
    for k, v in ((-8, -4), (-4, 4), (4, -4), (7, 4)): reta(d, (x + k, y + 3), (x + k + (v if q else -v // 2), y + 12), cor, 2)
    reta(d, (x + 4, y - 4), (x + 10, y - 13), "#3a2114", 2); cx(d, x + 14, y - 10, 1, 1, BRANCO)
def foto_cavalo_1(d, q=0): chao_(d, 27, "#4a4a55"); [cx(d, k - q * 5, 31, 7, 1, OURO) for k in range(2, 70, 14)]; moto_(d, 15 + q * 3, 18); cavalo_(d, 42, 14 - q * 2, q)
def foto_cavalo_2(d): foto_cavalo_1(d, 1)
def foto_canoa(d):
    chao_(d, 22, "#2f7fa0"); disco(d, 52, 8, 5, "#ffe27a"); pessoa(d, 30, 10, "#c4332a"); poli(d, MADEIRA, (8, 20), (56, 20), (48, 29), (16, 29)); reta(d, (38, 8), (46, 30), "#d8a05a", 2)
    for x in (4, 24, 46): cx(d, x, 32, 10, 1, "#8fd8ee")
def foto_caranguejo(d):
    chao_(d, 25, "#e0c07a"); pessoa(d, 9, 15, "#c4332a"); d.ellipse([28, 12, 56, 31], fill="#d9482f"); disco(d, 26, 12, 6, "#d9482f"); disco(d, 58, 11, 6, "#d9482f"); poli(d, "#8ec9e8", (26, 12), (22, 4), (30, 4)); poli(d, "#8ec9e8", (58, 11), (54, 3), (62, 3))
    for x in (37, 47): reta(d, (x, 13), (x, 8), "#d9482f", 2); disco(d, x, 7, 2, BRANCO); cx(d, x, 7, 1, 1, ESCURO)
    cx(d, 36, 23, 13, 2, ESCURO)
def foto_grafico(d):
    for y in (9, 17, 25): cx(d, 4, y, 56, 1, "#39424f")
    d.line([(5, 7), (15, 11), (22, 8), (32, 19), (39, 16), (54, 31)], fill="#ff4f5e", width=3); poli(d, "#ff4f5e", (58, 34), (49, 32), (57, 25))
def foto_nota10(d): poli(d, BRANCO, (14, 2), (46, 2), (50, 34), (18, 34)); [cx(d, 21, y, 24, 1, "#9aa3b8") for y in (14, 18, 22, 26)]; anel(d, 38, 9, 7, VERM, 2); num_(d, 33, 3, "10", VERM)
def foto_nota0(d): poli(d, BRANCO, (14, 2), (46, 2), (50, 34), (18, 34)); [cx(d, 21, y, 24, 1, "#9aa3b8") for y in (14, 18, 22, 26)]; anel(d, 38, 9, 7, VERM, 2); num_(d, 36, 3, "0", VERM)
def foto_olhos(d):
    for x, y, r in ((6, 26, 13), (22, 30, 12), (42, 29, 13), (58, 25, 13)): disco(d, x, y, r, "#1c4a2c")
    poli(d, "#d8ccb0", (22, 13), (15, 3), (19, 3), (27, 12)); poli(d, "#d8ccb0", (42, 13), (49, 3), (45, 3), (37, 12)); d.ellipse([22, 9, 42, 26], fill="#e8e0dc")
    for x in (27, 37): disco(d, x, 16, 2, VERM)
def foto_museu(d): chao_(d, 30, "#6b5138"); [disco(d, x, 15, 3, BRANCO) for x in range(16, 46, 5)]; [reta(d, (x, 15), (x + 1, 25), BRANCO, 2) for x in range(21, 42, 5)]; reta(d, (16, 15), (3, 25), BRANCO, 2); disco(d, 50, 9, 6, BRANCO); cx(d, 50, 8, 11, 6, BRANCO); disco(d, 50, 8, 1, ESCURO); reta(d, (25, 18), (22, 30), BRANCO, 3); reta(d, (40, 18), (42, 30), BRANCO, 3)
def foto_neblina(d): [nuvem_(d, x, y, 11, c) for x, y, c in ((14, 12, "#ffb8dc"), (48, 13, "#e79ad0"), (30, 25, "#ffd0ea"), (56, 29, "#ffb8dc"), (6, 30, "#e79ad0"))]; vape_(d, 32, 18)
def foto_erro(d): num_(d, 5, 3, ":(", BRANCO); [cx(d, 5, y, w, 2, BRANCO) for y, w in ((17, 44), (21, 36), (25, 40))]; cx(d, 47, 23, 11, 10, BRANCO); [cx(d, 49 + k % 3 * 3, 25 + k // 3 * 3, 2, 2, "#1f5fd0") for k in (0, 2, 4, 6, 7)]
def foto_lapide(d): chao_(d, 28, "#2f4a34"); d.rounded_rectangle([19, 4, 45, 40], 9, fill="#8b93a6"); num_(d, 24, 9, "RIP", ESCURO); cx(d, 24, 22, 17, 1, ESCURO); cx(d, 27, 25, 11, 1, ESCURO); chao_(d, 32, "#2f4a34"); disco(d, 10, 29, 3, "#ff7aa8")
def foto_desenho(d):
    cx(d, 8, 2, 48, 30, MADEIRA); cx(d, 10, 4, 44, 26, BRANCO)
    for x, c in ((17, VERM), (27, "#3f7dff"), (37, VERDE), (47, ROXO)): anel(d, x, 11, 3, c, 1); reta(d, (x, 14), (x, 22), c, 1); reta(d, (x - 4, 16), (x + 4, 16), c, 1); reta(d, (x, 22), (x - 3, 27), c, 1); reta(d, (x, 22), (x + 3, 27), c, 1)
def foto_placar(d):
    for k, (w, c) in enumerate(((46, OURO), (30, ACO), (22, "#c98a4a"), (4, VERM))): cx(d, 12, 3 + k * 8, w, 6, c); num_(d, 3, k * 8, str(k + 1), BRANCO)
def foto_gato(d):
    poli(d, "#e8a050", (18, 14), (18, 1), (28, 8)); poli(d, "#e8a050", (46, 14), (46, 1), (36, 8)); disco(d, 32, 19, 15, "#e8a050"); disco(d, 26, 17, 4, BRANCO); disco(d, 38, 17, 4, BRANCO); disco(d, 27, 18, 2, ESCURO); disco(d, 37, 18, 2, ESCURO); poli(d, "#ff7aa8", (30, 23), (34, 23), (32, 25)); d.ellipse([28, 26, 36, 32], fill=ESCURO)
def foto_danca_1(d, q=0):
    s = -1 if q else 1; chao_(d, 31, "#3a1f52"); disco(d, 32, 7, 6, BRANCO); disco(d, 30, 6, 1, ESCURO); disco(d, 34, 6, 1, ESCURO); cx(d, 29, 10, 7, 3, BRANCO); reta(d, (32, 13), (32 + s, 23), BRANCO, 2)
    for y in (15, 18): cx(d, 27, y, 11, 1, BRANCO)
    reta(d, (32, 14), (32 + s * 11, 8), BRANCO, 2); reta(d, (32, 14), (32 - s * 10, 21), BRANCO, 2); reta(d, (32, 23), (32 + s * 9, 31), BRANCO, 2); reta(d, (32, 23), (32 - s * 3, 32), BRANCO, 2); nota(d, 32 - s * 22, 12 - q * 3); nota(d, 32 + s * 21, 22 + q * 2, OURO)
def foto_danca_2(d): foto_danca_1(d, 1)
def foto_bomba_1(d, q=0): disco(d, 30, 21, 12, "#2b2f3a"); disco(d, 26, 17, 3, "#7d8aa0"); reta(d, (37, 11), (44, 5), MADEIRA, 2); estrela(d, 46, 5, 8 if q else 4, VERM if q else OURO, 8, .4)
def foto_bomba_2(d): foto_bomba_1(d, 1)


FOTOS = {foto_cavalo_1: "#8fc4e8", foto_cavalo_2: "#8fc4e8", foto_canoa: "#f0b070", foto_caranguejo: "#7fd0e8", foto_grafico: "#141a26", foto_nota10: "#7a4a2c", foto_nota0: "#5a3a4c",
         foto_olhos: "#0a1420", foto_museu: "#2c3a4a", foto_neblina: "#5a2f60", foto_erro: "#1f5fd0", foto_lapide: "#3a3f5a", foto_desenho: "#d8c0e8", foto_placar: "#1a1430",
         foto_gato: "#6fb8a8", foto_danca_1: "#6a2f8a", foto_danca_2: "#8a2f6a", foto_bomba_1: "#d8b84a", foto_bomba_2: "#ff9a5a"}


# Ícones 13x13 das reações e 36x36 dos comandos, na ficha da seleção.
REACOES = {"riso": lambda d: (disco(d, 6, 6, 5, OURO), cx(d, 3, 4, 2, 1, ESCURO), cx(d, 8, 4, 2, 1, ESCURO), cx(d, 3, 7, 7, 3, ESCURO), cx(d, 4, 7, 5, 1, BRANCO)),
           "coracao": lambda d: coracao(d, 6, 5, 4),
           "caveira": lambda d: (disco(d, 6, 5, 4, BRANCO), cx(d, 4, 8, 5, 3, BRANCO), cx(d, 4, 4, 2, 2, ESCURO), cx(d, 7, 4, 2, 2, ESCURO))}
def acao_ataque(d):
    d.pieslice([1, 3, 33, 35], 195, 330, fill="#ff7a35"); d.pieslice([3, 9, 31, 37], 195, 330, fill="#4a1c10"); reta(d, (8, 30), (25, 9), BRANCO, 4); reta(d, (7, 23), (15, 30), OURO, 3); reta(d, (5, 33), (10, 27), MADEIRA, 3)
def acao_segurar(d):
    anel(d, 18, 13, 11, "#4a5a78", 3); anel(d, 18, 13, 11, OURO, 3, -90, 170)
    cx(d, 15, 9, 6, 18, BRANCO); d.rounded_rectangle([11, 19, 28, 33], 4, fill=BRANCO); poli(d, BRANCO, (11, 27), (6, 21), (9, 19), (13, 23)); [cx(d, x, 19, 1, 5, "#7d8aa0") for x in (21, 25)]
def acao_habilidade(d): estrela(d, 18, 18, 15, "#8fd8ff", 4, .32); estrela(d, 18, 18, 8, BRANCO, 4, .35); estrela(d, 29, 7, 5, OURO, 4, .3); estrela(d, 7, 29, 5, OURO, 4, .3)
def acao_passiva(d): escudo(d, 18, 17, 13, "#2fae62"); mais(d, 18, 16, 5, BRANCO)


ACOES = {acao_ataque: "#4a1c10", acao_segurar: "#1c2a4a", acao_habilidade: "#14325a", acao_passiva: "#123a28"}


def carta(desenho, classe):
    a, b, c = FUNDO[classe]
    im = Image.new("RGBA", (L, A), a)
    d = ImageDraw.Draw(im)
    for i in range(0, 12, 2):
        g, h = math.radians(i * 30 + 8), math.radians(i * 30 + 34)
        poli(d, b, (32, 18), (32 + 60 * math.cos(g), 18 + 60 * math.sin(g)), (32 + 60 * math.cos(h), 18 + 60 * math.sin(h)))
    d.ellipse([12, 3, 52, 33], fill=c)
    return contornar(im, desenho)


def contornar(im, desenho):
    frente = Image.new("RGBA", im.size, (0, 0, 0, 0))
    desenho(ImageDraw.Draw(frente))
    masc = frente.getchannel("A")
    borda = Image.new("RGBA", im.size, ESCURO)
    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1)):
        im.paste(borda, (dx, dy), masc)
    im.alpha_composite(frente)
    return im


if __name__ == "__main__":
    pasta = sys.argv[1]
    os.makedirs(pasta, exist_ok=True)
    for classe, lista in CLASSES.items():
        for f in lista:
            carta(f, classe).save(os.path.join(pasta, f.__name__ + ".png"))
    for nome, f in STATUS.items():
        contornar(Image.new("RGBA", (23, 23), (0, 0, 0, 0)), f).save(os.path.join(pasta, f"status_{nome}.png"))
    for nome, f in REACOES.items():
        contornar(Image.new("RGBA", (13, 13), (0, 0, 0, 0)), f).save(os.path.join(pasta, f"reacao_{nome}.png"))
    for f, fundo in FOTOS.items():
        contornar(Image.new("RGBA", (L, A), fundo), f).save(os.path.join(pasta, f.__name__ + ".png"))
    for f, fundo in (ULTS | LOJA | ACOES).items():
        contornar(Image.new("RGBA", (A, A), fundo), f).save(os.path.join(pasta, f.__name__ + ".png"))
