class_name Trilha
extends AudioStreamPlayer

## Música do combo: entra baixinha em 10 abates, já num trecho pesado, sobe com a contagem e desce com ela até sumir.
## sons/combo.mp3 é "Bury the Light" (Devil May Cry 5), com direito autoral: não vai para o repositório público. Sem o arquivo, o combo fica mudo.

## Segundo da pancada e segundo em que a música acalma, medidos na onda. Cada combo pega o próximo trecho.
const TRECHOS: Array[Vector2] = [Vector2(452.4, 570.0), Vector2(240.0, 371.0), Vector2(504.0, 570.0)]
const ENTRADA := 0.5
const SAIDA := 1.5
var _ganho := 0.0
var _trecho := -1


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if ResourceLoader.exists("res://sons/combo.mp3"):
		stream = load("res://sons/combo.mp3")


## Volume de 0 a 1. Em 10 abates sai 13 dB abaixo do cheio, que chega no último degrau.
static func volume(sequencia: int) -> float:
	var subida := minf(1.0, float(sequencia) / Equipe.DEGRAUS[-1])
	return db_to_linear(-14.0 * (1.0 - subida)) * minf(1.0, float(sequencia) / Equipe.DEGRAUS[0])


func acompanhar(sequencia: int, delta: float) -> void:
	if stream == null:
		return
	var alvo := volume(sequencia)
	if not playing:
		if sequencia < Equipe.DEGRAUS[0]:
			return
		_trecho = (_trecho + 1) % TRECHOS.size()
		# Começa um pouco antes, para o volume chegar na pancada.
		play(TRECHOS[_trecho].x - ENTRADA)
	elif get_playback_position() > TRECHOS[_trecho].y - SAIDA:
		alvo = 0.0
	_ganho = move_toward(_ganho, alvo, delta / (ENTRADA if alvo > _ganho else SAIDA))
	if _ganho <= 0.0 and alvo <= 0.0:
		stop()
	volume_db = linear_to_db(maxf(Config.musica * _ganho, 0.0001)) - (14.0 if get_tree().paused else 7.0)


func _process(delta: float) -> void:
	var p := get_parent() as Partida
	var jogando: bool = p.equipe and p.estado not in [Partida.Estado.MENU, Partida.Estado.ESCOLHA, Partida.Estado.REFUGIO]
	acompanhar(p.equipe.sequencia if jogando else 0, delta)
