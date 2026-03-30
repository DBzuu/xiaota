class_name BattleController
extends RefCounted

const BattleStateResource = preload("res://scripts/core/battle_state.gd")
const PlayerStateResource = preload("res://scripts/data/player_state.gd")
const EnemyStateResource = preload("res://scripts/data/enemy_state.gd")
const CardDataResource = preload("res://scripts/cards/card_data.gd")

var state: BattleState


func start_test_battle() -> void:
	var player = PlayerStateResource.new()
	player.display_name = "Ironclad Prototype"
	player.max_hp = 48
	player.hp = 48
	player.max_energy = 3
	player.energy = 3

	var enemy = EnemyStateResource.new()
	enemy.display_name = "Training Slime"
	enemy.max_hp = 36
	enemy.hp = 36
	enemy.intent_text = "Attack"
	enemy.intent_value = 6

	state = BattleStateResource.new()
	state.player = player
	state.enemy = enemy
	state.draw_pile = _build_starting_deck()
	state.draw_pile.shuffle()
	state.hand.clear()
	state.discard_pile.clear()
	state.log_lines.clear()
	state.log_text = ""
	state.push_log("Battle initialized.")

	_start_player_turn()


func restart_battle() -> void:
	start_test_battle()


func play_card(card_index: int) -> bool:
	if state == null or state.is_finished() or state.phase != BattleState.PHASE_PLAYER:
		return false

	if card_index < 0 or card_index >= state.hand.size():
		return false

	var card = state.hand[card_index]
	if card.cost > state.player.energy:
		state.push_log("Not enough energy to play %s." % card.display_name)
		return false

	state.player.energy -= card.cost
	state.hand.remove_at(card_index)
	_resolve_card(card)
	state.discard_pile.append(card)
	state.push_log("Played %s." % card.display_name)
	_check_battle_end()

	return true


func end_turn() -> void:
	if state == null or state.is_finished() or state.phase != BattleState.PHASE_PLAYER:
		return

	for card in state.hand:
		state.discard_pile.append(card)
	state.hand.clear()
	state.phase = BattleState.PHASE_ENEMY
	state.push_log("Enemy turn.")

	_enemy_take_turn()

	if not state.is_finished():
		_start_player_turn()


func _start_player_turn() -> void:
	state.turn_number += 1
	state.phase = BattleState.PHASE_PLAYER
	state.player.block = 0
	state.player.energy = state.player.max_energy
	_draw_cards(state.cards_per_turn)
	state.push_log("Turn %d started. Draw %d cards." % [state.turn_number, state.hand.size()])


func _enemy_take_turn() -> void:
	if state.enemy.hp <= 0:
		_check_battle_end()
		return

	var damage: int = state.enemy.intent_value
	var unblocked_damage: int = max(damage - state.player.block, 0)
	state.player.block = max(state.player.block - damage, 0)
	state.player.hp = max(state.player.hp - unblocked_damage, 0)
	state.push_log("%s attacks for %d." % [state.enemy.display_name, damage])
	_check_battle_end()


func _resolve_card(card: CardData) -> void:
	match card.effect_kind:
		"damage":
			state.enemy.hp = max(state.enemy.hp - card.effect_value, 0)
		"block":
			state.player.block += card.effect_value
		"draw":
			_draw_cards(card.effect_value)


func _draw_cards(amount: int) -> void:
	for _i in amount:
		if state.draw_pile.is_empty():
			if state.discard_pile.is_empty():
				return
			state.draw_pile = state.discard_pile.duplicate()
			state.discard_pile.clear()
			state.draw_pile.shuffle()

		if state.draw_pile.is_empty():
			return

		state.hand.append(state.draw_pile.pop_back())


func _build_starting_deck() -> Array[CardData]:
	return [
		_make_card("strike_1", "Strike", 1, "attack", "damage", 6, "Deal 6 damage."),
		_make_card("strike_2", "Strike", 1, "attack", "damage", 6, "Deal 6 damage."),
		_make_card("strike_3", "Strike", 1, "attack", "damage", 6, "Deal 6 damage."),
		_make_card("defend_1", "Defend", 1, "skill", "block", 5, "Gain 5 Block."),
		_make_card("defend_2", "Defend", 1, "skill", "block", 5, "Gain 5 Block."),
		_make_card("focus", "Focus", 0, "skill", "draw", 1, "Draw 1 card.")
	]


func _make_card(
	card_id: String,
	display_name: String,
	cost: int,
	card_type: String,
	effect_kind: String,
	effect_value: int,
	description: String
) -> CardData:
	var card = CardDataResource.new()
	card.card_id = card_id
	card.display_name = display_name
	card.cost = cost
	card.card_type = card_type
	card.effect_kind = effect_kind
	card.effect_value = effect_value
	card.description = description
	return card


func _check_battle_end() -> void:
	if state.enemy.hp <= 0:
		state.enemy.hp = 0
		state.result = BattleState.RESULT_VICTORY
		state.phase = BattleState.PHASE_FINISHED
		state.push_log("Victory! Enemy defeated.")
	elif state.player.hp <= 0:
		state.player.hp = 0
		state.result = BattleState.RESULT_DEFEAT
		state.phase = BattleState.PHASE_FINISHED
		state.push_log("Defeat. Player fell in battle.")
