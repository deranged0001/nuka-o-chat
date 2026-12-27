class_name Golpe

## Corte em cone que dura alguns quadros. Acerta cada alvo no máximo uma vez.
## Força negativa puxa.

var _dano: int
var _raio: float
var _meio_angulo: float
var _forca: float
var _restante: float
var _atingidos: Array[Node3D] = []


func _init(dano: int, raio: float, graus: float, forca: float, duracao := 0.12) -> void:
	_dano = dano
	_raio = raio
	_meio_angulo = deg_to_rad(graus / 2.0)
	_forca = forca
	_restante = duracao


func acabou() -> bool:
	return _restante <= 0.0


func processar(delta: float, origem: Vector3, direcao: Vector3, alvos: Array[Node]) -> Array[Node3D]:
	var novos: Array[Node3D] = []
	for alvo: Node3D in alvos:
		if alvo in _atingidos:
			continue
		var d := alvo.global_position - origem
		d.y = 0.0
		# Colado no alvo, o ângulo não importa.
		if d.length() > _raio + alvo.raio_corpo or (d.length() > alvo.raio_corpo + 0.4 and direcao.angle_to(d) > _meio_angulo + 0.01):
			continue
		_atingidos.append(alvo)
		var para := d.normalized() if d.length() > 0.01 else direcao
		if alvo.receber(_dano, para * _forca):
			novos.append(alvo)
	_restante -= delta
	return novos
