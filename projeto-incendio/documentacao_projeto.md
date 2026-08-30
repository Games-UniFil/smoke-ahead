# 🔥 SMOKE AHEAD — Documentação Completa do Projeto

> **Engine:** Godot 4.6 · **Linguagem:** GDScript · **Plataforma:** PC / Web (Mouse)  
> **Gênero:** Arcade / Casual — Estilo *Whack-a-Mole*

---

## Índice

1. [Visão Geral do Projeto](#1-visão-geral-do-projeto)
2. [Processo de Criação](#2-processo-de-criação)
3. [Arquitetura do Projeto](#3-arquitetura-do-projeto)
4. [Diagrama de Cenas (Scene Tree)](#4-diagrama-de-cenas-scene-tree)
5. [Diagrama de Fluxo de Telas](#5-diagrama-de-fluxo-de-telas)
6. [Diagrama de Classes / Scripts](#6-diagrama-de-classes--scripts)
7. [Diagrama de Sequência — Loop Principal](#7-diagrama-de-sequência--loop-principal)
8. [Sistema de Dificuldade](#8-sistema-de-dificuldade)
9. [Estrutura de Arquivos](#9-estrutura-de-arquivos)
10. [Assets Utilizados](#10-assets-utilizados)
11. [Mecânicas Implementadas](#11-mecânicas-implementadas)
12. [Decisões Técnicas](#12-decisões-técnicas)

---

## 1. Visão Geral do Projeto

**Smoke Ahead** é um jogo de arcade casual no estilo *Whack-a-Mole* com temática de prevenção a incêndios florestais. O jogador deve clicar sobre focos de incêndio que surgem aleatoriamente no cenário para apagá-los, antes que o tempo de cada foco expire.

| Atributo | Valor |
|---|---|
| Nome | Smoke Ahead |
| Motor | Godot Engine 4.6 |
| Linguagem | GDScript |
| Plataforma | PC / Web |
| Controle | Mouse (ponto e clique) |
| Público-alvo | Livre |
| Tema | Prevenção a incêndios florestais |

---

## 2. Processo de Criação

### Fase 1 — Conceito e GDD

O projeto partiu da elaboração de um **Game Design Document (GDD)** definindo:

- **Gênero e mecânica central:** clicar em focos de incêndio para apagá-los
- **Fluxo de telas:** Menu → Seleção de Dificuldade → Jogo → Game Over
- **Sistema de dificuldade progressivo** baseado em `wait_time` do spawn e tempo de vida do fogo
- **Assets necessários:** floresta (tilemap), fogo animado (spritesheet), UI

### Fase 2 — Estrutura de Cenas no Godot

Criação das cenas principais:
1. `Menu.tscn` — tela inicial com logo e seleção de dificuldade
2. `Jogo.tscn` — cena principal com TileMap de floresta, HUD e spawner
3. `Fogo.tscn` — cena instanciável do foco de incêndio
4. `GameOver.tscn` — tela de fim de jogo com pontuação e recorde

### Fase 3 — Autoload e Estado Global

Criação do **`Global.gd`** como Autoload (singleton), centralizando:
- Dificuldade escolhida pelo jogador
- Pontos e vidas da partida em curso
- Recorde da sessão
- Funções de cálculo de parâmetros por dificuldade

### Fase 4 — Lógica do Fogo (`fogo.gd`)

Implementação da cena instanciável `Fogo.tscn`:
- `Area2D` com `CollisionShape2D` para detecção de clique
- `AnimatedSprite2D` tocando a animação `"queimando"` em loop
- `LifeTimer` (Timer `one_shot`) configurado externamente pelo spawner
- Dois sinais: `fogo_apagado` (clique do jogador) e `fogo_nao_apagado` (timeout)

### Fase 5 — Spawner e Loop de Jogo (`jogo.gd`)

Implementação do núcleo do jogo:
- `SpawnTimer` recebe o intervalo calculado pelo `Global` conforme dificuldade
- Spawn em posições aleatórias dentro da viewport (com margem de 48 px)
- Conexão de sinais do fogo → atualização de pontos/vidas → verificação de game over
- HUD atualizado em tempo real com pontos (numérico) e vidas (corações ♥)

### Fase 6 — Cenário com TileMap (`setup_floresta.gd`)

Script de editor (`@tool / EditorScript`) criado para automatizar:
- Criação do `TileSet` a partir do spritesheet `forest-palette01-day.png`
- Pintura do chão (grama) em toda a grade 82×46
- Posicionamento de árvores (copa + tronco) em posições pré-definidas nas camadas `Chao` e `Decoracao`

### Fase 7 — Game Over e Conscientização

`GameOver.tscn` implementado com:
- Exibição da pontuação final e recorde da sessão
- Exibição aleatória de **frases de conscientização** sobre incêndios florestais, atribuídas a "Bombeiro Florestal"
- Botão para retornar ao menu

---

## 3. Arquitetura do Projeto

```mermaid
graph TD
    subgraph Autoload["🌐 Autoload (Singleton)"]
        G[Global.gd]
    end

    subgraph Cenas["🎬 Cenas"]
        M[Menu.tscn]
        J[Jogo.tscn]
        F[Fogo.tscn]
        GO[GameOver.tscn]
    end

    subgraph Scripts["📜 Scripts"]
        MG[menu.gd]
        JG[jogo.gd]
        FG[fogo.gd]
        GOG[game_over.gd]
        SF[setup_floresta.gd]
    end

    G -->|dificuldade, pontos, vidas, recorde| J
    G -->|aplicar_dificuldade| M

    M --> MG
    J --> JG
    F --> FG
    GO --> GOG

    JG -->|instancia| F
    JG -->|fogo_apagado / fogo_nao_apagado| JG
    JG -->|change_scene| GO
    MG -->|change_scene| J
    GOG -->|change_scene| M

    SF -.->|EditorScript - configura TileMap| J
```

---

## 4. Diagrama de Cenas (Scene Tree)

### Menu.tscn
```
Menu (Node2D) [menu.gd]
├── TextureRect          ← Fundo (menu_background.jpg)
├── VBoxContainer
│   ├── LabelTitulo      ← "SMOKE AHEAD"
│   ├── BtnFacil         ← Button → _on_btn_facil_pressed()
│   ├── BtnMedio         ← Button → _on_btn_medio_pressed()
│   └── BtnDificil       ← Button → _on_btn_dificil_pressed()
```

### Jogo.tscn
```
Jogo (Node2D) [jogo.gd]
├── Chao (TileMapLayer)          ← Camada de grama
├── Decoracao (TileMapLayer)     ← Camada de árvores
├── SpawnTimer (Timer)           ← Dispara spawn de fogos
└── HUD (CanvasLayer)
    └── MarginContainer
        └── HBoxContainer
            ├── LabelPontos      ← "Pontos: 0"
            └── LabelVidas       ← "♥ ♥ ♥"
```

### Fogo.tscn
```
Fogo (Area2D) [fogo.gd]
├── CollisionShape2D     ← Área de colisão para clique
├── AnimatedSprite2D     ← Animação "queimando"
└── LifeTimer (Timer)    ← one_shot, configura tempo de vida
```

### GameOver.tscn
```
GameOver (Node2D) [game_over.gd]
├── Background
└── UI (CanvasLayer)
    └── VBox
        ├── LabelRecorde     ← "🏆 Recorde: X pontos"
        ├── LabelPontuacao   ← "Sua pontuação: X"
        ├── LabelFrase       ← Frase de conscientização aleatória
        └── BtnMenu          ← Voltar ao menu
```

---

## 5. Diagrama de Fluxo de Telas

```mermaid
flowchart TD
    A([🚀 Início]) --> B[Menu Principal\nSMOKE AHEAD]
    B --> C{Escolha de\nDificuldade}
    C -->|Fácil| D[Global.aplicar_dificuldade\nfacil\nspawn=2.5s / vida=5.0s / fogos=1]
    C -->|Médio| E[Global.aplicar_dificuldade\nmedio\nspawn=2.1s / vida=4.25s / fogos=1]
    C -->|Difícil| F[Global.aplicar_dificuldade\ndificil\nspawn=1.75s / vida=3.5s / fogos=2]
    D --> G[🎮 Jogo.tscn]
    E --> G
    F --> G
    G --> H{SpawnTimer\ndispara}
    H --> I[Instancia Fogo\nem posição aleatória]
    I --> J{Jogador\nclica?}
    J -->|Sim| K[✅ +1 Ponto\nfogo_apagado]
    J -->|Não - timeout| L[❌ -1 Vida\nfogo_nao_apagado]
    K --> H
    L --> M{vidas <= 0?}
    M -->|Não| H
    M -->|Sim| N[🔴 Game Over\nGameOver.tscn]
    N --> O[Exibe Pontuação\nRecorde + Frase]
    O -->|Botão Menu| B
```

---

## 6. Diagrama de Classes / Scripts

```mermaid
classDiagram
    class Global {
        +String dificuldade
        +int pontos
        +int vidas
        +int recorde
        +int fogos_por_spawn
        +float BASE_SPAWN_INTERVAL = 2.5
        +float BASE_FIRE_LIFETIME = 5.0
        +get_spawn_interval() float
        +get_fire_lifetime() float
        +aplicar_dificuldade(d: String) void
        +atualizar_recorde() void
    }

    class Jogo {
        +FogoScene: PackedScene
        +int SPAWN_MARGIN = 48
        -Node _global
        +_ready() void
        +_on_spawn_timer_timeout() void
        -_spawnar_fogo() void
        -_on_fogo_apagado() void
        -_on_fogo_nao_apagado() void
        -_atualizar_hud() void
        -_game_over() void
    }

    class Fogo {
        +float life_time = 5.0
        <<signal>> fogo_apagado
        <<signal>> fogo_nao_apagado
        +_ready() void
        +_input_event(viewport, event, shape_idx) void
        -_apagar_fogo() void
        -_on_life_timer_timeout() void
    }

    class Menu {
        -Node _global
        +_ready() void
        +_on_btn_facil_pressed() void
        +_on_btn_medio_pressed() void
        +_on_btn_dificil_pressed() void
    }

    class GameOver {
        -Node _global
        +Array FRASES_CONSCIENTIZACAO
        +_ready() void
        +_on_btn_menu_pressed() void
    }

    class SetupFloresta {
        <<EditorScript>>
        +_run() void
    }

    Jogo --> Global : acessa via /root/Global
    Menu --> Global : aplicar_dificuldade()
    GameOver --> Global : atualizar_recorde()
    Jogo "1" --> "N" Fogo : instancia e conecta sinais
    Fogo ..> Jogo : emit fogo_apagado\nemit fogo_nao_apagado
```

---

## 7. Diagrama de Sequência — Loop Principal

```mermaid
sequenceDiagram
    actor Jogador
    participant Menu
    participant Global
    participant Jogo
    participant Fogo

    Jogador->>Menu: Clica "Fácil / Médio / Difícil"
    Menu->>Global: aplicar_dificuldade("facil")
    Menu->>Jogo: change_scene_to_file("Jogo.tscn")

    Jogo->>Global: get_spawn_interval()
    Global-->>Jogo: 2.5s (fácil)
    Jogo->>Jogo: SpawnTimer.start()

    loop A cada tick do SpawnTimer
        Jogo->>Fogo: instantiate() × fogos_por_spawn
        Jogo->>Global: get_fire_lifetime()
        Global-->>Jogo: 5.0s (fácil)
        Jogo->>Fogo: fogo.life_time = 5.0
        Jogo->>Fogo: add_child(fogo)
        Fogo->>Fogo: LifeTimer.start(5.0)
        Fogo->>Fogo: AnimatedSprite2D.play("queimando")

        alt Jogador clica no fogo
            Jogador->>Fogo: InputEventMouseButton (LEFT)
            Fogo->>Fogo: emit fogo_apagado
            Fogo->>Jogo: fogo_apagado recebido
            Jogo->>Global: pontos += 1
            Jogo->>Jogo: _atualizar_hud()
            Fogo->>Fogo: queue_free()
        else Tempo esgota (LifeTimer)
            Fogo->>Fogo: emit fogo_nao_apagado
            Fogo->>Jogo: fogo_nao_apagado recebido
            Jogo->>Global: vidas -= 1
            Jogo->>Jogo: _atualizar_hud()
            Fogo->>Fogo: queue_free()
            alt vidas <= 0
                Jogo->>Jogo: SpawnTimer.stop()
                Jogo->>Global: (via GameOver) atualizar_recorde()
                Jogo->>GameOver: change_scene_to_file("GameOver.tscn")
            end
        end
    end
```

---

## 8. Sistema de Dificuldade

O `Global.gd` centraliza todos os parâmetros de dificuldade usando constantes base e multiplicadores:

```
BASE_SPAWN_INTERVAL = 2.5 s
BASE_FIRE_LIFETIME  = 5.0 s
```

| Dificuldade | Intervalo de Spawn | Vida do Fogo | Fogos/Spawn | Multiplicador |
|---|---|---|---|---|
| **Fácil** | 2.50 s | 5.00 s | 1 | ×1.00 |
| **Médio** | 2.13 s | 4.25 s | 1 | ×0.85 (−15%) |
| **Difícil** | 1.75 s | 3.50 s | 2 | ×0.70 (−30%) |

> **Difícil** também dobra a quantidade de fogos por spawn (1 → 2), aumentando a pressão visual.

### Fórmulas

```gdscript
# Intervalo de Spawn
get_spawn_interval():
    "facil"   → 2.5 × 1.00 = 2.50 s
    "medio"   → 2.5 × 0.85 = 2.13 s
    "dificil" → 2.5 × 0.70 = 1.75 s

# Tempo de Vida do Fogo
get_fire_lifetime():
    "facil"   → 5.0 × 1.00 = 5.00 s
    "medio"   → 5.0 × 0.85 = 4.25 s
    "dificil" → 5.0 × 0.70 = 3.50 s
```

---

## 9. Estrutura de Arquivos

```
projeto-incendio/
│
├── 📄 project.godot              ← Configuração do projeto Godot 4.6
├── 📄 GDD.md                     ← Game Design Document
│
├── 🎬 Menu.tscn                  ← Tela de menu + seleção de dificuldade
├── 🎬 Jogo.tscn                  ← Cena principal (floresta + HUD + spawner)
├── 🎬 Fogo.tscn                  ← Cena instanciável do foco de incêndio
├── 🎬 GameOver.tscn              ← Tela de fim de jogo
│
├── 📜 Global.gd                  ← Autoload: estado global e dificuldade
├── 📜 menu.gd                    ← Script da tela de menu
├── 📜 jogo.gd                    ← Script principal: spawn, HUD, game over
├── 📜 fogo.gd                    ← Script do foco de incêndio
├── 📜 game_over.gd               ← Script da tela de game over
├── 📜 setup_floresta.gd          ← EditorScript: configura TileMap
│
├── 🖼️ menu_background.jpg        ← Imagem de fundo do menu
├── 🖼️ floresta.jpg               ← Imagem de floresta (referência)
├── 🗄️ floresta_tileset.tres      ← Recurso TileSet gerado
├── 🗄️ fogo_frames.tres           ← Recurso de frames de animação do fogo
│
├── 📁 FlorestaAssets/            ← Spritesheets do tilemap de floresta
│   ├── forest-palette01-day.png  ← Paleta 1 — diurno  ✅ (em uso)
│   ├── forest-palette01-night.png
│   ├── forest-palette02-day.png
│   ├── forest-palette02-night.png
│   ├── forest-palette03-day.png
│   └── forest-palette03-night.png
│
├── 📁 FogoAssests/               ← Spritesheets animados do fogo (16×16)
│   ├── Fire_01_16x16_Sheet.png
│   ├── Fire_02_16x16_Sheet.png
│   ├── Fire_03_16x16_Sheet.png
│   ├── Fire_04_16x16_Sheet.png
│   └── Fire_05_16x16_Sheet.png
│
└── 📁 NewFireAssets/             ← Assets alternativos de fogo (grupos)
    ├── Group 4 - 1/
    ├── Group 4 - 2/
    ├── Group 4 - 3/
    ├── Group 4 - 4/
    └── Group 4 - 5/
```

---

## 10. Assets Utilizados

### Floresta (TileMap)
- **Arquivo:** `FlorestaAssets/forest-palette01-day.png`
- **Formato:** Spritesheet com tiles de 16×16 px
- **Uso:** `TileSetAtlasSource` configurado pelo `setup_floresta.gd`
- **Camadas:**
  - `Chao` — grade 82×46 tiles de grama (`col=14, row=7`)
  - `Decoracao` — árvores (copa `[0,0]` + tronco `[0,2]`) em posições pré-definidas

### Fogo (Animação)
- **Arquivos:** `FogoAssests/Fire_0X_16x16_Sheet.png` (5 variantes)
- **Formato:** Spritesheet 16×16 px, animação `"queimando"`
- **Recurso:** `fogo_frames.tres` (`SpriteFrames`)
- **Uso:** `AnimatedSprite2D` dentro de `Fogo.tscn`

### UI
- **Menu:** `menu_background.jpg` — imagem de floresta como fundo
- **HUD:** Labels (pontos + corações ♥)
- **Game Over:** Texto com recorde, pontuação e frase aleatória

---

## 11. Mecânicas Implementadas

### ✅ Ponto e Clique
O `Fogo.tscn` usa `Area2D` com `input_pickable = true`. O método `_input_event()` captura `InputEventMouseButton` com `MOUSE_BUTTON_LEFT` e chama `_apagar_fogo()`.

### ✅ Spawn Aleatório
O spawner em `jogo.gd` usa `randf_range()` com a área da viewport menos margem de 48 px, garantindo que fogos apareçam sempre visíveis:
```gdscript
fogo.position = Vector2(
    randf_range(vp_rect.position.x + 48, vp_rect.end.x - 48),
    randf_range(vp_rect.position.y + 48, vp_rect.end.y - 48)
)
```

### ✅ Sistema de Vidas (♥)
3 vidas por partida, exibidas como corações no HUD. Cada fogo não apagado consome 1 vida. Ao chegar a 0 vidas, a cena muda para `GameOver.tscn`.

### ✅ Pontuação e Recorde
Pontos incrementam a cada fogo apagado. O recorde é armazenado no `Global` (persiste durante a sessão) e exibido no Game Over.

### ✅ Frases de Conscientização
5 frases sobre prevenção a incêndios florestais são exibidas aleatoriamente no Game Over, atribuídas a "Bombeiro Florestal", reforçando a mensagem educativa do jogo.

---

## 12. Decisões Técnicas

| Decisão | Justificativa |
|---|---|
| **Autoload `Global.gd`** | Compartilhar estado (dificuldade, pontos, vidas) entre cenas sem singletons de scene-tree |
| **Configurar `life_time` antes de `add_child()`** | O `_ready()` do fogo lê `life_time` para iniciar o timer; atribuir após `add_child` seria tarde demais |
| **Sinais `fogo_apagado` / `fogo_nao_apagado`** | Desacoplamento: o fogo não conhece o spawner; comunica-se via sinais |
| **`Area2D` com `input_pickable`** | Abordagem nativa do Godot para detecção de clique em objetos 2D sem precisar de raycasting manual |
| **`@tool / EditorScript` para o TileMap** | Automação da configuração do cenário direto no editor, sem necessidade de configuração manual tile a tile |
| **Margem de spawn de 48 px** | Evita que fogos apareçam fora da área visível ou muito próximos à borda, garantindo que sempre sejam clicáveis |
| **Recorde apenas por sessão** | Simplicidade; sem necessidade de persistência em arquivo para o escopo atual do projeto |

---

*Documentação gerada em 30/08/2026 — Projeto Smoke Ahead · Godot 4.6*
