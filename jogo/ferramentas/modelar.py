"""Gera os modelos .glb. Uso: blender -b --factory-startup -P ferramentas/modelar.py -- <pasta de saída>
Frente do boneco: +Y no Blender, que vira -Z no Godot. As partes têm a origem na junta."""
import bpy, math, sys, os
from mathutils import Vector

SAIDA = sys.argv[sys.argv.index("--") + 1]
MATS = {}


def mat(cor, brilho=0.0, metal=0.0, asp=0.8):
    chave = (cor, brilho, metal, asp)
    if chave in MATS:
        return MATS[chave]
    m = bpy.data.materials.new("m%d" % len(MATS))
    m.use_nodes = True
    n = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
    rgb = tuple(int(cor[i:i + 2], 16) / 255 for i in (0, 2, 4))
    lin = tuple(c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4 for c in rgb) + (1,)
    n.inputs["Base Color"].default_value = lin
    n.inputs["Roughness"].default_value = asp
    n.inputs["Metallic"].default_value = metal
    if brilho:
        n.inputs["Emission Color"].default_value = lin
        n.inputs["Emission Strength"].default_value = brilho
    MATS[chave] = m
    return m


def limpar():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)


def junta(nome, pai, pos):
    o = bpy.data.objects.new(nome, None)
    bpy.context.collection.objects.link(o)
    o.parent = pai
    o.location = pos
    return o


def acabar(pai, pos, rot, m, bisel=0.0, esc=(1, 1, 1)):
    o = bpy.context.object
    o.parent = pai
    o.location = pos
    o.rotation_euler = [math.radians(a) for a in rot]
    o.scale = esc
    o.data.materials.append(m)
    # Estilo talhado: faces planas e quina chanfrada, sem nada arredondado.
    for p in o.data.polygons:
        p.use_smooth = False
    if bisel:
        b = o.modifiers.new("b", "BEVEL")
        b.width = bisel
        b.segments = 1
        b.limit_method = "ANGLE"
    return o


def cx(pai, tam, pos, m, bisel=.05, rot=(0, 0, 0), topo=None):
    """Caixa; topo=(x, y) afina a face de cima."""
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.object
    for v in o.data.vertices:
        f = topo if topo and v.co.z > 0 else (1, 1)
        v.co = (v.co.x * tam[0] * f[0], v.co.y * tam[1] * f[1], v.co.z * tam[2])
    return acabar(pai, pos, rot, m, min(bisel, min(tam) * .45))


def bola(pai, r, pos, m, esc=(1, 1, 1), rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_ico_sphere_add(radius=r, subdivisions=2)
    return acabar(pai, pos, rot, m, 0, esc)


def tubo(pai, r1, r2, h, pos, m, rot=(0, 0, 0), bisel=.02, lados=20):
    bpy.ops.mesh.primitive_cone_add(radius1=r1, radius2=r2, depth=h, vertices=lados)
    return acabar(pai, pos, rot, m, bisel)


def rosca(pai, r, g, pos, m, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=r, minor_radius=g, major_segments=20, minor_segments=6)
    return acabar(pai, pos, rot, m)


def malha(v, f):
    me = bpy.data.meshes.new("malha")
    me.from_pydata(v, [], f)
    me.update()
    o = bpy.data.objects.new("malha", me)
    bpy.context.collection.objects.link(o)
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")


def loft(pai, aneis, m, pos=(0, 0, 0), rot=(0, 0, 0)):
    """Peça única que passa por anéis de oito lados: (z, largura, fundo, y, chanfro)."""
    v, f = [], []
    for z, l, p, y, k in aneis:
        x, w = l / 2, p / 2
        q = min(x, w) * k
        v += [(a, b + y, z) for a, b in ((x, w - q), (x - q, w), (q - x, w), (-x, w - q), (-x, q - w), (q - x, -w), (x - q, -w), (x, q - w))]
    n = len(aneis)
    for i in range(n - 1):
        f += [(i * 8 + j, i * 8 + (j + 1) % 8, i * 8 + 8 + (j + 1) % 8, i * 8 + 8 + j) for j in range(8)]
    f += [tuple(range(8)), tuple(range(8 * n - 8, 8 * n))]
    malha(v, f)
    return acabar(pai, pos, rot, m)


def tons(cor, brilho=None):
    """Cor do fio, mais a faixa de luz e o fundo entre as mechas."""
    r, g, b = (int(cor[i:i + 2], 16) for i in (0, 2, 4))
    claro = brilho or "%02x%02x%02x" % tuple(min(255, int(x * 1.25 + 20)) for x in (r, g, b))
    return mat(cor, 0, 0, .5), mat(claro, 0, 0, .5), mat("%02x%02x%02x" % tuple(int(x * .62) for x in (r, g, b)), 0, 0, .5)


def pentear(pai, tom, v, f, cores):
    malha(v, f)
    o = acabar(pai, (0, 0, 0), (0, 0, 0), tom[0])
    # Os objetos do cabelo ficam na origem da cabeça mesmo quando penduram na junta que balança.
    o.location = -pai.location if pai.name.startswith("Cabelo") else (0, 0, 0)
    for m in tom[1:]:
        o.data.materials.append(m)
    for q, k in zip(o.data.polygons, cores):
        q.material_index = k
        q.use_smooth = True
    o.data.set_sharp_from_angle(angle=math.radians(50))
    return o


def barra(**z):
    """Altura da barra do cabelo por ângulo: g0 é a testa, g90 o lado, g180 a nuca. `e`/`d` separam os lados."""
    def alt(g, lado):
        ks = sorted((int(k[1:]), h) for k, h in z.items() if k[0] in ("g", lado))
        for (a, x), (b, y) in zip(ks, ks[1:]):
            if g <= b:
                t = (g - a) / (b - a)
                return x + (y - x) * t * t * (3 - 2 * t)
        return ks[-1][1]
    return lambda g: alt(abs((g + 180) % 360 - 180), "d" if (g + 180) % 360 > 180 else "e")


def massa(pai, tom, fim, topo=.57, raio=.205, gomos=14, relevo=.022, ponta=.03, abre=0.0, giro=0.0, coroa=(0, -.03),
          fase=0.0, arco=None, de=None, cachos=0, luz=.5):
    """O cabelo como um volume só: uma casca em volta da cabeça, com as mechas esculpidas na superfície.
    `arco` e `de` fazem só um pedaço (a parte de trás do cabelo comprido)."""
    ZC, n, R = .37, 13, raio
    H = topo - ZC
    ini, vao = (arco[0], arco[1] - arco[0]) if arco else (0, 360)
    N = max(40, gomos * 8)
    ate = lambda z: 1 + (ZC - z) / (R * 1.3) if z < ZC else math.acos(min(1, (z - ZC) / H) ** 1.25) / (math.pi / 2)
    v, cores, marca = [], [], []
    colunas = N + (1 if arco else 0)
    for dentro in (0, 1):
        for i in range(colunas):
            g = ini + vao * i / N
            zf = fim(g)
            for j in range(n):
                t = j / (n - 1)
                on = abs(math.cos(math.pi * gomos * (i / N) + math.radians(fase + giro * t))) if gomos else 1
                u0 = ate(de) if de else 0
                u = u0 + (ate(zf - ponta * (on - .35)) - u0) * t
                if u <= 1:
                    q = u * math.pi / 2
                    r, z = R * math.sin(q) ** .8, ZC + H * max(0, math.cos(q)) ** .8
                else:
                    r, z = R, ZC - (u - 1) * R * 1.3
                k = min(1, t * 2.2)
                if gomos:
                    ondinha = .55 + .45 * abs(math.cos(math.pi * (cachos * t + (int(gomos * i / N + .5) % 2) * .5))) if cachos else 1
                    r += relevo * (on - .3) * k * ondinha
                r += abre * t * t - (.022 * (1 - t) if de else 0)
                r *= .86 if dentro else 1
                z -= .02 if dentro and j == 0 else 0
                x, y = math.sin(math.radians(g)), math.cos(math.radians(g))
                e = (abs(x) ** 2.6 + abs(y) ** 2.6) ** (-1 / 2.6)
                w = (1 - min(1, u)) ** 1.5
                v.append((x * e * r + coroa[0] * w, y * e * r - .008 + coroa[1] * w, z))
                marca.append((t, on, u))
    f = []
    P = lambda d, i, j: (d * colunas + i % colunas) * n + j
    for d in (0, 1):
        for i in range(N):
            for j in range(n - 1):
                f.append((P(d, i, j), P(d, i, j + 1), P(d, i + 1, j + 1), P(d, i + 1, j)))
                on = (marca[P(0, i, j)][1] + marca[P(0, i + 1, j)][1]) / 2
                u = marca[P(0, i, j)][2]
                alto = luz + (.07 if int(gomos * i / N + .5) % 2 else 0)
                cores.append(2 if d or (gomos and on < .3 and j > 2) else (1 if gomos and on > .72 and alto <= u < alto + .1 else 0))
    for i in range(N):
        f.append((P(0, i, n - 1), P(1, i, n - 1), P(1, i + 1, n - 1), P(0, i + 1, n - 1)))
        cores.append(2)
        if de:
            f.append((P(0, i, 0), P(0, i + 1, 0), P(1, i + 1, 0), P(1, i, 0)))
            cores.append(2)
    if arco:
        for i in (0, N):
            for j in range(n - 1):
                f.append((P(0, i, j), P(1, i, j), P(1, i, j + 1), P(0, i, j + 1)))
                cores.append(2)
    return pentear(pai, tom, v, f, cores)


def tufo(pai, tom, pts, larg, esp=.05, bico=.18, luz=.42):
    """Mecha gorda e arredondada que passa pelos pontos em curva."""
    Q = [Vector(q) for q in pts]
    Q = [Q[0] * 2 - Q[1]] + Q + [Q[-1] * 2 - Q[-2]]
    P, n, L = [], 12, 8
    for i in range(n):
        x = i / (n - 1) * (len(Q) - 3)
        k = min(int(x), len(Q) - 4)
        t = x - k
        a, b, c, d = Q[k:k + 4]
        P.append(((b * 2) + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t * t + (b * 3 - a - c * 3 + d) * t ** 3) / 2)
    centro, v, f, cores = Vector((0, -.01, .33)), [], [], []
    for i, q in enumerate(P):
        k = i / (n - 1)
        rumo = (P[min(i + 1, n - 1)] - P[max(i - 1, 0)]).normalized()
        lado = rumo.cross((q - centro).normalized()).normalized()
        fora = lado.cross(rumo).normalized()
        g = .6 + .4 * math.sin(math.pi * min(.5, k)) if k < .5 else 1 - (1 - bico) * ((k - .5) / .5) ** 1.8
        for j in range(L):
            w = 2 * math.pi * j / L
            alt = math.sin(w)
            v.append(tuple(q + lado * (math.cos(w) * larg / 2 * g) + fora * (alt * esp * (.9 if alt > 0 else .45) * (g ** .7))))
    for i in range(n - 1):
        for j in range(L):
            f.append((i * L + j, i * L + (j + 1) % L, i * L + L + (j + 1) % L, i * L + L + j))
            k = i / (n - 1)
            cores.append(1 if j in (1, 2) and luz <= k < luz + .09 else (2 if j in (4, 5, 6, 7) else 0))
    f += [tuple(range(L)), tuple(range(L * n - L, L * n))]
    cores += [2, 0]
    return pentear(pai, tom, v, f, cores)


def pendurar(c):
    """Junta do cabelo solto: o jogo balança o que fica aqui."""
    return junta("Cabelo", c, (0, -.06, .4))


def placa(pai, pontos, esp, pos, m, rot=(0, 0, 0), bisel=.01):
    """Contorno 2D em XZ com espessura em Y."""
    n = len(pontos)
    v = [(x, -esp / 2, z) for x, z in pontos] + [(x, esp / 2, z) for x, z in pontos]
    f = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))]
    f += [(i, i + n, (i + 1) % n + n, (i + 1) % n) for i in range(n)]
    malha(v, f)
    return acabar(pai, pos, rot, m, bisel)


def boneco(pele, roupa, calca, sapato, largura=1.0, manga=None, perna=1.0, braco=1.0, queixo=True):
    """Quadril em .74 e topo da cabeça perto de 2. `perna` alarga a calça e `braco` engrossa o braço.
    A camisa inteira fica em `Roupa`, esticada em Z: os detalhes acompanham o tronco."""
    raiz = junta("Raiz", None, (0, 0, 0))
    P, R, C, S = mat(pele), mat(roupa), mat(calca), mat(sapato)
    canelas = {}
    for nome, x in (("PernaE", -.118 * largura), ("PernaD", .118 * largura)):
        j = junta(nome, raiz, (x, 0, .74))
        j.rotation_euler[1] = -.06 if x > 0 else .06
        # A coxa entra na canela: dobrando o joelho, não abre vão.
        joelho = junta("Joelho" + nome[-1], j, (0, 0, -.35))
        can = canelas[nome[-1]] = junta("Canela" + nome[-1], joelho, (0, 0, .35))
        loft(can, [(-.65, .18 * perna, .19 * perna, -.01, .5), (-.35, .2 * perna, .21 * perna, 0, .5), (-.29, .17 * perna, .18 * perna, 0, .5)], C)
        loft(j, [(-.41, .165 * perna, .175 * perna, 0, .5), (-.33, .195 * perna, .205 * perna, 0, .5), (-.09, .215 * largura, .21, 0, .5), (.0, .15 * largura, .15, 0, .5)], C)
        cx(can, (.17, .32, .13), (0, .055, -.675), S, .05, topo=(.85, .8))
    tronco = junta("Tronco", raiz, (0, 0, .74))
    t = junta("Roupa", tronco, (0, 0, 0))
    t.scale = (1, 1, 1.12)
    # Da barra da camisa ao pescoço numa peça só, com o ombro caindo em rampa até o braço.
    loft(t, [(-.15, .485 * largura, .3, 0, .4), (.08, .43 * largura, .26, 0, .45), (.34, .5 * largura, .27, 0, .45),
             (.48, .52 * largura, .25, 0, .5), (.545, .38 * largura, .2, 0, .5), (.6, .2 * largura, .16, 0, .6)], R)
    antes = {}
    for nome, x in (("E", -.245 * largura), ("D", .245 * largura)):
        j = junta("Braco" + nome, tronco, (x, 0, .515))
        # O topo da manga é largo e entra no tronco: girando o braço, não abre vão.
        loft(j, [(-.3, .165 * braco, .175 * braco, 0, .5), (-.1, .19 * braco, .2 * braco, 0, .5), (.02, .19 * braco, .2 * braco, 0, .5), (.075, .11 * braco, .13 * braco, 0, .5)], R)
        cot = junta("Cotovelo" + nome, j, (0, 0, -.28))
        # Origem de volta no ombro: o antebraço usa as mesmas medidas do braço esticado.
        an = antes[nome] = junta("Ante" + nome, cot, (0, 0, .28))
        loft(an, [(-.55, .1 * braco, .11 * braco, 0, .5), (-.36, .145 * braco, .15 * braco, 0, .5), (-.25, .14 * braco, .145 * braco, 0, .5)], mat(manga) if manga else P)
        # Punho fechado em volta do cabo
        cx(an, (.105, .12, .115), (0, .01, -.6), P, .03)
        cx(an, (.04, .05, .09), (.03 if nome == "E" else -.03, .06, -.585), P, .012)
    c = junta("Cabeca", tronco, (0, 0, .665))
    tubo(c, .075, .07, .16, (0, -.005, .02), P)
    # Rosto reto na frente, com maçã do rosto larga e mandíbula marcada.
    baixo = [(.07, .15, .16, .1, .5), (.14, .27, .3, .035, .45)] if queixo else [(.12, .17, .2, .01, .6), (.17, .27, .31, .01, .5)]
    loft(c, baixo + [(.25, .355, .365, .002, .45), (.4, .365, .37, 0, .45), (.5, .28, .3, -.01, .5)], P)
    cx(c, (.045, .07, .1), (0, .2, .235), P, .015, (-14, 0, 0), topo=(.6, .45))
    for x in (-.075, .075):
        cx(c, (.082, .02, .052), (x, .182, .285), mat("ffffff"), .008)
        cx(c, (.036, .02, .05), (x, .188, .285), mat("17131a"), .004)
    for x in (-.19, .19):
        cx(c, (.045, .08, .11), (x, -.01, .255), P, .015)
    arma = junta("Arma", antes["D"], (0, .02, -.6))
    return dict(raiz=raiz, t=t, c=c, arma=arma, ante=antes["E"], be=bpy.data.objects["BracoE"], bd=bpy.data.objects["BracoD"],
                pd=canelas["D"], pe=canelas["E"])


def sobrancelhas(c, m, incl=8, z=.335, grossura=.024):
    for x in (-.077, .077):
        cx(c, (.095, .035, grossura), (x, .188, z), m, .008, (0, incl * (1 if x < 0 else -1), 0))


def boca(c, m, z=.128, incl=0):
    cx(c, (.075, .02, .014), (0, .187, z), m, .004, (0, incl, 0))


def estrela(r1, r2):
    return [((r1 if i % 2 == 0 else r2) * math.sin(i * math.pi / 5), (r1 if i % 2 == 0 else r2) * math.cos(i * math.pi / 5)) for i in range(10)]


def iuri():
    b = boneco("d6a27c", "17161b", "4a4a50", "e9e4d8", 1.06, perna=1.22)
    c, t, cab = b["c"], b["t"], mat("0f0d12", 0, 0, .45)
    fio = tons("121017", "232331")
    # Comprido e repicado: nuca no pescoço, laterais no queixo e franja aberta no meio
    solto = pendurar(c)
    massa(solto, fio, barra(g0=-.02, g90=.0, g180=-.12), arco=(82, 278), de=.4, raio=.222, gomos=8, relevo=.034, ponta=.07, abre=.025, giro=20)
    massa(c, fio, barra(g0=.43, g30=.4, g58=.24, g90=.15, g180=.12), .585, .208, 15, .024, .04, coroa=(0, .0))
    for x in (-1, 1):
        tufo(c, fio, [(x * .012, .06, .585), (x * .1, .175, .545), (x * .185, .185, .4), (x * .212, .13, .22), (x * .19, .125, .04)], .135, .05)
        tufo(c, fio, [(x * .015, .1, .575), (x * .06, .205, .5), (x * .125, .222, .4), (x * .165, .2, .285)], .085, .04)
    sobrancelhas(c, cab, 8, .33, .026)
    cx(c, (.11, .025, .018), (0, .192, .16), cab, .006)
    for x in (-.055, .055):
        cx(c, (.014, .022, .05), (x, .183, .135), cab, .004, (0, 12 if x > 0 else -12, 0))
    bola(c, .034, (0, .165, .085), cab, (1, .7, 1))
    boca(c, mat("a25a4e"), .134)
    # Camiseta preta com caveiras e letreiro vermelho
    osso, tinta = mat("e9e6df"), mat("17161b")
    for x, z, r in ((-.12, .43, .062), (.12, .43, .062), (0, .3, .08)):
        bola(t, r, (x, .128, z), osso, (1, .25, 1.05))
        cx(t, (r * 1.1, .03, r * .7), (x, .13, z - r), osso, .008)
        for dx in (-.4, .4):
            bola(t, r * .27, (x + dx * r, .146, z - r * .05), tinta, (1, .5, 1.2))
    for i in range(7):
        cx(t, (.022, .02, .055 if i % 2 else .075), (-.105 + i * .035, .126, .13), mat("d4213d"), .003, (0, 8, 0))
    # Tatuagem no antebraço
    for k in range(4):
        cx(b["ante"], (.045, .012, .012), (0, .072 - k * .004, -.36 - k * .03), mat("4c4350"), .002)
    for j in (b["pe"], b["pd"]):
        cx(j, (.18, .33, .035), (0, .055, -.7225), mat("bdb9b2"), .012)
    # Chaves da portaria
    ouro = mat("e8c14a", 0, .7, .3)
    rosca(t, .045, .01, (.17, .15, -.06), ouro, (90, 0, 0))
    cx(t, (.025, .015, .1), (.17, .155, -.14), ouro, .004)
    # Foice
    a = b["arma"]
    junta("Pega", a, (0, 0, .34))
    tubo(a, .03, .03, 1.75, (0, 0, -.35), mat("5b3b28"))
    lam, fio = mat("aeb8c8", 0, .6, .3), mat("e9f4ff", .5)
    curva = [(.05, -1.12), (-.25, -1.2), (-.55, -1.14), (-.82, -.98), (-1.0, -.72), (-.78, -.86), (-.52, -.96), (-.25, -.99), (.05, -.93)]
    placa(a, curva, .05, (0, 0, 0), lam)
    placa(a, [curva[1], curva[2], curva[3], curva[4], (-.79, -.93), (-.54, -1.08), (-.25, -1.14)], .056, (0, 0, 0), fio, bisel=0)
    rosca(a, .05, .02, (0, 0, -1.03), mat("3aa06b", .4))


def bampa():
    b = boneco("e0ab8b", "cfd0d4", "3a3b42", "1c1a1e", 1.14, perna=1.15)
    c, t, cab = b["c"], b["t"], mat("2a1c17")
    fio = tons("35231c", "553a2e")
    # Degradê: raspado do lado, mais cheio em cima e puxado para a frente
    massa(c, tons("5d443a"), barra(g0=.44, g50=.42, g62=.29, g90=.24, g180=.13), .53, .194, 0, luz=9)
    massa(c, fio, barra(g0=.445, g60=.455, g90=.44, g180=.38), .58, .2, 12, .018, .03, coroa=(0, -.1), luz=.45)
    for x, z in ((-.12, .43), (-.045, .415), (.035, .42), (.11, .435)):
        tufo(c, fio, [(x * .8, -.01, .53), (x, .11, .58), (x * 1.08, .2, .515), (x * 1.1, .206, z)], .105, .042, .45)
    sobrancelhas(c, cab, -6, .332, .026)
    for x in (-.075, .075):
        cx(c, (.09, .04, .018), (x, .175, .309), mat("d49c7c"), .006)
    # Bigode e barba rala
    cx(c, (.125, .035, .032), (0, .188, .163), cab, .012)
    cx(c, (.178, .2, .1), (0, .05, .118), mat("9a7460"), .035, topo=(1.5, 1.12))
    boca(c, mat("a25a4e"), .13)
    # Camisa social aberta, gola e manga dobrada
    branco, preto = mat("dcdde0"), mat("17151b")
    placa(t, [(-.06, .57), (.06, .57), (0, .42)], .03, (0, .118, 0), preto)
    for x in (-1, 1):
        placa(t, [(x * .01, .44), (x * .07, .6), (x * .15, .57), (x * .09, .45)], .035, (0, .125, 0), branco)
    cx(t, (.014, .012, .42), (0, .135, .2), mat("c9c7c4"), .002)
    for j, l in ((b["be"], -1), (b["bd"], 1)):
        tubo(j, .092, .098, .07, (0, 0, -.29), branco, lados=12)
    # Estampa preta retorcida, só de um lado
    for x, z, r in ((.13, .5, .035), (.1, .43, .045), (.15, .37, .04), (.1, .3, .05), (.14, .22, .04), (.1, .15, .045), (.13, .07, .035)):
        rosca(t, r, .008, (x, .134, z), preto, (90, 0, 0))
    for i in range(9):
        cx(t, (.012, .012, .1), (.08 + (i % 3) * .045, .14, .5 - i * .055), preto, .002, (0, -40 + (i * 53) % 80, 0))
    # Bolsa atravessada, com o pano amarelo saindo
    cx(t, (.035, .02, .66), (-.045, .148, .27), preto, .004, (0, 32, 0))
    cx(t, (.035, .02, .66), (-.045, -.148, .27), preto, .004, (0, 32, 0))
    cx(t, (.09, .2, .27), (-.27, .05, -.08), preto, .025)
    bola(t, .085, (-.28, .08, .07), mat("f2c414"), (.8, 1.2, .8))
    # Espada
    a = b["arma"]
    aco, ouro = mat("cfd9e6", 0, .7, .25), mat("e8c14a", 0, .7, .3)
    tubo(a, .03, .03, .26, (0, 0, .02), mat("4a2c1c"))
    bola(a, .05, (0, 0, .17), ouro)
    cx(a, (.36, .08, .07), (0, 0, -.13), ouro, .02)
    placa(a, [(-.075, -.16), (.075, -.16), (.065, -1.0), (0, -1.16), (-.065, -1.0)], .035, (0, 0, 0), aco)
    # Escudo na mão esquerda, com a face para fora
    e = junta("Escudo", b["ante"], (0, 0, -.68))
    tubo(e, .33, .33, .07, (0, 0, 0), mat("a3211f"), bisel=.02, lados=32)
    rosca(e, .32, .035, (0, 0, -.01), ouro)
    placa(e, estrela(.2, .08), .05, (0, 0, -.05), mat("fff6e0"), (90, 0, 0))


def dantas():
    b = boneco("d9a886", "1d2440", "2b2a30", "14121a", 1.14, manga="1d2440", perna=1.15)
    c, t, cab = b["c"], b["t"], mat("17120f", 0, 0, .5)
    fio = tons("1d1613", "56443a")
    # Penteado para trás em ondas, com volume na frente
    massa(c, fio, barra(g0=.44, g40=.42, g60=.31, g90=.25, g180=.19), .575, .206, 12, .016, .025, abre=-.03, coroa=(0, -.13), giro=30, luz=.35)
    for x, h, y in ((-.135, -.02, 0), (-.05, .03, .012), (.045, .035, .012), (.13, -.012, 0)):
        tufo(c, fio, [(x * 1.02, .165, .425), (x * 1.12, .222 + y, .515 + h), (x + .015, .145, .605 + h), (x + .01, .02, .575 + h * .5), (x * .8, -.1, .5)], .125, .05, .4)
    for x in (-.178, .178):
        cx(c, (.03, .07, .13), (x, .05, .28), cab, .012)
    sobrancelhas(c, cab, 12, .345, .024)
    # Óculos retangulares pretos
    aro = mat("0c0b10")
    for x in (-.08, .08):
        for dz in (-.042, .042):
            cx(c, (.125, .02, .016), (x, .212, .285 + dz), aro, .004)
        for dx in (-.057, .057):
            cx(c, (.016, .02, .09), (x + dx, .212, .285), aro, .004)
        cx(c, (.014, .22, .018), (.19 if x > 0 else -.19, .11, .305), aro, .003)
    cx(c, (.04, .02, .016), (0, .214, .3), aro, .003)
    boca(c, mat("a25a4e"), .13, -8)
    # Paletó aberto por cima da camiseta preta
    placa(t, [(-.075, .58), (.075, .58), (.1, .3), (.07, -.04), (-.07, -.04), (-.1, .3)], .03, (0, .122, 0), mat("131218"))
    for x in (-1, 1):
        placa(t, [(x * .07, .2), (x * .08, .6), (x * .16, .57), (x * .18, .42), (x * .14, .4)], .03, (0, .133, 0), mat("34406e"))
    placa(t, [(-.07, .05), (.07, .05), (.06, -.13), (-.06, -.13)], .03, (0, .13, 0), mat("131218"))
    # Cordão com a carteira da OAB
    for x in (-1, 1):
        cx(t, (.018, .014, .3), (x * .035, .146, .43), mat("e8e6df"), .003, (0, x * 14, 0))
    cx(t, (.1, .018, .13), (0, .15, .22), mat("c0282d"), .008)
    cx(t, (.07, .02, .04), (0, .153, .24), mat("ffe9a8"), .003)
    for z in (-.49, -.52):
        rosca(b["ante"], .062, .01, (0, .0, z), mat("e0a63a" if z < -.5 else "e8e6df"))
    # Livro de patch notes
    a = b["arma"]
    capa = mat("6a35b8")
    cx(a, (.44, .13, .56), (0, 0, -.2), mat("f3ead2"), .01)
    for y in (-.08, .08):
        cx(a, (.5, .035, .62), (0, y, -.2), capa, .012)
    cx(a, (.05, .19, .62), (-.25, 0, -.2), mat("4d2590"), .02)
    for y in (-.1, .1):
        cx(a, (.3, .012, .06), (.02, y, -.08), mat("ffd75e", .6), .004)
        cx(a, (.2, .012, .035), (.02, y, -.2), mat("ffd75e", .6), .004)


def aboema():
    b = boneco("e6cfca", "15141d", "1b1a24", "0d0b10", .9)
    c, t, cab = b["c"], b["t"], mat("33221e", 0, 0, .5)
    fio = tons("3d2922", "62433a")
    # Cheio e cacheado, com franja
    solto = pendurar(c)
    massa(solto, fio, barra(g0=.0, g90=.03, g180=-.05), arco=(80, 280), de=.42, raio=.232, gomos=9, relevo=.05, ponta=.05, abre=.012, cachos=3)
    massa(c, fio, barra(g0=.42, g35=.38, g60=.22, g90=.17, g180=.12), .605, .222, 13, .046, .045, cachos=3, giro=25)
    for x, z in ((-.15, .33), (-.085, .37), (-.015, .355), (.06, .375), (.135, .335)):
        tufo(c, fio, [(x * .7, .1, .585), (x * 1.0, .205, .545), (x * 1.12 + .018, .245, .46), (x * 1.08 - .012, .222, z)], .1, .052, .5)
    sobrancelhas(c, cab, -4, .328, .024)
    for x in (-.075, .075):
        cx(c, (.07, .02, .012), (x, .18, .252), mat("c9a4b4"), .004)
    boca(c, mat("c0707a"), .13)
    # Headset
    preto = mat("101016", 0, .2, .4)
    for x in (-1, 1):
        tubo(c, .085, .085, .07, (x * .205, 0, .27), preto, (0, 90, 0), lados=20)
        rosca(c, .06, .012, (x * .242, 0, .27), mat("3f7dff", 1.0), (0, 90, 0))
    for i in range(9):
        g = math.radians(-80 + i * 20)
        cx(c, (.1, .06, .03), (math.sin(g) * .265, -.01, .3 + math.cos(g) * .28), preto, .01, (0, math.degrees(g), 0))
    cx(c, (.015, .22, .015), (-.17, .11, .16), preto, .004, (-18, 0, -28))
    bola(c, .026, (-.09, .21, .125), preto, (1.6, 1, 1))
    # Chifres de taurino
    for x in (-1, 1):
        tubo(c, .055, .042, .15, (x * .2, .03, .52), mat("d9cba8"), (0, x * 58, 0))
        tubo(c, .042, .005, .24, (x * .28, .03, .65), mat("f1e7cc"), (0, x * 8, 0))
    # Camisa de time preta, gola V e detalhe azul
    placa(t, [(-.075, .59), (.075, .59), (0, .38)], .03, (0, .118, 0), mat("e6cfca"))
    for x in (-1, 1):
        cx(t, (.018, .014, .24), (x * .042, .132, .48), mat("2f5fe0"), .003, (0, x * 19, 0))
        cx(t, (.03, .2, .36), (x * .188, 0, .2), mat("2f5fe0"), .01, (0, x * 5, 0))
    cx(t, (.11, .016, .06), (.09, .134, .3), mat("c0282d"), .008, (0, 8, 0))
    cx(t, (.08, .018, .022), (.09, .137, .3), mat("f0efe9"), .003, (0, 8, 0))
    cx(t, (.07, .016, .02), (-.09, .13, .31), mat("c9cbd6"), .003)
    # Guitarra em V: a mão da arma segura o braço dela, e a outra bate nas cordas
    a = junta("Guitarra", b["arma"], (0, 0, .34))
    junta("Pega", b["arma"], (0, .1, -.55))
    corpo = mat("b3162c", 0, .2, .25)
    cx(a, (.075, .06, 1.0), (0, 0, -.3), mat("4a2c1c"), .015)
    placa(a, [(-.06, .2), (.06, .2), (.12, .42), (0, .36), (-.12, .42)], .05, (0, 0, 0), corpo)
    placa(a, [(-.1, -.66), (.1, -.66), (.42, -1.36), (.2, -1.4), (0, -1.02), (-.2, -1.4), (-.42, -1.36)], .11, (0, 0, 0), corpo, bisel=.025)
    for z in (-.78, -.92):
        cx(a, (.15, .13, .05), (0, 0, z), mat("efe9dc"), .01)
    for x in (-.02, 0, .02):
        tubo(a, .004, .004, 1.1, (x, .04, -.42), mat("e9f4ff", .8), bisel=0, lados=6)


def junin():
    b = boneco("cf9c78", "f2c21c", "2350a8", "e9e4d8", .8, perna=.8, braco=.76, queixo=False)
    c, t, cab = b["c"], b["t"], mat("1a1310", 0, 0, .5)
    verde = mat("1f8a4c")
    # Sem queixo: a boca vai direto para o pescoço comprido
    loft(c, [(.0, .13, .13, 0, .5), (.15, .2, .26, .01, .5)], mat("cf9c78"))
    cx(c, (.08, .02, .014), (0, .158, .165), mat("a25a4e"), .004, (0, 7, 0))
    fio = tons("211814", "42312a")
    # Curto com topete de protagonista
    massa(c, fio, barra(g0=.45, g45=.42, g62=.3, g90=.25, g180=.19), .575, .204, 12, .016, .025, abre=-.03, coroa=(0, -.08))
    # A raiz sai da testa e a ponta sobe, para a frente ficar fechada
    for x, dx, z in ((-.13, -.02, .6), (.125, .035, .6), (-.05, .01, .66), (.045, .04, .69)):
        tufo(c, fio, [(x, .165, .425), (x * 1.08, .222, .51), (x + dx * .5, .2, .58 + (z - .6) * .4), (x + dx, .14, z)], .13, .06, .22, .45)
    for x in (-.075, .02, .09):
        tufo(c, fio, [(x, .1, .54), (x * 1.05, .06, .605), (x * .95, -.04, .6), (x * .8, -.12, .5)], .12, .045, .3)
    sobrancelhas(c, cab, -10, .34, .026)
    # Camisa amarela com verde, sem escudo de time nenhum
    placa(t, [(-.07, .59), (.07, .59), (0, .46)], .03, (0, .118, 0), verde)
    loft(t, [(-.155, .4, .302, 0, .4), (-.115, .39, .296, 0, .4)], verde)
    for j in (b["be"], b["bd"]):
        tubo(j, .07, .072, .04, (0, 0, -.285), verde, lados=12)
    for x, z, l in ((-.05, .33, .1), (.045, .33, .06), (-.05, .27, .06), (.03, .27, .1)):
        cx(t, (l, .016, .035), (x, .133, z), verde, .004)
    # Osso de dinossauro
    a = b["arma"]
    osso, sombra = mat("efe6cf"), mat("b9a988")
    tubo(a, .1, .07, 1.3, (0, 0, -.5), osso, bisel=.01, lados=14)
    for x in (-1, 1):
        bola(a, .2, (x * .14, 0, -1.2), osso, (1, .9, 1))
        bola(a, .12, (x * .08, 0, .17), osso, (1, .9, 1))
    for z, g in ((-.62, 12), (-.8, -16), (-.42, -8)):
        cx(a, (.15, .17, .018), (0, 0, z), sombra, .004, (0, g, 0))
    for z in (-.08, 0, .06):
        rosca(a, .078, .016, (0, 0, z), mat("5b3b28"))


def oculos(c, m, larg=.12, alt=.09, esp=.012):
    for x in (-.08, .08):
        for dz in (-alt / 2, alt / 2):
            cx(c, (larg, .018, esp), (x, .212, .285 + dz), m, .003)
        for dx in (-larg / 2, larg / 2):
            cx(c, (esp, .018, alt), (x + dx, .212, .285), m, .003)
        cx(c, (esp, .22, .016), (.19 if x > 0 else -.19, .11, .3), m, .003)
    cx(c, (.04, .018, esp), (0, .214, .3), m, .003)


def bigode(c, m, larg=.13, z=.185, grosso=.018):
    for x in (-1, 1):
        cx(c, (larg / 2, .02, grosso), (x * larg / 4, .192, z), m, .004, (0, x * 10, 0))


def cavanhaque(c, m):
    cx(c, (.085, .03, .07), (0, .172, .095), m, .015, topo=(1.3, 1))
    for x in (-.075, .075):
        cx(c, (.02, .02, .08), (x, .18, .135), m, .004)


def crusi():
    b = boneco("a8744f", "18171c", "23222a", "0f0e12", 1.16, manga="18171c", perna=1.2, braco=1.12)
    c, t, cab = b["c"], b["t"], mat("0f0d10", 0, 0, .4)
    fio = tons("131116", "282836")
    # Liso, cheio em cima e jogado para o lado
    massa(c, fio, barra(g0=.45, g45=.4, g62=.29, g90=.24, g180=.18), .585, .208, 12, .015, .025, abre=-.03, coroa=(.07, -.05), giro=-15)
    for i, (x0, x1, z) in enumerate(((.1, .15, .4), (.085, .055, .405), (.07, -.05, .39), (.055, -.155, .365))):
        tufo(c, fio, [(.075, -.06, .54), (x0 * .9, .1, .605), ((x0 + x1) / 2 + .01, .22, .55), (x1, .228 - abs(x1) * .13, z)], .125, .046, .3)
    sobrancelhas(c, cab, 2, .35, .022)
    oculos(c, mat("b9bcc4", 0, .8, .3), .115, .1, .01)
    bigode(c, cab, .12, .185, .014)
    boca(c, mat("8a4a40"), .14)
    # Jaqueta larga de gola alta, com o rabisco vermelho em cima da figura amarela
    preto, ziper = mat("24232a"), mat("8d9098", 0, .6, .4)
    loft(t, [(.53, .34, .27, 0, .5), (.65, .3, .26, .0, .5)], preto)
    cx(t, (.018, .016, .72), (0, .142, .22), ziper, .003)
    loft(t, [(-.17, .57, .33, 0, .4), (-.1, .57, .33, 0, .4)], preto)
    amarelo, verm = mat("e8b92a"), mat("d42a2a")
    cx(t, (.13, .014, .2), (.13, .142, .3), amarelo, .02)
    bola(t, .05, (.13, .14, .43), amarelo, (1, .3, 1))
    for i, (x, z, g) in enumerate(((.07, .37, 40), (.11, .36, -30), (.15, .38, 35), (.19, .36, -35), (.09, .27, 60), (.16, .26, -50))):
        cx(t, (.018, .014, .11), (x, .153, z), verm, .002, (0, g, 0))
    # Calculadora do tamanho de um escudo
    a = b["arma"]
    cx(a, (.46, .13, .76), (0, 0, -.34), mat("39424f"), .03)
    cx(a, (.38, .03, .17), (0, .07, -.6), mat("a9f0c0", .9), .008)
    for i, x in enumerate((-.11, -.02, .07)):
        cx(a, (.03, .01, .1), (x, .088, -.6), mat("14321f"), .002)
    for i in range(4):
        for j in range(4):
            cor = "ff8a2e" if j == 3 else ("d8362f" if i == 0 and j == 0 else "e8e4da")
            cx(a, (.07, .05, .07), (-.14 + j * .093, .075, -.42 + i * .1), mat(cor), .012)


def zurui():
    b = boneco("e8bd9d", "3b3f4c", "2b3a5a", "1a181c", 1.08, manga="16161b", perna=1.1, braco=1.15)
    c, t, cab = b["c"], b["t"], mat("d9b05a", 0, 0, .5)
    fio = tons("d2a550", "f6dc92")
    # Loiro penteado para trás e para o lado, com entradas
    massa(c, fio, barra(g0=.465, g28=.48, g45=.43, g62=.31, g90=.26, g180=.2), .575, .203, 12, .015, .022, abre=-.03, coroa=(.03, -.14), giro=20, luz=.35)
    for x, h in ((-.095, -.01), (-.02, .025), (.06, .015)):
        tufo(c, fio, [(x * 1.1 - .01, .15, .465), (x * 1.15, .182, .545 + h), (x + .03, .09, .603 + h), (x + .045, -.02, .575), (x * .7 + .04, -.11, .5)], .115, .046, .4)
    sobrancelhas(c, mat("a8823c"), 14, .34, .022)
    bigode(c, mat("c39a55"), .12, .185, .014)
    cavanhaque(c, mat("cfa37c"))
    boca(c, mat("a8574a"), .13, 0)
    # Jaqueta acolchoada aberta por cima da camisa xadrez
    fofo, linha = mat("1b1b21", 0, .1, .35), mat("5d6474")
    placa(t, [(-.09, .58), (.09, .58), (.12, .3), (.1, -.13), (-.1, -.13), (-.12, .3)], .03, (0, .125, 0), mat("353a49"))
    for z in (.42, .27, .12, -.03):
        cx(t, (.2, .012, .02), (0, .143, z), linha, .002)
    for x in (-.06, .0, .06):
        cx(t, (.012, .012, .62), (x, .144, .2), mat("8a3535") if x == 0 else linha, .002)
    for x in (-1, 1):
        placa(t, [(x * .02, .5), (x * .08, .61), (x * .13, .56), (x * .08, .47)], .03, (0, .145, 0), mat("4a5060"))
        for z in (-.07, .07, .21, .35, .48):
            cx(t, (.19 * 1.05, .33, .13), (x * .185, 0, z), fofo, .045)
    for j in (b["be"], b["bd"]):
        for z in (-.02, -.13, -.24):
            rosca(j, .085, .04, (0, 0, z), fofo)
    loft(t, [(.52, .36, .26, -.03, .5), (.64, .37, .25, -.05, .5)], fofo)
    # Microfone de mão, daqueles grandes
    a = b["arma"]
    preto = mat("1d1c22", 0, .3, .4)
    tubo(a, .055, .075, .62, (0, 0, -.12), preto, lados=14)
    rosca(a, .095, .03, (0, 0, -.44), mat("ffd84d", 0, .7, .3))
    bola(a, .17, (0, 0, -.6), mat("b9bcc4", 0, .6, .4))
    for g in (0, 60, 120):
        rosca(a, .172, .008, (0, 0, -.6), mat("5a5d66"), (90, 0, g))
    rosca(a, .172, .02, (0, 0, -.6), mat("5a5d66"))
    cx(a, (.03, .03, .07), (0, .07, -.2), mat("ff4d4d", 1.5), .008)


def markin():
    b = boneco("c08a66", "c9342a", "2b2d38", "17151b", 1.12, perna=1.1, braco=1.08)
    c, t = b["c"], b["t"]
    cab = mat("241a16", 0, 0, .5)
    fio = tons("2b1f1a", "654a3d")
    for x, z in ((-.125, .35), (-.055, .37), (.02, .36), (.095, .365)):
        tufo(c, fio, [(x * .8, .14, .5), (x, .2, .46), (x * 1.12 + .015, .212 - abs(x) * .1, z)], .09, .036, .3)
    massa(c, fio, barra(g0=.1, g90=.16, g180=.06), arco=(108, 252), de=.32, raio=.2, gomos=7, relevo=.02, ponta=.04, luz=9)
    # Capacete de motoboy aberto, com a viseira levantada
    casco, faixa = mat("e8e6e0", 0, .1, .3), mat("ff8a2e")
    loft(c, [(.2, .44, .3, -.09, .5), (.36, .47, .46, -.02, .5), (.5, .43, .43, -.02, .5), (.6, .28, .3, -.02, .5), (.64, .1, .12, -.02, .5)], casco)
    cx(c, (.1, .4, .05), (0, -.02, .61), faixa, .02)
    cx(c, (.4, .04, .15), (0, .235, .53), mat("2a3a52", 0, .4, .2), .02, (-32, 0, 0))
    for x in (-1, 1):
        cx(c, (.05, .16, .24), (x * .215, .05, .24), casco, .025)
        cx(c, (.02, .03, .2), (x * .17, .13, .1), mat("2b2d38"), .005, (0, x * 34, 0))
    sobrancelhas(c, cab, -12, .345, .026)
    cavanhaque(c, cab)
    bigode(c, cab, .13, .182, .018)
    boca(c, mat("f3ede2"), .13, 9)
    # Avental de lanchonete por cima da camiseta, com refletivo de entregador
    pano = mat("2c2a31")
    placa(t, [(-.13, .46), (.13, .46), (.17, .3), (.2, .05), (.2, -.2), (-.2, -.2), (-.2, .05), (-.17, .3)], .03, (0, .14, 0), pano)
    for x in (-1, 1):
        cx(t, (.035, .02, .18), (x * .11, .128, .5), pano, .004, (0, x * -10, 0))
    cx(t, (.2, .015, .12), (0, .162, -.04), mat("3d3a44"), .01)
    # Hambúrguer bordado
    tubo(t, .07, .07, .02, (0, .16, .3), mat("e09a45"), (90, 0, 0), lados=16)
    cx(t, (.16, .02, .025), (0, .172, .285), mat("7ed957"), .004)
    cx(t, (.15, .02, .03), (0, .172, .26), mat("6b3520"), .004)
    for j in (b["be"], b["bd"]):
        rosca(j, .09, .016, (0, 0, -.2), mat("d8ff5a", .6))
    # Mochila de entrega
    cx(t, (.5, .34, .52), (0, -.33, .28), mat("ff8a2e"), .03)
    cx(t, (.52, .36, .05), (0, -.33, .4), mat("d8ff5a", .5), .01)
    cx(t, (.3, .02, .16), (0, -.505, .22), mat("fff6dc"), .01)
    # Espátula
    a = b["arma"]
    aco = mat("cfd6e0", 0, .8, .25)
    tubo(a, .035, .04, .4, (0, 0, 0), mat("6b3b22"), lados=12)
    tubo(a, .02, .02, .42, (0, 0, -.38), aco, lados=8)
    placa(a, [(-.12, -.56), (.12, -.56), (.2, -.66), (.2, -1.08), (-.2, -1.08), (-.2, -.66)], .035, (0, 0, 0), aco)
    for x in (-.09, 0, .09):
        cx(a, (.03, .04, .26), (x, 0, -.86), mat("4a4f5a"), .008)


def naka():
    b = boneco("e8c4a4", "4a3fb0", "1d1c26", "eeeae2", 1.0, perna=1.1)
    c, t, cab = b["c"], b["t"], mat("121015", 0, 0, .4)
    fio = tons("151219", "272537")
    # Preto, volumoso e bagunçado, cobrindo a orelha e a nuca
    solto = pendurar(c)
    massa(solto, fio, barra(g0=.05, g90=.06, g180=-.06), arco=(72, 288), de=.42, raio=.232, gomos=9, relevo=.04, ponta=.085, abre=.02, giro=-35)
    massa(c, fio, barra(g0=.42, g35=.38, g60=.23, g90=.19, g180=.14), .61, .222, 11, .04, .07, giro=40, coroa=(.03, -.04))
    for x, dx, z in ((-.16, -.02, .3), (-.09, .035, .345), (-.015, -.03, .35), (.055, .03, .355), (.13, .03, .315)):
        tufo(c, fio, [(x * .5 + .015, .04, .58), (x * .95, .195, .575), (x * 1.1, .25, .46), (x * 1.08 + dx, .226 - abs(x) * .12, z)], .115, .05, .12)
    sobrancelhas(c, cab, -6, .335, .02)
    rosca(c, .018, .005, (.016, .236, .205), mat("d8dbe2", 0, .9, .2), (90, 0, 0))
    rosca(c, .026, .007, (.215, .0, .19), mat("d8dbe2", 0, .9, .2), (0, 90, 0))
    bigode(c, mat("a98a78"), .1, .183, .01)
    boca(c, mat("a8574a"), .13, 10)
    # Camisa de jogo roxa, ombro e manga pretos e listras laranja
    preto, lar, azul = mat("15141a"), mat("ff8a2e"), mat("2f6fe0")
    for j in (b["be"], b["bd"]):
        loft(j, [(-.31, .175, .185, 0, .5), (-.1, .2, .21, 0, .5), (.03, .2, .21, 0, .5), (.08, .12, .14, 0, .5)], preto)
        for z in (-.02, -.07):
            rosca(j, .1, .012, (0, 0, z), lar)
    for x in (-1, 1):
        cx(t, (.035, .2, .5), (x * .215, 0, .14), azul, .012, (0, x * 4, 0))
    placa(t, [(-.075, .59), (.075, .59), (0, .45)], .03, (0, .118, 0), preto)
    # Mascote inventado: bomba com pavio
    bola(t, .075, (0, .135, .27), lar, (1, .3, 1))
    cx(t, (.02, .02, .07), (.05, .145, .35), lar, .004, (0, 35, 0))
    for x in (-.025, .025):
        cx(t, (.018, .012, .03), (x, .16, .28), preto, .003)
    # Corrente
    for x in (-1, 1):
        cx(t, (.016, .014, .2), (x * .05, .14, .5), mat("e8c14a", 0, .8, .3), .003, (0, x * 26, 0))
    # Ficha gigante, segurada pela borda
    a = b["arma"]
    f = junta("Ficha", a, (0, 0, -.36))
    tubo(f, .33, .33, .1, (0, 0, 0), mat("c9282d"), (90, 0, 0), .015, 32)
    tubo(f, .2, .2, .115, (0, 0, 0), mat("fff6dc"), (90, 0, 0), .008, 28)
    tubo(f, .15, .15, .13, (0, 0, 0), mat("c9282d"), (90, 0, 0), .008, 28)
    for i in range(8):
        g = math.radians(i * 45)
        cx(f, (.09, .115, .07), (math.sin(g) * .29, 0, math.cos(g) * .29), mat("fff6dc"), .008, (0, i * 45, 0))
    placa(f, estrela(.1, .045), .15, (0, 0, 0), mat("ffd84d", .5))


def italos():
    b = boneco("c08e6a", "29282d", "3a3f4d", "6b4a30", 1.2, perna=1.15, braco=1.05)
    c, t, cab = b["c"], b["t"], mat("1a1412", 0, 0, .5)
    # Boné bege gasto
    fio = tons("211916", "56443b")
    massa(c, fio, barra(g0=.42, g50=.4, g62=.29, g90=.24, g180=.18), .53, .2, 14, .014, .03, luz=9)
    bone, aba = mat("b89a6e"), mat("957a52")
    loft(c, [(.37, .42, .43, -.005, .5), (.5, .4, .41, -.01, .5), (.6, .27, .29, -.015, .5), (.63, .1, .12, -.015, .5)], bone)
    cx(c, (.3, .24, .03), (0, .29, .4), aba, .014, (-8, 0, 0), topo=(.9, .95))
    cx(c, (.1, .02, .07), (0, .212, .5), mat("d9c49a"), .01)
    for x, z in ((-.12, .47), (.14, .52)):
        cx(c, (.05, .03, .03), (x, .185, z), mat("8a6c48"), .006, (0, 25, 0))
    sobrancelhas(c, cab, 16, .34, .026)
    bigode(c, cab, .14, .185, .02)
    cavanhaque(c, cab)
    boca(c, mat("8f4a3e"), .13, -9)
    for x in (-1, 1):
        rosca(c, .026, .007, (x * .215, .0, .19), mat("d8dbe2", 0, .9, .2), (0, 90, 0))
    # Camiseta preta desbotada com mancha de farinha
    loft(t, [(-.2, .58, .34, 0, .4), (-.1, .57, .33, 0, .4)], mat("232227"))
    for x, z, l, g in ((-.12, .3, .1, 20), (.1, .12, .14, -12), (-.05, .02, .08, 40), (.16, .38, .06, 0), (-.16, -.04, .07, -30)):
        cx(t, (l, .012, l * .45), (x, .142, z), mat("8f8b86"), .012, (0, g, 0))
    # Tatuagens nos dois antebraços
    tinta = mat("2c3a42")
    for an in (b["ante"], bpy.data.objects["AnteD"]):
        for z, g in ((-.33, 0), (-.38, 18), (-.43, -14), (-.48, 8)):
            cx(an, (.152, .158, .014), (0, 0, z), tinta, .003, (0, g, 0))
        cx(an, (.05, .16, .06), (.02, 0, -.405), tinta, .012, (0, 45, 0))
    # Bola de captura própria: laranja e grafite, com trava em losango
    a = b["arma"]
    graf = mat("2b2f3a", 0, .3, .4)
    bola(a, .22, (0, 0, -.22), mat("ff8a2e", 0, .1, .35))
    tubo(a, .228, .228, .09, (0, 0, -.22), graf, lados=28)
    cx(a, (.1, .07, .1), (0, .22, -.22), mat("8ff0ff", 1.5), .01, (0, 45, 0))
    for x in (-.13, .13):
        cx(a, (.03, .3, .03), (x, 0, -.35), graf, .008)


def gian():
    b = boneco("ecc6a8", "9cc9e8", "4a4d5c", "f1eee8", 1.06, perna=1.15, braco=.98)
    c, t, cab = b["c"], b["t"], mat("1f1613", 0, 0, .4)
    fio = tons("2b1d18", "543a30")
    # Liso e cheio, com a franja comprida de lado
    massa(c, fio, barra(g0=.44, g40=.38, g58=.22, g90=.17, g180=.11), .59, .214, 13, .018, .03, coroa=(.06, -.02), abre=-.03)
    for x0, x1, x2, z in ((.09, .16, .195, .27), (.075, .07, .085, .36), (.065, -.02, -.035, .345), (.055, -.105, -.13, .315), (.045, -.17, -.205, .235)):
        tufo(c, fio, [(.06, -.05, .555), (x0, .1, .612), (x1, .215 - abs(x1) * .15, .53), (x2, .235 - abs(x2) * .28, z)], .12, .046, .25)
    sobrancelhas(c, cab, -4, .33, .02)
    boca(c, mat("b8645a"), .13, 8)
    # Camiseta larga azul-clara e corrente fina
    loft(t, [(-.21, .52, .33, 0, .4), (-.1, .52, .32, 0, .4)], mat("8dbbdb"))
    rosca(t, .1, .014, (0, .02, .585), mat("7fb0d3"))
    prata = mat("d8dbe2", 0, .9, .2)
    for x in (-1, 1):
        cx(t, (.01, .012, .2), (x * .045, .132, .49), prata, .002, (0, x * 24, 0))
    bola(t, .016, (0, .142, .4), prata)
    for j in (b["be"], b["bd"]):
        tubo(j, .098, .108, .1, (0, 0, -.27), mat("8dbbdb"), lados=14)
    # Vape descartável exagerado
    a = b["arma"]
    cx(a, (.2, .14, .5), (0, 0, -.18), mat("ff7ac0", 0, .2, .3), .05)
    cx(a, (.205, .145, .17), (0, 0, -.02), mat("7fe0c8", 0, .2, .3), .05)
    cx(a, (.1, .02, .16), (0, .072, -.24), mat("1b1720"), .01)
    cx(a, (.06, .02, .03), (0, .082, -.21), mat("8cff6b", 2), .003)
    tubo(a, .05, .035, .14, (0, 0, -.49), mat("fff0f6"), lados=12)


def nico():
    b = boneco("f0cbb2", "8f9299", "2a2a35", "efeae4", .86, perna=.95, braco=.78, queixo=True)
    c, t, cab = b["c"], b["t"], mat("141116", 0, 0, .4)
    fio = tons("18141b", "2a2738")
    # Médio, ondulado e em camadas, até o ombro, com a ponta virada para fora
    solto = pendurar(c)
    massa(solto, fio, barra(g0=-.1, g80=-.1, g180=-.17), arco=(70, 290), de=.42, raio=.216, gomos=9, relevo=.036, ponta=.05, abre=.065, giro=25)
    massa(solto, fio, barra(g0=.1, g80=.08, g180=.04), arco=(66, 294), de=.47, raio=.23, gomos=8, relevo=.036, ponta=.06, abre=.03, giro=-20)
    massa(c, fio, barra(g0=.44, g35=.4, g58=.26, g90=.2, g180=.18), .595, .216, 13, .024, .04, coroa=(.03, .0))
    for x in (-1, 1):
        tufo(c, fio, [(.03 + x * .015, .05, .598), (x * .115, .175, .555), (x * .2, .165, .39), (x * .212, .13, .2), (x * .235, .13, .03)], .105, .044)
    for x1, z in ((-.13, .33), (-.065, .365), (.005, .375), (.09, .355)):
        tufo(c, fio, [(.03, .06, .597), (.02 + x1 * .5, .165, .578), (x1, .23, .48), (x1 * 1.12, .218, z)], .082, .036, .2)
    sobrancelhas(c, cab, -8, .345, .015)
    for x in (-1, 1):
        cx(c, (.09, .022, .012), (x * .08, .19, .316), cab, .003, (0, x * -8, 0))
        bola(c, .03, (x * .12, .168, .215), mat("f0a59a"), (1, .3, .7))
    # Sorriso aberto
    cx(c, (.135, .02, .04), (0, .19, .155), mat("a03c46"), .015, topo=(1.15, 1))
    cx(c, (.115, .022, .016), (0, .195, .166), mat("ffffff"), .004)
    # Blusa cinza canelada, gola redonda e um botão
    for i in range(9):
        cx(t, (.012, .014, .62), (-.15 + i * .0375, .126, .14), mat("7b7e86"), .003)
    rosca(t, .085, .014, (0, .015, .59), mat("7b7e86"))
    bola(t, .018, (0, .138, .5), mat("f3efe8"))
    for j in (b["be"], b["bd"]):
        tubo(j, .072, .078, .05, (0, 0, -.285), mat("7b7e86"), lados=12)
    for x, z, cor in ((-.07, -.05, "ff4d4d"), (.09, .06, "4db8ff"), (.03, -.1, "ffd84d")):
        bola(t, .025, (x, .142, z), mat(cor), (1.3, .3, 1))
    # Pincel maior que ela
    a = b["arma"]
    tubo(a, .035, .05, 1.65, (0, 0, -.1), mat("d8a05a"), lados=12)
    tubo(a, .05, .1, .3, (0, 0, -1.05), mat("d6dae2", 0, .8, .25), lados=16)
    for z in (-.98, -1.12):
        rosca(a, .088, .012, (0, 0, z), mat("9aa0ab"))
    loft(a, [(-1.72, .03, .03, 0, .5), (-1.58, .2, .16, 0, .5), (-1.4, .29, .22, 0, .5), (-1.18, .2, .18, 0, .5)], mat("ff5fa8"))
    loft(a, [(-1.74, .02, .02, .01, .5), (-1.6, .16, .17, 0, .5), (-1.52, .23, .19, 0, .5)], mat("4db8ff"))
    bola(a, .055, (0, 0, .74), mat("ff5fa8"))
    junta("Pega", a, (0, 0, -.42))


def kaik():
    b = boneco("b98260", "7d9440", "3c4250", "4a3424", 1.1, perna=1.05, braco=1.12)
    c, t, cab = b["c"], b["t"], mat("1c1512", 0, 0, .5)
    fio = tons("241b17", "43332b")
    # Raspado do lado e amassado em cima
    massa(c, tons("4b382e"), barra(g0=.44, g50=.42, g62=.29, g90=.23, g180=.13), .53, .194, 0, luz=9)
    massa(c, fio, barra(g0=.45, g60=.46, g90=.44, g180=.4), .565, .206, 10, .026, .035, coroa=(-.05, -.06), giro=50, luz=.45)
    for x, dx, z in ((-.125, .02, .435), (-.04, -.035, .43), (.05, .035, .425), (.125, -.015, .44)):
        tufo(c, fio, [(x * .7, .02, .5), (x, .125, .568), (x + dx, .215, .54), (x + dx * 1.7, .214, z)], .11, .046, .35)
    sobrancelhas(c, cab, -14, .335, .026)
    for x in (-1, 1):
        cx(c, (.09, .024, .026), (x * .075, .188, .312), mat("a06d4e"), .004)
        cx(c, (.075, .018, .014), (x * .075, .184, .247), mat("7a4d4c"), .004)
    boca(c, mat("8a4c40"), .1, 0)
    # Camisa de uniforme com gola, bolso e crachá
    escuro = mat("5f7230")
    for x in (-1, 1):
        placa(t, [(x * .01, .47), (x * .07, .61), (x * .14, .57), (x * .09, .46)], .03, (0, .128, 0), escuro)
    cx(t, (.03, .014, .5), (0, .138, .2), escuro, .003)
    for z in (.36, .22, .08):
        bola(t, .012, (0, .148, z), mat("efe9d8"))
    cx(t, (.12, .014, .12), (.12, .138, .33), escuro, .008)
    cx(t, (.1, .018, .14), (-.12, .145, .27), mat("f3f3ef"), .008)
    cx(t, (.045, .02, .05), (-.12, .15, .29), mat("b98260"), .008)
    cx(t, (.07, .02, .014), (-.12, .15, .235), mat("d8362f"), .002)
    cx(t, (.012, .014, .2), (-.1, .143, .43), mat("2f6fe0"), .002, (0, 16, 0))
    # Faixa no antebraço e luva de obra nas duas mãos: a arma são os punhos
    faixa, luva = mat("efe6d2"), mat("e07a2a")
    for an in (b["ante"], bpy.data.objects["AnteD"]):
        for z, g in ((-.4, 8), (-.44, -8), (-.48, 8)):
            rosca(an, .072 - abs(z + .4) * .12, .016, (0, 0, z), faixa, (0, g, 0))
        cx(an, (.2, .22, .2), (0, .015, -.61), luva, .05)
        for x in (-.06, -.02, .02, .06):
            cx(an, (.034, .05, .07), (x, .12, -.66), mat("b85a18"), .012)


def mercador():
    """Encapuzado: ninguém vê o rosto, só dois olhos acesos no escuro do capuz."""
    b = boneco("3a2f38", "4a3558", "2a2230", "1c161f", 1.05, manga="4a3558")
    c, t = b["c"], b["t"]
    pano, dobra, breu = mat("5a3f6e"), mat("40294f"), mat("08060c")
    for o in list(c.children):
        bpy.data.objects.remove(o, do_unlink=True)
    # Capuz com aba na frente e ponta caída nas costas
    loft(c, [(-.06, .5, .46, -.02, .5), (.2, .5, .5, -.02, .5), (.42, .47, .48, -.03, .5), (.58, .3, .34, -.08, .5), (.68, .1, .14, -.19, .5)], pano)
    loft(c, [(.05, .3, .08, .225, .5), (.25, .36, .08, .24, .5), (.42, .26, .08, .215, .5)], breu)
    for x, g in ((-.18, 8), (.18, -8)):
        cx(c, (.06, .1, .42), (x, .245, .235), dobra, .02, (0, g, 0))
    cx(c, (.34, .1, .07), (0, .24, .455), dobra, .02)
    for x in (-.075, .075):
        cx(c, (.055, .02, .04), (x, .29, .27), mat("ffd05a", 3), .004)
    # Capa até o chão, com barra remendada
    loft(t, [(-.62, .86, .74, -.04, .5), (-.3, .72, .6, -.03, .5), (.1, .58, .44, -.02, .5), (.45, .6, .34, -.01, .5), (.6, .34, .28, -.01, .5)], pano)
    for x, z, g in ((-.22, -.42, 12), (.2, -.36, -9), (.02, -.5, 4)):
        cx(t, (.15, .03, .13), (x, .31, z), dobra, .008, (6, g, 0))
    cx(t, (.62, .47, .07), (0, -.02, .1), mat("b98a3a"), .015)
    # Mochila maior que ele, cheia de coisa achada no lixo
    couro_m, corda = mat("6b4a30"), mat("d0b080")
    cx(t, (.66, .4, .72), (0, -.4, .3), couro_m, .07, topo=(.85, .9))
    tubo(t, .13, .13, .84, (0, -.42, .74), mat("a03a4a"), (0, 90, 0), lados=12)
    for x in (-.2, .2):
        cx(t, (.05, .43, .76), (x, -.4, .3), corda, .01)
    cx(t, (.3, .06, .22), (.02, -.62, .26), mat("2a2f3a"), .02)
    cx(t, (.24, .02, .16), (.02, -.655, .26), mat("5ac8ff", 1.2), .005)
    tubo(t, .1, .08, .14, (-.4, -.4, .15), mat("9aa0a8", 0, .4), lados=10)
    # Cajado com lampião
    a, pau = b["arma"], mat("6e4c2c")
    tubo(a, .035, .03, 1.9, (0, 0, -.35), pau, lados=8)
    cx(a, (.05, .3, .05), (0, .12, -1.28), pau, .01)
    tubo(a, .1, .1, .2, (0, .25, -1.12), mat("ffb84a", 3), lados=8)
    for z in (-1.0, -1.24):
        tubo(a, .125, .1, .05, (0, .25, z), mat("2a2230"), lados=8)


# Com nomes depois da pasta, refaz só esses.
QUAIS = sys.argv[sys.argv.index("--") + 2:]
for f in (iuri, bampa, dantas, aboema, junin, crusi, zurui, markin, naka, italos, gian, nico, kaik, mercador):
    if QUAIS and f.__name__ not in QUAIS:
        continue
    limpar()
    f()
    bpy.ops.export_scene.gltf(filepath=os.path.join(SAIDA, f.__name__ + ".glb"), export_format="GLB", export_apply=True, export_animations=False)
    print("MODELO", f.__name__, len(bpy.data.objects))
