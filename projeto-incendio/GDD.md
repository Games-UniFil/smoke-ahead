# Documento de Design de Jogo (GDD) - SMOKE AHEAD

## 1. Visão Geral
* **Gênero:** Arcade / Casual (Estilo "Whack-a-Mole" / Bate-Toupeira)
* **Plataforma:** PC / Web (Mouse)
* **Público-Alvo:** Livre
* **Resumo do Jogo:** O jogador deve proteger uma floresta apagando pequenos focos de incêndio que surgem aleatoriamente pelo cenário. Para apagar um incêndio, basta 1 clique do mouse. O desafio está na velocidade em que os focos aparecem de acordo com a dificuldade escolhida.

## 2. Mecânicas de Jogo (Core Gameplay)
* **Ações do Jogador:** Ponto e clique. Um clique com o botão esquerdo do mouse sobre um incêndio o extingue imediatamente.
* **Comportamento do Fogo:** Os focos de incêndio surgem em pontos pré-determinados (ou aleatórios) no cenário. Eles permanecem na tela por um curto período.
* **Sistema de Dificuldade:** A dificuldade escolhida altera o `Wait Time` (tempo de espera) de surgimento de novos incêndios e o tempo limite que eles ficam na tela.
  * **Fácil:** Os incêndios aparecem devagar e o jogador tem bastante tempo para reagir.
  * **Médio:** Ritmo moderado, exigindo um pouco mais de atenção.
  * **Difícil:** Os incêndios surgem muito rápido (2 por vez), testando os reflexos do jogador.
  * **Insano:** Mesma frequência e quantidade do Difícil, porém o tempo de vida do fogo na tela é reduzido pela metade.

## 3. Telas e Fluxo (UI/UX)
1. **Tela Inicial (Menu Principal)**
   * Nome do jogo SMOKE AHEAD 
   * Botão **"Iniciar"**.
2. **Tela de Seleção de Dificuldade**
   * Botões: **Fácil**, **Médio** e **Difícil**.
   * Ao clicar em qualquer um deles, a variável global de dificuldade é definida e o jogo carrega a cena principal.
3. **Tela de Jogo (Gameplay)**
   * O cenário ao fundo utilizando os assets da pasta `FlorestaAssets`.
   * Os incêndios são instanciados utilizando os assets da pasta `FogoAssets` (note que a pasta no projeto está escrita como `FogoAssests`).
   * *Opcional futuro:* UI mostrando Pontuação e Vidas/Tempo.
4. **Tela de Fim de Jogo (Game Over)** *(Opcional para expandir o jogo)*
   * Mostra a pontuação final e um botão para jogar novamente ou voltar ao menu.

## 4. Assets e Recursos
* **Floresta:** Arquivos localizados na pasta `FlorestaAssets`. Servirá como `Background` (fundo) da cena do jogo.
* **Fogo:** Arquivos localizados na pasta `FogoAssests`. Será configurado como um objeto interativo (ex: `Area2D` no Godot) para receber os cliques do mouse.

## 5. Estrutura Proposta no Godot
* **Cenas (Scenes):**
  * `Menu.tscn`: Contém o menu inicial.
  * `Dificuldade.tscn`: Contém a seleção de dificuldades.
  * `Jogo.tscn`: A cena principal com a floresta e o script que gera os fogos (`Spawner`).
  * `Fogo.tscn`: Cena instanciável do foco de incêndio, contendo um `Area2D`, `CollisionShape2D` e `Sprite2D`.
* **Gerenciamento:**
  * Um script `Global.gd` (Autoload) para armazenar qual dificuldade o jogador escolheu na tela anterior, para que a cena de jogo saiba quão rápido deve gerar o fogo.
