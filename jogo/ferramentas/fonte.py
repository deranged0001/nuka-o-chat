"""Desenha a fonte de pixel do jogo e grava o .ttf. Uso: python ferramentas/fonte.py fontes/pixel.ttf
Minúscula usa o desenho da maiúscula. Um pixel vale 100 unidades: tamanhos múltiplos de 10 saem nítidos."""
import struct, sys

# Cada letra são 7 linhas de cima para baixo.
L = {
    "A": "01110 10001 10001 11111 10001 10001 10001", "B": "11110 10001 10001 11110 10001 10001 11110",
    "C": "01111 10000 10000 10000 10000 10000 01111", "D": "11110 10001 10001 10001 10001 10001 11110",
    "E": "11111 10000 10000 11110 10000 10000 11111", "F": "11111 10000 10000 11110 10000 10000 10000",
    "G": "01111 10000 10000 10011 10001 10001 01111", "H": "10001 10001 10001 11111 10001 10001 10001",
    "I": "1 1 1 1 1 1 1", "J": "00001 00001 00001 00001 10001 10001 01110",
    "K": "10001 10010 10100 11000 10100 10010 10001", "L": "1000 1000 1000 1000 1000 1000 1111",
    "M": "1000001 1100011 1010101 1001001 1000001 1000001 1000001", "N": "100001 110001 101001 100101 100011 100001 100001",
    "O": "01110 10001 10001 10001 10001 10001 01110", "P": "11110 10001 10001 11110 10000 10000 10000",
    "Q": "01110 10001 10001 10001 10101 10010 01101", "R": "11110 10001 10001 11110 10100 10010 10001",
    "S": "01111 10000 10000 01110 00001 00001 11110", "T": "11111 00100 00100 00100 00100 00100 00100",
    "U": "10001 10001 10001 10001 10001 10001 01110", "V": "10001 10001 10001 10001 01010 01010 00100",
    "W": "1000001 1000001 1000001 1001001 1010101 1100011 1000001", "X": "10001 10001 01010 00100 01010 10001 10001",
    "Y": "10001 10001 01010 00100 00100 00100 00100", "Z": "11111 00001 00010 00100 01000 10000 11111",
    "0": "01110 10001 10011 10101 11001 10001 01110", "1": "010 110 010 010 010 010 111",
    "2": "01110 10001 00001 00110 01000 10000 11111", "3": "11110 00001 00001 01110 00001 00001 11110",
    "4": "10010 10010 10010 11111 00010 00010 00010", "5": "11111 10000 11110 00001 00001 10001 01110",
    "6": "01110 10000 10000 11110 10001 10001 01110", "7": "11111 00001 00010 00100 00100 00100 00100",
    "8": "01110 10001 10001 01110 10001 10001 01110", "9": "01110 10001 10001 01111 00001 00001 01110",
    ".": "0 0 0 0 0 0 1", ",": "00 00 00 00 00 01 10", ":": "0 0 1 0 0 1 0", "!": "1 1 1 1 1 0 1",
    "?": "01110 10001 00001 00110 00100 00000 00100", "-": "0000 0000 0000 1111 0000 0000 0000",
    "+": "00000 00100 00100 11111 00100 00100 00000", "%": "110001 110010 000100 001000 010011 100011 000000",
    "/": "00001 00001 00010 00100 01000 10000 10000", "|": "1 1 1 1 1 1 1", "'": "1 1 0 0 0 0 0",
    "[": "111 100 100 100 100 100 111", "]": "111 001 001 001 001 001 111",
    '"': "101 101 000 000 000 000 000", ";": "00 00 01 00 00 01 10", "=": "0000 0000 1111 0000 1111 0000 0000",
    "*": "00000 10101 01110 11111 01110 10101 00000", "…": "00000 00000 00000 00000 00000 00000 10101",
    "█": "11111 11111 11111 11111 11111 11111 11111",
    "(": "01 10 10 10 10 10 01", ")": "10 01 01 01 01 01 10",
}
ACENTOS = {"agudo": ["00010", "00100"], "grave": ["01000", "00100"], "til": ["01001", "10010"], "circ": ["00100", "01010"]}
COM = {"Á": "A agudo", "É": "E agudo", "Í": "I agudo", "Ó": "O agudo", "Ú": "U agudo", "À": "A grave", "Ã": "A til",
       "Õ": "O til", "Â": "A circ", "Ê": "E circ", "Ô": "O circ"}


def pontos(linhas, topo):
    """Traço engrossado em um pixel para a direita."""
    return {(x + d, topo - y) for y, l in enumerate(linhas) for x, c in enumerate(l) if c == "1" for d in (0, 1)}


desenhos = {" ": (set(), 4)}
for c, d in L.items():
    d = d.split()
    desenhos[c] = (pontos(d, 6), len(d[0]) + 2)
for c, d in COM.items():
    base, ac = d.split()
    p, larg = desenhos[base]
    if base == "I":
        p, larg = {(x + 1, y) for x, y in p}, 5
        extra = {(x - 1, y) for x, y in pontos(ACENTOS[ac], 9)}
    else:
        extra = pontos(ACENTOS[ac], 9)
    desenhos[c] = (p | extra, larg)
desenhos["Ç"] = (desenhos["C"][0] | {(2, -1), (3, -1), (2, -2), (1, -2)}, desenhos["C"][1])


def glifo(p):
    if not p:
        return b""
    rets = []
    for y in sorted({b for _, b in p}):
        xs = sorted(a for a, b in p if b == y)
        ini = ant = xs[0]
        for x in xs[1:] + [None]:
            if x != ant + 1 if x is not None else True:
                rets.append((ini, y, ant + 1, y + 1))
                ini = x
            ant = x
    # shortcut: um retângulo por trecho, com 4 unidades de sobra para não abrir fresta; unir contornos se a borda falhar.
    pts = [q for a, b, c, d in rets for q in ((a * 100, b * 100 - 4), (a * 100, d * 100), (c * 100, d * 100), (c * 100, b * 100 - 4))]
    xs, ys = [q[0] for q in pts], [q[1] for q in pts]
    s = struct.pack(">hhhhh", len(rets), min(xs), min(ys), max(xs), max(ys))
    s += b"".join(struct.pack(">H", i * 4 + 3) for i in range(len(rets))) + struct.pack(">H", 0) + b"\x01" * len(pts)
    for eixo in (xs, ys):
        s += b"".join(struct.pack(">h", b - a) for a, b in zip([0] + eixo, eixo))
    return s + b"\0" * (-len(s) % 4)


chars = sorted(desenhos)
glifos = [glifo(pontos(["1111"] * 7, 6))] + [glifo(desenhos[c][0]) for c in chars]
larg = [600] + [desenhos[c][1] * 100 for c in chars]
mapa = {}
for i, c in enumerate(chars, 1):
    mapa[ord(c)] = mapa[ord(c.lower())] = i
n = len(glifos)
loca, pos = [0], 0
for g in glifos:
    pos += len(g)
    loca.append(pos)
cod = sorted(mapa)
seg = [(c, c, (mapa[c] - c) % 65536) for c in cod] + [(65535, 65535, 1)]
k = len(seg)
e = k.bit_length() - 1
sub = struct.pack(">HHHH", k * 2, 2 << e, e, k * 2 - (2 << e)) + b"".join(struct.pack(">H", s[1]) for s in seg) + b"\0\0"
sub += b"".join(struct.pack(">H", s[0]) for s in seg) + b"".join(struct.pack(">H", s[2]) for s in seg) + b"\0\0" * k
cmap = struct.pack(">HHHHI", 0, 1, 3, 1, 12) + struct.pack(">HHH", 4, len(sub) + 6, 0) + sub
textos = {1: "Nuka Pixel", 2: "Regular", 4: "Nuka Pixel", 6: "NukaPixel"}
regs, dados = b"", b""
for i, t in textos.items():
    b = t.encode("utf-16-be")
    regs += struct.pack(">HHHHHH", 3, 1, 0x409, i, len(b), len(dados))
    dados += b
tabelas = {
    b"OS/2": struct.pack(">HhHHH10h", 3, 600, 400, 5, 0, *[0] * 10) + b"\0" * 10 + b"\0" * 16 + b"NUKA"
    + struct.pack(">HHHhhhHHIIhhHHH", 64, 32, 255, 1000, -200, 0, 1000, 200, 1, 0, 500, 700, 0, 32, 0),
    b"cmap": cmap,
    b"glyf": b"".join(glifos),
    b"head": struct.pack(">IIIIHHqqhhhhHHhhh", 0x10000, 0x10000, 0, 0x5F0F3CF5, 3, 1000, 0, 0, 0, -204, 900, 1000, 0, 8, 2, 1, 0),
    b"hhea": struct.pack(">IhhhHhhhhhhhhhhhH", 0x10000, 1000, -200, 0, max(larg), 0, 0, 900, 1, 0, 0, 0, 0, 0, 0, 0, n),
    b"hmtx": b"".join(struct.pack(">Hh", w, struct.unpack(">h", g[2:4])[0] if g else 0) for w, g in zip(larg, glifos)),
    b"loca": b"".join(struct.pack(">I", v) for v in loca),
    b"maxp": struct.pack(">IH13H", 0x10000, n, 200, 50, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0),
    b"name": struct.pack(">HHH", 0, len(textos), 6 + len(regs)) + regs + dados,
    b"post": struct.pack(">IIhhIIIII", 0x30000, 0, 0, 0, 0, 0, 0, 0, 0),
}
q = len(tabelas)
e = q.bit_length() - 1
cab = struct.pack(">IHHHH", 0x10000, q, 16 << e, e, q * 16 - (16 << e))
pos, corpo = 12 + 16 * q, b""
for nome in sorted(tabelas):
    t = tabelas[nome]
    cheio = t + b"\0" * (-len(t) % 4)
    soma = sum(struct.unpack(">%dI" % (len(cheio) // 4), cheio)) % 2 ** 32
    cab += nome + struct.pack(">III", soma, pos + len(corpo), len(t))
    corpo += cheio
open(sys.argv[1], "wb").write(cab + corpo)
