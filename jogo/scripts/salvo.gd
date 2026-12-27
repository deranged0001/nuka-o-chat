class_name Salvo

## Uma partida guardada fora da pasta do jogo.

const VERSAO := 2

static var arquivo := "user://partida.save"


static func gravar(dados: Dictionary) -> bool:
	dados.versao = VERSAO
	# Grava ao lado e só então troca: uma queda no meio não estraga o que já existia.
	var f := FileAccess.open(arquivo + ".novo", FileAccess.WRITE)
	if f == null or not f.store_var(dados):
		return false
	f.close()
	return DirAccess.rename_absolute(arquivo + ".novo", arquivo) == OK


static func apagar() -> void:
	if FileAccess.file_exists(arquivo):
		DirAccess.remove_absolute(arquivo)


## Vazio se não há partida ou se o arquivo não serve.
static func ler() -> Dictionary:
	if not FileAccess.file_exists(arquivo):
		return {}
	var f := FileAccess.open(arquivo, FileAccess.READ)
	if f == null or f.get_length() < 8:
		return {}
	var d: Variant = f.get_var()
	return d if d is Dictionary and _serve(d) else {}


static func _tem(d: Dictionary, tipos: Dictionary) -> bool:
	return tipos.keys().all(func(c: String) -> bool: return typeof(d.get(c)) == tipos[c])


static func _serve(d: Dictionary) -> bool:
	if not _tem(d, {"versao": TYPE_INT, "semente": TYPE_INT, "etapa": TYPE_INT, "mapa": TYPE_DICTIONARY, "contadas": TYPE_ARRAY,
			"nivel": TYPE_INT, "xp": TYPE_INT, "pendentes": TYPE_INT, "patch": TYPE_INT, "membros": TYPE_ARRAY}):
		return false
	if d.versao != VERSAO or d.etapa < 1 or d.etapa > Partida.ETAPAS or d.membros.is_empty():
		return false
	if not _tem(d.mapa, {"postos": TYPE_ARRAY, "soltos": TYPE_ARRAY, "chaves": TYPE_INT, "lugar": TYPE_VECTOR3}):
		return false
	if d.mapa.postos.size() != Pantanal.LUGARES.size() or d.mapa.soltos.size() > Pantanal.BAUS or not d.contadas.all(func(n: Variant) -> bool: return n is int):
		return false
	if not d.mapa.soltos.all(func(b: Variant) -> bool: return b is bool) or not d.mapa.postos.all(_posto_serve):
		return false
	return d.membros.all(func(m: Variant) -> bool:
		return m is Dictionary and _tem(m, {"id": TYPE_STRING, "poderes": TYPE_DICTIONARY, "stats": TYPE_DICTIONARY, "maxima": TYPE_INT,
				"vida": TYPE_INT, "escudo": TYPE_INT, "ult": TYPE_FLOAT}) and m.id in Elenco.ORDEM and m.maxima > 0)


static func _posto_serve(m: Variant) -> bool:
	return m is Dictionary and _tem(m, {"estado": TYPE_INT, "visto": TYPE_BOOL, "cota": TYPE_INT, "chave": TYPE_BOOL}) \
			and m.estado >= 0 and m.estado < Posto.Estado.size()
