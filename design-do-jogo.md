# Design do jogo da turma

Status: aprovado em 24/12/2026, com o corte das motivações individuais. Fichas e tretas completas em `notas-do-jogo.md`.
**[Vocês]** marca decisão do grupo. **[Claude]** marca escolha minha, que pode mudar.

## Para que serve

Um jogo para o grupo de amigos rir das próprias resenhas. [Vocês]

Deu certo se alguém jogar, reconhecer a piada, rir e querer outra partida para ver quem aparece. [Claude]

**Não pode virar:** um jogo em que a piada só está no texto, um clone de Hades sem a cara da turma, ou um projeto tão grande que nunca fica pronto. [Claude]

## História

- Um canal de texto do servidor foi nukado. Nele estavam fotos e vídeos de momentos do grupo. [Vocês]
- O objetivo é chegar ao topo e recuperar o que foi perdido. [Vocês]
- Subir pelos mundos é como rolar o canal para cima, até a primeira mensagem. [Claude]
- A Lixeira é onde cai tudo que foi deletado. Tem o visual de pantanal com palafitas e lixo que o grupo pediu. [Claude]
- Cada chefe vencido devolve uma lembrança: foto ou vídeo real do grupo, de preferência do jogo daquele mapa. Ela fica guardada em uma galeria mesmo depois de morrer. [Claude]
- Morrer faz você cair de volta na Lixeira. [Claude]
- O dono do servidor não quer o canal de volta e compra traidores com cargo de moderador. [Claude]
- Todo mundo acusa o Naka da nuke, e ele jura que não foi. [Claude]
- Abertura, a noite da nuke: os 13 em seus computadores no mesmo plano, corte rápido em cada um rindo, chat lotado, silêncio de repente porque alguém apagou o chat, e todo mundo é puxado e cai na Lixeira. [Vocês]
- Depois da queda, a cutscene das telas: o grupo cai junto, a queda separa todo mundo e cada um fica preso numa tela. O guia se apresenta, só tem força para abrir uma, e as outras são levadas para longe. Por isso os amigos aparecem durante a jornada. [Vocês]
- O guia é o bot do servidor. Ele executou a nuke porque alguém mandou, foi apagado junto e ajuda por culpa. Não conta quem mandou. [Vocês]
- O apagão para tudo: a tela fica vermelha e "CANAL APAGADO" bate no meio, com som de explosão. [Vocês]
- Nas conversas o bot aparece em 3D. Cada personagem responde do seu jeito, e o botão mostra o que a resposta dá. As falas ficam em `jogo/scripts/novela.gd`. [Vocês]
- Tudo funciona com o mouse: a seleção tem "Voltar" e as cutscenes têm "Pular". [Vocês]
- A primeira escolha é secreta: silhueta com chiado, nome, arma e uma pista. Golpes e atributos aparecem depois da escolha, por 3 s. As pistas ficam em `PISTAS`, no `elenco.gd`. [Vocês]
- Configurações > Testes > Bloquear elenco esconde todo mundo de novo, com confirmação. Moedas, melhorias e partida salva ficam. [Vocês]
- Configurações > Testes > Testar chefe leva direto à luta do chefe do mundo escolhido, com um recruta e poderes sorteados. Nada é salvo. [Vocês]
- Testar chefe, Rever abertura, Rever morte e Bloquear elenco são só para teste: não aparecem no executável da turma. [Vocês]
- A cutscene liga na seleção sem corte: a câmera entra na tela do rosto do bot, passa pelo chiado e recua na parede de telas. [Claude]
- As falas da cutscene ficam em `jogo/scripts/telas.gd`. [Claude]
- Depois de cada morte, a pessoa vai ao Cache, uma ilha digital redonda flutuando no vazio. Quem chega anda reto até o bot, que é gigante e fica no fundo. De cada lado dele há um portal para tentar de novo. A barraca do mercador fica na borda esquerda, na diagonal. Toda morte tem cena: a câmera desce da luta até o corpo, ele vira partículas brilhantes e se remonta no Cache. A primeira morte é obrigatória: nada pula, e os portais só abrem depois da primeira compra. Nas seguintes, Esc pula a cena e vem a tela de fim: uma lápide com o nome da pessoa, a lista de números da partida e os botões "Ir para o lobby" e "Sair do jogo". Na primeira morte, o bot cai do céu e explica que a pessoa morreu por estar fraca: as cartas somem, mas as notas ficam e compram melhorias permanentes com o mercador. Cada personagem responde do seu jeito. Dá para rever em Configurações, em "Rever morte". Missões do bot e outros NPCs ficam para depois. O mercador é encapuzado e sem rosto, e quem ele é fica em aberto. [Vocês] Nessa conversa, a câmera mostra de frente quem fala, e o clique só avança com a fala já escrita, para quem morre clicando não pular tudo. Setas no chão levam da pessoa até a barraca, que fica marcada com "COMPRE AQUI" até a primeira visita. As setas dos portais só aparecem depois dela.

## Personagem principal

- Ao dar play, a pessoa escolhe quem quer ser. No começo todos estão bloqueados: a pessoa libera um e desbloqueia os outros jogando. [Vocês]
- Cada um tem uma passiva e uma habilidade próprias. [Vocês]
- O escolhido é o protagonista da história daquela partida. [Vocês]
- Todos têm o mesmo objetivo: recuperar o canal. Motivação individual foi descartada pelo grupo. [Vocês]
- O que muda com o protagonista são as falas e as tretas com o time. [Claude]
- O mesmo personagem serve como protagonista ou recrutado, com a mesma passiva e habilidade. [Claude]

## Caminho

Cada mapa é uma paródia de um jogo que o grupo joga, no lugar dos estados. [Vocês]
Os nomes, a ordem e o conteúdo abaixo são proposta. [Claude]

| Ordem | Mapa | Remete a | Como é | Chefe |
|---|---|---|---|---|
| Início | A Lixeira | Nenhum jogo | Pantanal, palafitas, lixo. Mapa aberto com 11 acampamentos | Caranguejão da Praia, que matou o Bampa no WoW Hardcore |
| 1 | O Descampado | WoW | Savana seca, acampamentos, missões inúteis de matar javali | O minotauro do Aboema, que te segue pelo mapa antes da luta |
| 2 | Bomba no B | Counter-Strike e Valorant | Vila de deserto, caixas, fumaça, bomba para desarmar | Um amigo deixado para trás no carrossel, com a AK47 |
| 3 | Rota do Meio | LoL e Dota | Três rotas, torres, selva e um rio que divide os dois lados | O dono do servidor, na primeira versão |
| 4 | Mundo Quadrado | Minecraft | Tudo em cubos, noite com monstros, chão que quebra | A definir |
| Fim | O Topo | O canal perdido | A primeira mensagem do canal | O dono do servidor, no jogo completo |

- **Portaria do Iuri:** passagem entre os mapas, com loja e conversa do time.

### O carrossel

O carrossel, no estilo do TFT, foi aprovado pelo grupo, que pediu para ligá-lo ao canal nukado. [Vocês]
A ligação abaixo é proposta. [Claude]

- Quando o canal foi nukado, cada amigo ficou preso dentro de uma mensagem apagada.
- Vencido o chefe, um pedaço do canal volta e 3 mensagens corrompidas giram em círculo. Cada uma mostra a silhueta do amigo e um trecho do que ele escreveu.
- Você corre e pega uma. A mensagem é restaurada, o amigo sai dela e entra no time.
- As outras duas são apagadas de novo e caem na Lixeira. Quem você deixou para trás pode voltar como chefe, cobrando por isso.

### Direitos autorais

Os mapas lembram os jogos, mas tudo é feito do zero: nome, modelo, som, música e interface. Nada é copiado ou extraído dos originais, e não usamos logos nem personagens deles. [Vocês pediram essa saída se houvesse risco]

## Decisões principais

- Roguelike de ação em tempo real, inspirado em Hades 1 e 2. [Vocês]
- Executável baixado no PC. [Vocês]
- 3D simples com câmera de cima. [Vocês]
- Cada nível é um bioma. Passou do bioma, recruta um amigo. [Vocês]
- O recrutado entra no grupo e anda com você. [Vocês]
- Amigos com treta podem se virar contra você no chefe. [Vocês]
- Feito em Godot 4, sugestão do Claude aceita pelo grupo. [Vocês]
- Para um jogador. [Claude]

## Como é uma partida

1. Você escolhe quem quer ser e controla só esse personagem. [Vocês]
2. O mapa é aberto. Você anda por onde quiser, enfrenta os acampamentos que escolher e junta 3 chaves para chegar ao chefe. [Vocês]
3. Acampamento vencido dá um baú ou uma chave. Quando é poder, alguém do time oferece 3 e você escolhe 1. No mapa 1, ainda sozinho, os poderes são do seu próprio personagem. [Claude]
4. Um dos acampamentos prende um amigo: vencido, 3 sorteados giram no carrossel e você recruta 1. [Vocês]
5. Morreu: a partida acaba e você recomeça em um mapa novo. As notas e as melhorias da loja ficam. [Vocês]

Jogo completo: 4 mapas e o Topo, terminando com time de 5 (você e 4 recrutados). [Claude]

### Mapa aberto

Troca as salas fechadas, que só abriam depois de limpar a onda. É Hades misturado com Diablo: mapa livre, com coisas espalhadas. [Vocês]

- O mapa é uma ilha grande, sorteada a cada partida, com trilhas, mato, poças e 11 acampamentos. Quanto mais longe do começo, mais difícil, do nível 1 ao 5. [Claude]
- Tipos de acampamento: 3 com chave, 1 com o amigo preso, 2 de horda e 5 de bando. [Claude]
- O acampamento dorme até alguém chegar perto ou bater em alguém de lá. Só um luta por vez. [Claude]
- Ninguém fica trancado: dá para ir embora no meio. Quem estava lutando vem atrás, e o resto espera do jeito que ficou. [Claude]
- A chave fica com um campeão. A primeira está sempre em um acampamento de nível 1, a segunda no nível 3 e a última no 4 ou no 5. [Claude]
- As três chaves abrem a ponte do norte, que leva à arena do chefe. Ela fecha atrás de quem entra. [Claude]
- Bando e horda guardam um baú com corrente: poder novo, melhorar um poder que já tem, ou vida. [Claude]
- Há também 7 baús soltos, sem guarda, com notas, marmitas ou XP. [Claude]
- Entre os acampamentos aparecem poucos bichos soltos, para o caminho não ficar vazio nem cansar. [Claude]
- Uma seta no chão aponta para a chave mais perto. O mapinha mostra as chaves, o que já foi visto e "?" no resto. [Claude]
- Só as chaves são obrigatórias. Quem explora mais chega ao chefe mais forte. [Claude]

### Novela

- O jogo conta a história em cenas de conversa, como novela ou romance simulator. [Vocês]
- Tem cena no começo, depois de alguns acampamentos, quando um amigo é recrutado e no final. As falas mudam com quem você escolheu e com as tretas do grupo. [Claude]
- Algumas respostas dão bônus pequeno: vida, carga de ult ou XP. Esc pula a cena. [Claude]
- As cenas estão em `jogo/scripts/novela.gd`. [Claude]

## Controles [Claude]

| Ação | Teclado e mouse | Controle |
|---|---|---|
| Andar | WASD | Analógico |
| Ataque | Botão esquerdo | X |
| Especial | Botão direito | Y |
| Dash | Espaço | A |
| Ult de quem você joga | R | RB |
| Ult automática de quem você joga (liga e desliga) | Q | LB |

**Dash.** É uma cambalhota, com sombras da pessoa pelo caminho. No começo é um só, e volta em 1,5 s. Depois de dois acampamentos vencidos aparece a carta **Fôlego**, igual para todos: no nível 1 o dash volta em 1 s, no 2 dá para emendar dois, no 3 ele volta de graça como descrito abaixo. [Vocês]

- Golpe até 0,35 s depois do dash bate 50% mais forte. Se ele abater alguém, devolve o dash (Fôlego 3).
- Atravessar um ataque no meio do dash dá uma câmera lenta curta e devolve o dash (Fôlego 3).
- O dash corta a espera do golpe anterior.

**Sequência de abates.** Matar sem parar acelera o time inteiro. O contador fica à direita, com uma barra de 4 segundos que enche de novo a cada acerto ou abate. Esvaziou, a contagem desce aos poucos, sem zerar de uma vez, e volta a subir no próximo abate. [Vocês] No caminho entre dois trechos e na luta do chefe ela não desce. Quando a luta acaba, desce até zero em uns 8 segundos. Repassar por um degrau na mesma sequência não dá o presente de novo.

| Abates | Aviso | Efeito |
|---|---|---|
| 10 | ESQUENTOU | +5% de velocidade, +8% de ritmo de ataque |
| 40 | FLOOD | +10% e +16% |
| 90 | SEM FREIO | +15% e +24%, puxa tudo que caiu no chão |
| 150 | NUKA! | +20% e +32%, e uma bomba em volta. A bomba repete a cada 150 |


## Menu e seleção [Vocês]

- Menu inicial com o nome do jogo, Jogar, Loja, Configurações (volume e tela cheia) e Sair do jogo.
- Seleção no estilo de jogo de luta: retratos em grade, boneco grande de um lado e ficha do outro.
- Embaixo do nome: classe (Assassino, Tanque, Mago, Suporte, Lutador, Atirador) e tipo do dano principal. Aparece antes da primeira escolha e no carrossel. [Vocês]
- A ficha tem um ícone por comando: ataque, segurar (quem tem), habilidade, ult e efeito sempre ativo. [Vocês]
- Confirmar a escolha toca uma apresentação de uns 3 segundos: a câmera mergulha na arma, passa pelo rosto, gira em volta e abre no golpe, com o nome na tela. Cada um dos 13 tem o seu movimento. Clique, Enter ou Esc pula. Na primeira escolha, a ficha revelada aparece logo depois. [Vocês pediram, Claude detalhou]
- Fundo da seleção: parede de telas com as fotos perdidas do canal, na cor de quem está escolhido. [Claude]
- O chat da abertura mistura texto, resposta, foto, GIF, áudio, enquete, reação e aviso do canal. As mensagens ficam em `jogo/scripts/mensagens.gd`. As que têm "nome" são reais, tiradas do Discord do grupo, e passam primeiro; as fotos são `cartas/chat_*.png`. [Claude]
- Fundo do menu: mensagens do grupo sobem sobre o Pantanal de noite, a bomba cai e apaga todas. [Claude]
- Nada da interface fica colado na borda da tela. [Vocês]
- O nome é **Nuka o Chat Nuka o Chat**: no menu, dois balões de chat, com uma bomba no lugar do O. [Vocês]
- Esc pausa a luta: continuar, configurações, salvar e sair, sair sem salvar. Há uma vaga de jogo salvo. [Vocês]
- Dá para salvar a qualquer hora. Quem volta aparece no último acampamento vencido, e a luta largada no meio espera com quem faltava. Perder ou vencer apaga o jogo salvo. [Claude]
- Bonecos em estilo talhado: faces planas, quina chanfrada e tronco numa peça só. [Claude]

## Os recrutados [Claude]

- Seguem você, atacam sozinhos o inimigo mais próximo e desviam mal de propósito.
- Todos usam a mesma inteligência. O que muda é a distância de luta, o ataque e o golpe especial.
- Cada personagem tem uma habilidade (botão direito, recarrega com o tempo) e uma ult (carrega com dano). A ult é a mesma jogando ou recrutado. [Vocês]
- A ult carrega com o dano que o time causa (2600), e não com o tempo. O dano da própria ult não conta.
- Com a barra cheia, você mira e aperta R: a animação aparece e a ult sai. Cada ult se joga de um jeito diferente. [Vocês] Os recrutados soltam a deles sozinhos, sem animação, no maior grupo de inimigos. [Vocês]
- Os poderes de habilidade melhoram a ult quando o dono é recrutado.

| Recrutado | Ult | Efeito |
|---|---|---|
| Iuri | Drain Gang | Joga a foice: um redemoinho puxa e corta por 2,4 s e prende no fim. Ele segue lutando |
| Bampa | Voadora | Atravessa a luta em linha reta e dá escudo ao time |
| Dantas | Nerf | Todos em volta levam 50% a mais de dano, e o martelo do juiz cai nos 12 mais fortes |
| Aboema | Show ao vivo | Toca andando por 4 s: cada acorde alcança mais longe e cura o time |
| Junin | Entrada triunfal | Some no céu e cai com o osso gigante: cratera, empurrão e trava |
| Crusi | Integral | Duas curvas saem da calculadora, ferem tudo entre elas e terminam em "= 42!" |
| Zurui | Textão | Grita em linha reta por 2,6 s e empurra |
| Markin | Corre na pista | Dá voltas de moto e termina com o cavalo atropelado |
| Naka | Nuka o Chat | Uma bomba cai na mira e deixa veneno no chão |
| Ítalos | Time completo | Seis bolas soltam seis criaturas que lutam sozinhas |
| Gian | Nuvem de morango | Nuvem que fere e hipnotiza por 5 s |
| Nico | Obra-prima | Três pinceladas em volta: vermelha queima, azul esfria, amarela cura |
| Kaik | Turno dobrado | Murros em toda a volta por 2 s e um golpe final |

## Inimigos da Lixeira

Bichos do Pantanal que a nuke deixou malucos. O grupo pediu mais bichos, com sentido, uns atirando e outros corpo a corpo. [Vocês] Os tipos e números são proposta. [Claude]

| Bicho | Como ataca |
|---|---|
| Siri | Corpo a corpo, em bando |
| Piranha | Dá o bote de longe |
| Mosquito | Voa e atira |
| Sapo | Atira três de uma vez |
| Jacaré | Pesado, investe |

- Até 72 vivos ao mesmo tempo. O scroll do mouse aproxima e afasta a câmera.
- **Campeões:** o sapo pula e solta um anel de tiros, o mosquito gira uma espiral, o jacaré emenda três botes.

**Dificuldade.** Vale o que for maior: o nível do lugar ou quantos acampamentos já foram vencidos. O bicho comum não morre em um golpe leve do Iuri no começo. Cada grau multiplica a vida por 1,2 e deixa os bichos 5% mais rápidos. No sexto, eles têm 2,5 vezes a vida do primeiro. [Claude]

**Tamanho da luta.** Um acampamento tem 66 bichos mais 16 por nível, e a horda tem 60% a mais. Eles chegam em grupos, cada vez maiores. Em partidas simuladas indo direto às chaves, o chefe apareceu perto dos 6 minutos, no nível 5. [Claude]

**Cascudo.** Versão maior de qualquer bicho, com anel laranja no chão: o triplo da vida, 30% mais dano e quatro vezes a XP. Não aparece no primeiro acampamento. Depois, a chance é de 3,5% vezes o grau de dificuldade.


### Caranguejão da Praia

- A luta nunca para e nunca escreve o que fazer. A mecânica se explica por luz, cor, som e câmera. [Vocês]
- As mecânicas são obrigatórias: não dá para vencer só batendo. [Vocês]
- Todo chefe tem cutscene ao morrer. Chefe com segunda fase também tem cutscene na troca. O caranguejo tem uma fase só. [Vocês]
- Com pinça inteira, o casco não deixa passar dano nenhum: sai faísca e as pinças acendem. Cada pinça tem uma barra de vida discreta em cima. Quebrou as duas, ele tomba por 6 segundos e leva mais. Depois elas crescem de novo.
- Círculo vermelho no chão: saia. Faixa vermelha: ele vai investir.
- Maré alta, com 70% e com 35% da vida: ele mergulha e ninguém bate em ninguém, só os bichos atacam, e chegam mais 10. O lugar verde nasce longe dele. A água sobe por 8 segundos até a onda estourar. Quem fica fora perde 80% da vida máxima, e armadura não ajuda. Depois ele volta para a luta.
- Com o Bampa no time, os dois trocam provocações e o Bampa treme: anda 12% mais devagar por 5 segundos. É só piada. O Bampa não é obrigatório: sem ele a luta é a mesma, com falas próprias.
- A vida de quem você controla aparece também em cima da cabeça: verde, amarela, e vermelha piscando no fim. [Vocês pediram; o formato é do Claude]

**Morte em cena** (`scripts/morte_do_chefe.gd`, cerca de 23 segundos, dá para pular): ele cai de casco no chão e pede desculpa pelo hardcore. O Bampa chega, fala e dá o último golpe. Sem o Bampa no time, quem você joga bate, com fala própria. O casco racha em luz, a câmera gira e ele explode nas fotos e mensagens que tinha engolido. No fim, cacos de vidro voam e encaixam na foto do ícone do Pantanal. Cada chefe devolve um pedaço, 5 no total, e o que foi recuperado fica salvo. [Vocês] A foto atual (`foto_pantanal.png`) é provisória. Transformar a mensagem dourada no próximo recruta espera o segundo mapa existir.

## Drops e nível

A ideia é de vocês. [Vocês] Os detalhes são proposta. [Claude]

- Cada inimigo morto deixa um pedaço de mensagem apagada, que vale XP. Às vezes deixa uma marmita, que cura.
- Chegou perto, o item voa até você. Quando o acampamento é vencido, o que sobrou vem sozinho.
- Encheu a barra, o jogo pausa e alguém do time oferece 3 poderes, no meio da luta.
- O nível vale só para a partida. Morreu, zera.
- Alguns inimigos deixam notas, o dinheiro da loja. O campeão deixa 10 e o chefe deixa 50.
- O prêmio do baú vem além das cartas de nível.
- Causam menos dano que você, para a luta continuar sendo sua.
- Se caírem, levantam quando o acampamento é vencido, com 30% da vida.
- Soltam falas curtas durante a luta e conversam entre si entre as lutas.
- Contorno colorido em cada um, para a tela não virar bagunça.

## Loja

Melhorias permanentes compradas com notas no menu, no estilo do Vampire Survivors. [Vocês] Valores e regras são proposta. [Claude]

- As melhorias valem para qualquer personagem, para ninguém perder progresso ao trocar de boneco.
- A partida começa mais difícil, para a loja fazer falta.
- O preço base sobe um tanto igual a cada nível: 30, 60, 90.
- O saldo é o maior número da tela, numa placa dourada. Cada melhoria mostra o preço: verde dá para comprar, vermelho ainda não. [Vocês pediram clareza; o formato é do Claude]
- "Desfazer compras" devolve o que foi gasto menos uma taxa. [Vocês] A taxa é de 20%. [Claude]
- Vida, dano e os outros atributos valem a partir da próxima partida nova, não da partida salva.

| Melhoria | Por nível | Níveis | Preço base |
|---|---|---|---|
| Vida | +10% | 5 | 30 |
| Dano | +8% | 5 | 35 |
| Armadura | -1 de dano por golpe | 3 | 40 |
| Recuperação | +6 de vida por minuto | 5 | 30 |
| Recarga | habilidade e ult 5% mais cedo | 3 | 40 |
| Área | +5% de alcance | 3 | 35 |
| Ritmo | +5% de velocidade de ataque | 3 | 35 |
| Duração | habilidades duram +0,5 s | 3 | 30 |
| Correria | +5% de velocidade para andar | 3 | 30 |
| Ímã | +30% de alcance de coleta | 5 | 15 |
| Sorte | +20% de chance de nota e marmita | 3 | 30 |
| Experiência | +8% | 5 | 25 |
| Dinheiro | +20% | 5 | 20 |
| Maldição | +10% de inimigos e da vida deles | 5 | 25 |
| Segunda chance | volta uma vez com 50% da vida | 1 | 200 |
| Trocar cartas | +1 troca por oferta | 3 | 40 |
| Banir carta | 1 carta por partida | 3 | 25 |
| Banguela | 4% dos inimigos não dão dano | 3 | 35 |

## Treta e traição

A ideia é de vocês. O funcionamento abaixo é proposta. [Claude]

- Cada dupla com treta no time tem uma barra de clima, de 0 a 100. Vale também entre você e um recrutado.
- A barra sobe 5 por sala e mais 15 quando você aceita poder de um dos dois.
- Alguns eventos entre salas deixam você tomar partido ou acalmar os dois.
- Em 60, aparece o aviso de "clima pesado" e as falas ficam atravessadas.
- Se chegar a 100, a traição acontece no próximo chefe.
- Trai quem tiver menos poderes aceitos por você. Empate é sorteado. Se a treta for com o seu personagem, o recrutado trai.
- O traidor sai do time no meio da luta, leva os poderes dele e luta ao lado do chefe.
- Derrotou o traidor: ele volta ao time com metade da vida, os poderes voltam e a barra zera.
- Só uma traição por chefe.

## Primeira versão

Seis personagens, escolhidos porque juntos já têm 5 tretas e 1 dupla:

| Personagem | Passiva | Habilidade | Defeito |
|---|---|---|---|
| Iuri | Aguenta: parte do dano recebido vira escudo | Porteiro: barra os inimigos por alguns segundos | Às vezes a habilidade se repete no lugar errado |
| Bampa | Leal: o clima ruim sobe mais devagar com ele | Topa tudo: dobra o dano do time e a dificuldade da sala | Gasta parte do seu ouro |
| Zurui | Teimoso: mais dano a cada golpe seguido no mesmo alvo | Ditador: silencia os inimigos | Como recrutado, pode sumir por uma sala. Como protagonista, a habilidade às vezes demora mais para voltar |
| Dantas | Patch notes: melhora um poder a cada mapa | Advogado: anula a próxima penalidade | O mesmo patch enfraquece outro poder |
| Crusi | Cálculo: cada terceiro golpe é crítico | Fumaça: deixa os inimigos lentos | A fumaça atrapalha a sua visão |
| Naka | Contatos: chance de chamar reforço ao entrar na sala | Nuke: limpa a sala. Em chefe, só causa dano alto | A nuke também acerta você |

### Armas

Cada personagem usa uma arma específica, para diferenciar as builds. [Vocês]
Cada personagem ataca de um jeito. O combo de 3 golpes fica só com o Bampa. [Vocês]
A lista de armas é do grupo. [Vocês] O jeito de jogar é proposta. [Claude]

| Personagem | Arma | Jeito de jogar |
|---|---|---|
| Iuri | Foice | Clique corta. Segurar e soltar gira a foice e puxa os inimigos |
| Bampa | Espada e escudo | Combo de 3, e o terceiro é uma escudada. O escudo corta o dano de frente |
| Dantas | Livro de patch notes | De longe. Metralha 8 páginas, joga o livro e só volta a atirar quando ele retorna |
| Aboema | Guitarra elétrica | Ritmo. Clicar no tempo sobe o volume até 3 e aumenta a onda. No máximo, cura o time |
| Crusi | Calculadora | Atira números na sequência 1, 1, 2, 3, 5. O 5 é o mais forte e atravessa |
| Zurui | Microfone | Reclama em cone. Cada golpe seguido alcança mais e dói mais, até 5 |
| Junin | Osso grande de dinossauro | Cada clique é um pulo até a mira, com pancada em volta. O dash cancela. Fica mais forte com menos vida, até alguém chamar de Jorge |
| Markin | Espátula de hambúrguer | Alterna chapada de perto e hambúrguer atirado. A cada 15 acertos, cura o time |
| Naka | Ficha de aposta | Cada ficha sorteia de 1 a 6. O 6 dói três vezes mais e pode virar uma nukinha |
| Ítalos | Pokébola, com visual próprio | A bola vai, volta e captura inimigo comum com até 15% da vida. Só joga de novo com ela na mão |
| Gian | Fumaça do vape. Para recarregar, puxa de novo | Dez baforadas que atravessam, depois precisa puxar |
| Nico | Pincel maior que ela | Reveza três tintas: vermelha queima, azul esfria, amarela cura |
| Kaik | Murros | Murros cada vez mais rápidos. O sétimo é um gancho forte |

### Balanço

Quem é forte em uma coisa é fraco em outra. [Vocês] Os números vêm de lutas simuladas no formato antigo de salas, nas salas 1 e 3, sem cartas nem loja. [Claude]

| Personagem | Forte | Fraco |
|---|---|---|
| Iuri | Dano alto e em área | Pouca vida (80) |
| Bampa | Mais vida (125) e escudo de frente | Um dos menores danos |
| Dantas | Longe do perigo | Pouca vida (80), ult demora 40% mais e precisa buscar o livro |
| Aboema | Cura o time e ondas largas | Depende de acertar o compasso; errar desce um nível do volume |
| Junin | Pancada mais pesada, cresce ferido | Pouca vida e fica exposto no pulo |
| Crusi | Alcance | Dano médio |
| Zurui | Dano cresce com golpes seguidos | Vida abaixo da média, precisa ficar perto |
| Markin | Vida alta e cura | O menor dano |
| Naka | Vida alta e picos de dano | Depende da sorte e é quem mais apanha |
| Ítalos | Vida alta e captura | Desarmado enquanto a bola não volta |
| Gian | Atravessa grupos | Precisa parar para recarregar |
| Nico | Cura e escudo para o time | Dano médio e precisa ficar perto |
| Kaik | Muito dano colado no alvo | O menor alcance |

Gian é o Jewan das fichas: a arma é o pod que ele vive pedindo dinheiro para comprar. [Claude, suposição]
Com arma própria, a Nico passa a ser personagem jogável. [Claude, suposição]
Ordem de produção: Iuri, Bampa, Dantas e, por último, Aboema. [Vocês]

**Builds:** cada personagem tem 13 poderes. Dois mudam a habilidade; os outros mudam a arma, são passivos ou ajudam o time. São 169 cartas: 52 de defesa, 63 de dano físico e 54 de dano mágico. [Claude]

**Fusões:** uma carta no nível 3, mais outra carta certa em qualquer nível, libera um poder novo. [Vocês] São duas por personagem, 26 no total. As dos oito novos estão em `jogo/scripts/elenco.gd`. A fusão liberada vem primeiro na próxima oferta daquele personagem. Fusão não tem penalidade. [Vocês]

| Personagem | Fusão | Nível 3 de | Mais | Efeito |
|---|---|---|---|---|
| Iuri | Redemoinho de fogo | Foice em brasa | Foice afiada | O giro no máximo deixa o chão em chamas [Vocês] |
| Iuri | Frio de Estocolmo | Playlist de nicho | Foice de guarda | As foices girando congelam |
| Bampa | Churrascão | Churrasco | Escudada | O terceiro golpe deixa o chão em chamas |
| Bampa | Intoxicação alimentar | Marmita azeda | Escudo de prego | Levou dano, solta nuvem de veneno |
| Dantas | Processo congelado | Café gelado | Página extra | O livro congela por onde passa |
| Dantas | Trânsito em julgado | Processo em cadeia | Cláusula pesada | O raio pega 6 bichos e os deixa frágeis |
| Aboema | Toque da boiada | Canção hipnótica | Volume no 11 | O acorde no volume 3 hipnotiza todos |
| Aboema | Beijo gelado | Suga-alma | Sede de vampiro | O abate congela em volta e cura mais 2 |
| Junin | Meteoro | Brasa pré-histórica | Cratera | A pancada deixa o chão em chamas |
| Junin | Fóssil radioativo | Osso mofado | Extinção | O veneno passa para os outros quando o bicho morre |

**Status:** [Vocês] pediram, os números são proposta. [Claude] Cada um aparece como ícone em cima do bicho.

- **Fogo:** dano por segundo, por 3 s.
- **Veneno:** dano menor, mas acumula até 5 doses, por 4 s.
- **Gelo:** o frio atrasa e, quando enche, congela por 1,2 s. Depois, 2,5 s sem pegar frio.
- **Hipnose:** por 3 s o bicho ataca os outros bichos.
- Campeão fica metade do tempo. O chefe não congela nem é hipnotizado.

**Efeitos da segunda leva:** golpe com dano dobrado, eliminar bicho fraco, arma girando em volta, raio, explosão no abate, brasa, lentidão, espinhos, esquiva que machuca, chance de não levar o golpe, escudo ao entrar no mapa e dano extra com pouca vida. Os nomes saem das fichas do grupo. [Claude]

- **Tretas:** Iuri e Bampa, Zurui e Bampa (AK47), Dantas e Zurui (WoW), Crusi e Bampa, Crusi e Dantas (faculdade).
- **Dupla:** Iuri e Zurui, mesma escola, com um poder combinado.
- **Poderes:** 6 por personagem, 36 no total.
- **Mapas:** Lixeira como início, depois O Descampado, Bomba no B e Rota do Meio, com 7 salas e chefe em cada.
- **Chefe do Descampado:** o minotauro do Aboema. O cavalo do Markin aparece como minichefe.
- **Chefe de Bomba no B:** um amigo que você deixou para trás no carrossel, com a AK47.
- **Chefe da Rota do Meio:** o dono do servidor, Zurui. Se ele estiver no seu time, outro amigo assume o cargo. No jogo completo, essa luta vai para o Topo e a Rota ganha outro chefe.
- **Lembranças:** 3 no começo, uma por chefe. As fotos e os vídeos são enviados pela turma.
- **Inimigos:** 5 tipos por bioma.
- **Vitals:** aparece em uma sala, dá um bônus pequeno e some no meio da frase.
- **Salvamento:** recorde, configurações e a galeria de lembranças.

## Depois da primeira versão

- Markin, Jewan, Ítalos e Kaik entram em grupos pequenos.
- Cassino: apostar as notas da loja. A turma ainda vai definir como funciona. Só com dinheiro do jogo, nunca dinheiro de verdade. [Vocês]
- Mundo Quadrado e O Topo. A Hamburgueria do Markin e a USP entram como sala ou evento.
- A luta pela Nico: você escolhe Iuri ou Kaik, e o outro vira o chefe. A Nico desenha melhorias para os dois lados.

## Fora do plano

- Multiplayer, celular e venda do jogo.

## Visual e som [Claude]

- Bonecos 3D simples feitos no Blender, com um esqueleto e um conjunto de animações para todos.
- Cada um é reconhecido por cabelo, corpo, roupa e arma.
- O cabelo é um volume só, com mechas grossas esculpidas, uma faixa de luz e a barra desenhada pelo corte de cada um. O comprido balança com o corpo. [Pedido de vocês]
- O contador de abates treme a partir de 25, pega fogo animado a partir de 50 e vira arco-íris a partir de 100. [Vocês]
- **Trilha:** "Bury the Light" (Devil May Cry 5), só no combo. Tem direito autoral: trocar antes de publicar o jogo. Entra bem baixa em 10 abates, já num trecho pesado, sobe junto com a contagem até o volume cheio em 150 e desce com ela até sumir. [Vocês]
- **Antes de publicar em qualquer lugar:** conferir as músicas. Se alguma de terceiros tiver entrado no lugar da original, trocar ou licenciar. [Vocês pediram o lembrete]
- Cada arma tem o próprio som de batida, em três variações para não enjoar. Golpe pesado ganha um grave, crítico ganha um brilho e inimigo que morre estoura. [Pedido de vocês]
- Golpe tem preparo, passo à frente e volta. Quem apanha amassa e inclina para trás. [Pedido de vocês]
- Estilo pixel retrô: tela em pixels finos, poucas cores e contorno escuro. Substitui o traço de nanquim. O pixel tem metade do tamanho da imagem de estudo. [Vocês]
- Iuri, Bampa, Dantas e Aboema foram modelados a partir de fotos deles. Crusi, Zurui, Naka, Ítalos, Gian e Nico também. Junin foi feito pela descrição; Markin e Kaik foram inventados, com autorização do grupo. Vitals só aparece no chat.
- Retrato desenhado ao lado das falas.
- Falas em texto. Áudios gravados pela turma podem entrar depois.
- Sem música com direitos autorais dentro do jogo.

## Humor

- Sexual e humor negro liberados pelo grupo. [Vocês]
- A piada sexual fica em fala, texto e duplo sentido, sem cena ou imagem sexual. Raça e sexualidade não viram o motivo da piada. [Claude]

## Jeitos de construir que consideramos

| Jeito | Prós e contras | Resultado |
|---|---|---|
| Godot, 3D simples | Gratuito, gera `.exe`, as animações servem para todos. Acabamento mais simples | **Escolhido pelo grupo** |
| Godot, pixel art 2D | Muito charme e leve. Cada personagem precisa de desenhos próprios em várias direções | Descartado |
| Unity, 3D | Muito material pronto. Mais pesado, sem vantagem neste tamanho | Descartado |

Sobre os recrutados, a opção de só darem poderes foi descartada pelo grupo. Eles andam e lutam com você.

## Ordem de construção [Claude]

1. Sala de teste com o combate básico. **Feito e aprovado pelo grupo em 24/12/2026.**
2. Iuri, Bampa, Dantas e Aboema com armas, modelos próprios e som. Tela de escolha, sala maior com portas e upgrade, e um dos outros entra como recrutado. Depois do teste: ataques diferentes, ult dos recrutados, drops e nível.
3. Poderes, treta e traição com os dois, e um chefe.
4. Os outros personagens e os 3 mapas. **Os 13 personagens estão prontos para teste em 25/12/2026.**
5. Falas, retratos e o executável para a turma.

O acabamento anda junto com cada passo, em vez de ficar para o final. O grupo achou a primeira sala boa como começo, mas simples demais.

## Decisões do construtor

Números de vida, dano e recarga, formato das salas, efeitos visuais e organização do código.

## O que ainda falta da turma

Nada disto impede o começo:

- As histórias por trás de AK47 e WoW, para escrever as falas de treta.
- 3 fotos ou vídeos de momentos do grupo, para as primeiras lembranças.
