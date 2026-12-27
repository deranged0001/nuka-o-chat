class_name Loja

## Notas e melhorias que ficam entre partidas. Valem para qualquer personagem.

## `passo` é o ganho por nível, mostrado vezes `escala`. O preço sobe um `preco` inteiro a cada nível.
const ITENS := {
	"vida": {"nome": "Vida", "maximo": 5, "passo": 0.1, "preco": 30, "cor": Color("4fbf85"), "escala": 100.0,
		"efeito": "+%d%% de vida para o time", "frase": "Marmita reforçada."},
	"dano": {"nome": "Dano", "maximo": 5, "passo": 0.08, "preco": 35, "cor": Color("ff7a3c"), "escala": 100.0,
		"efeito": "+%d%% de dano para o time", "frase": "Chicotada nas costas do inimigo."},
	"armadura": {"nome": "Armadura", "maximo": 3, "passo": 1.0, "preco": 40, "cor": Color("5f8fe0"), "escala": 1.0,
		"efeito": "-%d de dano em cada golpe levado", "frase": "Aguenta o tranco igual o Iuri."},
	"recuperacao": {"nome": "Recuperação", "maximo": 5, "passo": 0.1, "preco": 30, "cor": Color("ff6f86"), "escala": 60.0,
		"efeito": "+%d de vida por minuto, sozinha", "frase": "Um cochilo depois do almoço."},
	"recarga": {"nome": "Recarga", "maximo": 3, "passo": 0.05, "preco": 40, "cor": Color("c08bff"), "escala": 100.0,
		"efeito": "Habilidade e ult carregam %d%% mais cedo", "frase": "Menos espera, mais resenha."},
	"area": {"nome": "Área", "maximo": 3, "passo": 0.05, "preco": 35, "cor": Color("8fe36a"), "escala": 100.0,
		"efeito": "+%d%% de alcance nos ataques", "frase": "Pega até quem estava só olhando."},
	"cadencia": {"nome": "Ritmo", "maximo": 3, "passo": 0.05, "preco": 35, "cor": Color("ffb84a"), "escala": 100.0,
		"efeito": "+%d%% de velocidade de ataque", "frase": "Patch notes: buff em tudo."},
	"duracao": {"nome": "Duração", "maximo": 3, "passo": 0.5, "preco": 30, "cor": Color("e8d26a"), "escala": 1.0,
		"efeito": "Habilidades duram mais %.1f s", "frase": "Só mais uma partida e eu saio."},
	"velocidade": {"nome": "Correria", "maximo": 3, "passo": 0.05, "preco": 30, "cor": Color("6fd8ff"), "escala": 100.0,
		"efeito": "+%d%% de velocidade para andar", "frase": "Entrega em dez minutos."},
	"ima": {"nome": "Ímã", "maximo": 5, "passo": 0.3, "preco": 15, "cor": Color("ff6fae"), "escala": 100.0,
		"efeito": "+%d%% de alcance para puxar itens", "frase": "Vem pra mim."},
	"sorte": {"nome": "Sorte", "maximo": 3, "passo": 0.2, "preco": 30, "cor": Color("5fd068"), "escala": 100.0,
		"efeito": "+%d%% de chance de cair nota e marmita", "frase": "Hoje o drop vem."},
	"xp": {"nome": "Experiência", "maximo": 5, "passo": 0.08, "preco": 25, "cor": Color("5aa6ff"), "escala": 100.0,
		"efeito": "+%d%% de XP ganho", "frase": "Backup do chat em dia."},
	"dinheiro": {"nome": "Dinheiro", "maximo": 5, "passo": 0.2, "preco": 20, "cor": Color("a8d94f"), "escala": 100.0,
		"efeito": "+%d%% de notas ganhas", "frase": "O Naka é o Grana das Notas."},
	"maldicao": {"nome": "Maldição", "maximo": 5, "passo": 0.1, "preco": 25, "cor": Color("b04fe0"), "escala": 100.0,
		"efeito": "+%d%% de inimigos, e eles com mais vida", "frase": "Mais bicho, mais XP e notas."},
	"reviver": {"nome": "Segunda chance", "maximo": 1, "passo": 0.5, "preco": 200, "cor": Color("ffe08a"), "escala": 100.0,
		"efeito": "Uma vez por partida, volta com %d%% da vida", "frase": "Mais uma, só mais uma."},
	"trocar": {"nome": "Trocar cartas", "maximo": 3, "passo": 1.0, "preco": 40, "cor": Color("5ac8c8"), "escala": 1.0,
		"efeito": "+%d troca em cada oferta de poder", "frase": "Essa mão veio ruim."},
	"banir": {"nome": "Banir carta", "maximo": 3, "passo": 1.0, "preco": 25, "cor": Color("ef5a50"), "escala": 1.0,
		"efeito": "%d carta por partida que nunca mais aparece", "frase": "Dono do servidor manda."},
	"banguela": {"nome": "Banguela", "maximo": 3, "passo": 0.04, "preco": 35, "cor": Color("ff9fc0"), "escala": 100.0,
		"efeito": "%d%% dos inimigos nascem sem dar dano", "frase": "Late, mas não morde."},
}

static var notas := 0
static var niveis := {}
## Quem já pode ser escolhido para começar uma partida.
static var liberados: Array[String] = []
## A conversa que manda para a loja já aconteceu.
static var ensinou := false
## Mundos cujo chefe já devolveu o pedaço dele da foto do Pantanal.
static var cacos: Array[int] = []


## Acompanha o arquivo de preferências, então teste e captura não tocam na loja de quem joga.
static func arquivo() -> String:
	return Config.arquivo.replace("config", "loja")


static func carregar() -> void:
	var c := ConfigFile.new()
	c.load(arquivo())
	notas = maxi(0, int(c.get_value("loja", "notas", 0)))
	niveis = {}
	for id: String in ITENS:
		niveis[id] = clampi(int(c.get_value("niveis", id, 0)), 0, ITENS[id].maximo)
	var salvos: Variant = c.get_value("elenco", "liberados", [])
	liberados.assign(Elenco.ORDEM.filter(func(id: String) -> bool: return salvos is Array and id in salvos))
	ensinou = bool(c.get_value("elenco", "ensinou", false))
	var achados: Variant = c.get_value("foto", "cacos", [])
	cacos.assign(range(Partida.MUNDOS.size()).filter(func(i: int) -> bool: return achados is Array and i in achados))


static func salvar() -> bool:
	var c := ConfigFile.new()
	c.set_value("loja", "notas", notas)
	for id: String in ITENS:
		c.set_value("niveis", id, nivel(id))
	c.set_value("elenco", "liberados", Array(liberados))
	c.set_value("elenco", "ensinou", ensinou)
	c.set_value("foto", "cacos", Array(cacos))
	# Grava ao lado e só então troca: uma queda no meio não apaga o progresso.
	if c.save(arquivo() + ".novo") == OK and DirAccess.rename_absolute(arquivo() + ".novo", arquivo()) == OK:
		return true
	push_warning("Não deu para salvar a loja.")
	return false


## Verdadeiro se a pessoa ainda estava bloqueada.
static func liberar(id: String) -> bool:
	if id in liberados:
		return false
	liberados.append(id)
	salvar()
	return true


static func recuperar_caco(mundo: int) -> void:
	if mundo not in cacos:
		cacos.append(mundo)
		salvar()


## Esconde o elenco de novo. Moedas e melhorias ficam. Se não gravar, nada muda.
static func bloquear_todos() -> bool:
	var antes := liberados.duplicate()
	liberados.clear()
	if salvar():
		return true
	liberados.assign(antes)
	return false


## Primeira derrota: garante o preço da primeira melhoria, para a dica da loja servir na hora.
static func ensinar() -> void:
	ensinou = true
	notas = maxi(notas, ITENS.vida.preco)
	salvar()


static func nivel(id: String) -> int:
	return niveis.get(id, 0)


static func cheio(id: String) -> bool:
	return nivel(id) >= ITENS[id].maximo


static func texto(id: String, no_nivel: int) -> String:
	return ITENS[id].efeito % snappedf(bonus(id, no_nivel) * ITENS[id].escala, 0.1)


static func bonus(id: String, no_nivel := -1) -> float:
	return ITENS[id].passo * (nivel(id) if no_nivel < 0 else no_nivel)


static func preco(id: String) -> int:
	return ITENS[id].preco * (nivel(id) + 1)


static func comprar(id: String) -> bool:
	if cheio(id) or notas < preco(id):
		return false
	notas -= preco(id)
	niveis[id] = nivel(id) + 1
	salvar()
	return true


## Parte do que foi gasto que fica com a loja quando a pessoa desfaz as compras.
const TAXA := 0.2


static func taxa() -> int:
	return ceili(gasto() * TAXA)


## Quanto já foi gasto nas melhorias que a pessoa tem.
static func gasto() -> int:
	var total := 0
	for id: String in ITENS:
		total += ITENS[id].preco * nivel(id) * (nivel(id) + 1) / 2
	return total


static func devolver() -> void:
	notas += gasto() - taxa()
	niveis = {}
	salvar()


## Só para quem entra agora: partida salva já guarda os números somados.
static func aplicar(p: Personagem) -> void:
	p.somar_stat("vida", roundi(p.vida.maxima * bonus("vida")))
	p.somar_stat("dano", bonus("dano"))
	p.somar_stat("recarga", -bonus("recarga"))
	p.somar_stat("alcance", bonus("area"))
	p.somar_stat("cadencia", bonus("cadencia"))
	p.somar_stat("hab_tempo", bonus("duracao"))
	p.somar_stat("velocidade", bonus("velocidade"))
