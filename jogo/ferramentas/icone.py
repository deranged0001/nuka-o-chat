"""Desenha o ícone do jogo: cogumelo da nuke dentro de um balão de chat. Uso: uv run --with pillow python ferramentas/icone.py"""
from PIL import Image, ImageDraw

N = 32
im = Image.new("RGBA", (N, N))
d = ImageDraw.Draw(im)
CONTORNO, FUNDO, CLARO = "#14101f", "#5b4be0", "#8274ff"


def balao(x0, y0, x1, y1, cor):
    d.rectangle((x0 + 2, y0, x1 - 2, y1), fill=cor)
    d.rectangle((x0, y0 + 2, x1, y1 - 2), fill=cor)
    d.rectangle((x0 + 1, y0 + 1, x1 - 1, y1 - 1), fill=cor)


balao(0, 0, 31, 27, CONTORNO)
d.polygon([(4, 27), (13, 27), (4, 31)], fill=CONTORNO)
balao(2, 2, 29, 25, FUNDO)
d.polygon([(6, 25), (10, 25), (6, 28)], fill=FUNDO)
d.line((4, 2, 27, 2), fill=CLARO)
d.line((2, 4, 2, 22), fill=CLARO)


def nuvem(cor, folga):
    for x, y, r in [(10, 10, 4), (16, 8, 5), (22, 10, 4)]:
        d.ellipse((x - r - folga, y - r - folga, x + r + folga, y + r + folga), fill=cor)
    d.rectangle((14 - folga, 12, 18 + folga, 21), fill=cor)
    d.ellipse((8 - folga, 20 - folga, 24 + folga, 23 + folga), fill=cor)


nuvem(CONTORNO, 1)
nuvem("#ff6a1f", 0)
for caixa in [(8, 6, 12, 10), (12, 4, 19, 9), (20, 6, 24, 10), (15, 12, 17, 20), (11, 20, 21, 22)]:
    d.ellipse(caixa, fill="#ffb52e")
for caixa in [(13, 5, 17, 7), (9, 7, 10, 8), (16, 13, 16, 19)]:
    d.rectangle(caixa, fill="#fff3b0")

im.resize((256, 256), Image.NEAREST).save("icone.png")
# 48 não é múltiplo de 32: sai do desenho grande, para não entortar os pixels.
tamanhos = [im.resize((16, 16), Image.LANCZOS), im, im.resize((192, 192), Image.NEAREST).resize((48, 48), Image.LANCZOS)] \
    + [im.resize((t, t), Image.NEAREST) for t in (64, 128, 256)]
tamanhos[-1].save("icone.ico", sizes=[t.size for t in tamanhos], append_images=tamanhos[:-1])
