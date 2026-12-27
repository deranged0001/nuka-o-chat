class_name Coleta
extends Node3D

## O que o inimigo deixa: pedaço de mensagem (XP), nota (dinheiro da loja) ou marmita (vida).

const IMA := 3.2
const PEGAR := 0.7
const CURA := 12

var tipo: String
var equipe: Equipe
var valor := 1
## Fim da sala: voa até a pessoa de qualquer distância.
var puxada := false

var _velocidade := 0.0
var _fase := randf() * TAU


func _init(qual: String) -> void:
	tipo = qual


func _ready() -> void:
	add_to_group("coletas")
	if tipo == "xp":
		var azul := Formas.fixo(Color(0.35, 0.65, 1.0), 1.4)
		Formas.peca(self, Formas.caixa(Vector3(0.42, 0.28, 0.1)), Vector3(0, 0.5, 0), azul)
		var ponta := Formas.peca(self, Formas.caixa(Vector3(0.13, 0.13, 0.1)), Vector3(-0.1, 0.35, 0), azul)
		ponta.rotation.z = PI / 4.0
		for x: float in [-0.11, 0.0, 0.11]:
			Formas.peca(self, Formas.esfera(0.03), Vector3(x, 0.5, 0.06), Formas.fixo(Color.WHITE, 1.0))
	elif tipo == "nota":
		var verde := Formas.fixo(Color("5fd068"), 1.1)
		Formas.peca(self, Formas.caixa(Vector3(0.62, 0.34, 0.08)), Vector3(0, 0.5, 0), verde)
		Formas.peca(self, Formas.caixa(Vector3(0.5, 0.22, 0.1)), Vector3(0, 0.5, 0), Formas.fixo(Color("1f7a3a"), 0.5))
		Formas.peca(self, Formas.esfera(0.1), Vector3(0, 0.5, 0), Formas.fixo(Color("ffe98a"), 1.3))
	else:
		Formas.peca(self, Formas.caixa(Vector3(0.5, 0.2, 0.38)), Vector3(0, 0.4, 0), Formas.fixo(Color("d9dde0"), 0.3))
		Formas.peca(self, Formas.caixa(Vector3(0.52, 0.06, 0.4)), Vector3(0, 0.53, 0), Formas.fixo(Color(1.0, 0.35, 0.4), 1.2))


func _physics_process(delta: float) -> void:
	_fase += delta * 3.0
	rotation.y = sin(_fase * 0.6) * 0.7
	position.y = sin(_fase) * 0.08
	var quem := equipe.protagonista()
	if quem.vida.atual <= 0:
		return
	var d := quem.global_position - global_position
	d.y = 0.0
	if d.length() < PEGAR:
		_pegar(quem)
		return
	if puxada or _velocidade > 0.0 or d.length() < IMA * (1.0 + Loja.bonus("ima")):
		_velocidade = minf(_velocidade + 45.0 * delta, 40.0)
		global_position += d.normalized() * minf(_velocidade * delta, d.length())


func _pegar(quem: Personagem) -> void:
	if tipo == "xp":
		equipe.ganhar_xp(1)
		Som.tocar("botao", -10.0)
	elif tipo == "nota":
		equipe.ganhar_notas(valor)
		Som.tocar("botao", -5.0)
	else:
		quem.vida.curar(CURA)
		Som.tocar("poder", -8.0)
	remove_from_group("coletas")
	queue_free()
