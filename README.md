# VINGANÇA DO PATO 🦆🔫

> *A temporada de caça acabou... pra eles!*

Mini-game **shoot 'em up vertical** feito em **Godot 4.8** para a Atividade Complementar de Jogos Digitais.

É uma sátira dos jogos clássicos de caça ao pato, só que com os papéis invertidos. Você é um pato-real de bandana vermelha com uma metralhadora presa ao ombro. Seus inimigos são caçadores caricatos, de narigão vermelho e bigodão, que invadiram o brejo.

## A experiência

**"Ser a caça que virou caçador"**: o pato só sobrevive aproveitando o caos e se arriscando.

- **Humor:** os caçadores somem num *POOF* de desenho animado e o boné sai voando. Eles gritam frases como "ERA SÓ HOBBY!", "CHAMA O IBAMA!" e "VOU PROCESSAR!". O especial é um grasnado gigante, a trilha é uma polca e a tela de derrota diz "PATO COM LARANJA...".
- **Tensão:** um tiro e o pato vira assado. A cada "dia da temporada de caça" (a cada 25 s) aparecem mais caçadores, mais rápidos e mais agressivos.
- **Ganância:** o pão cai dos caçadores derrotados e some pela parte de baixo da tela. Para pegar o pão e subir o multiplicador, o pato precisa voar perto dos inimigos.
- **Poupar recurso:** o QUÁÁÁ-BOOM salva sua vida, mas zera o multiplicador. A dúvida entre usar agora ou segurar é o coração do jogo.

## Controles

| Ação | Teclado | Controle |
|---|---|---|
| Mover | Setas / WASD | Analógico / D-pad |
| Atirar (segure) | Z / J / Espaço | A |
| Rasante (esquiva) | C / K / Shift | B |
| QUÁÁÁ-BOOM (especial) | X / L | X / Y |
| Pausa | Esc / P | Start |

## Como cada requisito foi atendido

| Requisito | Implementação | Onde |
|---|---|---|
| **Personagem com ≥ 3 ações** | Mover em 8 direções, atirar, rasante (dash invencível que "engole" chumbinho e dá Fúria) e QUÁÁÁ-BOOM | [player.gd](scripts/game/player.gd) |
| **Animações** (pato ≥ 2, inimigo ≥ 1) | Pato: `fly` (bater de asas, 4 quadros), `bank_left` e `bank_right`. Caçador de Balão: 4 quadros. Caçador a Jato: 2 quadros. Dirigível: `fly` e `charge`. Também: nuvem *poof* (8 quadros), pão girando e itens piscando | [sprite_lib.gd](scripts/sprite_lib.gd) |
| **Inimigos (≥ 1 tipo)** | **Caçador de Balão** (zigue-zague, atira mirando), **Caçador a Jato** (IA, investidas), **Dirigível do Chefão** (resistente, leques e anéis de tiros) | [scripts/game/](scripts/game/) |
| **Morte e reinício do personagem** | Ao ser atingido sem capacete, o pato explode em penas, a câmera fica lenta e aparece o Game Over. "Jogar de novo" recarrega a cena do zero, no estado inicial | [world.gd](scripts/game/world.gd) `_on_player_died` |
| **Morte e respawn do inimigo** | Tiro nos inimigos → *POOF*, boné voando, pontos e pão. O Spawner repõe continuamente os inimigos derrotados ou que saíram da tela | [enemy.gd](scripts/game/enemy.gd), [spawner.gd](scripts/game/spawner.gd) |
| **Dificuldade gradativa** | O nível sobe continuamente (`1 + tempo/25`). Isso aumenta a frequência e a velocidade dos inimigos e a velocidade e densidade dos tiros. No nível 2 os balões começam a atirar, chegam formações em V e entra o Caçador a Jato. No nível 3 entra o Dirigível. Cada novo dia é anunciado com uma faixa cômica | [spawner.gd](scripts/game/spawner.gd) |
| **Menus** | Menu de entrada (Jogar / Como jogar / Sair), Pausa (Continuar / Recomeçar / Menu) e Game Over (pontos, recorde, estatísticas) | [scripts/ui/](scripts/ui/) |
| **Câmera especial E inimigo inteligente** | **Câmera:** segue o pato na horizontal com suavização e antecipação, porque o mundo é mais largo que a tela. Também tem tremor por "trauma" e zoom-punch no especial. **IA do Caçador a Jato:** máquina de estados com *steering behaviors* (arrive, separação entre caçadores, desvio dos tiros do pato) e mira por interceptação, que prevê onde o pato vai estar | [game_camera.gd](scripts/game/game_camera.gd), [jetpack.gd](scripts/game/jetpack.gd) |
| **Ação especial com vantagem e punição** | **QUÁÁÁ-BOOM:** destrói todos os caçadores e tiros da tela. Em troca, gasta 50% da Fúria, **zera o multiplicador**, e quem é derrotado assim rende só 25% dos pontos e **não solta pão** | [world.gd](scripts/game/world.gd) `_on_pulse` |
| **Sistema de recompensas** | **Pão:** +pontos, +0.1 no multiplicador (até x8) e +Fúria. **Caixa de munição:** metralhadora até o nível 4, depois vira bônus de 1000 × multiplicador. **Capacete:** aguenta um tiro. O rasante pelos chumbinhos ("NHAC!") recompensa a habilidade. Recorde salvo em disco | [pickup.gd](scripts/game/pickup.gd), [world.gd](scripts/game/world.gd) |
| **Tilemap** | Brejo com `TileMapLayer` (lago, margens onduladas, juncos, vitórias-régias, patos de isca e cartuchos vazios), repetido infinitamente com `Parallax2D`. Nuvens em camada mais rápida dão profundidade | [background.gd](scripts/game/background.gd) |

## Assets

Todos os sprites (pixel art) e sons (efeitos e música) são **originais e gerados por código** em [tools/generate_assets.py](tools/generate_assets.py), com Python + Pillow. Nenhum asset de terceiros foi usado. Para regenerar:

```
pip install pillow
python tools/generate_assets.py
```

## Estrutura

```
scenes/            cenas (.tscn): menu, jogo, jogador, inimigos, projéteis, itens
scripts/autoload/  Game: controles, recorde, áudio, troca de cenas
scripts/game/      jogador, inimigos, spawner, câmera, cenário, regras da partida
scripts/ui/        HUD, menus, tema visual
scripts/fx/        efeitos: poof, textos flutuantes, onda de choque, penas/boné
assets/            sprites e áudio gerados
tools/             gerador de assets
```

## Exportar para Web

1. No Godot 4.8: **Editor → Gerenciar Modelos de Exportação → Baixar e Instalar**.
2. **Projeto → Exportar → Web → Exportar Projeto**. O preset já aponta para `build/web/index.html`, sem threads, então funciona no GitHub Pages e no itch.io.
3. Publique a pasta `build/web/`.

Para gravar uma demonstração sem jogar, rode com `-- --autoplay`: o pato voa, atira e não morre.
