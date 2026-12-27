"""Gera os efeitos sonoros do zero. Uso: python ferramentas/sons.py <pasta de saída>"""
import math, random, struct, sys, wave

TAXA = 22050
random.seed(7)


def som(dur, f):
    return [f(i / TAXA, i / TAXA / dur) for i in range(int(dur * TAXA))]


def ruido_grave(n, corte):
    y, saida = 0.0, []
    for _ in range(n):
        y += corte * (random.uniform(-1, 1) - y)
        saida.append(y)
    return saida


def varrer(f1, f2, dur, forma=math.sin):
    fase, saida = 0.0, []
    n = int(dur * TAXA)
    for i in range(n):
        fase += 2 * math.pi * (f1 + (f2 - f1) * i / n) / TAXA
        saida.append(forma(fase))
    return saida


def env(xs, ataque=.01, queda=3.0):
    n = len(xs)
    return [x * min(1, i / max(1, ataque * TAXA)) * (1 - i / n) ** queda for i, x in enumerate(xs)]


def somar(*partes):
    n = max(len(p) for p in partes)
    return [sum(p[i] if i < len(p) else 0 for p in partes) for i in range(n)]


def vol(xs, v):
    return [x * v for x in xs]


def serra(f):
    return 2 * ((f / (2 * math.pi)) % 1) - 1


def acorde(notas, dur, queda):
    def f(t, p):
        s = sum(serra(2 * math.pi * n * t * d) for n in notas for d in (1, 1.004))
        return math.tanh(s * 1.6) * (1 - p) ** queda
    xs, y, saida = som(dur, f), 0.0, []
    for x in xs:
        y += .35 * (x - y)
        saida.append(y)
    return env(saida, .004, .3)


def sino(notas, passo, dur):
    n = int((passo * (len(notas) - 1) + dur) * TAXA)
    saida = [0.0] * n
    for k, f in enumerate(notas):
        ini = int(k * passo * TAXA)
        for i in range(int(dur * TAXA)):
            t = i / TAXA
            saida[ini + i] += (math.sin(2 * math.pi * f * t) + .3 * math.sin(4 * math.pi * f * t)) * math.exp(-7 * t)
    return saida


def ar(dur, corte, q=1.6):
    n = int(dur * TAXA)
    r = ruido_grave(n, corte)
    return [x * math.sin(math.pi * i / n) ** q for i, x in enumerate(r)]


def risada(dur, vozes):
    """Turma rindo: cada voz solta "ha ha ha" caindo de tom, com a boca abrindo e fechando."""
    n = int(dur * TAXA)
    saida = [0.0] * n
    for f0, passo, ini in vozes:
        fase, a1, a2, b1, b2 = 0.0, 0.0, 0.0, 0.0, 0.0
        for i in range(int(ini * TAXA), n):
            t = i / TAXA - ini
            ciclo = t % 1.5
            k = ciclo / passo
            p = k % 1
            forca = math.sin(math.pi * min(1, p / .6)) if p < .6 and ciclo < 1.25 else 0
            fase += 2 * math.pi * f0 * (1.25 - .3 * ciclo) * (1.06 - .12 * p) / TAXA
            x = (serra(fase) * .7 + random.uniform(-1, 1) * .35) * forca * (1 - ciclo * .45)
            # Duas ressonâncias, perto do "a" aberto.
            a1 += .19 * (x - a1 - 1.0 * a2); a2 += .19 * a1
            b1 += .32 * (x - b1 * .6 - b2); b2 += .32 * b1
            saida[i] += a1 + .6 * b1
    return [x * min(1, i / 400, (n - i) / 400) for i, x in enumerate(saida)]


def agudo(n, corte):
    """Chiado sem o grave: estalo, faísca, papel."""
    y, saida = 0.0, []
    for _ in range(n):
        x = random.uniform(-1, 1)
        y += corte * (x - y)
        saida.append(x - y)
    return saida


def toque(freqs, dur, queda, forca=1.0):
    """Corpo que ressoa: metal, osso, plástico. As notas não combinam entre si de propósito."""
    return [forca * sum(math.sin(2 * math.pi * f * t) * math.exp(-queda * (1 + k * .5) * t) / (k + 1)
                        for k, f in enumerate(freqs)) for t in (i / TAXA for i in range(int(dur * TAXA)))]


def pancada(f1, f2, dur, peso=1.0, estalo=.5):
    """O corpo de toda batida: um soco grave que desce e um estalo curtinho na frente."""
    grave = env(varrer(f1, f2, dur), .001, 2.2)
    return somar(vol(grave, peso), vol(env(agudo(int(.018 * TAXA), .5), .0003, 3), estalo),
                 vol(env(ruido_grave(int(dur * .6 * TAXA), .35), .001, 3.5), peso * .9))


def bater(xs, forca=1.8):
    """Satura, para a batida soar cheia sem ficar mais alta."""
    return [math.tanh(x * forca) * .8 for x in xs]


def atraso(xs, dur):
    return [0.0] * int(dur * TAXA) + xs


def batida(arma, d):
    """Um som de acerto por arma. `d` desafina de leve, para não repetir igual."""
    if arma == "corte":
        return bater(somar(pancada(190 * d, 55, .14, .9, .5), vol(env(agudo(int(.11 * TAXA), .25), .004, 2.2), .55),
                           toque([2150 * d, 3370 * d, 4710 * d], .16, 26, .28)))
    if arma == "escudo":
        return bater(somar(pancada(150 * d, 48, .2, 1.2, .5), toque([412 * d, 655 * d, 1130 * d, 1790 * d], .32, 13, .5)))
    if arma == "papel":
        return bater(somar(pancada(260 * d, 90, .09, .6, .9), vol(env(agudo(int(.05 * TAXA), .35), .001, 2.5), .9)))
    if arma == "corda":
        return bater(somar(pancada(170 * d, 55, .15, .9, .5), vol(acorde([98 * d, 147 * d, 233 * d], .2, 2.6), .7)))
    if arma == "osso":
        return bater(somar(pancada(150 * d, 38, .24, 1.4, .6), toque([310 * d, 545 * d, 870 * d], .15, 34, .8)))
    if arma == "tecla":
        return bater(somar(pancada(230 * d, 80, .1, .8, .7), toque([740 * d, 1310 * d], .08, 45, .5),
                           atraso(vol(env(varrer(1480 * d, 1480 * d, .045), .002, .6), .22), .02)))
    if arma == "voz":
        return bater(somar(pancada(130 * d, 45, .22, 1.2, .3), vol(env(varrer(95 * d, 62 * d, .2, serra), .003, 1.6), .45)))
    if arma == "chapa":
        return bater(somar(pancada(200 * d, 70, .12, .8, .7), toque([620 * d, 985 * d, 1640 * d, 2530 * d], .26, 17, .6)))
    if arma == "ficha":
        return bater(somar(pancada(240 * d, 90, .08, .7, .6), toque([2480 * d, 3920 * d], .13, 30, .5),
                           atraso(toque([2790 * d, 4310 * d], .11, 34, .35), .045)))
    if arma == "bola":
        return bater(somar(pancada(330 * d, 105, .13, 1.1, .5), toque([905 * d, 1420 * d], .07, 50, .45)))
    if arma == "fumaca":
        return bater(somar(pancada(140 * d, 60, .12, .7, .1), vol(ar(.2, .3, .7), 1.6)))
    if arma == "tinta":
        chapinha = somar(*[atraso(vol(env(varrer(520 * d + 160 * k, 190, .05), .002, 1.5), .4), .018 + .024 * k) for k in range(4)])
        return bater(somar(pancada(210 * d, 62, .13, .9, .3), vol(env(ruido_grave(int(.12 * TAXA), .7), .002, 2.2), .9), chapinha))
    return bater(somar(pancada(175 * d, 44, .16, 1.4, 1.0), vol(env(agudo(int(.035 * TAXA), .4), .0005, 3), .7)), 2.2)


BATIDAS = ("corte", "escudo", "papel", "corda", "osso", "tecla", "voz", "chapa", "ficha", "bola", "fumaca", "tinta", "soco")


SONS = {
    "foice": somar(vol(ar(.26, .28), 2.2), vol(env(varrer(900, 300, .22), .05, 2), .12)),
    "espada": somar(vol(ar(.15, .55), 1.6), vol(env(varrer(2400, 1500, .13), .01, 3), .12)),
    "escudo": somar(vol(env(varrer(260, 90, .25), .002, 3), 1), vol(sino([1240, 1870], 0, .3), .2)),
    "pagina": vol(ar(.13, .8, 1), 1.0),
    "livro": somar(vol(ar(.35, .3), 1.8), vol(env(varrer(300, 520, .3), .05, 1), .25)),
    "guitarra1": acorde([110, 164.8, 220], .4, 1.5),
    "guitarra2": acorde([130.8, 196, 261.6], .4, 1.5),
    "guitarra3": acorde([82.4, 123.5, 164.8, 329.6], .9, 1.3),
    "impacto": somar(vol(env(varrer(210, 60, .12), .001, 2.5), 1), vol(env(ruido_grave(1800, .6), .001, 4), 1)),
    "impacto_forte": somar(vol(env(varrer(170, 38, .28), .001, 2), 1.3), vol(env(ruido_grave(4400, .4), .001, 4), 1.6)),
    "dash": vol(ar(.2, .4, .8), 1.8),
    "dano": somar(vol(env(varrer(330, 110, .22, serra), .002, 2), .5), vol(env(ruido_grave(3000, .5), .001, 3), .7)),
    "aviso": vol(env(varrer(520, 780, .14), .01, 1), .35),
    "tiro": vol(env(varrer(900, 240, .16), .002, 2), .5),
    "estouro": somar(vol(env(ruido_grave(5200, .35), .001, 3), 2), vol(env(varrer(420, 70, .2), .001, 2), .7)),
    "habilidade": somar(vol(sino([392, 587, 784], .06, .5), .5), vol(ar(.5, .2), 1.5)),
    "poder": vol(sino([523, 659, 784, 1046], .08, .6), .5),
    "porta": somar(vol(env(varrer(70, 130, .5), .1, 1), .8), vol(sino([330, 440], .15, .5), .4)),
    "recruta": vol(sino([392, 494, 587, 784, 988], .09, .8), .5),
    "botao": vol(sino([660], 0, .12), .4),
    "derrota": vol(sino([392, 330, 262, 196], .22, .9), .55),
    "vitoria": vol(sino([523, 659, 784, 1046, 1318], .12, 1.1), .5),
    "osso": somar(vol(env(varrer(140, 34, .32), .001, 2), 1.4), vol(env(varrer(760, 410, .09), .001, 4), .6), vol(env(ruido_grave(4000, .3), .001, 4), 1.4)),
    "ult": somar(vol(env(varrer(160, 1500, .42, serra), .3, .4), .3), vol(ar(.45, .5, .7), 1.2),
                 [0] * int(.4 * TAXA) + acorde([98, 146.8, 196, 293.7], .9, 1.2)),
    "ult_queda": somar(vol(env(varrer(150, 26, .9), .001, 1.6), 1.6), vol(env(ruido_grave(20000, .25), .001, 2.5), 2.6),
                       vol(env(varrer(900, 120, .18, serra), .001, 2), .5)),
    "risada": vol(risada(4.5, [(150, .19, 0), (215, .17, .2), (125, .22, .45), (290, .15, .1), (180, .2, .7)]), .35),
    "mensagem": vol(sino([880, 1175], .05, .1), .3),
    "apagou": somar(vol(env(varrer(420, 28, .5, serra), .001, 1.2), .6), vol(env(ruido_grave(3000, .5), .001, 4), .8)),
    "puxao": vol(env(varrer(180, 1900, .35), .02, .8), .4),
    "queda": vol(ar(2.6, .3, .8), 2.4),
    # Pancada, estilhaço e a energia caindo.
    "apagao": somar(vol(env(varrer(120, 26, 1.6), .001, 1.6), 1.8), vol(env(ruido_grave(30000, .22), .001, 3.5), 3.2),
                    vol(env(ruido_grave(2600, .8), .001, 3), .9), vol(env(varrer(560, 30, 1.1, serra), .001, 1.4), .45)),
}
for arma in BATIDAS:
    for k, d in enumerate((1.0, .91, 1.1), 1):
        SONS["bate_%s%d" % (arma, k)] = batida(arma, d)
SONS.update({
    # Vai por baixo do som da arma quando o golpe é forte.
    "peso": bater(somar(vol(env(varrer(120, 30, .38), .001, 1.8), 1.7), vol(env(ruido_grave(5200, .2), .001, 3), 1.8),
                        vol(env(agudo(500, .3), .0003, 3), .5)), 1.6),
    "critico": bater(somar(toque([1760, 2637, 3951], .34, 11, .5), vol(env(varrer(3200, 900, .1), .001, 2), .3))),
    # Bicho estourando: molhado e curto.
    "esmaga": bater(somar(vol(env(varrer(300, 48, .16), .001, 1.8), .9), vol(env(ruido_grave(int(.2 * TAXA), .55), .002, 2.6), 1.3),
                          *[atraso(vol(env(varrer(700 - 90 * k, 160, .045), .002, 1.5), .3), .03 + .03 * k) for k in range(4)])),
    # O ar de cada golpe, antes de acertar.
    "ar_leve": vol(ar(.12, .6, 1.3), 1.5),
    "ar_pesado": somar(vol(ar(.3, .22, 1.4), 2.6), vol(env(varrer(210, 90, .26), .06, 1.5), .18)),
    "ar_chapa": somar(vol(ar(.16, .5, 1.4), 1.5), toque([1640, 2530], .12, 22, .07)),
    "ar_pincel": somar(vol(ar(.24, .35, 1.2), 1.9), vol(ar(.24, .9, 3), .3)),
    "joga_ficha": somar(toque([2480, 3920], .16, 20, .35), vol(ar(.12, .6), .7)),
    "joga_bola": somar(vol(ar(.2, .38, 1.1), 1.7), vol(env(varrer(420, 760, .09), .004, 1.4), .22)),
    "tecla": somar(vol(env(varrer(1180, 1180, .05), .002, .5), .22), vol(ar(.1, .7), .9)),
    "sopro": vol(ar(.3, .24, .7), 2.6),
    "grito": bater(somar(vol(env(varrer(190, 330, .2, serra), .012, 1.2), .35), vol(env(varrer(382, 655, .2), .012, 1.2), .3), vol(ar(.2, .5), .7)), 1.4),
})

for nome, xs in SONS.items():
    pico = max(abs(x) for x in xs)
    ganho = .8 / pico if pico > .8 else 1
    with wave.open(f"{sys.argv[1]}/{nome}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(TAXA)
        w.writeframes(b"".join(struct.pack("<h", int(x * ganho * 32767)) for x in xs))
print(len(SONS), "sons")
