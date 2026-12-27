"""Esculpe os bichos e o chefe. Uso: blender -b --factory-startup -P ferramentas/monstros.py -- <pasta de saída> [nomes]
Cada corpo é uma pele só: as formas se fundem num campo de distância e viram uma malha lisa.
A cor vai em cada vértice, com sujeira nas dobras. Frente do bicho: +Y no Blender, que vira -Z no Godot."""
import bmesh, bpy, math, os, random, sys
import numpy as np
import openvdb as vdb
from mathutils import Vector, noise

ARGS = sys.argv[sys.argv.index("--") + 1:]
MATS = {}
OSSO, OSSO_SUJO, GOELA = "b3a684", "6e6048", "3d0c12"


def lin(cor, vivo=.5):
    """Cor já desbotada: o filtro do jogo aviva tudo de volta."""
    rgb = [int(cor[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    cinza = sum(rgb) / 3
    rgb = [cinza + (c - cinza) * vivo for c in rgb]
    return np.array([c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4 for c in rgb])


def mat(cor="ffffff", brilho=0.0):
    if (cor, brilho) not in MATS:
        m = bpy.data.materials.new("m%d" % len(MATS))
        m.use_nodes = True
        n = next(x for x in m.node_tree.nodes if x.type == "BSDF_PRINCIPLED")
        n.inputs["Base Color"].default_value = (*lin(cor, 1), 1)
        if brilho:
            n.inputs["Emission Color"].default_value = (*lin(cor, 1), 1)
            n.inputs["Emission Strength"].default_value = brilho
        MATS[(cor, brilho)] = m
    return MATS[(cor, brilho)]


def junta(nome, pai=None, pos=(0, 0, 0)):
    o = bpy.data.objects.new(nome, None)
    bpy.context.collection.objects.link(o)
    o.parent = pai
    o.location = pos
    return o


def objeto(pai, v, f, cores, m=None):
    me = bpy.data.meshes.new("pele")
    me.from_pydata([tuple(map(float, p)) for p in v], [], [tuple(map(int, q)) for q in f])
    me.update()
    o = bpy.data.objects.new("pele", me)
    bpy.context.collection.objects.link(o)
    o.parent = pai
    me.materials.append(m or mat())
    pintar(o, cores)
    me.shade_smooth()
    return o


def pintar(o, cores):
    at = o.data.color_attributes.new("Col", "FLOAT_COLOR", "POINT")
    rgba = np.ones((len(o.data.vertices), 4))
    rgba[:, :3] = cores
    at.data.foreach_set("color", rgba.ravel())
    o.data.color_attributes.active_color = at


# Formas do corpo. `corte` tira em vez de somar: é como se abre a boca.
def bola(pos, r, cor, rot=(0, 0, 0), corte=False, k=.1):
    r = (r, r, r) if isinstance(r, (int, float)) else r
    from mathutils import Euler
    m = np.array(Euler([math.radians(a) for a in rot]).to_matrix())
    return dict(pos=np.array(pos, float), r=np.array(r, float), m=m, cor=lin(cor), corte=corte, k=k, alcance=max(r))


def tubo(pts, cor, corte=False, k=.08):
    return dict(pts=np.array(pts, float), cor=lin(cor), corte=corte, k=k)


def dist(f, p):
    if "pts" in f:
        d = np.full(len(p), 1e9)
        for a, b in zip(f["pts"][:-1], f["pts"][1:]):
            ab = b[:3] - a[:3]
            t = np.clip((p - a[:3]) @ ab / max(ab @ ab, 1e-9), 0, 1)
            d = np.minimum(d, np.linalg.norm(p - a[:3] - t[:, None] * ab, axis=1) - (a[3] + t * (b[3] - a[3])))
        return d
    q = (p - f["pos"]) @ f["m"]
    k0 = np.linalg.norm(q / f["r"], axis=1)
    k1 = np.linalg.norm(q / f["r"] ** 2, axis=1)
    return k0 * (k0 - 1) / np.maximum(k1, 1e-6)


def campo(formas, p, ruga, freq):
    d = None
    for f in sorted(formas, key=lambda f: f["corte"]):
        e = dist(f, p)
        if d is None:
            d = e
            continue
        k = f["k"]
        if f["corte"]:
            h = np.clip(.5 - .5 * (d + e) / k, 0, 1)
            d = d * (1 - h) - e * h + k * h * (1 - h)
        else:
            h = np.clip(.5 + .5 * (e - d) / k, 0, 1)
            d = e * (1 - h) + d * h - k * h * (1 - h)
    x, y, z = (p * freq).T
    onda = np.sin(x + 1.7 * np.sin(y * .7)) * np.sin(y + 1.3 * np.sin(z * .8)) * np.sin(z + 1.9 * np.sin(x * .6))
    return d + ruga * onda


def corpo(pai, formas, celula, tris, mancha, ruga=.02, freq=11.0, sujeira=.3):
    lo, hi = [], []
    for f in formas:
        if f["corte"]:
            continue
        if "pts" in f:
            lo.append((f["pts"][:, :3] - f["pts"][:, 3:]).min(0)); hi.append((f["pts"][:, :3] + f["pts"][:, 3:]).max(0))
        else:
            lo.append(f["pos"] - f["alcance"]); hi.append(f["pos"] + f["alcance"])
    lo = np.min(lo, 0) - celula * 4
    n = np.ceil((np.max(hi, 0) + celula * 4 - lo) / celula).astype(int)
    eixos = [lo[i] + np.arange(n[i]) * celula for i in range(3)]
    p = np.stack(np.meshgrid(*eixos, indexing="ij"), -1).reshape(-1, 3)
    g = vdb.FloatGrid(1.0)
    g.copyFromArray(campo(formas, p, ruga, freq).reshape(n).astype(np.float32))
    v, t, q = g.convertToPolygons(isovalue=0.0, adaptivity=0.0)
    v = v * celula + lo
    o = objeto(pai, v, [*t, *q], np.ones((len(v), 3)))
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.select_all(action="DESELECT")
    o.select_set(True)
    d = o.modifiers.new("d", "DECIMATE")
    d.ratio = min(1.0, tris / (len(t) + 2 * len(q)))
    bpy.ops.object.modifier_apply(modifier="d")
    v = np.array([x.co for x in o.data.vertices])
    # Normal pelo campo: aponta sempre para fora e não depende da malha.
    e = celula * .5
    nor = np.stack([campo(formas, v + e * np.eye(3)[i], ruga, freq) - campo(formas, v - e * np.eye(3)[i], ruga, freq) for i in range(3)], 1)
    nor /= np.maximum(np.linalg.norm(nor, axis=1, keepdims=True), 1e-9)
    face = o.data.polygons[0]
    if np.dot(np.array(face.normal), nor[face.vertices[0]]) < 0:
        o.data.flip_normals()
    ds = np.abs(np.stack([dist(f, v) for f in formas], 1))
    peso = np.exp(-(ds - ds.min(1, keepdims=True)) / (celula * 1.1))
    cor = (peso[:, :, None] * np.array([f["cor"] for f in formas])[None]).sum(1) / peso.sum(1, keepdims=True)
    tam = float(np.max(n) * celula)
    ruido = np.array([noise.noise(Vector(x) * (7.0 / tam)) + .5 * noise.noise(Vector(x) * (17.0 / tam)) for x in v])
    m = np.clip((ruido - .08) * 5, 0, .75)[:, None]
    cor = cor * (1 - m) + cor * lin(mancha) * 4 * m
    ar = np.mean([np.clip(campo(formas, v + nor * h, 0, freq) / h, 0, 1) for h in (tam * .03, tam * .07, tam * .13)], 0)
    cor *= (sujeira + (1 - sujeira) * ar)[:, None] * (1 + .25 * ruido)[:, None]
    o.data.color_attributes.remove(o.data.color_attributes["Col"])
    pintar(o, np.clip(cor, 0, 1))
    o.data.shade_smooth()
    return o


def fio(pai, pts, base, ponta=None, lados=6):
    """Dente, garra, espinho ou perna fina: tubo liso com raio em cada ponto."""
    pts = np.array(pts, float)
    # Curva suave pelos pontos dados.
    if len(pts) == 3:
        t = np.linspace(0, 1, 5)[:, None]
        c = 2 * pts[1] - .5 * (pts[0] + pts[2])
        pts = (1 - t) ** 2 * pts[0] + 2 * t * (1 - t) * c + t ** 2 * pts[2]
    v, cores = [], []
    a, b = lin(base), lin(ponta or base)
    for i, p in enumerate(pts):
        d = Vector(pts[min(i + 1, len(pts) - 1)][:3] - pts[max(i - 1, 0)][:3]).normalized()
        u = d.orthogonal().normalized() if i == 0 else (u - d * u.dot(d)).normalized()
        w = d.cross(u)
        for j in range(lados):
            g = math.tau * j / lados
            v.append(np.array(p[:3]) + max(p[3], .002) * np.array(u * math.cos(g) + w * math.sin(g)))
            cores.append(a + (b - a) * i / (len(pts) - 1))
    n = len(pts)
    f = [(i * lados + j, i * lados + (j + 1) % lados, (i + 1) * lados + (j + 1) % lados, (i + 1) * lados + j) for i in range(n - 1) for j in range(lados)]
    f += [tuple(range(lados))[::-1], tuple(range((n - 1) * lados, n * lados))]
    return objeto(pai, v, f, np.array(cores))


def dente(pai, pos, para, r, cor=OSSO):
    pos, para = np.array(pos, float), np.array(para, float)
    return fio(pai, [(*pos, r), (*(pos + para * .55 + np.array([0, -.12, 0]) * np.linalg.norm(para)), r * .7), (*(pos + para), .003)], OSSO_SUJO, cor, 5)


def olho(pai, pos, r, pele, cor="c9b34a", brilho=.9, pupila=(0, 1, .1)):
    """Olho fundo: pupila em fenda e pálpebra pesada, caída para dentro."""
    d = Vector(pupila).normalized()

    def esfera(raio, lugar, m, tinta):
        bpy.ops.mesh.primitive_uv_sphere_add(radius=raio, segments=10, ring_count=8, location=lugar)
        o = bpy.context.object
        o.parent = pai
        o.data.materials.append(m)
        pintar(o, tinta)
        o.data.shade_smooth()
        return o

    r *= .8
    esfera(r, pos, mat(cor, brilho), np.ones(3))
    esfera(r * .5, Vector(pos) + d * r * .66, mat(), lin("0c0608")).scale = (.4, .8, 1.3)
    lado = 1 if pos[0] >= 0 else -1
    capa = esfera(r * 1.28, pos, mat(), lin(pele))
    bm = bmesh.new()
    bm.from_mesh(capa.data)
    # Sobrancelha de raiva: a pálpebra desce mais do lado do nariz.
    fora = [v for v in bm.verts if v.co.z - lado * v.co.x * .55 + max(0, -v.co.y) * 2 < r * .12]
    bmesh.ops.delete(bm, geom=fora, context="VERTS")
    bm.to_mesh(capa.data)
    bm.free()


def lamina(pai, pts, cor, borda, esp=.012):
    """Membrana rasgada: contorno em 3D, com os dois lados."""
    p = np.array(pts, float)
    c = p.mean(0)
    n = np.cross(p[1] - p[0], p[-1] - p[0])
    n = n / np.linalg.norm(n) * esp
    q = np.vstack([p + n, [c + n], p - n, [c - n]])
    k = len(p)
    f = [(i, (i + 1) % k, k) for i in range(k)] + [((i + 1) % k + k + 1, i + k + 1, 2 * k + 1) for i in range(k)]
    f += [(i, i + k + 1, (i + 1) % k + k + 1, (i + 1) % k) for i in range(k)]
    cores = np.array([*[lin(borda)] * k, lin(cor)] * 2)
    return objeto(pai, q, f, cores)


def siri():
    t = junta("Raiz")
    casca, escuro = "9a8c86", "6a5a60"
    f = [bola((0, 0, .5), (.5, .4, .25), casca), bola((-.12, -.14, .68), (.34, .28, .2), escuro), bola((.24, -.1, .64), (.18, .2, .16), casca),
         bola((0, .16, .38), (.38, .3, .18), "8a7660"), bola((0, .45, .4), (.25, .2, .12), GOELA, corte=True, k=.05),
         tubo([(-.13, .22, .6, .07), (-.24, .36, .98, .05)], escuro), tubo([(.14, .24, .6, .08), (.18, .36, .8, .07)], escuro)]
    for s in (-1, 1):
        for y in (-.3, -.08, .14):
            f.append(tubo([(s * .34, y, .46, .09), (s * .74, y * 1.5 - .03, .7, .065), (s * 1.0, y * 2.1 - .05, .03, .025)], escuro, k=.05))
    # Uma garra inchada, a outra atrofiada.
    f += [tubo([(.36, .24, .46, .1), (.7, .46, .56, .12)], escuro), bola((.72, .78, .56), (.25, .34, .2), casca),
          tubo([(.84, .95, .58, .13), (.96, 1.24, .6, .08), (.76, 1.44, .6, .02)], casca, k=.05), tubo([(.6, .95, .52, .1), (.5, 1.18, .52, .06), (.6, 1.36, .54, .02)], "8a7660", k=.05),
          tubo([(-.36, .24, .44, .08), (-.6, .48, .44, .08), (-.62, .72, .44, .09), (-.52, .9, .44, .02)], escuro)]
    for x, y, z, r in ((-.25, -.3, .8, .07), (.05, -.2, .82, .09), (.36, .02, .72, .06), (-.38, .0, .7, .05)):
        f.append(bola((x, y, z), r, "a39358", k=.04))
    corpo(t, f, .035, 1500, "4a2a2a")
    for i in range(5):
        x = (i - 2) * .09
        dente(t, (x, .46 - abs(x) * .3, .52), (0, .04, -.14 - .03 * (i % 2)), .028)
        dente(t, (x + .04, .46 - abs(x) * .3, .29), (0, .05, .11), .024)
    olho(t, (-.25, .39, 1.02), .11, "5a4a50")
    olho(t, (.18, .4, .84), .085, "5a4a50")


def piranha():
    t = junta("Raiz")
    pele, barriga = "4d5b5a", "8c7468"
    f = [bola((0, -.12, .68), (.3, .5, .4), pele), bola((0, -.02, .46), (.28, .42, .26), barriga), bola((0, .28, .92), (.27, .38, .2), pele, (12, 0, 0)),
         tubo([(0, .1, .36, .22), (0, .44, .3, .19), (0, .72, .38, .12)], barriga), bola((0, .62, .62), (.36, .42, .19), GOELA, (8, 0, 0), True, .05),
         tubo([(0, -.5, .7, .18), (0, -.95, .84, .06)], pele)]
    for s in (-1, 1):
        f.append(tubo([(s * .22, .0, .44, .1), (s * .56, .1, .44, .07), (s * .62, .36, .05, .05)], pele, k=.05))
        f.append(bola((s * .2, .36, 1.04), .12 if s > 0 else .09, pele, k=.05))
        for y in (-.42, -.28, -.14):
            f.append(tubo([(s * .33, y, .9, .025), (s * .37, y + .06, .55, .025)], "2c1a1c", True, .03))
    corpo(t, f, .035, 1600, "2e3a30")
    for i in range(7):
        x = (i - 3) * .075
        y = .74 - abs(i - 3) * .06
        dente(t, (x, y - .1, .84), (0, .06, -.24 - .07 * (i % 2)), .032)
        dente(t, (x, y, .42), (x * .3, .06, .24 + .06 * ((i + 1) % 2)), .032)
    for s in (-1, 1):
        for k in (-.08, 0, .08):
            dente(t, (s * .62 + k, .38, .06), (k * .5, .16, -.03), .024)
    for i in range(5):
        dente(t, (0, .1 - i * .15, 1.04 - i * .05), (0, -.14, .3 - i * .03), .035, "5d4a40")
    lamina(t, [(0, -.85, .85), (0, -1.1, 1.3), (0, -1.12, 1.05), (0, -1.32, .98), (0, -1.12, .82), (0, -1.25, .52), (0, -1.0, .66)], "4a3f3f", "7d5a50", .02)
    olho(t, (.27, .44, 1.08), .12, "3c4846", pupila=(.5, 1, .2))
    olho(t, (-.24, .44, 1.08), .09, "3c4846", pupila=(-.5, 1, .2))


def mosquito():
    t = junta("Raiz")
    c, sangue = "474150", "713034"
    corpo(t, [bola((0, 0, 1.18), (.2, .26, .24), c), bola((0, .3, 1.08), (.15, .17, .15), c),
              tubo([(0, -.18, 1.08, .12), (0, -.5, .95, .26), (0, -.86, .7, .22), (0, -1.12, .56, .03)], sangue),
              bola((.12, -.56, 1.1), .1, "8f5a48", k=.04), bola((-.14, -.8, .84), .09, "8f5a48", k=.04),
              *[bola((0, y, z), (.3, .025, .3), "3b1a1e", (25, 0, 0), True, .03) for y, z in ((-.36, 1.02), (-.62, .88), (-.84, .72))]],
          .032, 900, "2c2420", freq=14)
    fio(t, [(0, .42, 1.06, .045), (0, .72, .92, .03), (0, .92, .56, .004)], "2a2028", "8f3a34")
    for s in (-1, 1):
        for y, fim in ((.12, .5), (0, .05), (-.1, -.45)):
            fio(t, [(s * .12, y, 1.08, .04), (s * .55, (y + fim) * .5, 1.42, .03)], c)
            fio(t, [(s * .55, (y + fim) * .5, 1.42, .03), (s * .8, fim, .62, .022), (s * .74, fim * 1.2, .2, .008)], c, "8f7a5c")
        lamina(t, [(s * .08, .06, 1.36), (s * .55, .2, 1.62), (s * 1.0, .02, 1.7), (s * .82, -.12, 1.6), (s * .98, -.32, 1.6), (s * .66, -.3, 1.52), (s * .6, -.55, 1.5), (s * .36, -.3, 1.42)], "7c7a78", "b0a898")
        olho(t, (s * .12, .38, 1.17), .13 if s > 0 else .1, "38323e", "a8402f", .9, (s * .5, 1, .1))
        fio(t, [(s * .05, .42, 1.2, .015), (s * .16, .62, 1.4, .012), (s * .24, .8, 1.34, .004)], c)
    for i in range(4):
        dente(t, (0, .12 - i * .1, 1.38), (0, -.06, .16), .02, "6b5a58")


def sapo():
    t = junta("Raiz")
    c, b = "5c6246", "9c9274"
    f = [bola((0, -.12, .52), (.62, .56, .42), c), bola((0, .26, .32), (.5, .36, .27), b), bola((0, .2, .72), (.46, .36, .2), c),
         bola((0, .56, .54), (.48, .32, .11), GOELA, (-4, 0, 0), True, .05), bola((.3, .24, .92), .17, c, k=.06), bola((-.3, .28, .88), .13, c, k=.06)]
    for s in (-1, 1):
        f += [bola((s * .56, -.28, .36), (.22, .38, .27), c), tubo([(s * .7, -.45, .2, .12), (s * .78, -.05, .08, .09), (s * .88, .2, .05, .05)], c),
              tubo([(s * .46, .2, .4, .13), (s * .66, .34, .22, .09), (s * .62, .52, .05, .07)], c)]
    sorte = random.Random(4)
    for i in range(15):
        a, r = sorte.uniform(0, math.tau), sorte.uniform(.1, .5)
        x, y = math.cos(a) * r, math.sin(a) * r - .22
        z = .52 + .42 * math.sqrt(max(0, 1 - (x / .62) ** 2 - ((y + .12) / .56) ** 2))
        f.append(bola((x, y, z), sorte.uniform(.05, .11), "a89a56", k=.035))
    corpo(t, f, .038, 1700, "33402a")
    for i in range(9):
        x = (i - 4) * .1
        dente(t, (x, .62 - x * x * .8, .64), (0, .03, -.1 - .05 * (i % 2)), .024)
    fio(t, [(.05, .45, .48, .1), (.12, .82, .4, .09), (.2, .88, .1, .05)], "6e2a30", "9a5450", 8)
    for s in (-1, 1):
        for k in (-.09, 0, .09):
            dente(t, (s * .62 + k, .54, .05), (k * .6, .16, -.02), .026)
    olho(t, (.33, .38, .96), .14, "4a5038", pupila=(.2, 1, .2))
    olho(t, (-.32, .38, .92), .11, "4a5038", pupila=(-.2, 1, .2))
    olho(t, (.02, .5, .82), .06, "4a5038")


def jacare():
    t = junta("Raiz")
    c, e, b = "4c5140", "363a30", "8a8064"
    f = [bola((0, -.2, .52), (.44, .85, .3), c), bola((0, -.15, .36), (.38, .75, .2), b), bola((0, .5, .6), (.34, .36, .24), c),
         tubo([(0, -.85, .5, .28), (.12, -1.4, .4, .18), (.42, -1.95, .3, .04)], c),
         tubo([(0, .6, .68, .24), (0, 1.1, .82, .16), (0, 1.5, .84, .15)], c), tubo([(0, .55, .36, .22), (0, 1.05, .22, .15), (0, 1.4, .2, .1)], b),
         bola((0, 1.0, .5), (.24, .6, .13), GOELA, (4, 0, 0), True, .05), bola((.1, 1.55, .96), .07, e, k=.05), bola((-.1, 1.55, .96), .07, e, k=.05)]
    for s in (-1, 1):
        f.append(bola((s * .2, .62, .86), .13, e, k=.06))
        for y in (.3, -.65):
            f.append(tubo([(s * .34, y, .46, .17), (s * .72, y - .08, .42, .12), (s * .74, y + .14, .07, .09)], c, k=.06))
        # Costela à mostra no flanco podre.
        f.append(bola((s * .44, -.18, .5), (.12, .34, .17), "4a1c1c", corte=True, k=.05))
    corpo(t, f, .045, 2200, "2b3024", .022, 9)
    for s in (-1, 1):
        for i in range(4):
            y = -.42 + i * .16
            fio(t, [(s * .3, y, .74, .03), (s * .47, y + .02, .52, .034), (s * .32, y, .28, .028)], OSSO, OSSO_SUJO, 5)
        for k in range(6):
            y = .72 + k * .14
            dente(t, (s * (.19 - k * .008), y, .7 + k * .012), (s * .03, .02, -.22 - .07 * (k % 2)), .035)
            dente(t, (s * (.15 - k * .012), y - .04, .32 - k * .012), (s * .04, .02, .2 + .06 * ((k + 1) % 2)), .032)
        for y in (.3, -.65):
            for k in (-.09, 0, .09):
                dente(t, (s * .74 + k, y + .18, .07), (k * .5, .18, -.04), .032)
        for i in range(8):
            y = .3 - i * .2
            alto = .8 - max(0, i - 4) * .1
            dente(t, (s * .13 + max(0, i - 5) * .09, y, alto), (s * .05, -.1, .26 - abs(i - 3) * .025), .055, "6f6a50")
    olho(t, (.23, .72, .92), .1, "363a30", "c79a3a", 1.0, (.4, 1, .1))
    olho(t, (-.23, .72, .92), .08, "363a30", "c79a3a", 1.0, (-.4, 1, .1))


def caranguejo():
    t = junta("Raiz")
    c, e, b = "6e4440", "463032", "8c7a68"
    f = [bola((0, -.1, 1.6), (2.0, 1.35, .75), c, k=.3), bola((0, -.45, 2.15), (1.4, .95, .55), e, k=.3), bola((.7, -.2, 2.2), (.6, .6, .45), c, k=.2),
         bola((0, .8, 1.35), (1.3, .7, .6), b, k=.25), bola((0, 1.45, 1.3), (.8, .55, .42), GOELA, corte=True, k=.12),
         # Rachadura na casca, com carne dentro.
         tubo([(-1.3, .3, 2.2, .1), (-.8, -.1, 2.62, .13), (-.7, -.6, 2.7, .1), (-.2, -.9, 2.6, .07)], "7a1f1f", corte=True, k=.08)]
    for s in (-1, 1):
        f.append(tubo([(s * .42, .85, 1.95, .2), (s * (.5 + .1 * s), 1.1, 2.6 + .18 * s, .13)], e, k=.15))
        f.append(tubo([(s * 1.3, .7, 1.5, .35), (s * 1.75, .95, 1.5, .3)], e, k=.15))
        for y in (-.85, -.3, .25):
            f.append(tubo([(s * 1.45, y, 1.5, .3), (s * 2.5, y * 1.6, 2.15, .21), (s * 2.85, y * 2.0, .9, .15), (s * 3.05, y * 2.2, .03, .05)], e, k=.12))
    for x, y, z, r in ((-1.2, -.5, 2.15, .24), (.2, -1.0, 2.45, .28), (1.35, -.5, 2.15, .22), (1.0, .3, 2.35, .18), (-.3, .35, 2.4, .16), (-1.55, .1, 1.95, .17)):
        f += [bola((x, y, z), (r, r, r * 1.2), "9a9078", k=.08), bola((x * 1.02, y, z + r * 1.1), r * .55, "1d1414", corte=True, k=.03)]
    corpo(t, f, .075, 9000, "33241e", .035, 5.5)
    for i in range(11):
        x = (i - 5) * .15
        dente(t, (x, 1.42 - x * x * .35, 1.72 - x * x * .25), (0, .12, -.42 - .14 * (i % 2)), .075)
        dente(t, (x + .06, 1.4 - x * x * .35, .92 + x * x * .25), (0, .14, .34 + .12 * ((i + 1) % 2)), .07)
    for i in range(13):
        a = math.radians(-20 + i * 220 / 12) + math.pi
        x, y = math.cos(a), math.sin(a)
        dente(t, (x * 1.75, y * 1.1 - .15, 1.85), (x * .6, y * .5, .38 + .14 * (i % 2)), .17, "9c8c70")
    olho(t, (.62, 1.18, 2.98), .3, "3a2424", "b5ab84", .35, (0, 1, -.1))
    olho(t, (-.42, 1.18, 2.6), .23, "3a2424", "b5ab84", .35, (0, 1, -.1))
    for x, z, r in ((-.75, 1.75, .1), (-.95, 1.55, .07), (.8, 1.78, .08), (.98, 1.52, .11)):
        olho(t, (x, 1.32 - abs(x) * .12, z), r, "3a2424", "a8342a", 1.2)
    # A espada de quem morreu no hardcore ainda está cravada nele.
    for p, l, q, cor in (((-.5, -.55, 3.3), .13, 1.5, "8a8580"), ((-.5, -.55, 4.05), .42, .12, "7a5c34"), ((-.5, -.55, 4.3), .06, .42, "4a3324")):
        bpy.ops.mesh.primitive_cube_add(size=1, location=p)
        o = bpy.context.object
        o.scale = (l * 2, .09, q)
        o.data.materials.append(mat())
        pintar(o, lin(cor))
        o.rotation_euler = (0, 0, .4)
        o.parent = t
    for s, nome in ((-1, "PincaE"), (1, "PincaD")):
        g = junta(nome, t, (s * 1.7, .9, 1.5))
        f = [tubo([(s * .05, 0, 0, .27), (s * .3, .55, .1, .32)], e, k=.15), bola((s * .32, 1.2, .05), (.66, .8, .5), c, k=.2),
             tubo([(s * .66, 1.6, .05, .36), (s * 1.0, 2.2, .05, .25), (s * .62, 2.85, .05, .04)], c, k=.15),
             tubo([(s * .02, 1.6, 0, .27), (s * -.12, 2.1, 0, .17), (s * .2, 2.6, 0, .04)], b, k=.12),
             bola((s * .1, 1.0, .5), .16, "9a9078", k=.06), bola((s * .55, 1.35, .5), .2, "9a9078", k=.06)]
        corpo(g, f, .07, 2600, "33241e", .03, 6)
        for k in range(4):
            dente(g, (s * (.74 - k * .02), 1.95 + k * .18, .05), (s * -.24, .04, 0), .07)
            dente(g, (s * (.06 - k * .01), 1.85 + k * .16, 0), (s * .2, .04, 0), .06)
        for k in range(4):
            dente(g, (s * .92, .8 + k * .32, .2), (s * .32, .05, .22), .11, "9c8c70")


def juntar():
    """Uma malha por junta: com horda na tela, peça solta custa caro."""
    donos = {}
    for o in [o for o in bpy.data.objects if o.type == "MESH"]:
        donos.setdefault(o.parent, []).append(o)
    for pecas in donos.values():
        bpy.ops.object.select_all(action="DESELECT")
        for o in pecas:
            o.select_set(True)
        bpy.context.view_layer.objects.active = pecas[0]
        bpy.ops.object.join()


for f in (siri, piranha, mosquito, sapo, jacare, caranguejo):
    if ARGS[1:] and f.__name__ not in ARGS[1:]:
        continue
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    f()
    juntar()
    tris = sum(len(p.vertices) - 2 for o in bpy.data.objects if o.type == "MESH" for p in o.data.polygons)
    bpy.ops.export_scene.gltf(filepath=os.path.join(ARGS[0], f.__name__ + ".glb"), export_format="GLB", export_apply=True, export_animations=False, export_vertex_color="ACTIVE")
    print("MODELO", f.__name__, tris)
