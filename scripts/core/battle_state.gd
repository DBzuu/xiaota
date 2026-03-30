class_name BattleState
extends Resource

const PHASE_PLAYER := "player_turn"
const PHASE_ENEMY := "enemy_turn"
const PHASE_FINISHED := "finished"

const RESULT_IN_PROGRESS := "in_progress"
const RESULT_VICTORY := "victory"
const RESULT_DEFEAT := "defeat"

var turn_number: int = 0
var phase: String = PHASE_PLAYER
var result: String = RESULT_IN_PROGRESS
var log_text: String = ""
var log_lines: Array[String] = []
var cards_per_turn: int = 5

var player: PlayerState
var enemy: EnemyState

var draw_pile: Array[CardData] = []
var hand: Array[CardData] = []
var discard_pile: Array[CardData] = []


func is_finished() -> bool:
	return result != RESULT_IN_PROGRESS


func push_log(message: String) -> void:
	log_lines.append(message)
	while log_lines.size() > 6:
		log_lines.remove_at(0)
	log_text = "\n".join(log_lines)
