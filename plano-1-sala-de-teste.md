# Sala de teste: plano de implementação

> **Para quem executa:** SUB-SKILL OBRIGATÓRIA: `superpowers:executing-plans` ou `superpowers:subagent-driven-development`, tarefa por tarefa.

**Objetivo:** uma sala jogável na Lixeira para descobrir se andar, bater e dar dash é gostoso.

**Arquitetura:** projeto Godot em `jogo/`. A vida é um componente reutilizado por jogador e inimigo. Os números ficam exportados no topo de cada script, para ajustar rápido depois do teste da turma.

**Tecnologia:** Godot 4.8, GDScript, sem complementos.

**Spec:** `design-do-jogo.md`, passo 1 da ordem de construção.

## Regras gerais

- 3D simples com câmera de cima. Nesta etapa, os bonecos são formas simples. Os modelos do Blender vêm depois.
- WASD anda, botão esquerdo ataca, botão direito usa o especial, Espaço dá dash. No controle: analógico, X, Y e A.
- Um personagem e um tipo de inimigo. Sem escolha de personagem, recrutas, poderes ou treta nesta etapa.
- Textos na tela em português. Nada copiado de outros jogos.
- Testes em `jogo/testes/testes.gd` (`extends SceneTree`), com `assert_eq(nome, recebido, esperado)` e saída com código 1 se algo falhar.
- Comando de teste: `<godot> --headless --path jogo --script res://testes/testes.gd`. Esperado: `0 falhas`.
- Cada tarefa começa pelo teste falhando e termina com todos passando.

## Foco da revisão

1. Bater ou receber dano depois de morto: a vida fica em 0 e `morreu` dispara uma vez (Tarefa 1).
2. Andar na diagonal: mesma velocidade que andar reto (Tarefa 2).
3. Dash contra a parede: não atravessa nem trava (Tarefa 2).
4. Um ataque atingir o mesmo inimigo várias vezes: só conta uma (Tarefa 3).
5. Morrer durante um dash ou ataque: a sala recomeça limpa (Tarefa 4).

---

### Tarefa 1: Projeto e vida

**Arquivos:** criar `jogo/project.godot`, `jogo/scripts/vida.gd`, `jogo/testes/testes.gd`

**Produz:** `class_name Vida extends Node`; `@export var maxima := 100`; `var atual: int`; `var invulneravel := false`; `func ferir(dano: int) -> bool`, que retorna se causou dano; sinais `mudou(atual: int, maxima: int)` e `morreu`.

- [ ] Testes: `ferir(30)` com 100 deixa 70. `ferir(500)` deixa 0. Ferir de novo retorna `false`, e `morreu` disparou 1 vez. Com `invulneravel = true`, `ferir(10)` retorna `false` e a vida não muda.
- [ ] Rodar e ver falhar. Implementar. Rodar e ver passar.
- [ ] Registrar as ações `cima`, `baixo`, `esquerda`, `direita`, `ataque`, `especial` e `dash` em `project.godot`, com teclado, mouse e controle.

### Tarefa 2: Andar, dash e sala

**Arquivos:** criar `jogo/scripts/jogador.gd`, `jogo/cenas/jogador.tscn`, `jogo/cenas/sala.tscn`

**Consome:** `Vida`.
**Produz:** `class_name Jogador extends CharacterBody3D`; `func velocidade_para(entrada: Vector2) -> Vector3`; `func iniciar_dash(direcao: Vector3) -> bool`. Exportados: `velocidade := 7.0`, `velocidade_dash := 22.0`, `duracao_dash := 0.18`, `recarga_dash := 0.6`.

- [ ] Testes: `velocidade_para(Vector2(1, 1)).length()` é 7.0. `iniciar_dash` retorna `true`, e chamado logo depois retorna `false`. Durante o dash, `vida.invulneravel` é `true`, e depois volta a `false`. Dash contra a parede da sala termina com o jogador dentro dela.
- [ ] Implementar. O jogador olha para o mouse. No controle, olha para onde anda.
- [ ] Sala de 24 por 18 metros com palafitas de madeira, água verde em volta, lixo espalhado e paredes invisíveis. Câmera fixa em ângulo de 55 graus que segue o jogador com suavidade.

### Tarefa 3: Ataque, especial e inimigo

**Arquivos:** criar `jogo/scripts/golpe.gd`, `jogo/scripts/inimigo.gd`, `jogo/cenas/inimigo.tscn`. Modificar `jogo/scripts/jogador.gd`

**Consome:** `Vida.ferir`, `Jogador`.
**Produz:** `class_name Golpe extends Area3D` com `func ativar(dano: int, duracao: float) -> void`; `class_name Inimigo extends CharacterBody3D` com `var alvo: Node3D` e `func empurrar(forca: Vector3) -> void`.

- [ ] Testes: um `ativar(20, 0.15)` sobre um inimigo de 60 de vida deixa 40, mesmo após vários quadros. Um segundo `ativar` deixa 20. Inimigo com `alvo` distante se aproxima. Inimigo morto sai da cena.
- [ ] Ataque: sequência de 3 golpes com dano 20, 20 e 35. O terceiro empurra mais.
- [ ] Especial: golpe em volta do jogador, dano 40, recarga de 4 segundos.
- [ ] Inimigo "saco de lixo": 60 de vida, velocidade 3.5. Para, avisa por 0.5 segundo piscando em vermelho e então ataca com dano 10.
- [ ] Impacto: pausa de 0.05 segundo, tremor curto da câmera, inimigo pisca em branco e solta partículas.

### Tarefa 4: Rodada completa e tela

**Arquivos:** criar `jogo/scripts/sala.gd`, `jogo/scripts/interface.gd`. Modificar `jogo/cenas/sala.tscn`

**Consome:** `Vida.mudou`, `Vida.morreu`, `Inimigo.alvo`.
**Produz:** `func iniciar_onda(numero: int) -> void`; `var inimigos_vivos: int`.

- [ ] Testes: a onda 1 cria 3 inimigos, a 2 cria 5 e a 3 cria 7. Com `inimigos_vivos` em 0, a próxima começa. Matar o jogador durante um dash e recomeçar deixa vida 100, onda 1 e nenhum inimigo antigo.
- [ ] Tela: barra de vida, recarga do dash e do especial, número da onda.
- [ ] Vitória após a onda 3: "Sala limpa!". Morte: "Mensagem apagada. Você caiu na Lixeira." Ataque ou `R` recomeça.

### Tarefa 5: Conferência no jogo aberto

- [ ] Rodar todos os testes: `0 falhas`.
- [ ] Abrir o jogo, jogar as 3 ondas, morrer uma vez e recomeçar. Conferir por captura de tela que tudo aparece e que não há erro no console.
- [ ] A turma joga e responde: o golpe tem peso? O dash salva? Dá vontade de jogar outra?

Só depois do sim da turma começa o passo 2 do design: escolha de personagem e primeiro recruta.
