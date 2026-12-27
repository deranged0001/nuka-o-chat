class_name Novela
extends Control

## Cena de conversa entre as lutas: quem fala aparece grande, com caixa de texto e escolhas.

signal acabou(efeito: String)

const LETRAS_POR_SEGUNDO := 55.0
const ROBO := "robo"
const CARANGUEJO := "caranguejo"
const MERCADOR := "mercador"
const COR_DO_ROBO := Color("ff4f6a")

const EFEITOS := {"vida": "+25 de vida", "ult": "ult mais cheia", "xp": "+35 de XP"}

## Fala de cada um quando é quem joga: chegada na Lixeira (2), sala 2, sala 3, última sala e final.
const EU := {
	"iuri": ["Nukaram o chat no meu turno? Eu sou o porteiro, pô!", "Só jogo de Kayn humano. Se não tiver Kayn, eu levo a foice mesmo.",
		"Isso aqui tá mais sujo que a call às quatro da manhã.", "Põe Drain Gang para tocar. Drain Gang, põe para tocar.",
		"Trabalhei o dia inteiro e ainda tenho que espantar jacaré.", "Portaria liberada. Pode subir todo mundo."],
	"bampa": ["Sumiu tudo? Até a foto de quando eu era gordo?", "Bora, eu topo. Nem sei o que é, mas eu topo.",
		"Comprei um terreno aqui embaixo. Parecia um bom negócio.", "Calma, crianças, o pai tá chegando!",
		"Se der ruim, a gente pede uma pizza. Eu pago. Eu sempre pago.", "Deu certo! Vou comprar alguma coisa inútil para comemorar."],
	"dantas": ["Apagar o canal sem aviso prévio? Isso não estava no patch notes.", "Como advogado, eu oriento vocês a correr.",
		"Esse mapa está desbalanceado. Já anotei doze problemas.", "Pela minha análise, o melhor amigo do meta atual é o que chegar primeiro.",
		"Li as regras da Lixeira inteiras. Tem uma brecha no fim.", "Causa ganha. O próximo patch é nosso."],
	"aboema": ["Apagaram meus áudios de guitarra. Isso é pessoal.", "Eu já sou branco igual fantasma. Aqui eu tô em casa.",
		"A acústica desse lixão é boa, viu.", "Eu sigo os outros de longe. É o meu jeito de ajudar.",
		"Última música do show. Nada passa por mim.", "Valeu, Lixeira! Vocês foram uma plateia horrível."],
	"junin": ["Claro que me apagaram. Sempre apagam o protagonista primeiro.", "Relaxa. A câmera tá em mim.",
		"Esse é o capítulo em que eu fico forte.", "Podem vir, coadjuvantes. Tem espaço no meu pôster.",
		"Batalha final. Alguém filma meu lado bom. Não, o queixo não.", "Fim da temporada. Eu disse que era sobre mim."],
	"crusi": ["Pela probabilidade, cair aqui era impossível. Interessante.", "Na USP tem um lugar igual a esse. Chamam de bandejão.",
		"Trinta e sete garrafas, doze pneus e um jacaré. Fecha a conta.", "Eu estava muito sério ou muito chapado. Um dos dois.",
		"Se x é a saída, falta achar o x.", "Como queríamos demonstrar."],
	"zurui": ["Vocês caíram na Lixeira sem me avisar?!", "Já está no segundo mapa? Eu nem comecei ainda!",
		"Isso aqui está errado. Tudo. Do chão até o céu.", "No meu servidor ninguém apagava canal sem a minha permissão.",
		"Eu falei que era para o outro lado. Eu sempre falo.", "Ganhamos? Tá, mas podia ter sido mais rápido."],
	"markin": ["Entrega para a Lixeira? Taxa de deslocamento é o dobro.", "Rapaz, já vi cozinha mais suja que isso. A do Junin.",
		"Se aparecer um cavalo, dessa vez eu freio.", "Vou abrir uma filial aqui. Público não falta.",
		"Chefão no fim da rua? Boto na conta dele.", "Pedido entregue. Cinco estrelas, por favor."],
	"naka": ["Antes que perguntem: não fui eu.", "Dá para alugar isso aqui. Tenho um contato.",
		"Não me deem a liderança. Da última vez sumiu a PT.", "Esse lugar vale umas notas se passar uma vassoura.",
		"Tem um botão vermelho ali. Eu só estou comentando.", "A casa ganhou. Hoje a casa somos nós."],
	"italos": ["Saí do trabalho e caí na Lixeira. Nem senti diferença.", "Tudo dá errado comigo. Podem anotar.",
		"Se eu tivesse Twitter, esse lugar já estava cancelado.", "Vi uma moça ali e quase esqueci a missão.",
		"Só mais esse. Todo dia é só mais esse.", "Deu certo? Comigo? Tem alguma coisa errada."],
	"gian": ["Pedi para a IA me tirar daqui. Ela mandou reiniciar.", "Alguém tem dez reais? É rápido.",
		"Dá para vender metade desse lixo. Confia.", "Estou respondendo quatro pessoas, já falo com vocês.",
		"Tenho um esquema para passar do chefe. Não perguntem.", "Saímos! Agora, sobre aqueles dez reais..."],
	"nico": ["Apagaram os meus desenhos também? Todos?", "Esse verde é horrível. Vou desenhar assim mesmo.",
		"Vocês gostaram da minha pincelada? Falem alguma coisa.", "Desenhei a gente fugindo. Você está na frente.",
		"Se a gente ganhar, faço um pôster. Se perder, também.", "Acabei! Quem vai ser a primeira pessoa a elogiar?"],
	"kaik": ["Eu estou no horário de almoço.", "...",
		"Conversar? Não, obrigado. Prefiro o jacaré.", "Já trabalhei em lugar pior. Hoje de manhã.",
		"Falta muito? Entro às seis.", "Pronto. Vou voltar para o trabalho."],
}

## Fala de cada um quando é recrutado: chegada, treta geral, sala 4 e última sala.
const ELE := {
	"iuri": ["Demorou, hein? Eu tava segurando a porta aqui. A porta eu tava segurando.", "Não reparem, eu tava no terceiro replay do mesmo álbum.",
		"Botei Bladee para tocar na call. Ninguém reclama.", "Kayn humano, sempre. A outra forma eu nem olho."],
	"bampa": ["Opa! Eu nem sabia que estava preso. Achei que era promoção.", "Vou com você até o fim. Que fim? Não importa.",
		"Alguém quer uma geladeira usada? Comprei três.", "Fica atrás do pai que o pai tem escudo."],
	"dantas": ["Pela minha conta, você demorou quatro minutos a mais que o ideal.", "Eu entro no time. Mas vou dar pitaco.",
		"Seu dash está dois quadros atrasado. Só um pitaco.", "Estratégia: bater neles antes que eles batam na gente."],
	"aboema": ["Eu já estava atrás de você faz dez minutos. Você não olhou.", "Eu jogo de suporte. Alguém tem que ter bom gosto.",
		"Compus uma música sobre a gente. São onze minutos de solo.", "Quando eu tocar, você corre para cima."],
	"junin": ["Até que enfim o resgate do personagem principal.", "Pode me chamar de Junin. Só Junin. Não existe outro nome.",
		"Se alguém gritar Jorge, não sou eu.", "Você distrai. Eu apareço no replay."],
	"crusi": ["Calculei que você chegava em três minutos. Errei por dois.", "Eu entro. Mas alguém tem que saber somar.",
		"Estatisticamente, a gente já devia ter perdido.", "O chefe tem um ponto fraco. Deixa eu achar o x."],
	"zurui": ["Agora que vocês me chamam? Já estão na metade!", "Eu vou, mas vou reclamando.",
		"Eu faria diferente. Só estou falando.", "Se minha namorada ligar, eu sumo. Já avisei."],
	"markin": ["Demorou, hein? O lanche até esfriou.", "Subo na garupa de ninguém. Sobe você.",
		"Cadê o Junin? Ele me deve um capacete.", "Chefão é igual cliente: grita, mas paga."],
	"naka": ["Eu nem estava preso. Estava negociando.", "Entro no time, mas a liderança é sua.",
		"Tenho gente que arruma de tudo. Menos saída.", "Aposto na gente. Com o seu dinheiro."],
	"italos": ["Até que enfim. Eu já estava brigando com a parede.", "Vou, mas estou cansado, e com raiva.",
		"Conheci alguém aqui na Lixeira. Já deu errado.", "Pode contar comigo. Nisso pode."],
	"gian": ["Opa! Tem dez reais aí? Não? Vou junto mesmo assim.", "Entro no time. Tem plano de saúde?",
		"Fiz um aplicativo para escapar daqui. Não abre.", "Se eu cair, avisa as quatro."],
	"nico": ["Você veio! Eu desenhei você chegando. Olha.", "Posso entrar? Vocês me querem no time mesmo?",
		"Fiz um retrato do grupo. Fala que gostou.", "Vou caprichar. Olha para mim quando eu acertar."],
	"kaik": ["Oi.", "Eu ajudo. Não precisa puxar assunto.",
		"Três pessoas falando ao mesmo tempo. Que inferno.", "Resolvo o chefe e volto para o serviço."],
}

## O que cada um responde. Por linha: empurrão do bot, foi o Naka?, recruta no time, sala 4 e última sala.
## Em cada par, a primeira resposta é a que ajuda mais o clima e a segunda é a grossa.
const RESPOSTAS := {
	"iuri": [["Me dá a foice e abre a porta.", "Calma, deixa eu entender o turno."],
		["Não foi ele. Não foi ele, não.", "Foi ele. Eu vi pela portaria."],
		["Entra, entra. Pode entrar, entra.", "Crachá na mão e foice no bicho."],
		["Boa. Muito boa. Boa mesmo.", "Tá bom, mas olha o jacaré."],
		["Foi bom demais passar o turno contigo.", "Se eu cair, toca Bladee no enterro."]],
	"bampa": [["Topo! Nem ouvi, mas topo!", "Me ensina, que eu aprendo comendo."],
		["O Naka? Imagina, é um menino bom!", "Foi, mas eu perdoo depois da surra."],
		["Vem cá dar um abraço no pai!", "Entra, filho, e segura esse escudo."],
		["Adorei! Quanto custa? Eu compro.", "Depois, filho. O pai está brigando."],
		["Amo vocês. Já até reservei a pizzaria.", "Quem morrer paga o rodízio."]],
	"dantas": [["Quero o buff de dano. Está no meta.", "Experiência primeiro. É mais eficiente."],
		["Sem prova, meu cliente é inocente.", "Culpado. Tenho doze laudos."],
		["Contratação aprovada. Assina aqui.", "Entra, mas joga do jeito que eu falar."],
		["Aprovado, com três ressalvas.", "Seu foco caiu nove por cento. Volta."],
		["Foi o melhor time que eu já corrigi.", "Já deixei o seu testamento pronto."]],
	"aboema": [["Liga o amplificador no máximo.", "Deixa eu afinar primeiro."],
		["Quem tem ouvido bom sabe: não foi.", "Desafinou na hora de negar. Foi ele."],
		["Estava faltando a sua voz na banda.", "Entra no tempo e não erra o compasso."],
		["Ficou bonito. Vou roubar o refrão.", "Silêncio. Meu solo vai começar."],
		["Se acabar aqui, acabou no tom certo.", "Morre baixinho, que eu estou gravando."]],
	"junin": [["Cena de poder do protagonista. Já!", "Todo herói tem a cena de treino."],
		["O Naka? Não tem roteiro para isso.", "Claro que foi. Todo filme tem vilão."],
		["Você é meu coadjuvante favorito.", "Entra, mas fica fora do meu pôster."],
		["Boa fala. Vou deixar no corte final.", "Corta! A câmera é aqui, em mim."],
		["Você merecia um filme só seu.", "Se um de nós cair, não sou eu."]],
	"crusi": [["Potência máxima. Eu já fiz a conta.", "Prefiro crescimento exponencial."],
		["Falta dado. Inocente por enquanto.", "Noventa e oito por cento de chance."],
		["Com você, a conta finalmente fecha.", "Entra e ocupa a variável que falta."],
		["Elegante. Quase uma demonstração.", "Interessante. Agora bate no jacaré."],
		["Você foi minha constante nisso tudo.", "A chance de você sobreviver é um terço."]],
	"zurui": [["Já era para ter me dado isso antes!", "Vocês têm mais nível que eu! Injusto!"],
		["Não foi. E não discute comigo.", "Foi ele! Eu falei! Ninguém me ouve!"],
		["Demorou, mas que bom que você veio.", "Entra logo, que já está tudo atrasado!"],
		["Tá, ficou bom. Não acostuma.", "Está errado, mas depois a gente briga."],
		["Eu reclamo porque eu gosto de vocês.", "Se der errado, a culpa é sua."]],
	"markin": [["Chapa quente, patrão. Pode mandar.", "Vou pela rota mais longa. Rende mais."],
		["O Naka é cliente fiel. Não foi.", "Foi ele, e ainda pediu sem cebola."],
		["Sobe na garupa, que você é de casa.", "Entra e já pega um pedido."],
		["Essa foi boa. Ganhou batata grande.", "Fala menos, que o lanche esfria."],
		["Para você, o lanche era de graça.", "Se morrer, eu cobro da sua família."]],
	"naka": [["Dobra a aposta. Tudo no dano.", "Investimento de longo prazo. Gostei."],
		["Juro pela minha agência.", "Só falo com o meu advogado."],
		["Fechado. Você vale cada centavo.", "Entra, mas a comissão é minha."],
		["Tem potencial. Vou te agenciar.", "Tempo é dinheiro, e o jacaré vem aí."],
		["Você foi meu melhor investimento.", "Fiz um seguro no seu nome. Relaxa."]],
	"italos": [["Estou com raiva. Usa isso.", "Aos poucos, que hoje eu já trabalhei."],
		["Deixa o cara. Todo mundo já me culpou.", "Foi ele. Sempre tem um."],
		["Uma coisa deu certo hoje: você.", "Entra, antes que dê errado."],
		["Gostei. Me deu até ânimo, olha só.", "Agora não. Estou com ódio do jacaré."],
		["Vocês são a parte boa do meu dia.", "Se der ruim, eu já estava esperando."]],
	"gian": [["Bota tudo no vape, digo, na arma.", "Isso rende juros? Então eu quero."],
		["Não foi. Ele ainda me deve dinheiro.", "Foi. Tenho os prints para vender."],
		["Você voltou! E a minha grana voltou?", "Entra, a taxa é dez reais."],
		["Muito bom. Dá para vender isso.", "Peraí, estou respondendo as quatro."],
		["Eu nunca ia te vender. Barato, não.", "Me passa a sua senha, por garantia."]],
	"nico": [["Quero uma pincelada enorme!", "Deixa eu praticar o traço antes."],
		["Ele elogiou meu desenho. Não foi ele.", "Foi. Já fiz até o retrato falado."],
		["Guardei um lugar para você no desenho!", "Entra, mas não pisa na tinta."],
		["Que lindo! Agora elogia o meu?", "Depois! Estou no meio de um traço."],
		["Vou desenhar a gente todo dia.", "Fica parado. Vai ser seu último retrato."]],
	"kaik": [["O que for mais rápido.", "Tanto faz. Estou acostumado a treinar."],
		["Não sei. Não falei com ele.", "Foi. Posso ir?"],
		["Que bom. Era isso.", "Entra. Sem conversa."],
		["Legal.", "Estou trabalhando."],
		["Vocês são legais. Não espalha.", "Se eu morrer, avisa no trabalho."]],
}

## Tretas de quem já tem história. A ordem dos dois não importa.
const TRETAS := {
	"bampa+iuri": [["iuri", "Antes de tudo: e aquela AK47?"], ["bampa", "De novo isso da AK47? Você nunca vai largar!"]],
	"aboema+iuri": [["iuri", "Tinha um tauren me seguindo em Barrens. Era você, não era?"], ["aboema", "Eu só estava passando. Passei quarenta vezes."]],
	"dantas+zurui": [["zurui", "Você mexeu na minha interface do WoW, Dantas?"], ["dantas", "Mexi. Estava dezessete por cento pior."]],
	"bampa+zurui": [["zurui", "Bampa, a AK47 era minha!"], ["bampa", "Era nossa! Você não estava nem online!"]],
	"gian+italos": [["italos", "Quem tentou hackear a minha conta do jogo dos bichinhos?"], ["gian", "Hackear é uma palavra forte. Eu testei a senha."]],
	"iuri+kaik": [["iuri", "A gente ainda não resolveu a disputa pela Nico."], ["kaik", "Eu resolvo depois do expediente."]],
	"bampa+crusi": [["crusi", "A USP é melhor que qualquer coisa."], ["bampa", "Melhor que rodízio? Calma lá!"]],
	"crusi+dantas": [["crusi", "A USP é melhor que qualquer coisa."], ["dantas", "Objeção. Quem tem OAB aqui sou eu."]],
	"junin+markin": [["markin", "E o incidente do banheiro, Junin?"], ["junin", "A gente combinou de nunca mais falar disso."]],
	"crusi+junin": [["junin", "Quem me mutar vai ficar sem cargo."], ["crusi", "Já calculei. Vale a pena."]],
	"iuri+zurui": [["iuri", "A gente estudou na mesma escola e você já reclamava."], ["zurui", "Porque já estava tudo errado!"]],
}


## Os testes desligam para não parar a partida.
static var ligada := true

## Não dá para fechar no Esc: só lendo até o fim.
var obrigatoria := false
var _fila: Array = []
var _linha := {}
var _efeito := ""
var _letras := 0.0
var _trava := 0.25
var _figuras := {}
var _nome: Label
var _texto: Label
var _dica: Label
var _caixa: StyleBoxFlat
var _escolhas := HBoxContainer.new()
var _bot: Bot


static func _fala(quem: String, fala: String) -> Dictionary:
	return {"quem": quem, "fala": fala}


static func _pergunta(quem: String, fala: String, escolhas: Array) -> Dictionary:
	return {"quem": quem, "fala": fala, "escolhas": escolhas}


static func _opcao(texto: String, efeito: String, quem: String, resposta: String) -> Dictionary:
	return {"texto": texto, "efeito": efeito, "resposta": _fala(quem, resposta)}


## O bot fala de olhos baixos.
static func _culpa(fala: String) -> Dictionary:
	return {"quem": ROBO, "fala": fala, "culpa": true}


## Conversa do começo da sala. `ele` vazio: ainda não tem recruta.
static func da_jornada(numero: int, eu: String, ele: String) -> Array:
	var minhas: Array = EU[eu]
	var digo: Array = RESPOSTAS[eu]
	match numero:
		1:
			return [
				_fala(eu, minhas[0]),
				_fala(ROBO, "Eu vou junto e marco o seu mapa. Lutar é com você: eu gastei tudo para quebrar a sua tela."),
				_fala(eu, minhas[1]),
				_fala(ROBO, "Três bichos grandes guardam as chaves da ponte do norte. Ande por onde quiser, mas volte com as três."),
				_pergunta(ROBO, "Tenho energia para um empurrão só. Quer bater mais forte agora ou aprender mais rápido?", [
					_opcao(digo[0][0], "ult", ROBO, "Feito. Quando a coisa ficar feia, aperte R."),
					_opcao(digo[0][1], "xp", ROBO, "Feito. A cada nível, você escolhe uma carta."),
				]),
			]
		2:
			return [
				_fala(eu, minhas[2]),
				_culpa("Eu apaguei o canal, mas alguém deu a ordem. E eu não posso dizer quem."),
				_pergunta(ROBO, "Todo mundo está acusando você. Foi você?" if eu == "naka" else "Todo mundo acusa o Naka. Você acha que foi ele?", [
					_opcao(digo[1][0], "vida", ROBO, "Vou anotar. Não digo em qual lista."),
					_opcao(digo[1][1], "ult", ROBO, "Então mantenha a arma na mão."),
				]),
			]
		3:
			return [
				_fala(ROBO, "Este acampamento guardava três mensagens. Tem um amigo seu preso em cada uma."),
				_fala(eu, minhas[3]),
				_fala(ROBO, "Só dá para tirar um. Os outros vão lembrar disso na call."),
			]
	if ele == "":
		return []
	var dele: Array = ELE[ele]
	match numero:
		4:
			return [
				_fala(ele, dele[2]),
				_pergunta(ele, "E aí, o que você achou?", [
					_opcao(digo[3][0], "vida", ele, "Olha só. Fiquei até sem graça."),
					_opcao(digo[3][1], "xp", ele, "Grosseria. Mas é justo."),
				]),
			]
		5:
			if "zurui" in [eu, ele]:
				return [
					_fala(ROBO, "A namorada do Zurui mandou mensagem. Quer saber onde ele está."),
					_fala("zurui", "Fala que é a última partida!"),
					_fala(ele if eu == "zurui" else eu, "Ele vai sumir. Já vi essa cena."),
				]
			return [
				_fala(ROBO, "O Zurui mandou avisar que vocês começaram sem ele e já estão avançados demais."),
				_fala(eu, "A gente já limpou meio Pantanal."),
				_fala(ROBO, "Ele reclamou mesmo assim."),
				_fala(ele, "Coloca na conta dele."),
			]
		6:
			return [
				_fala(ROBO, "Daqui para a frente não tem volta. O dono do servidor não quer esse canal de volta."),
				_fala(eu, minhas[4]),
				_fala(ele, dele[3]),
				_pergunta(ele, "Se a gente não sair dessa, quer me dizer alguma coisa?", [
					_opcao(digo[4][0], "vida", ele, "Para, que vai borrar o pixel."),
					_opcao(digo[4][1], "ult", ele, "Agora eu tenho motivo para morrer aqui."),
				]),
			]
	return []


static func da_chegada(eu: String, ele: String) -> Array:
	var dele: Array = ELE[ele]
	var cena: Array = [_fala(ele, dele[0])]
	var par := [eu, ele]
	par.sort()
	var treta: Array = TRETAS.get("+".join(par), [])
	if treta:
		for linha: Array in treta:
			cena.append(_fala(linha[0], linha[1]))
	else:
		cena.append(_fala(ele, dele[1]))
	cena.append(_pergunta(ele, "Então, posso entrar no time?", [
		_opcao(RESPOSTAS[eu][2][0], "vida", ele, "Assim eu choro. Não conta para ninguém."),
		_opcao(RESPOSTAS[eu][2][1], "xp", ele, "Romântico como sempre."),
	]))
	return cena


## O chefe reconhece o Bampa: foi ele que acabou com o hardcore dele na praia.
static func do_chefe(eu: String, tem_bampa: bool) -> Array:
	if not tem_bampa:
		return [
			_fala(CARANGUEJO, "Cadê o Bampa? Da última vez ele deixou o char inteiro comigo."),
			_fala(eu, "Foi você que matou o Bampa no hardcore?!"),
			_fala(CARANGUEJO, "Na praia. De lado. Ele nem viu."),
		]
	var cena: Array = [
		_fala(CARANGUEJO, "Eu conheço essa cara. Praia, hardcore, um grito na call..."),
		_fala("bampa", "Não. Não, não, não. Esse não!"),
		_fala(CARANGUEJO, "Bampa! Eu guardei as suas botas!"),
	]
	if eu != "bampa":
		cena.append(_fala(eu, "Bampa, você morreu para ISSO?"))
	cena.append(_fala("bampa", "Era elite! E eu estava sem poção! Hoje eu volto para casa com aquelas botas."))
	return cena


## Primeira conversa na barraca do lobby.
static func do_mercador(eu: String) -> Array:
	return [
		_fala(MERCADOR, "Você apanhou bonito. Dava para ouvir daqui."),
		_fala(eu, "Isso aqui é impossível! Quem é você?"),
		_fala(MERCADOR, "Alguém que vende coisas. Rosto é cobrado à parte."),
		_fala(MERCADOR, "O bot já fez o sermão, né? Notas para mim, força para você."),
		_fala(MERCADOR, "E a melhoria vale para sempre, com qualquer personagem que você usar."),
		_fala(eu, "E se eu não tiver nota nenhuma?"),
		_fala(MERCADOR, "A primeira é por minha conta. Só a primeira. Depois, os portais levam você de volta."),
	]


static func do_final(eu: String, ele: String) -> Array:
	var cena: Array = [_fala(ROBO, "Arquivo restaurado: um pedaço da foto do Pantanal."), _fala(eu, EU[eu][5])]
	if ele != "":
		cena.append(_fala(ele, "Falta o resto do canal. Quem nukou ainda está lá em cima."))
	cena.append(_fala(ROBO, "Continua no próximo mapa."))
	return cena


func _init(cena: Array, eu: String, sem_pular := false) -> void:
	obrigatoria = sem_pular
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fila = cena.duplicate()
	var fundo := ColorRect.new()
	fundo.color = Color(0.05, 0.03, 0.1, 0.62)
	add_child(fundo)
	fundo.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	if Elenco.FICHAS.has(eu):
		_por_figura(eu, true)
	for linha: Dictionary in cena:
		if not _figuras.has(linha.quem):
			_por_figura(linha.quem, linha.quem == eu)

	var painel := PanelContainer.new()
	_caixa = StyleBoxFlat.new()
	_caixa.bg_color = Color("171226")
	_caixa.set_border_width_all(5)
	_caixa.set_content_margin_all(22)
	_caixa.anti_aliasing = false
	painel.add_theme_stylebox_override("panel", _caixa)
	add_child(painel)
	painel.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	painel.offset_left = 90
	painel.offset_right = -90
	painel.offset_top = -224
	painel.offset_bottom = -48
	painel.mouse_filter = MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	painel.add_child(v)
	_nome = Interface._rotulo(26, HORIZONTAL_ALIGNMENT_LEFT)
	v.add_child(_nome)
	_texto = Interface._rotulo(26, HORIZONTAL_ALIGNMENT_LEFT)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD
	_texto.size_flags_vertical = SIZE_EXPAND_FILL
	v.add_child(_texto)
	_dica = Interface._rotulo(15, HORIZONTAL_ALIGNMENT_RIGHT)
	_dica.modulate.a = 0.7
	v.add_child(_dica)
	_escolhas.add_theme_constant_override("separation", 12)
	add_child(_escolhas)
	# Rente à caixa, para não tapar o rosto de ninguém.
	_escolhas.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_escolhas.offset_left = 90
	_escolhas.offset_right = -90
	_escolhas.offset_top = -314
	_escolhas.offset_bottom = -236
	_proxima()


func _por_figura(quem: String, na_esquerda: bool) -> void:
	var f := Entrada._figura(quem)
	f.flip_h = not na_esquerda
	add_child(f)
	f.set_anchors_and_offsets_preset(PRESET_LEFT_WIDE if na_esquerda else PRESET_RIGHT_WIDE)
	if na_esquerda:
		f.offset_left = -20
		f.offset_right = 640
	else:
		f.offset_left = -640
		f.offset_right = 20
	if quem == ROBO:
		_bot = f.find_children("*", "Bot", true, false)[0]
	_figuras[quem] = f


func _process(delta: float) -> void:
	_trava -= delta
	_letras += delta * LETRAS_POR_SEGUNDO
	_texto.visible_characters = int(_letras)
	if _bot:
		_bot.falando = _linha.quem == ROBO and not _escreveu()
		_bot.culpa = 1.0 if _linha.has("culpa") else 0.0
	if _linha.has("escolhas") and _escreveu() and _escolhas.get_child_count() == 0:
		_mostrar_escolhas()
	if Input.is_action_just_pressed("pausa"):
		pular()
	elif _trava <= 0.0 and (Input.is_action_just_pressed("ataque") or Input.is_action_just_pressed("ui_accept")):
		avancar()


func _escreveu() -> bool:
	return _letras >= _texto.text.length()


## Completa a fala que está saindo, ou vai para a próxima. Escolha espera o botão.
func avancar() -> void:
	if not _escreveu():
		_letras = _texto.text.length()
	elif not _linha.has("escolhas"):
		_proxima()


func pular() -> void:
	if not obrigatoria:
		_fechar()


func escolher(indice: int) -> void:
	var opcao: Dictionary = _linha.escolhas[indice]
	_efeito = opcao.efeito
	_fila.push_front(opcao.resposta)
	for b in _escolhas.get_children():
		_escolhas.remove_child(b)
		b.queue_free()
	Som.tocar("botao")
	_proxima()


func _proxima() -> void:
	if _fila.is_empty():
		_fechar()
		return
	_linha = _fila.pop_front()
	_letras = 0.0
	_trava = 0.15
	var fora: Array = {ROBO: ["BOT DO SERVIDOR", COR_DO_ROBO], CARANGUEJO: ["CARANGUEJÃO DA PRAIA", Color("ff6a3a")], MERCADOR: ["???", Color("b98aff")]}.get(_linha.quem, [])
	var cor: Color = fora[1] if fora else Elenco.FICHAS[_linha.quem].cor
	_nome.text = fora[0] if fora else Elenco.FICHAS[_linha.quem].nome
	_nome.add_theme_color_override("font_color", cor.lightened(0.25))
	_caixa.border_color = cor
	_texto.text = _linha.fala
	_texto.visible_characters = 0
	_dica.text = ("Escolha uma resposta" if _linha.has("escolhas") else "Clique ou Enter continua") + ("" if obrigatoria else "   Esc pula a cena")
	# Quem não fala sai, menos quem joga, que só escurece.
	for quem: String in _figuras:
		var f: Control = _figuras[quem]
		var fala: bool = quem == _linha.quem
		f.modulate = Color.WHITE if fala else Color(0.35, 0.32, 0.45)
		f.visible = fala or f.anchor_left == 0.0


func _mostrar_escolhas() -> void:
	for i in _linha.escolhas.size():
		var b := Interface._botao("%s\n%s" % [_linha.escolhas[i].texto, EFEITOS[_linha.escolhas[i].efeito]], Color("ffb52e"), Vector2(540, 78))
		b.pressed.connect(escolher.bind(i))
		_escolhas.add_child(b)
		Interface._liberar_depois(b, i == 0)


func _fechar() -> void:
	if is_queued_for_deletion():
		return
	set_process(false)
	queue_free()
	acabou.emit(_efeito)
