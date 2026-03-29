extends Control

const PlayerStateResource = preload("res://scripts/data/player_state.gd")
const EnemyStateResource = preload("res://scripts/data/enemy_state.gd")
const CardDataResource = preload("res://scripts/cards/card_data.gd")
const BattleStateResource = preload("res://scripts/core/battle_state.gd")

@onready var turn_label: Label = %TurnLabel
@onready var player_name_label: Label = %PlayerNameLabel
@onready var player_hp_label: Label = %PlayerHpLabel
@onready var player_block_label: Label = %PlayerBlockLabel
@onready var player_energy_label: Label = %PlayerEnergyLabel
@onready var enemy_name_label: Label = %EnemyNameLabel
@onready var enemy_hp_label: Label = %EnemyHpLabel
@onready var enemy_intent_label: Label = %EnemyIntentLabel
@onready var log_label: Label = %LogLabel
@onready var hand_container: HBoxContainer = %HandContainer
@onready var end_turn_button: Button = %EndTurnButton
@onready var result_label: Label = %ResultLabel

var battle_state: BattleState


func _ready() -> void:
	_build_baseline_state()
	_refresh_view()


func _build_baseline_state() -> void:
	var player := PlayerStateResource.new()
	player.display_name = "Ironclad Prototype"

	var enemy := EnemyStateResource.new()
	enemy.display_name = "Training Slime"
	enemy.intent_text = "Attack"
	enemy.intent_value = 6

	battle_state = BattleStateResource.new()
	battle_state.player = player
	battle_state.enemy = enemy
	battle_state.draw_pile = [
		_create_card("strike", "Strike", 1, "attack", 6, "Deal 6 damage."),
		_create_card("defend", "Defend", 1, "skill", 5, "Gain 5 Block."),
		_create_card("focus", "Focus", 0, "skill", 1, "Baseline test card.")
	]
	battle_state.hand = battle_state.draw_pile.duplicate()
	battle_state.log_text = "Baseline battle scene ready. M1-00 complete enough for task splitting."


func _create_card(
	card_id: String,
	display_name: String,
	cost: int,
	card_type: String,
	effect_value: int,
	description: String
) -> CardData:
	var card := CardDataResource.new()
	card.card_id = card_id
	card.display_name = display_name
	card.cost = cost
	card.card_type = card_type
	card.effect_value = effect_value
	card.description = description
	return card


func _refresh_view() -> void:
	turn_label.text = "Turn %d | Phase: %s" % [battle_state.turn_number, battle_state.phase]
	player_name_label.text = "Name: %s" % battle_state.player.display_name
	player_hp_label.text = "HP: %d / %d" % [battle_state.player.hp, battle_state.player.max_hp]
	player_block_label.text = "Block: %d" % battle_state.player.block
	player_energy_label.text = "Energy: %d" % battle_state.player.energy

	enemy_name_label.text = "Name: %s" % battle_state.enemy.display_name
	enemy_hp_label.text = "HP: %d / %d" % [battle_state.enemy.hp, battle_state.enemy.max_hp]
	enemy_intent_label.text = "Intent: %s for %d" % [battle_state.enemy.intent_text, battle_state.enemy.intent_value]

	log_label.text = battle_state.log_text
	result_label.text = "Result: %s" % battle_state.result.capitalize()
	end_turn_button.disabled = battle_state.is_finished()
	_refresh_hand()


func _refresh_hand() -> void:
	for child in hand_container.get_children():
		child.queue_free()

	for card in battle_state.hand:
		var card_panel := PanelContainer.new()
		card_panel.custom_minimum_size = Vector2(140, 96)

		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 10)
		margin.add_theme_constant_override("margin_top", 10)
		margin.add_theme_constant_override("margin_right", 10)
		margin.add_theme_constant_override("margin_bottom", 10)
		card_panel.add_child(margin)

		var label := Label.new()
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text = "%s\nCost %d\n%s" % [card.display_name, card.cost, card.description]
		margin.add_child(label)
		hand_container.add_child(card_panel)


func _on_end_turn_pressed() -> void:
	if battle_state.is_finished():
		return

	battle_state.phase = "enemy_turn"
	battle_state.log_text = "End Turn pressed. Enemy action and full turn flow will be implemented in M1-03 to M1-07."
	_refresh_view()
