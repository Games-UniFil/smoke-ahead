extends Node

# Autoload global — registrado em Project Settings > Autoload como "Global"
# Dificuldade atual: "facil", "medio" ou "dificil"
var dificuldade: String = "facil"
var pontos: int = 0
var vidas: int = 3
var recorde: int = 0  # Maior pontuação já atingida na sessão

# Quantidade de fogos instanciados por tick de spawn
# Fácil: 1 | Médio: 1 | Difícil: 2 (+50% arredondado de 1 → 1.5 → 2)
var fogos_por_spawn: int = 1

# Valores base (dificuldade fácil)
const BASE_SPAWN_INTERVAL: float = 2.5
const BASE_FIRE_LIFETIME: float  = 5.0

# Retorna o tempo (segundos) entre o surgimento de novos fogos
func get_spawn_interval() -> float:
	match dificuldade:
		"facil":   return BASE_SPAWN_INTERVAL
		"medio":   return BASE_SPAWN_INTERVAL * 0.85   # −15%
		"dificil": return BASE_SPAWN_INTERVAL * 0.70   # −30%
		"insano":  return BASE_SPAWN_INTERVAL * 0.70   # Mesmo ritmo do difícil
		_:         return BASE_SPAWN_INTERVAL

# Retorna quanto tempo (segundos) cada fogo fica na tela antes de causar dano
func get_fire_lifetime() -> float:
	match dificuldade:
		"facil":   return BASE_FIRE_LIFETIME
		"medio":   return BASE_FIRE_LIFETIME * 0.85    # −15%
		"dificil": return BASE_FIRE_LIFETIME * 0.70    # −30%
		"insano":  return (BASE_FIRE_LIFETIME * 0.70) * 0.5  # Metade do tempo do difícil (-65%)
		_:         return BASE_FIRE_LIFETIME

# Atualiza fogos_por_spawn conforme a dificuldade escolhida
func aplicar_dificuldade(d: String) -> void:
	dificuldade = d
	match d:
		"facil":             fogos_por_spawn = 1
		"medio":             fogos_por_spawn = 1
		"dificil", "insano": fogos_por_spawn = 2   # Segue os padrões do difícil
		_:                   fogos_por_spawn = 1

# Atualiza o recorde se a pontuação atual for maior
func atualizar_recorde() -> void:
	if pontos > recorde:
		recorde = pontos
