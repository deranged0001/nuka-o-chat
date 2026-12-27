"""Lápide da tela de fim da partida. Uso, a partir de jogo/: uv run --no-project --with pillow python ferramentas/lapide.py"""
import random
from PIL import Image, ImageDraw

random.seed(4)
L, A = 104, 112
im = Image.new("RGBA", (L, A), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
BORDA, SOMBRA, PEDRA, LUZ = "#14101f", "#3f4460", "#676e8e", "#959dbd"


def pedra(x0, x1, topo, base, raio, cor):
    d.ellipse([x0, topo, x1, topo + raio * 2], fill=cor)
    d.rectangle([x0, topo + raio, x1, base], fill=cor)


# Monte de terra atrás da pedra.
d.ellipse([2, 88, 101, 111], fill=BORDA)
d.ellipse([4, 90, 99, 109], fill="#3b2a26")
d.ellipse([8, 90, 95, 102], fill="#523a30")
# Pedra com lado escuro, face e filete de luz.
pedra(16, 87, 6, 98, 34, BORDA)
pedra(18, 85, 8, 97, 33, SOMBRA)
pedra(18, 80, 8, 97, 31, LUZ)
pedra(21, 80, 11, 97, 29, PEDRA)
for _ in range(46):
    x, y = random.randint(24, 76), random.randint(32, 92)
    d.line([x, y, x + random.randint(0, 3), y], fill=random.choice(["#5b6280", "#747c9d"]))
# Caveira de olhos em X.
d.ellipse([34, 18, 67, 45], fill=BORDA)
d.rectangle([41, 40, 60, 51], fill=BORDA)
d.ellipse([36, 20, 65, 43], fill="#ece6d6")
d.rectangle([43, 40, 58, 49], fill="#ece6d6")
d.ellipse([36, 20, 44, 40], fill="#c9c1b0")
d.ellipse([38, 20, 65, 42], fill="#ece6d6")
for cx in (44, 57):
    for i in range(-3, 4):
        for s in (i, -i):
            d.rectangle([cx + i, 32 + s, cx + i + 1, 32 + s], fill="#c0303a")
d.polygon([(50, 37), (52, 37), (53, 40), (49, 40)], fill=BORDA)
for x in (46, 50, 54):
    d.line([x, 44, x, 49], fill=BORDA)
# Rachadura.
r = [(80, 30), (75, 35), (77, 41), (71, 46), (73, 52), (69, 56)]
d.line(r, fill=BORDA, width=2)
d.line([(75, 41), (79, 46)], fill=BORDA)
d.line([(x + 2, y) for x, y in r[1:]], fill=LUZ)
# Mato na frente.
for x in range(8, 97, 3):
    h = random.randint(4, 11)
    cor = random.choice(["#2f5a3c", "#3f7a4c", "#24452f"])
    d.line([x, 101, x + random.randint(-2, 2), 101 - h], fill=cor, width=2)
# Flor murcha e vela apagada.
d.line([20, 100, 17, 88, 12, 86], fill="#4c6a3c", width=2)
d.ellipse([7, 84, 13, 91], fill="#8c2f4a")
d.rectangle([86, 88, 91, 101], fill="#ded3b4")
d.rectangle([90, 88, 91, 101], fill="#a99c7c")
d.line([88, 85, 88, 87], fill=BORDA)
for x, y in ((89, 82), (88, 79), (90, 76), (89, 73)):
    d.point([x, y], fill="#8a8fa8")
im.save("lapide.png")
