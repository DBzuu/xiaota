class_name BattleState
extends Resource

var turn_number: int = 1
var phase: String = "player_turn"
var result: String = "in_progress"
var log_text: String = ""

var player: PlayerState
var enemy: EnemyState

var draw_pile: Array[CardData] = []
var hand: Array[CardData] = []
var discard_pile: Array[CardData] = []


func is_finished() -> bool:
	return result != "in_progress"
