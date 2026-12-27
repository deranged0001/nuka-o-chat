class_name Carrossel
extends Node3D

## Mensagens apagadas giram em círculo. Encostar em uma recupera o amigo preso nela.

signal escolhido(id: String)

const RAIO := 4.6

var _vagas: Array[Node3D] = []
var _ids: Array[String] = []
var _angulo := 0.0
var _acabou := false
var _tempo := 0.0


func _init(ids: Array[String]) -> void:
	_ids = ids


func _ready() -> void:
	Tinta.anel(self, RAIO + 0.9, 0.3, Color(0.35, 0.4, 1.0), 0.03, 0.0, 1.8 / (RAIO + 0.9))
	for id in _ids:
		var ficha: Dictionary = Elenco.FICHAS[id]
		var vaga := Node3D.new()
		add_child(vaga)
		_vagas.append(vaga)
		vaga.add_child(Modelo.new(id))
		var vidro: Color = ficha.cor
		vidro.a = 0.22
		Formas.peca(vaga, Formas.cilindro(0.85, 2.5), Vector3(0, 1.25, 0), Formas.material(vidro, 0.5))
		var texto := Label3D.new()
		texto.text = "%s\n%s\n\"%s\"" % [ficha.nome, Elenco.rotulos(id), ficha.mensagem]
		texto.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		texto.no_depth_test = true
		texto.font_size = 44
		texto.outline_size = 14
		texto.pixel_size = 0.0075
		texto.position.y = 3.3
		vaga.add_child(texto)
	_posicionar()


func posicao_de(id: String) -> Vector3:
	return _vagas[_ids.find(id)].global_position


func _physics_process(delta: float) -> void:
	_tempo += delta
	if _acabou:
		return
	_angulo += delta * 0.8
	_posicionar()


## Só aceita depois de um instante, para ninguém pegar sem querer.
func tentar_pegar(ponto: Vector3) -> void:
	if _acabou or _tempo < 1.0:
		return
	for i in _vagas.size():
		if _vagas[i].global_position.distance_to(ponto) < 1.35:
			_acabou = true
			for k in _vagas.size():
				if k == i:
					_vagas[k].hide()
				else:
					create_tween().tween_property(_vagas[k], "position:y", -4.0, 0.9).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
			create_tween().tween_callback(queue_free).set_delay(1.0)
			escolhido.emit(_ids[i])
			return


func _posicionar() -> void:
	for i in _vagas.size():
		var a := _angulo + i * TAU / _vagas.size()
		_vagas[i].position = Vector3(cos(a), 0, sin(a)) * RAIO
		_vagas[i].rotation.y = PI
