class_name Elenco

## Fichas dos personagens. Golpe "corte": cone. Golpe "tiro": projétil.
## Estilos de ataque: "combo" encadeia os golpes, "carga" solta o segundo golpe ao segurar,
## "pente" gasta páginas e depois joga o livro, "ritmo" aumenta o volume ao tocar no tempo,
## "papel" e "fere" são as etiquetas embaixo do nome. "fere" é o dano principal, uma chave de CLASSES.
## "nota_dano" é a barra Dano da seleção, de 0 a 1: vem de luta medida, então mude junto com os golpes.
## "salto" pula na mira e bate no chão. "turma": cada um tem o seu em `Turma`.

const ORDEM: Array[String] = ["iuri", "bampa", "dantas", "aboema", "junin",
		"crusi", "zurui", "markin", "naka", "italos", "gian", "nico", "kaik"]

## Aparecem fechados na seleção. Quem ganhar ficha sai daqui e entra em ORDEM.
const EM_BREVE: Array[String] = []

const FICHAS := {
	"iuri": {
		"nome": "Iuri", "arma": "Foice", "bate": "corte", "cor": Color("4fbf85"), "vida": 80, "nota_dano": 0.85, "papel": "Assassino", "fere": "fisico", "velocidade": 6.8,
		"estilo": "carga",
		"resumo": "Corta quem está na frente.",
		"segurar": "Solte para girar a foice e puxar todo mundo.",
		"falas_ult": ["Drain Gang!", "Sem crachá não entra!"],
		"ult": "Drain Gang", "texto_ult": "Joga a foice e abre um redemoinho que puxa, corta e, no fim, prende todo mundo.",
		"passiva": "Aguenta: parte do dano recebido vira escudo.",
		"habilidade": "Porteiro", "texto_habilidade": "Fere quem está em volta e prende na grade por 3 s.",
		"recarga": 9.0, "distancia": 2.6,
		"golpes": [
			{"tipo": "corte", "dano": 27, "raio": 2.9, "graus": 170, "forca": 5.0, "espera": 0.32, "avanco": 5.0, "som": "foice"},
			{"tipo": "corte", "dano": 92, "raio": 4.2, "graus": 360, "forca": -11.0, "espera": 0.5, "avanco": 2.0, "som": "foice"},
		],
		"falas": ["Só jogo de Kayn humano.", "Pode bater, eu aguento.", "Aqui só entra com crachá.", "Bota um Bladee aí.", "Só jogo de Kayn humano. Já falei isso?"],
		"mensagem": "só jogo de k██n humano",
	},
	"bampa": {
		"nome": "Bampa", "arma": "Espada e escudo", "bate": "corte", "cor": Color("ef5a50"), "vida": 125, "nota_dano": 0.45, "papel": "Tanque", "fere": "fisico", "velocidade": 7.0,
		"estilo": "combo",
		"resumo": "Combo de 3 golpes. O terceiro é uma escudada.",
		"falas_ult": ["Eu topo qualquer coisa!", "Segura que o pai tá on!"],
		"ult": "Voadora", "texto_ult": "Atravessa a luta em linha reta, derruba quem está no caminho e dá escudo ao time.",
		"passiva": "Escudo: metade do dano que vem de frente.",
		"habilidade": "Topa tudo", "texto_habilidade": "O time causa o dobro de dano, mas também recebe o dobro.",
		"recarga": 14.0, "distancia": 2.0,
		"golpes": [
			{"tipo": "corte", "dano": 12, "raio": 2.3, "graus": 120, "forca": 5.0, "espera": 0.21, "avanco": 6.0, "som": "espada"},
			{"tipo": "corte", "dano": 12, "raio": 2.3, "graus": 120, "forca": 5.0, "espera": 0.21, "avanco": 6.0, "som": "espada"},
			{"tipo": "corte", "dano": 20, "raio": 2.4, "graus": 130, "forca": 18.0, "espera": 0.4, "avanco": 11.0, "som": "ar_pesado", "bate": "escudo", "escudada": true},
		],
		"falas": ["Bora, eu topo!", "Comprei isso à toa, mas funciona.", "Que dia lindo pra apanhar!", "Tô contigo até o fim."],
		"mensagem": "bora, eu t██o qualquer coisa",
	},
	"dantas": {
		"nome": "Dantas", "arma": "Livro de patch notes", "bate": "papel", "cor": Color("a86bff"), "vida": 80, "nota_dano": 0.65, "carga_ult": 1.4, "papel": "Mago", "fere": "magico", "velocidade": 7.2,
		"estilo": "pente",
		"resumo": "Metralha 8 páginas. Aí joga o livro, e só volta a atirar quando ele retorna.",
		"falas_ult": ["Tá no patch: vocês foram nerfados.", "Protesto aceito!"],
		"ult": "Nerf", "texto_ult": "Todos em volta levam 50% a mais de dano, e o martelo cai nos 12 mais fortes.",
		"passiva": "Patch notes: a cada acampamento, uma coisa é buffada e outra é nerfada.",
		"habilidade": "Advogado", "texto_habilidade": "Habeas corpus: ninguém do time leva dano por alguns segundos.",
		"recarga": 14.0, "distancia": 8.0,
		"golpes": [
			{"tipo": "tiro", "dano": 12, "velocidade": 21.0, "alcance": 12.0, "forca": 3.0, "espera": 0.15, "som": "pagina"},
			{"tipo": "tiro", "dano": 38, "velocidade": 17.0, "alcance": 9.0, "forca": 11.0, "espera": 0.5, "som": "livro", "livro": true},
		],
		"falas": ["Isso foi nerfado.", "Tá escrito aqui, ó.", "Protesto!", "Vocês não leram o patch."],
		"mensagem": "l██ram o patch? eu li",
	},
	"aboema": {
		"nome": "Aboema", "arma": "Guitarra elétrica", "bate": "corda", "cor": Color("ff4f7b"), "vida": 105, "nota_dano": 0.65, "papel": "Suporte", "fere": "magico", "velocidade": 7.0,
		"estilo": "ritmo",
		"resumo": "Clique quando o anel fechar. No tempo, o volume sobe e a onda cresce. Errou, desce um.",
		"falas_ult": ["Silêncio na plateia.", "Essa aqui é inédita!"],
		"ult": "Show ao vivo", "texto_ult": "Toca andando por 4 s: cada acorde alcança mais longe e cura o time.",
		"passiva": "Plateia: acertar um acorde no volume máximo cura o time.",
		"habilidade": "Solo", "texto_habilidade": "Cura o time e atordoa os inimigos por perto.",
		"recarga": 13.0, "distancia": 3.4,
		"golpes": [
			{"tipo": "corte", "dano": 17, "raio": 3.8, "graus": 100, "forca": 5.0, "espera": 0.3, "avanco": 1.0, "som": "guitarra1", "onda": true},
			{"tipo": "corte", "dano": 22, "raio": 4.3, "graus": 130, "forca": 6.0, "espera": 0.3, "avanco": 1.0, "som": "guitarra1", "onda": true},
			{"tipo": "corte", "dano": 27, "raio": 4.8, "graus": 180, "forca": 8.0, "espera": 0.3, "avanco": 1.0, "som": "guitarra2", "onda": true},
			{"tipo": "corte", "dano": 34, "raio": 5.2, "graus": 360, "forca": 11.0, "espera": 0.3, "avanco": 0.0, "som": "guitarra3", "onda": true},
		],
		"falas": ["Essa é em mi menor.", "Nada passa por mim.", "Silêncio na plateia.", "Tô te seguindo, relaxa."],
		"mensagem": "ouve ess█ riff aqui",
	},
	"junin": {
		"nome": "Junin", "arma": "Osso de dinossauro", "bate": "osso", "cor": Color("ffb52e"), "vida": 90, "nota_dano": 0.8, "papel": "Lutador", "fere": "fisico", "velocidade": 7.2,
		"estilo": "salto",
		"resumo": "Cada clique é um pulo até a mira, com uma pancada em volta. O dash cancela o pulo.",
		"falas_ult": ["Parou tudo. O protagonista chegou.", "Me muta agora, quero ver!"],
		"ult": "Entrada triunfal", "texto_ult": "Some no céu e cai com o osso gigante: abre uma cratera, espalha e trava.",
		"passiva": "Protagonista: quanto menos vida, mais dano. A cada 3 golpes levados, chamam de Jorge e o bônus some por 4 s.",
		"habilidade": "Hora do protagonista", "texto_habilidade": "Bônus no máximo por alguns segundos, e ninguém chama de Jorge.",
		"recarga": 13.0, "distancia": 3.2,
		"golpes": [
			{"tipo": "corte", "dano": 50, "raio": 2.6, "graus": 360, "forca": 8.0, "espera": 0.42, "avanco": 0.0, "som": "osso", "pancada": true},
		],
		"falas": ["Eu sou o protagonista, pô.", "Quem me mutar vai ficar sem cargo.", "WoW Brasil!", "Jorge? Não conheço nenhum Jorge."],
		"mensagem": "quem me m██ar fica sem cargo",
	},
	"crusi": {
		"nome": "Crusi", "arma": "Calculadora", "bate": "tecla", "cor": Color("9fd8e8"), "vida": 105, "nota_dano": 0.6, "papel": "Atirador", "fere": "magico", "velocidade": 6.9,
		"estilo": "turma",
		"resumo": "Joga números. Atacar sem parar soma a sequência: o quinto é enorme e atravessa.",
		"falas_ult": ["USP é melhor que qualquer coisa!", "Isso cai na prova!"],
		"ult": "Integral", "texto_ult": "Desenha um gráfico no chão. Tudo que fica entre as curvas explode.",
		"passiva": "Sequência: 1, 1, 2, 3, 5. Parar de atacar volta ao começo.",
		"habilidade": "Raiz quadrada", "texto_habilidade": "Tira um terço da vida que resta dos bichos em volta e prende por 1 s.",
		"recarga": 10.0, "distancia": 7.0,
		"golpes": [
			{"tipo": "tiro", "dano": 12, "velocidade": 19.0, "alcance": 11.0, "forca": 3.0, "espera": 0.2, "som": "tecla"},
		],
		"falas": ["Fiz a conta: dá ruim.", "Na USP isso é matéria do primeiro semestre.", "Calma, eu tô calculando. Ou viajando.", "Noves fora, sobrou você."],
		"mensagem": "a usp é mel██r que qualquer coisa",
	},
	"zurui": {
		"nome": "Zurui", "arma": "Microfone", "bate": "voz", "cor": Color("ffe27a"), "vida": 95, "nota_dano": 0.85, "papel": "Mago", "fere": "magico", "velocidade": 7.0,
		"estilo": "turma",
		"resumo": "Reclama em cone. Quanto mais reclama sem parar, mais longe e mais forte.",
		"falas_ult": ["Vocês começaram sem mim!", "O servidor é meu!"],
		"ult": "Textão", "texto_ult": "Reclama por 2,6 s em linha reta. Quem está na frente ouve tudo.",
		"passiva": "Começaram sem mim: +30% de dano nos primeiros 8 s de cada mapa.",
		"habilidade": "Mutado", "texto_habilidade": "Cala os bichos em volta: param por 2 s e levam mais dano por 4 s.",
		"recarga": 11.0, "distancia": 3.4,
		"golpes": [
			{"tipo": "corte", "dano": 9, "raio": 3.6, "graus": 75, "forca": 5.0, "espera": 0.26, "avanco": 1.5, "som": "grito"},
		],
		"falas": ["Vocês já estão muito avançados!", "Não, não, não. Tá tudo errado.", "Quem mandou entrar sem me chamar?", "Não tô careca, é a luz."],
		"mensagem": "começaram s██ mim??",
	},
	"markin": {
		"nome": "Markin", "arma": "Espátula", "bate": "chapa", "cor": Color("ffb35c"), "vida": 120, "nota_dano": 0.5, "papel": "Tanque", "fere": "fisico", "velocidade": 7.1,
		"estilo": "turma",
		"resumo": "Alterna uma chapada de espátula com um hambúrguer voador.",
		"falas_ult": ["Entrega expressa!", "Sai da pista!"],
		"ult": "Corre na pista", "texto_ult": "Faz a volta de moto em cima de todo mundo. No fim, aparece o cavalo.",
		"passiva": "Lanche da casa: a cada 15 acertos, o time inteiro cura 3.",
		"habilidade": "Entrega", "texto_habilidade": "Acelera a moto na mira e atropela quem estiver na frente.",
		"recarga": 8.0, "distancia": 3.0,
		"golpes": [
			{"tipo": "corte", "dano": 23, "raio": 2.6, "graus": 130, "forca": 7.0, "espera": 0.24, "avanco": 5.0, "som": "ar_chapa"},
			{"tipo": "tiro", "dano": 18, "velocidade": 18.0, "alcance": 10.0, "forca": 5.0, "espera": 0.28, "som": "joga_bola", "bate": "tinta"},
		],
		"falas": ["Vai querer com fritas?", "O cavalo que entrou na frente, tá?", "Chora mais que sai mais barato.", "Junin, segura meu capacete."],
		"mensagem": "atropelei um ca██lo",
	},
	"naka": {
		"nome": "Naka", "arma": "Ficha de aposta", "bate": "ficha", "cor": Color("f2c414"), "vida": 120, "nota_dano": 0.7, "papel": "Atirador", "fere": "fisico", "velocidade": 6.9,
		"estilo": "turma",
		"resumo": "Cada ficha é um dado de 1 a 6. O 6 causa muito mais e pode virar uma nuke pequena.",
		"falas_ult": ["Que botão é esse aqui?", "Tudo no vermelho!"],
		"ult": "Nuka o Chat", "texto_ult": "Deixa cair uma bomba na mira. Explode tudo e deixa veneno no chão.",
		"passiva": "Tem contato: o grupo ganha 25% mais notas com ele junto.",
		"habilidade": "Roleta", "texto_habilidade": "Sorteia: curar o time, dobrar o dano por 4 s ou parar todo mundo por 3 s.",
		"recarga": 11.0, "distancia": 7.0,
		"golpes": [
			{"tipo": "tiro", "dano": 25, "velocidade": 21.0, "alcance": 12.0, "forca": 4.0, "espera": 0.24, "som": "joga_ficha"},
		],
		"falas": ["Não fui eu que nukei. Juro.", "Tenho um contato que resolve isso.", "Lidera você. Comigo a PT acaba.", "Aposto dez notas que você cai primeiro."],
		"mensagem": "que b██ão é esse aqui?",
	},
	"italos": {
		"nome": "Ítalos", "arma": "Bola de captura", "bate": "bola", "cor": Color("ff9a5a"), "vida": 120, "nota_dano": 0.7, "papel": "Atirador", "fere": "fisico", "velocidade": 6.8,
		"estilo": "turma",
		"resumo": "Joga a bola, que atravessa e volta. Captura bicho comum com pouca vida.",
		"falas_ult": ["Hoje eu não tô bom!", "Vai todo mundo!"],
		"ult": "Time completo", "texto_ult": "Joga seis bolas de uma vez. Seis bichinhos brigam por você durante 7 s.",
		"passiva": "Revolta: cada golpe levado dá +8% de dano, até 5 vezes por mapa.",
		"habilidade": "Vai lá", "texto_habilidade": "Solta um bichinho que luta por 8 s.",
		"recarga": 9.0, "distancia": 5.0,
		"golpes": [
			{"tipo": "tiro", "dano": 19, "velocidade": 17.0, "alcance": 8.5, "forca": 4.0, "espera": 0.22, "som": "joga_bola"},
		],
		"falas": ["Trabalhei doze horas para isso.", "Se eu tivesse Twitter, vocês iam ver.", "Que dia horrível.", "Ela visualizou e não respondeu."],
		"mensagem": "que dia ho██ível",
	},
	"gian": {
		"nome": "Gian", "arma": "Vape", "bate": "fumaca", "cor": Color("7fe0c8"), "vida": 95, "nota_dano": 0.65, "papel": "Mago", "fere": "magico", "velocidade": 7.3,
		"estilo": "turma",
		"resumo": "Solta fumaça que atravessa. Depois de 10 tragos, precisa puxar de novo.",
		"falas_ult": ["Sabor morango com processo!", "Essa aqui é importada!"],
		"ult": "Nuvem de morango", "texto_ult": "Cobre a área de fumaça doce por 5 s. Os bichos ficam lentos, levam dano e trocam de lado.",
		"passiva": "Duro: +20% de dano enquanto o grupo tem menos de 50 notas.",
		"habilidade": "Me empresta 10?", "texto_habilidade": "Tira até 5 notas dos bichos em volta, fere e deixa todos lentos por 3 s.",
		"recarga": 8.0, "distancia": 4.6,
		"golpes": [
			{"tipo": "tiro", "dano": 12, "velocidade": 12.0, "alcance": 7.0, "forca": 1.5, "espera": 0.17, "som": "sopro"},
		],
		"falas": ["Pedi para a IA fazer. Funcionou de primeira.", "Me empresta dez reais? É pro pod.", "Tô falando com quatro. Com cinco, contando você.", "Esse esquema é limpo. Quase."],
		"mensagem": "me empresta 10 re██s?",
	},
	"nico": {
		"nome": "Nico", "arma": "Pincel gigante", "bate": "tinta", "cor": Color("ff9fd0"), "vida": 110, "nota_dano": 0.6, "papel": "Suporte", "fere": "magico", "velocidade": 6.8,
		"estilo": "turma",
		"resumo": "Pinceladas largas. Vermelha queima, azul esfria e amarela cura.",
		"falas_ult": ["Fala que ficou bonito!", "Essa vai para o portfólio!"],
		"ult": "Obra-prima", "texto_ult": "Pinta o chão em volta três vezes: fogo, gelo e um golpe que cura o time.",
		"passiva": "Arte de presente: todo mapa começa com +8 de escudo para o time.",
		"habilidade": "Desenhei vocês", "texto_habilidade": "O time cura 15 e ganha 15 de escudo.",
		"recarga": 11.0, "distancia": 3.0,
		"golpes": [
			{"tipo": "corte", "dano": 21, "raio": 3.5, "graus": 200, "forca": 4.0, "espera": 0.34, "avanco": 3.0, "som": "ar_pincel"},
		],
		"falas": ["Ficou bom? Pode falar a verdade. Não, não pode.", "Desenhei todo mundo. Você ficou lindo.", "Só mais um retoque.", "Alguém curtiu? Ninguém curtiu?"],
		"mensagem": "desenhei vo██s",
	},
	"kaik": {
		"nome": "Kaik", "arma": "Punhos", "bate": "soco", "cor": Color("a8c86a"), "vida": 100, "nota_dano": 0.85, "papel": "Lutador", "fere": "fisico", "velocidade": 7.2,
		"estilo": "turma",
		"resumo": "Soca muito rápido e acelera a cada soco. O sétimo é um gancho.",
		"falas_ult": ["Hora extra!", "Bati o ponto!"],
		"ult": "Turno dobrado", "texto_ult": "Avança no alvo e solta uma chuva de socos por 2 s. O último joga todo mundo longe.",
		"passiva": "Social skill 0: +25% de dano sem ninguém do time por perto.",
		"habilidade": "Hora extra", "texto_habilidade": "Soca muito mais rápido por 5 s.",
		"recarga": 11.0, "distancia": 1.8,
		"golpes": [
			{"tipo": "corte", "dano": 9, "raio": 2.1, "graus": 90, "forca": 1.5, "espera": 0.15, "avanco": 2.5, "som": "ar_leve", "soco": true},
			{"tipo": "corte", "dano": 34, "raio": 2.6, "graus": 120, "forca": 11.0, "espera": 0.3, "avanco": 5.0, "som": "ar_pesado", "soco": true},
		],
		"falas": ["Oi. Tchau.", "Tô no trabalho.", "Meu turno acaba nunca.", "..."],
		"mensagem": "tô no tra██lho",
	},
}

## Poderes: 2 da arma, 2 da habilidade e 2 do time. Cada um pode subir até o nível 3.
## A classe dá a cor da carta. Defesa: vida, escudo, cura e velocidade. Físico: pancada. Mágico: som, páginas e habilidades.
const CLASSES := {
	"defesa": {"nome": "Defesa", "cor": Color("3fd07a")},
	"fisico": {"nome": "Dano físico", "cor": Color("ff7a35")},
	"magico": {"nome": "Dano mágico", "cor": Color("c65cff")},
	"fusao": {"nome": "Fusão", "cor": Color("ffd05a")},
}
const NIVEL_MAXIMO := 3
const PODERES := {
	"iuri": [
		{"id": "afiada", "classe": "fisico", "nome": "Foice afiada", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "colheita", "classe": "defesa", "nome": "Colheita", "tipo": "Arma", "texto": "Cada abate cura 1", "stat": "cura_abate", "valor": 1},
		{"id": "portao", "classe": "defesa", "nome": "Portão fechado", "tipo": "Habilidade", "texto": "Porteiro dura mais 1,5 s", "texto_ult": "Drain Gang trava por mais 1,5 s", "stat": "hab_tempo", "valor": 1.5},
		{"id": "barrado", "classe": "magico", "nome": "Barrado na porta", "tipo": "Habilidade", "texto": "Porteiro causa mais 40 de dano", "texto_ult": "Drain Gang causa mais 40 de dano no fim", "stat": "hab_dano", "valor": 40},
		{"id": "gangue", "classe": "defesa", "nome": "Gangue completa", "tipo": "Time", "texto": "+20 de vida máxima para o time", "stat": "vida", "valor": 20, "time": true},
		{"id": "costas", "classe": "defesa", "nome": "Costas marcadas", "tipo": "Time", "texto": "O time transforma 20% do dano em escudo", "stat": "absorver", "valor": 0.2, "time": true},
		{"id": "chicote", "classe": "fisico", "nome": "Mono Kayn humano", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "lista", "classe": "magico", "nome": "Fora da lista", "tipo": "Arma", "texto": "O golpe elimina bicho comum com menos de 8% da vida", "stat": "execucao", "valor": 0.08},
		{"id": "foices", "classe": "fisico", "nome": "Foice de guarda", "tipo": "Passiva", "texto": "+1 foice girando em volta. Causa 14", "stat": "orbita", "valor": 1},
		{"id": "reptil", "classe": "defesa", "nome": "Sangue reptiliano", "tipo": "Passiva", "texto": "8% de chance de não levar o golpe", "stat": "esquiva", "valor": 0.08},
		{"id": "plantao", "classe": "defesa", "nome": "Plantão", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "playlist", "classe": "magico", "nome": "Playlist de nicho", "tipo": "Time", "texto": "Golpes do time deixam o bicho 15% mais lento", "stat": "lentidao", "valor": 0.15, "time": true},
		{"id": "foguinho", "classe": "fisico", "nome": "Foice em brasa", "tipo": "Arma", "texto": "Golpes queimam: 6 de dano por segundo, 3 s", "stat": "queima", "valor": 6},
	],
	"bampa": [
		{"id": "paizao", "classe": "fisico", "nome": "Espada de paizão", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "escudada", "classe": "fisico", "nome": "Escudada", "tipo": "Arma", "texto": "+70% de dano no terceiro golpe", "stat": "terceiro", "valor": 0.7},
		{"id": "topamais", "classe": "fisico", "nome": "Topa mais", "tipo": "Habilidade", "texto": "Topa tudo dura mais 3 s", "texto_ult": "Voadora dá mais 12 de escudo", "stat": "hab_tempo", "valor": 3.0},
		{"id": "topaja", "classe": "fisico", "nome": "Topa já", "tipo": "Habilidade", "texto": "Topa tudo recarrega 20% mais rápido", "texto_ult": "Voadora carrega 20% mais rápido", "stat": "recarga", "valor": -0.2},
		{"id": "familia", "classe": "defesa", "nome": "Pai de família", "tipo": "Time", "texto": "Cura 10 do time ao vencer acampamento", "stat": "cura_sala", "valor": 10, "time": true},
		{"id": "bora", "classe": "defesa", "nome": "Bora!", "tipo": "Time", "texto": "+10% de velocidade para o time", "stat": "velocidade", "valor": 0.1, "time": true},
		{"id": "churrasco", "classe": "magico", "nome": "Churrasco", "tipo": "Arma", "texto": "Golpes queimam: 6 de dano por segundo, 3 s", "stat": "queima", "valor": 6},
		{"id": "cartao", "classe": "magico", "nome": "Cartão estourado", "tipo": "Arma", "texto": "Abate com a espada explode e causa 14 em volta", "stat": "explosao", "valor": 14},
		{"id": "prego", "classe": "fisico", "nome": "Escudo de prego", "tipo": "Passiva", "texto": "Levou dano, devolve 20 em todos em volta", "stat": "espinhos", "valor": 20},
		{"id": "barrigada", "classe": "fisico", "nome": "Barrigada", "tipo": "Passiva", "texto": "A esquiva causa 20 em quem você atravessa", "stat": "dash_dano", "valor": 20, "so_jogador": true},
		{"id": "exgordo", "classe": "defesa", "nome": "Reserva de ex-gordo", "tipo": "Passiva", "texto": "+25 de vida máxima", "stat": "vida", "valor": 25},
		{"id": "marmita", "classe": "defesa", "nome": "Marmita pra geral", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "azeda", "classe": "fisico", "nome": "Marmita azeda", "tipo": "Arma", "texto": "Golpes envenenam: 2 por segundo, acumula até 5 vezes", "stat": "veneno", "valor": 2},
	],
	"dantas": [
		{"id": "pagina", "classe": "magico", "nome": "Página extra", "tipo": "Arma", "texto": "Joga mais uma página por golpe", "stat": "paginas", "valor": 1},
		{"id": "edicao", "classe": "magico", "nome": "Edição revisada", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "recurso", "classe": "magico", "nome": "Recurso aceito", "tipo": "Habilidade", "texto": "Advogado recarrega 20% mais rápido", "texto_ult": "Nerf carrega 20% mais rápido", "stat": "recarga", "valor": -0.2},
		{"id": "liminar", "classe": "defesa", "nome": "Liminar", "tipo": "Habilidade", "texto": "Advogado dura mais 1,5 s", "texto_ult": "Nerf dura mais 1,5 s", "stat": "hab_tempo", "valor": 1.5},
		{"id": "buff", "classe": "fisico", "nome": "Buff não documentado", "tipo": "Time", "texto": "+15% de dano para o time", "stat": "dano", "valor": 0.15, "time": true},
		{"id": "hotfix", "classe": "fisico", "nome": "Hotfix", "tipo": "Time", "texto": "+12% de velocidade de ataque para o time", "stat": "cadencia", "valor": 0.12, "time": true},
		{"id": "clausula", "classe": "fisico", "nome": "Cláusula pesada", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "processo", "classe": "magico", "nome": "Processo em cadeia", "tipo": "Arma", "texto": "A cada 8 acertos, raio em 3 bichos. Causa 25", "stat": "raio", "valor": 25},
		{"id": "vademecum", "classe": "magico", "nome": "Vade mecum", "tipo": "Passiva", "texto": "+1 livro girando em volta. Causa 14", "stat": "orbita", "valor": 1},
		{"id": "habeas", "classe": "defesa", "nome": "Habeas corpus", "tipo": "Passiva", "texto": "8% de chance de não levar o golpe", "stat": "esquiva", "valor": 0.08},
		{"id": "multa", "classe": "fisico", "nome": "Multa por atraso", "tipo": "Time", "texto": "O time causa até +20% de dano com pouca vida", "stat": "furia", "valor": 0.2, "time": true},
		{"id": "acordo", "classe": "defesa", "nome": "Acordo coletivo", "tipo": "Time", "texto": "O time transforma 10% do dano em escudo", "stat": "absorver", "valor": 0.1, "time": true},
		{"id": "cafe", "classe": "magico", "nome": "Café gelado", "tipo": "Arma", "texto": "Golpes esfriam. Com frio cheio, o bicho congela por 1,2 s", "stat": "gelo", "valor": 0.2},
	],
	"aboema": [
		{"id": "distorcao", "classe": "magico", "nome": "Distorção", "tipo": "Arma", "texto": "+20% de alcance das ondas", "stat": "alcance", "valor": 0.2},
		{"id": "volume", "classe": "magico", "nome": "Volume no 11", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "bis", "classe": "defesa", "nome": "Bis", "tipo": "Habilidade", "texto": "Solo cura mais 15", "texto_ult": "Show ao vivo cura mais 3 por batida", "stat": "hab_cura", "valor": 15},
		{"id": "microfonia", "classe": "magico", "nome": "Microfonia", "tipo": "Habilidade", "texto": "Solo atordoa por mais 1 s", "texto_ult": "Show ao vivo dura mais 1 s", "stat": "hab_tempo", "valor": 1.0},
		{"id": "turne", "classe": "defesa", "nome": "Turnê", "tipo": "Time", "texto": "+15 de vida máxima para o time", "stat": "vida", "valor": 15, "time": true},
		{"id": "afinacao", "classe": "magico", "nome": "Afinação", "tipo": "Time", "texto": "Habilidades e ults do time carregam 10% mais rápido", "stat": "recarga", "valor": -0.1, "time": true},
		{"id": "amplificador", "classe": "magico", "nome": "Amplificador", "tipo": "Arma", "texto": "A cada 8 acertos, raio em 3 bichos. Causa 25", "stat": "raio", "valor": 25},
		{"id": "palheta", "classe": "fisico", "nome": "Palheta afiada", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "chifrada", "classe": "fisico", "nome": "Chifrada", "tipo": "Passiva", "texto": "A esquiva causa 20 em quem você atravessa", "stat": "dash_dano", "valor": 20, "so_jogador": true},
		{"id": "palidez", "classe": "defesa", "nome": "Sede de vampiro", "tipo": "Passiva", "texto": "Cada abate cura 1", "stat": "cura_abate", "valor": 1},
		{"id": "sugaalma", "classe": "magico", "nome": "Suga-alma", "tipo": "Time", "texto": "Golpes do time deixam o bicho 15% mais lento", "stat": "lentidao", "valor": 0.15, "time": true},
		{"id": "camarim", "classe": "defesa", "nome": "Camarim", "tipo": "Time", "texto": "Cura 8 do time ao vencer acampamento", "stat": "cura_sala", "valor": 8, "time": true},
		{"id": "cantiga", "classe": "magico", "nome": "Canção hipnótica", "tipo": "Arma", "texto": "8% de chance de hipnotizar: o bicho ataca os outros", "stat": "hipnose", "valor": 0.08},
	],
	"junin": [
		{"id": "fossil", "classe": "fisico", "nome": "Fóssil raro", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "cratera", "classe": "fisico", "nome": "Cratera", "tipo": "Arma", "texto": "+20% de área da pancada", "stat": "alcance", "valor": 0.2},
		{"id": "monologo", "classe": "magico", "nome": "Monólogo", "tipo": "Habilidade", "texto": "Hora do protagonista dura mais 2 s", "texto_ult": "Entrada triunfal trava por mais 1 s", "stat": "hab_tempo", "valor": 2.0},
		{"id": "close", "classe": "magico", "nome": "Close na câmera", "tipo": "Habilidade", "texto": "Hora do protagonista recarrega 20% mais rápido", "texto_ult": "Entrada triunfal carrega 20% mais rápido", "stat": "recarga", "valor": -0.2},
		{"id": "coadjuvantes", "classe": "fisico", "nome": "Coadjuvantes", "tipo": "Time", "texto": "+10% de dano para o time", "stat": "dano", "valor": 0.1, "time": true},
		{"id": "cargo", "classe": "defesa", "nome": "Cargo garantido", "tipo": "Time", "texto": "Cada abate cura 1 de quem matou", "stat": "cura_abate", "valor": 1, "time": true},
		{"id": "brasa", "classe": "magico", "nome": "Brasa pré-histórica", "tipo": "Arma", "texto": "Golpes queimam: 6 de dano por segundo, 3 s", "stat": "queima", "valor": 6},
		{"id": "extincao", "classe": "magico", "nome": "Extinção", "tipo": "Arma", "texto": "Abate com o osso explode e causa 14 em volta", "stat": "explosao", "valor": 14},
		{"id": "ossada", "classe": "fisico", "nome": "Ossada", "tipo": "Passiva", "texto": "+1 osso girando em volta. Causa 14", "stat": "orbita", "valor": 1},
		{"id": "raivajorge", "classe": "fisico", "nome": "Raiva do Jorge", "tipo": "Passiva", "texto": "Até +35% de dano com pouca vida", "stat": "furia", "valor": 0.35},
		{"id": "duble", "classe": "defesa", "nome": "Dublê", "tipo": "Passiva", "texto": "8% de chance de não levar o golpe", "stat": "esquiva", "valor": 0.08},
		{"id": "apoio", "classe": "defesa", "nome": "Elenco de apoio", "tipo": "Time", "texto": "+12 de vida máxima para o time", "stat": "vida", "valor": 12, "time": true},
		{"id": "mofo", "classe": "fisico", "nome": "Osso mofado", "tipo": "Arma", "texto": "Golpes envenenam: 2 por segundo, acumula até 5 vezes", "stat": "veneno", "valor": 2},
	],
	"crusi": [
		{"id": "bandejao", "classe": "defesa", "nome": "Bandejão", "tipo": "Time", "texto": "Cura 10 do time ao vencer acampamento", "stat": "cura_sala", "valor": 10, "time": true},
		{"id": "brisa", "classe": "defesa", "nome": "Brisa", "tipo": "Time", "texto": "O time transforma 20% do dano em escudo", "stat": "absorver", "valor": 0.2, "time": true},
		{"id": "moletom", "classe": "defesa", "nome": "Moletom da USP", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "gabarito", "classe": "defesa", "nome": "Gabarito", "tipo": "Passiva", "texto": "8% de chance de não levar o golpe", "stat": "esquiva", "valor": 0.08},
		{"id": "expoente", "classe": "fisico", "nome": "Elevado a dois", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "porcentagem", "classe": "fisico", "nome": "Porcentagem", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "restozero", "classe": "fisico", "nome": "Resto zero", "tipo": "Arma", "texto": "O golpe elimina bicho comum com menos de 8% da vida", "stat": "execucao", "valor": 0.08},
		{"id": "derivada", "classe": "fisico", "nome": "Derivada", "tipo": "Time", "texto": "+12% de velocidade de ataque para o time", "stat": "cadencia", "valor": 0.12, "time": true},
		{"id": "parcela", "classe": "fisico", "nome": "Mais uma parcela", "tipo": "Arma", "texto": "Joga mais um número por ataque", "stat": "paginas", "valor": 1},
		{"id": "raizcubica", "classe": "magico", "nome": "Raiz cúbica", "tipo": "Habilidade", "texto": "Raiz quadrada causa mais 40 de dano", "texto_ult": "Integral causa mais 40 de dano no fim", "stat": "hab_dano", "valor": 40},
		{"id": "prova", "classe": "magico", "nome": "Semana de prova", "tipo": "Habilidade", "texto": "Raiz quadrada prende por mais 2 s", "stat": "hab_tempo", "valor": 2},
		{"id": "fumace", "classe": "magico", "nome": "Fumacê", "tipo": "Arma", "texto": "Golpes envenenam: 2 por segundo, acumula até 5 vezes", "stat": "veneno", "valor": 2},
		{"id": "teorema", "classe": "magico", "nome": "Teorema do raio", "tipo": "Passiva", "texto": "A cada 8 acertos, raio em 3 bichos. Causa 25", "stat": "raio", "valor": 25},
	],
	"zurui": [
		{"id": "dominio", "classe": "defesa", "nome": "Dono do servidor", "tipo": "Time", "texto": "+12 de vida máxima para o time", "stat": "vida", "valor": 12, "time": true},
		{"id": "fiorestante", "classe": "defesa", "nome": "Último fio", "tipo": "Passiva", "texto": "8% de chance de não levar o golpe", "stat": "esquiva", "valor": 0.08},
		{"id": "puffer", "classe": "defesa", "nome": "Jaqueta fofa", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "silenciar", "classe": "defesa", "nome": "Silenciar todos", "tipo": "Habilidade", "texto": "Mutado dura mais 2 s", "texto_ult": "Textão dura mais 2 s", "stat": "hab_tempo", "valor": 2},
		{"id": "berro", "classe": "fisico", "nome": "Berro", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "empolgado", "classe": "fisico", "nome": "Empolgado", "tipo": "Time", "texto": "+12% de velocidade de ataque para o time", "stat": "cadencia", "valor": 0.12, "time": true},
		{"id": "treta", "classe": "fisico", "nome": "Caçar treta", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "caixona", "classe": "fisico", "nome": "Caixa de som", "tipo": "Arma", "texto": "+20% de alcance da arma", "stat": "alcance", "valor": 0.2},
		{"id": "atrasado", "classe": "fisico", "nome": "Cheguei atrasado", "tipo": "Passiva", "texto": "A esquiva causa 20 em quem você atravessa", "stat": "dash_dano", "valor": 20, "so_jogador": true},
		{"id": "banimento", "classe": "magico", "nome": "Banimento", "tipo": "Habilidade", "texto": "Mutado causa 40 de dano em volta", "stat": "hab_dano", "valor": 40},
		{"id": "eco", "classe": "magico", "nome": "Eco na call", "tipo": "Passiva", "texto": "A cada 8 acertos, raio em 3 bichos. Causa 25", "stat": "raio", "valor": 25},
		{"id": "gelonacall", "classe": "magico", "nome": "Climão", "tipo": "Arma", "texto": "Golpes esfriam. Com frio cheio, o bicho congela por 1,2 s", "stat": "gelo", "valor": 0.2},
		{"id": "vacuo", "classe": "magico", "nome": "Lábia de ditador", "tipo": "Passiva", "texto": "8% de chance de hipnotizar: o bicho ataca os outros", "stat": "hipnose", "valor": 0.08},
	],
	"markin": [
		{"id": "avental", "classe": "defesa", "nome": "Avental grosso", "tipo": "Time", "texto": "+12 de vida máxima para o time", "stat": "vida", "valor": 12, "time": true},
		{"id": "capacete", "classe": "defesa", "nome": "Capacete", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "combofamilia", "classe": "defesa", "nome": "Combo família", "tipo": "Time", "texto": "Cura 10 do time ao vencer acampamento", "stat": "cura_sala", "valor": 10, "time": true},
		{"id": "lanchinho", "classe": "defesa", "nome": "Lanche no caminho", "tipo": "Habilidade", "texto": "Entrega cura 15 do time", "stat": "hab_cura", "valor": 15},
		{"id": "espatula", "classe": "fisico", "nome": "Espátula afiada", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "motor", "classe": "fisico", "nome": "Motor mexido", "tipo": "Time", "texto": "+10% de velocidade para o time", "stat": "velocidade", "valor": 0.1, "time": true},
		{"id": "buzina", "classe": "fisico", "nome": "Buzina", "tipo": "Passiva", "texto": "A esquiva causa 20 em quem você atravessa", "stat": "dash_dano", "valor": 20, "so_jogador": true},
		{"id": "malpassado", "classe": "fisico", "nome": "Mal passado", "tipo": "Arma", "texto": "O golpe elimina bicho comum com menos de 8% da vida", "stat": "execucao", "valor": 0.08},
		{"id": "duplo", "classe": "fisico", "nome": "Hambúrguer duplo", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "entregaexpressa", "classe": "magico", "nome": "Entrega expressa", "tipo": "Habilidade", "texto": "Entrega causa mais 40 de dano", "texto_ult": "Corre na pista causa mais 40 de dano no começo e no fim", "stat": "hab_dano", "valor": 40},
		{"id": "pimenta", "classe": "magico", "nome": "Molho de pimenta", "tipo": "Arma", "texto": "Golpes queimam: 6 de dano por segundo, 3 s", "stat": "queima", "valor": 6},
		{"id": "maionese", "classe": "magico", "nome": "Maionese de ontem", "tipo": "Arma", "texto": "Golpes envenenam: 2 por segundo, acumula até 5 vezes", "stat": "veneno", "valor": 2},
		{"id": "chapaeletrica", "classe": "magico", "nome": "Chapa elétrica", "tipo": "Passiva", "texto": "A cada 8 acertos, raio em 3 bichos. Causa 25", "stat": "raio", "valor": 25},
	],
	"naka": [
		{"id": "sorteio", "classe": "defesa", "nome": "Sorteio do grupo", "tipo": "Time", "texto": "Cura 10 do time ao vencer acampamento", "stat": "cura_sala", "valor": 10, "time": true},
		{"id": "segurancas", "classe": "defesa", "nome": "Seguranças", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "cofre", "classe": "defesa", "nome": "Cofre", "tipo": "Time", "texto": "O time transforma 20% do dano em escudo", "stat": "absorver", "valor": 0.2, "time": true},
		{"id": "blefe", "classe": "defesa", "nome": "Blefe", "tipo": "Passiva", "texto": "8% de chance de não levar o golpe", "stat": "esquiva", "valor": 0.08},
		{"id": "fichaalta", "classe": "fisico", "nome": "Ficha alta", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "dadoviciado", "classe": "fisico", "nome": "Dado viciado", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "allin", "classe": "fisico", "nome": "Tudo ou nada", "tipo": "Time", "texto": "Com menos da metade da vida, o time causa +20% de dano", "stat": "furia", "valor": 0.2, "time": true},
		{"id": "cobrador", "classe": "fisico", "nome": "Cobrador", "tipo": "Arma", "texto": "O golpe elimina bicho comum com menos de 8% da vida", "stat": "execucao", "valor": 0.08},
		{"id": "pilha", "classe": "fisico", "nome": "Pilha de fichas", "tipo": "Arma", "texto": "Joga mais uma ficha por ataque", "stat": "paginas", "valor": 1},
		{"id": "girodasorte", "classe": "magico", "nome": "Giro da sorte", "tipo": "Habilidade", "texto": "Dano dobrado e parada da Roleta duram mais 2 s", "stat": "hab_tempo", "valor": 2},
		{"id": "bancaquebra", "classe": "magico", "nome": "Quebrar a banca", "tipo": "Habilidade", "texto": "Roleta causa 40 de dano em volta", "stat": "hab_dano", "valor": 40},
		{"id": "uranio", "classe": "magico", "nome": "Ficha de urânio", "tipo": "Arma", "texto": "Golpes envenenam: 2 por segundo, acumula até 5 vezes", "stat": "veneno", "valor": 2},
		{"id": "cacaniquel", "classe": "magico", "nome": "Caça-níquel", "tipo": "Passiva", "texto": "A cada 8 acertos, raio em 3 bichos. Causa 25", "stat": "raio", "valor": 25},
	],
	"italos": [
		{"id": "cafepreto", "classe": "defesa", "nome": "Café preto", "tipo": "Time", "texto": "+12 de vida máxima para o time", "stat": "vida", "valor": 12, "time": true},
		{"id": "folga", "classe": "defesa", "nome": "Dia de folga", "tipo": "Time", "texto": "Cura 10 do time ao vencer acampamento", "stat": "cura_sala", "valor": 10, "time": true},
		{"id": "bonedasorte", "classe": "defesa", "nome": "Boné da sorte", "tipo": "Passiva", "texto": "8% de chance de não levar o golpe", "stat": "esquiva", "valor": 0.08},
		{"id": "saladetreino", "classe": "defesa", "nome": "Treino em dupla", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "bolapesada", "classe": "fisico", "nome": "Bola pesada", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "contraataque", "classe": "fisico", "nome": "Resposta atravessada", "tipo": "Passiva", "texto": "Levou dano, devolve 20 em todos em volta", "stat": "espinhos", "valor": 20},
		{"id": "pressa", "classe": "fisico", "nome": "Pressa de ir embora", "tipo": "Time", "texto": "+12% de velocidade de ataque para o time", "stat": "cadencia", "valor": 0.12, "time": true},
		{"id": "captura", "classe": "fisico", "nome": "Captura certeira", "tipo": "Arma", "texto": "O golpe elimina bicho comum com menos de 8% da vida", "stat": "execucao", "valor": 0.08},
		{"id": "bolaefeito", "classe": "fisico", "nome": "Bola com efeito", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "bichoforte", "classe": "magico", "nome": "Bicho treinado", "tipo": "Habilidade", "texto": "O bichinho luta por mais 2 s", "texto_ult": "Os seis bichinhos lutam por mais 2 s", "stat": "hab_tempo", "valor": 2},
		{"id": "evolucao", "classe": "magico", "nome": "Evolução", "tipo": "Habilidade", "texto": "Vai lá causa 40 de dano em volta", "stat": "hab_dano", "valor": 40},
		{"id": "tipogelo", "classe": "magico", "nome": "Tipo gelo", "tipo": "Arma", "texto": "Golpes esfriam. Com frio cheio, o bicho congela por 1,2 s", "stat": "gelo", "valor": 0.2},
		{"id": "tipotrovao", "classe": "magico", "nome": "Tipo trovão", "tipo": "Passiva", "texto": "A cada 8 acertos, raio em 3 bichos. Causa 25", "stat": "raio", "valor": 25},
	],
	"gian": [
		{"id": "podnovo", "classe": "defesa", "nome": "Pod novo", "tipo": "Time", "texto": "Cada abate do time cura 1", "stat": "cura_abate", "valor": 1, "time": true},
		{"id": "cortina", "classe": "defesa", "nome": "Cortina de fumaça", "tipo": "Passiva", "texto": "8% de chance de não levar o golpe", "stat": "esquiva", "valor": 0.08},
		{"id": "wifi", "classe": "defesa", "nome": "Wi-Fi do vizinho", "tipo": "Time", "texto": "O time transforma 20% do dano em escudo", "stat": "absorver", "valor": 0.2, "time": true},
		{"id": "prompt", "classe": "defesa", "nome": "Prompt perfeito", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "bateria", "classe": "fisico", "nome": "Bateria cheia", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "tragoduplo", "classe": "fisico", "nome": "Trago duplo", "tipo": "Arma", "texto": "Solta mais uma fumaça por ataque", "stat": "paginas", "valor": 1},
		{"id": "fiado", "classe": "fisico", "nome": "Fiado", "tipo": "Time", "texto": "Com menos da metade da vida, o time causa +20% de dano", "stat": "furia", "valor": 0.2, "time": true},
		{"id": "golpebaixo", "classe": "fisico", "nome": "Esquema errado", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "boleto", "classe": "fisico", "nome": "Boleto vencido", "tipo": "Arma", "texto": "O golpe elimina bicho comum com menos de 8% da vida", "stat": "execucao", "valor": 0.08},
		{"id": "juros", "classe": "magico", "nome": "Juros abusivos", "tipo": "Habilidade", "texto": "Me empresta 10? causa mais 40 de dano", "stat": "hab_dano", "valor": 40},
		{"id": "parcelado", "classe": "magico", "nome": "Parcelado em doze", "tipo": "Habilidade", "texto": "A lentidão do empréstimo dura mais 2 s", "texto_ult": "A nuvem dura mais 2 s", "stat": "hab_tempo", "valor": 2},
		{"id": "mentolado", "classe": "magico", "nome": "Mentolado", "tipo": "Arma", "texto": "Golpes esfriam. Com frio cheio, o bicho congela por 1,2 s", "stat": "gelo", "valor": 0.2},
		{"id": "essencia", "classe": "magico", "nome": "Essência vencida", "tipo": "Arma", "texto": "Golpes envenenam: 2 por segundo, acumula até 5 vezes", "stat": "veneno", "valor": 2},
	],
	"nico": [
		{"id": "caderno", "classe": "defesa", "nome": "Caderno de esboços", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "abraco", "classe": "defesa", "nome": "Pedido de abraço", "tipo": "Habilidade", "texto": "Desenhei vocês cura mais 15", "texto_ult": "Obra-prima cura mais 15 do time", "stat": "hab_cura", "valor": 15},
		{"id": "lanchedatarde", "classe": "defesa", "nome": "Lanche da tarde", "tipo": "Time", "texto": "+12 de vida máxima para o time", "stat": "vida", "valor": 12, "time": true},
		{"id": "elogio", "classe": "defesa", "nome": "Elogio sincero", "tipo": "Time", "texto": "O time transforma 20% do dano em escudo", "stat": "absorver", "valor": 0.2, "time": true},
		{"id": "pincelao", "classe": "fisico", "nome": "Cerdas de aço", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "tracofirme", "classe": "fisico", "nome": "Traço firme", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "telona", "classe": "fisico", "nome": "Tela maior", "tipo": "Arma", "texto": "+20% de alcance da arma", "stat": "alcance", "valor": 0.2},
		{"id": "prazo", "classe": "fisico", "nome": "Prazo de entrega", "tipo": "Time", "texto": "+12% de velocidade de ataque para o time", "stat": "cadencia", "valor": 0.12, "time": true},
		{"id": "borracha", "classe": "fisico", "nome": "Borracha", "tipo": "Arma", "texto": "O golpe elimina bicho comum com menos de 8% da vida", "stat": "execucao", "valor": 0.08},
		{"id": "encomenda", "classe": "magico", "nome": "Encomenda paga", "tipo": "Habilidade", "texto": "Desenhei vocês causa 40 de dano em volta", "stat": "hab_dano", "valor": 40},
		{"id": "guache", "classe": "magico", "nome": "Guache gelado", "tipo": "Arma", "texto": "Golpes esfriam. Com frio cheio, o bicho congela por 1,2 s", "stat": "gelo", "valor": 0.2},
		{"id": "neon", "classe": "magico", "nome": "Tinta neon", "tipo": "Passiva", "texto": "A cada 8 acertos, raio em 3 bichos. Causa 25", "stat": "raio", "valor": 25},
		{"id": "moldura", "classe": "magico", "nome": "Molduras de guarda", "tipo": "Passiva", "texto": "Um pincel gira em volta e fere quem encosta", "stat": "orbita", "valor": 1},
	],
	"kaik": [
		{"id": "garrafa", "classe": "defesa", "nome": "Garrafa térmica", "tipo": "Time", "texto": "+12 de vida máxima para o time", "stat": "vida", "valor": 12, "time": true},
		{"id": "valetransporte", "classe": "defesa", "nome": "Vale-transporte", "tipo": "Time", "texto": "+10% de velocidade para o time", "stat": "velocidade", "valor": 0.1, "time": true},
		{"id": "luva", "classe": "defesa", "nome": "Luva de obra", "tipo": "Time", "texto": "O time entra em cada mapa com +10 de escudo", "stat": "escudo_sala", "valor": 10, "time": true},
		{"id": "feriado", "classe": "defesa", "nome": "Feriado", "tipo": "Time", "texto": "Cura 10 do time ao vencer acampamento", "stat": "cura_sala", "valor": 10, "time": true},
		{"id": "soqueira", "classe": "fisico", "nome": "Soqueira", "tipo": "Arma", "texto": "+30% de dano da arma", "stat": "arma", "valor": 0.3},
		{"id": "metabatida", "classe": "fisico", "nome": "Meta batida", "tipo": "Arma", "texto": "12% de chance de golpe com dano dobrado", "stat": "critico", "valor": 0.12},
		{"id": "horista", "classe": "fisico", "nome": "Horista", "tipo": "Time", "texto": "+12% de velocidade de ataque para o time", "stat": "cadencia", "valor": 0.12, "time": true},
		{"id": "bateponto", "classe": "fisico", "nome": "Bater ponto", "tipo": "Arma", "texto": "O golpe elimina bicho comum com menos de 8% da vida", "stat": "execucao", "valor": 0.08},
		{"id": "cotovelada", "classe": "fisico", "nome": "Cotovelada", "tipo": "Passiva", "texto": "Levou dano, devolve 20 em todos em volta", "stat": "espinhos", "valor": 20},
		{"id": "bancohoras", "classe": "magico", "nome": "Banco de horas", "tipo": "Habilidade", "texto": "Hora extra dura mais 2 s", "texto_ult": "Turno dobrado dura mais 0,6 s", "stat": "hab_tempo", "valor": 2},
		{"id": "estresse", "classe": "magico", "nome": "Estresse acumulado", "tipo": "Habilidade", "texto": "Hora extra causa 40 de dano em volta", "stat": "hab_dano", "valor": 40},
		{"id": "fritando", "classe": "magico", "nome": "Chapa quente", "tipo": "Arma", "texto": "Golpes queimam: 6 de dano por segundo, 3 s", "stat": "queima", "valor": 6},
		{"id": "arcondicionado", "classe": "magico", "nome": "Ar-condicionado no 16", "tipo": "Arma", "texto": "Golpes esfriam. Com frio cheio, o bicho congela por 1,2 s", "stat": "gelo", "valor": 0.2},
	],
}


## Fusão: o primeiro poder no nível máximo, mais o segundo em qualquer nível. Cada carta entra em uma só.
## Carta de quem está jogando, igual para todos. Só aparece do meio da partida em diante.
const ETAPA_DO_FOLEGO := 3
const FOLEGO := {"id": "folego", "classe": "defesa", "nome": "Fôlego", "tipo": "Passiva", "so_jogador": true,
	"textos": ["O dash volta em 1 s", "Dois dashes seguidos", "Matar ou escapar com o dash devolve ele"]}
const FUSOES := {
	"iuri": [
		{"id": "inferno", "classe": "fusao", "nome": "Redemoinho de fogo", "de": ["foguinho", "afiada"], "texto": "O giro no máximo deixa o chão em chamas"},
		{"id": "estocolmo", "classe": "fusao", "nome": "Frio de Estocolmo", "de": ["playlist", "foices"], "texto": "As foices de guarda esfriam o bicho até congelar"},
	],
	"bampa": [
		{"id": "churrascao", "classe": "fusao", "nome": "Churrascão", "de": ["churrasco", "escudada"], "texto": "O terceiro golpe deixa o chão em chamas"},
		{"id": "intoxicacao", "classe": "fusao", "nome": "Intoxicação alimentar", "de": ["azeda", "prego"], "texto": "Levou dano, solta uma nuvem de veneno em volta"},
	],
	"dantas": [
		{"id": "geladeira", "classe": "fusao", "nome": "Processo congelado", "de": ["cafe", "pagina"], "texto": "O livro congela todo mundo por onde passa"},
		{"id": "supremo", "classe": "fusao", "nome": "Trânsito em julgado", "de": ["processo", "clausula"], "texto": "O raio pega 6 bichos e eles levam +50% de dano por 4 s"},
	],
	"aboema": [
		{"id": "boiada", "classe": "fusao", "nome": "Toque da boiada", "de": ["cantiga", "volume"], "texto": "O acorde no volume 3 hipnotiza todo mundo que acertar"},
		{"id": "beijo", "classe": "fusao", "nome": "Beijo gelado", "de": ["sugaalma", "palidez"], "texto": "Abate com a guitarra congela quem está em volta e cura mais 2"},
	],
	"junin": [
		{"id": "meteoro", "classe": "fusao", "nome": "Meteoro", "de": ["brasa", "cratera"], "texto": "A pancada deixa o chão em chamas"},
		{"id": "radioativo", "classe": "fusao", "nome": "Fóssil radioativo", "de": ["mofo", "extincao"], "texto": "Bicho envenenado espalha o veneno quando morre"},
	],
	"crusi": [
		{"id": "fractal", "classe": "fusao", "nome": "Fractal", "de": ["expoente", "parcela"], "texto": "O quinto número se divide e acerta mais 3 bichos"},
		{"id": "hotbox", "classe": "fusao", "nome": "Sala fechada", "de": ["fumace", "brisa"], "texto": "Levou dano, solta uma nuvem de veneno em volta", "efeito": "intoxicacao"},
	],
	"zurui": [
		{"id": "estrondo", "classe": "fusao", "nome": "Estrondo", "de": ["eco", "caixona"], "texto": "O raio pega 6 bichos e eles levam +50% de dano por 4 s", "efeito": "supremo"},
		{"id": "modolento", "classe": "fusao", "nome": "Modo lento", "de": ["gelonacall", "berro"], "texto": "Na reclamação máxima, cada grito congela", "efeito": "silencio"},
	],
	"markin": [
		{"id": "flambado", "classe": "fusao", "nome": "Flambado", "de": ["pimenta", "espatula"], "texto": "O hambúrguer deixa fogo onde acerta"},
		{"id": "escapamento", "classe": "fusao", "nome": "Escapamento furado", "de": ["maionese", "buzina"], "texto": "Esquiva e Entrega deixam um rastro de veneno"},
	],
	"naka": [
		{"id": "cassino", "classe": "fusao", "nome": "Cassino clandestino", "de": ["dadoviciado", "fichaalta"], "texto": "Todo 6 explode em volta", "efeito": "jackpot"},
		{"id": "chuvaacida", "classe": "fusao", "nome": "Chuva radioativa", "de": ["uranio", "pilha"], "texto": "Bicho envenenado espalha o veneno quando morre", "efeito": "radioativo"},
	],
	"italos": [
		{"id": "timelendario", "classe": "fusao", "nome": "Dupla lendária", "de": ["bichoforte", "bolapesada"], "texto": "Vai lá solta 2 bichinhos em vez de 1"},
		{"id": "nevasca", "classe": "fusao", "nome": "Nevasca", "de": ["tipogelo", "folga"], "texto": "Abate congela quem está em volta e cura 2", "efeito": "beijo"},
	],
	"gian": [
		{"id": "vapegelo", "classe": "fusao", "nome": "Ice extremo", "de": ["mentolado", "bateria"], "texto": "A fumaça congela muito mais rápido"},
		{"id": "narguile", "classe": "fusao", "nome": "Narguilé", "de": ["essencia", "tragoduplo"], "texto": "Puxar de novo solta uma nuvem de veneno em volta"},
	],
	"nico": [
		{"id": "aquarela", "classe": "fusao", "nome": "Aquarela", "de": ["guache", "telona"], "texto": "Toda pincelada queima, esfria e cura ao mesmo tempo"},
		{"id": "galeria", "classe": "fusao", "nome": "Galeria de inverno", "de": ["moldura", "pincelao"], "texto": "Os pincéis de guarda esfriam o bicho até congelar", "efeito": "estocolmo"},
	],
	"kaik": [
		{"id": "burnout", "classe": "fusao", "nome": "Burnout", "de": ["fritando", "soqueira"], "texto": "O gancho deixa o chão em chamas"},
		{"id": "friocorp", "classe": "fusao", "nome": "Frio corporativo", "de": ["arcondicionado", "metabatida"], "texto": "O gancho congela todo mundo em volta"},
	],
}


## A fusão em que esta carta entra. Vazio se não entra em nenhuma.
static func fusao_com(dono: String, carta: String) -> Dictionary:
	for f: Dictionary in FUSOES[dono]:
		if carta in f.de:
			return f
	return {}


static func poder(dono: String, carta: String) -> Dictionary:
	for p: Dictionary in PODERES[dono] + [FOLEGO]:
		if p.id == carta:
			return p
	return {}


static func stats_iniciais() -> Dictionary:
	return {
		"arma": 1.0, "terceiro": 1.0, "cadencia": 1.0, "alcance": 1.0, "velocidade": 1.0, "dano": 1.0,
		"recarga": 1.0, "hab_tempo": 0.0, "hab_dano": 0.0, "hab_cura": 0.0, "paginas": 0.0,
		"absorver": 0.0, "cura_abate": 0.0, "cura_sala": 0.0,
		"critico": 0.0, "execucao": 0.0, "orbita": 0.0, "esquiva": 0.0, "escudo_sala": 0.0, "lentidao": 0.0,
		"queima": 0.0, "explosao": 0.0, "espinhos": 0.0, "dash_dano": 0.0, "raio": 0.0, "furia": 0.0,
		"veneno": 0.0, "gelo": 0.0, "hipnose": 0.0,
	}


## Tudo o que a seleção conta de quem ainda não foi liberado.
const PISTAS := {
	"iuri": "Repete tudo duas vezes. Repete tudo duas vezes.",
	"bampa": "Topa qualquer coisa antes de ouvir o que é. Já comprou três geladeiras.",
	"dantas": "Leu as regras até o fim. Achou doze erros e uma brecha.",
	"aboema": "Se você ouvir um acorde atrás de você, já é tarde.",
	"junin": "Jura que o jogo é sobre ele. Não chame pelo outro nome.",
	"crusi": "A resposta é quarenta e dois. A pergunta é problema seu.",
	"zurui": "Vai dizer que você demorou para escolher. E vai ficar cada vez mais alto.",
	"markin": "Chega quente em trinta minutos. O cavalo não teve a mesma sorte.",
	"naka": "Pode dar muito certo ou muito errado. Ele cobra a comissão nos dois casos.",
	"italos": "Tudo dá errado com ele. Os bichos pequenos deviam se preocupar.",
	"gian": "Tem cheiro de morango e pede dez reais.",
	"nico": "Cada cor faz uma coisa. Elogie antes de perguntar.",
	"kaik": "Não quer conversar. As mãos falam por ele.",
}


static func rotulos(id: String) -> String:
	return "%s, %s" % [FICHAS[id].papel, CLASSES[FICHAS[id].fere].nome.to_lower()]
