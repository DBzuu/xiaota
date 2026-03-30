extends Control

const BattleControllerResource = preload("res://scripts/battle/battle_controller.gd")

@onready var turn_label: Label = %TurnLabel
@onready var player_name_label: Label = %PlayerNameLabel
@onready var player_hp_label: Label = %PlayerHpLabel
@onready var player_block_label: Label = %PlayerBlockLabel
@onready var player_energy_label: Label = %PlayerEnergyLabel
@onready var deck_count_label: Label = %DeckCountLabel
@onready var discard_count_label: Label = %DiscardCountLabel
@onready var enemy_name_label: Label = %EnemyNameLabel
@onready var enemy_hp_label: Label = %EnemyHpLabel
@onready var enemy_intent_label: Label = %EnemyIntentLabel
@onready var log_label: Label = %LogLabel
@onready var hand_container: HBoxContainer = %HandContainer
@onready var end_turn_button: Button = %EndTurnButton
@onready var restart_button: Button = %RestartButton
@onready var result_label: Label = %ResultLabel

var battle_controller


func _ready() -> void:
	battle_controller = BattleControllerResource.new()
	battle_controller.start_test_battle()
	_refresh_view()

func _refresh_view() -> void:
	var battle_state = battle_controller.state
	turn_label.text = "Turn %d | Phase: %s" % [battle_state.turn_number, _format_state_label(battle_state.phase)]
	player_name_label.text = "Name: %s" % battle_state.player.display_name
	player_hp_label.text = "HP: %d / %d" % [battle_state.player.hp, battle_state.player.max_hp]
	player_block_label.text = "Block: %d" % battle_state.player.block
	player_energy_label.text = "Energy: %d" % battle_state.player.energy
	deck_count_label.text = "Draw Pile: %d" % battle_state.draw_pile.size()
	discard_count_label.text = "Discard: %d" % battle_state.discard_pile.size()

	enemy_name_label.text = "Name: %s" % battle_state.enemy.display_name
	enemy_hp_label.text = "HP: %d / %d" % [battle_state.enemy.hp, battle_state.enemy.max_hp]
	enemy_intent_label.text = "Intent: %s for %d" % [battle_state.enemy.intent_text, battle_state.enemy.intent_value]

	log_label.text = battle_state.log_text
	result_label.text = "Result: %s" % _format_state_label(battle_state.result)
	end_turn_button.disabled = battle_state.is_finished() or battle_state.phase != BattleState.PHASE_PLAYER
	restart_button.visible = battle_state.is_finished()
	_refresh_hand()


func _refresh_hand() -> void:
	var battle_state = battle_controller.state

	for child in hand_container.get_children():
		child.queue_free()

	for card_index in battle_state.hand.size():
		var card = battle_state.hand[card_index]
		var button = Button.new()
		button.custom_minimum_size = Vector2(156, 120)
		button.text = "%s\nCost %d\n%s" % [card.display_name, card.cost, card.description]
		button.disabled = battle_state.is_finished() or battle_state.phase != BattleState.PHASE_PLAYER or card.cost > battle_state.player.energy
		button.pressed.connect(_on_card_pressed.bind(card_index))
		hand_container.add_child(button)


func _on_card_pressed(card_index: int) -> void:
	battle_controller.play_card(card_index)
	_refresh_view()


func _on_end_turn_pressed() -> void:
	battle_controller.end_turn()
	_refresh_view()


func _on_restart_button_pressed() -> void:
	battle_controller.restart_battle()
	_refresh_view()


func _format_state_label(value: String) -> String:
	return value.replace("_", " ").capitalize()
