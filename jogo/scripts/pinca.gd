class_name Pinca
extends Inimigo

## Ponto fraco do caranguejo: enquanto houver pinça, o casco não deixa passar nada.

var peca: Node3D
var lado := 1.0

var _brilho := 0.0


func _init(malha: Node3D, qual_lado: float, vida_dela: int) -> void:
	super("pinca", float(vida_dela))
	peca = malha
	lado = qual_lado
	raio_corpo = 1.1 * Chefe.TAMANHO


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	_modelo = peca
	add_to_group("inimigos")
	add_child(vida)
	Tinta.anel(self, 1.8, 0.35, Chefe.OURO, 0.06, 8.0)
	_barrinha = Tinta.barrinha(self, 4.0, Vector2(2.4, 0.3))
	_barrinha.set_instance_shader_parameter("cor", Chefe.OURO)
	_barrinha.set_instance_shader_parameter("vida", 1.0)
	vida.morreu.connect(_ao_morrer)


## Pula quando batem no casco, para mostrar onde é o certo.
func chamar_atencao() -> void:
	_brilho = 0.0


func empurrar(_forca: Vector3) -> void:
	pass


func travar(_tempo_preso: float) -> void:
	pass


func hipnotizar(_tempo_preso: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	_arder(delta)
	_fragil = maxf(0.0, _fragil - delta)
	_brilho -= delta
	if _brilho <= 0.0:
		_brilho = 0.8
		Formas.piscar(peca, Color(1.0, 0.8, 0.25, 0.55), 0.35)


func _ao_morrer() -> void:
	peca.hide()
	super()
