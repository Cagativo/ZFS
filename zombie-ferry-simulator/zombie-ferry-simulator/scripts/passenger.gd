extends Node2D
class_name Passenger

enum Archetype {
	OFFICE_WORKER,
	STUDENT,
	CRYPTO_BRO,
	GRANDMA,
	INFLUENCER
}

signal humanity_changed(passenger: Passenger, current_value: float, max_value: float)
signal became_zombie(passenger: Passenger)

@export var max_humanity: float = 100.0
@export var base_decay_rate: float = 2.0
@export var aura_recovery_rate: float = 6.0
@export var zombie_recovery_multiplier: float = 0.45
@export var restore_amount: float = 30.0
@export var use_uniform_frame_slicing: bool = true
@export var use_manual_frame_regions: bool = true
@export var sprite_scale: float = 0.12
@export var debug_sprite_alignment: bool = false
@export var frame3_use_manual_region: bool = true
@export var frame3_manual_region: Rect2 = Rect2(773.0, 332.0, 379.0, 413.0)
@export var frame3_manual_offset: Vector2 = Vector2(-4.0, 3.0)
@export_range(0.7, 1.3, 0.01) var frame3_manual_scale: float = 1.0
@export var frame4_use_manual_region: bool = true
@export var frame4_manual_region: Rect2 = Rect2(1152.0, 377.0, 295.0, 365.0)
@export var frame4_manual_offset: Vector2 = Vector2(0.0, 0.0)
@export_range(0.7, 1.3, 0.01) var frame4_manual_scale: float = 1.0
@export_range(0.7, 1.3, 0.01) var frame3_scale_bias: float = 0.9
@export var frame3_offset_bias: Vector2 = Vector2(-4.0, 3.0)
@export var wander_speed: float = 12.0
@export var zombie_wander_speed_multiplier: float = 0.65
@export var wander_change_interval_min: float = 1.6
@export var wander_change_interval_max: float = 3.6

const INFLUENCER_SPEECH_LINES: PackedStringArray = [
	"Link in bio.",
	"This changes everything."
]
const HUMAN_SPEECH_LINES: PackedStringArray = [
	"Just one more reel.",
	"Rise and grind.",
	"This changes everything."
]
const CRYPTO_SPEECH_LINES: PackedStringArray = [
	"Number go up.",
	"Trust me bro."
]
const GRANDMA_SPEECH_LINES: PackedStringArray = [
	"Have you eaten?",
	"Such nice weather."
]
const INFLUENCER_SPEECH_LINE: String = "Link in bio."
const ZOMBIE_SPEECH_LINE: String = "DOOMSCROLLING..."
const SPEECH_DURATION_SECONDS: float = 2.2
const PASSENGER_SPRITE_PATH: String = "res://assets/passenger.png"
const PASSENGER_SPRITE_FRAMES: int = 4
const PASSENGER_SPRITE_ROWS: int = 1
const TARGET_SPRITE_SIZE: float = 108.0
const MANUAL_FRAME_REGIONS: Array[Rect2] = [
	Rect2(117.0, 289.0, 252.0, 455.0),
	Rect2(437.0, 289.0, 257.0, 456.0),
	Rect2(773.0, 332.0, 379.0, 413.0),
	Rect2(1152.0, 377.0, 295.0, 365.0)
]
const SPRITE_ALPHA_THRESHOLD: float = 16.0
const SPRITE_REGION_PADDING: float = 2.0
const MAX_BODY_WIDTH_RATIO: float = 0.68
const LATE_FRAME_WIDTH_RATIO: float = 0.56
const SHIRT_COLORS: Array[Color] = [
	Color(0.84, 0.36, 0.28, 0.95),
	Color(0.23, 0.63, 0.84, 0.95),
	Color(0.93, 0.74, 0.24, 0.95),
	Color(0.38, 0.72, 0.42, 0.95),
	Color(0.76, 0.44, 0.88, 0.95),
	Color(0.9, 0.56, 0.25, 0.95)
]
const BENCH_AVOID_RECTS: Array[Rect2] = [
	Rect2(220.0, 168.0, 136.0, 44.0),
	Rect2(604.0, 168.0, 136.0, 44.0),
	Rect2(220.0, 438.0, 136.0, 44.0),
	Rect2(604.0, 438.0, 136.0, 44.0)
]
const PASSENGER_SEPARATION_RADIUS: float = 42.0
const PASSENGER_SEPARATION_WEIGHT: float = 1.35
const BENCH_AVOID_WEIGHT: float = 1.4
const EDGE_AVOID_WEIGHT: float = 0.85
const HUMANITY_SEGMENT_COUNT: int = 5
const ZOMBIE_CHASE_RADIUS: float = 170.0
const ZOMBIE_CHASE_WEIGHT: float = 1.2
const STATE_TRANSITION_FLASH_SECONDS: float = 0.8
const ZOMBIE_GLOW_SCALE: float = 1.18
const ZOMBIE_GLOW_OFFSET: Vector2 = Vector2(9.0, 1.0)

var humanity: float = 0.0
var is_zombie: bool = false
var base_humanity_loss_per_second: float = 0.0
var humanity_loss_per_second: float = 0.0
var feedback_base_position: Vector2 = Vector2.ZERO
var feedback_tween: Tween = null
var speech_time_left: float = 0.0
var speech_cooldown: float = 0.0
var passenger_texture: Texture2D = null
var wander_direction: Vector2 = Vector2.RIGHT
var wander_time_left: float = 0.0
var playable_bounds: Rect2 = Rect2(210.0, 170.0, 540.0, 260.0)
var is_influencer: bool = false
var influencer_bonus_granted: bool = false
var influencer_speech_time_left: float = 0.0
var influencer_pulse_time: float = 0.0
var influencer_sparkle_time_left: float = 0.0
var influencer_particle_time_left: float = 0.0
var base_sprite_scale: float = 0.12
var visual_scale_variation: float = 1.0
var shirt_color: Color = Color.WHITE
var base_sprite_tint: Color = Color.WHITE
var glow_texture: Texture2D = null
var particles_material: ParticleProcessMaterial = null
var cluster_id: int = -1
var cluster_center: Vector2 = Vector2.ZERO
var cluster_radius: float = 0.0
var speech_tween: Tween = null
var humanity_indicator: Node2D = null
var humanity_segments: Array[Polygon2D] = []
var archetype_icon_label: Label = null
var phone_glow: Sprite2D = null
var phone_rect: Polygon2D = null
var posture_time: float = 0.0
var in_player_aura: bool = false
var is_targeted: bool = false
var archetype: Archetype = Archetype.OFFICE_WORKER
var archetype_tint: Color = Color(1.0, 1.0, 1.0, 1.0)
var aura_effectiveness_multiplier: float = 1.0
var state_transition_label: Label = null
var state_transition_flash: Sprite2D = null
var state_transition_tween: Tween = null
var last_visual_state: String = ""
var archetype_outline: Line2D = null
var save_wave_sprite: Sprite2D = null
var save_wave_tween: Tween = null
var sprite_frame_size: Vector2 = Vector2.ZERO
var runtime_frame_regions: Array[Rect2] = []
var runtime_frame_offsets: Array[Vector2] = []
var runtime_frame_scale_factors: Array[float] = []
var runtime_canonical_body_size: Vector2 = Vector2.ZERO

@onready var body: Polygon2D = $Body
@onready var shirt: Polygon2D = $Shirt
@onready var sprite: Sprite2D = $Sprite2D
@onready var state_glow: Sprite2D = $StateGlow
@onready var influencer_particles: GPUParticles2D = $InfluencerParticles
@onready var influencer_aura: Polygon2D = $InfluencerAura
@onready var influencer_aura_outline: Line2D = $InfluencerAuraOutline
@onready var influencer_label: Label = $InfluencerLabel
@onready var influencer_sparkle: Label = $InfluencerSparkle
@onready var feedback_label: Label = $FeedbackLabel
@onready var speech_label: Label = $SpeechLabel

func _ready() -> void:
	add_to_group("passengers")
	humanity = max_humanity
	base_humanity_loss_per_second = base_decay_rate
	humanity_loss_per_second = base_humanity_loss_per_second
	feedback_label.visible = false
	speech_label.visible = false
	influencer_label.visible = false
	influencer_sparkle.visible = false
	influencer_aura.visible = false
	influencer_aura_outline.visible = false
	state_glow.texture = _create_glow_texture()
	state_glow.centered = true
	state_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	state_glow.visible = true
	particles_material = _create_particles_material()
	influencer_particles.process_material = particles_material
	influencer_particles.texture = _create_particle_texture()
	influencer_particles.amount = 6
	influencer_particles.lifetime = 0.95
	influencer_particles.one_shot = true
	influencer_particles.explosiveness = 1.0
	influencer_particles.randomness = 0.9
	influencer_particles.emitting = false
	speech_cooldown = randf_range(4.6, 8.2)
	influencer_speech_time_left = randf_range(2.0, 4.0)
	_create_humanity_indicator()
	_create_state_readability_nodes()
	base_sprite_scale = sprite_scale
	_initialize_visual_variation()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.hframes = PASSENGER_SPRITE_FRAMES
	sprite.vframes = PASSENGER_SPRITE_ROWS
	sprite.region_enabled = use_manual_frame_regions or (not use_uniform_frame_slicing)
	_load_sprite_texture()
	_roll_wander_direction(true)
	_update_label_positions()
	_update_visual()
	last_visual_state = get_state_name_for_scoring()
	humanity_changed.emit(self, humanity, max_humanity)

func set_archetype(new_archetype: Archetype) -> void:
	archetype = new_archetype
	archetype_tint = _get_archetype_tint(new_archetype)
	base_humanity_loss_per_second = base_decay_rate * _get_archetype_decay_scale(new_archetype)
	humanity_loss_per_second = base_humanity_loss_per_second
	_update_archetype_icon()
	_update_archetype_outline()
	_update_visual()

func set_initial_humanity(value: float) -> void:
	humanity = clampf(value, 0.0, max_humanity)
	is_zombie = humanity <= 24.0
	if is_zombie:
		humanity = 0.0
	_update_visual()
	humanity_changed.emit(self, humanity, max_humanity)

func get_archetype_score_value() -> int:
	if archetype == Archetype.STUDENT:
		return 2
	if archetype == Archetype.CRYPTO_BRO:
		return 8
	if archetype == Archetype.GRANDMA:
		return 5
	if archetype == Archetype.INFLUENCER:
		return 10
	return 1

func is_grandma() -> bool:
	return archetype == Archetype.GRANDMA

func is_crypto_bro() -> bool:
	return archetype == Archetype.CRYPTO_BRO

func restore_humanity_amount(amount: float) -> void:
	if is_zombie:
		return
	humanity = min(humanity + amount, max_humanity)
	_update_visual()
	humanity_changed.emit(self, humanity, max_humanity)

func set_influencer(enabled: bool) -> void:
	is_influencer = enabled
	influencer_label.visible = enabled
	influencer_aura.visible = enabled
	influencer_aura_outline.visible = enabled
	influencer_sparkle.visible = false
	influencer_particles.emitting = enabled
	if enabled:
		influencer_speech_time_left = randf_range(1.2, 2.4)
		influencer_sparkle_time_left = randf_range(0.25, 0.8)
		influencer_particle_time_left = randf_range(0.6, 1.4)
		influencer_pulse_time = 0.0
		influencer_label.scale = Vector2.ONE * 1.15
	else:
		influencer_label.scale = Vector2.ONE

func set_decay_multiplier(multiplier: float) -> void:
	humanity_loss_per_second = base_humanity_loss_per_second * multiplier

func set_aura_effectiveness_multiplier(multiplier: float) -> void:
	aura_effectiveness_multiplier = max(multiplier, 0.0)

func set_playable_bounds(bounds: Rect2) -> void:
	playable_bounds = bounds
	_clamp_to_ferry_bounds()

func set_cluster_home(new_cluster_id: int, center: Vector2, radius: float) -> void:
	cluster_id = new_cluster_id
	cluster_center = center
	cluster_radius = radius

func set_aura_focus(in_aura: bool) -> void:
	in_player_aura = in_aura
	_update_humanity_indicator_visibility()

func set_targeted(targeted: bool) -> void:
	is_targeted = targeted
	_update_humanity_indicator_visibility()

func apply_humanity_aura(in_aura: bool, delta: float) -> void:
	if in_aura:
		var recovery_rate: float = aura_recovery_rate * _get_recovery_multiplier()
		recovery_rate *= aura_effectiveness_multiplier
		if is_zombie:
			recovery_rate *= zombie_recovery_multiplier
		humanity = min(humanity + recovery_rate * delta, max_humanity)
	else:
		humanity = max(humanity - humanity_loss_per_second * delta, 0.0)

	if is_zombie and humanity > 24.0:
		is_zombie = false

	if humanity <= 24.0:
		if not is_zombie:
			_turn_into_zombie()
		return

	_update_visual()
	humanity_changed.emit(self, humanity, max_humanity)

func show_humanity_feedback(feedback_text: String = "+ Humanity", feedback_color: Color = Color(1.0, 1.0, 1.0, 1.0)) -> void:
	if is_zombie:
		return

	feedback_label.text = feedback_text
	feedback_label.visible = true
	feedback_label.position = feedback_base_position
	feedback_label.modulate = feedback_color

	if feedback_tween != null and feedback_tween.is_running():
		feedback_tween.kill()

	feedback_tween = create_tween()
	feedback_tween.parallel().tween_property(feedback_label, "position", feedback_base_position + Vector2(0.0, -18.0), 1.0)
	feedback_tween.parallel().tween_property(feedback_label, "modulate:a", 0.0, 1.0)
	feedback_tween.finished.connect(_on_feedback_tween_finished, CONNECT_ONE_SHOT)

func play_save_feedback(score_points: int) -> void:
	if is_zombie:
		return

	show_humanity_feedback("+%d" % max(score_points, 1), Color(0.58, 1.0, 0.66, 1.0))
	_trigger_save_wave()
	_trigger_save_pulse()

func _process(delta: float) -> void:
	posture_time += delta
	_update_wander(delta)
	_update_speech(delta)
	_clamp_to_ferry_bounds()
	_update_influencer_aura(delta)
	_update_state_animation(delta)
	_update_label_positions()
	if debug_sprite_alignment:
		queue_redraw()

func _draw() -> void:
	if not debug_sprite_alignment:
		return
	if not sprite.visible or passenger_texture == null:
		return

	var frame_size: Vector2 = _get_frame_source_size()
	if frame_size.x <= 0.0 or frame_size.y <= 0.0:
		return

	var scale_abs: Vector2 = Vector2(absf(sprite.scale.x), absf(sprite.scale.y))
	var center: Vector2 = sprite.position + Vector2(sprite.offset.x * scale_abs.x, sprite.offset.y * scale_abs.y)
	var half_size: Vector2 = Vector2(frame_size.x * scale_abs.x * 0.5, frame_size.y * scale_abs.y * 0.5)
	var rect: Rect2 = Rect2(center - half_size, half_size * 2.0)

	draw_rect(rect, Color(1.0, 0.22, 0.22, 0.95), false, 2.0)
	draw_line(Vector2(-10.0, 0.0), Vector2(10.0, 0.0), Color(0.2, 1.0, 0.34, 0.95), 2.0)
	draw_line(Vector2(0.0, -10.0), Vector2(0.0, 10.0), Color(0.2, 1.0, 0.34, 0.95), 2.0)
	draw_line(center + Vector2(-6.0, 0.0), center + Vector2(6.0, 0.0), Color(0.95, 0.95, 0.2, 0.9), 2.0)
	draw_line(center + Vector2(0.0, -6.0), center + Vector2(0.0, 6.0), Color(0.95, 0.95, 0.2, 0.9), 2.0)

func _update_wander(delta: float) -> void:
	var move_speed: float = wander_speed
	if is_zombie:
		move_speed *= zombie_wander_speed_multiplier

	var steering: Vector2 = _get_avoidance_vector()
	var cluster_pull: Vector2 = _get_cluster_pull()
	var zombie_chase: Vector2 = _get_zombie_chase_vector()
	var move_direction: Vector2 = wander_direction
	if steering != Vector2.ZERO:
		move_direction = (wander_direction + steering).normalized()
	if cluster_pull != Vector2.ZERO:
		move_direction = (move_direction + cluster_pull).normalized()
	if zombie_chase != Vector2.ZERO:
		move_direction = (move_direction + zombie_chase).normalized()
	if move_direction == Vector2.ZERO:
		move_direction = wander_direction

	global_position += move_direction * move_speed * delta
	wander_direction = move_direction
	wander_time_left = max(wander_time_left - delta, 0.0)
	if wander_time_left <= 0.0:
		_roll_wander_direction(false)

func _roll_wander_direction(force: bool) -> void:
	if force or wander_direction == Vector2.ZERO:
		var angle: float = randf() * TAU
		wander_direction = Vector2(cos(angle), sin(angle))
	else:
		var angle_offset: float = randf_range(-PI * 0.85, PI * 0.85)
		wander_direction = wander_direction.rotated(angle_offset).normalized()

	if wander_direction == Vector2.ZERO:
		wander_direction = Vector2.RIGHT

	wander_time_left = randf_range(wander_change_interval_min, wander_change_interval_max)

func _clamp_to_ferry_bounds() -> void:
	if playable_bounds.size.x <= 0.0 or playable_bounds.size.y <= 0.0:
		return

	var clamped_position: Vector2 = Vector2(
		clampf(global_position.x, playable_bounds.position.x, playable_bounds.end.x),
		clampf(global_position.y, playable_bounds.position.y, playable_bounds.end.y)
	)
	if clamped_position != global_position:
		global_position = clamped_position
		wander_direction = -wander_direction
		if wander_direction == Vector2.ZERO:
			wander_direction = Vector2.RIGHT

func _update_influencer_aura(delta: float = 0.0) -> void:
	if not is_influencer:
		influencer_sparkle.visible = false
		influencer_particles.emitting = false
		return

	influencer_pulse_time += delta
	var pulse: float = 1.0 + sin(influencer_pulse_time * 1.45) * 0.08
	var aura_points: PackedVector2Array = PackedVector2Array()
	for segment: int in range(29):
		var angle: float = TAU * float(segment) / 24.0
		aura_points.append(Vector2(cos(angle), sin(angle)) * 52.0)
	influencer_aura.polygon = aura_points
	influencer_aura.color = Color(0.79, 0.36, 1.0, 0.24)
	influencer_aura.scale = Vector2.ONE * pulse
	influencer_aura_outline.points = aura_points
	influencer_aura_outline.default_color = Color(0.93, 0.62, 1.0, 0.94)
	influencer_aura_outline.scale = Vector2.ONE * pulse
	influencer_particle_time_left = max(influencer_particle_time_left - delta, 0.0)
	if influencer_particle_time_left <= 0.0:
		influencer_particles.restart()
		influencer_particle_time_left = randf_range(0.8, 1.8)
	influencer_sparkle_time_left = max(influencer_sparkle_time_left - delta, 0.0)
	if influencer_sparkle_time_left <= 0.0:
		influencer_sparkle.visible = not influencer_sparkle.visible
		influencer_sparkle_time_left = randf_range(0.18, 0.65)
	influencer_sparkle.position = Vector2(12.0 + sin(influencer_pulse_time * 4.0) * 6.0, -52.0 + cos(influencer_pulse_time * 4.8) * 5.0)

func _get_cluster_pull() -> Vector2:
	if cluster_radius <= 0.0:
		return Vector2.ZERO

	var delta_to_center: Vector2 = cluster_center - global_position
	var distance_to_center: float = delta_to_center.length()
	if distance_to_center <= cluster_radius:
		return Vector2.ZERO

	var pull_strength: float = clampf((distance_to_center - cluster_radius) / cluster_radius, 0.0, 1.0)
	return delta_to_center.normalized() * pull_strength * 1.15

func _get_zombie_chase_vector() -> Vector2:
	if not is_zombie:
		return Vector2.ZERO

	var closest_target: Passenger = null
	var closest_distance: float = ZOMBIE_CHASE_RADIUS
	for passenger_node: Node in get_tree().get_nodes_in_group("passengers"):
		if passenger_node == self or not passenger_node is Passenger:
			continue
		var other: Passenger = passenger_node as Passenger
		if not other.visible or other.is_zombie:
			continue
		var distance: float = global_position.distance_to(other.global_position)
		if distance < closest_distance:
			closest_target = other
			closest_distance = distance

	if closest_target == null:
		return Vector2.ZERO

	var chase_strength: float = clampf((ZOMBIE_CHASE_RADIUS - closest_distance) / ZOMBIE_CHASE_RADIUS, 0.25, 1.0)
	return (closest_target.global_position - global_position).normalized() * chase_strength * ZOMBIE_CHASE_WEIGHT

func restore_humanity() -> void:
	if is_zombie:
		return

	humanity = min(humanity + restore_amount, max_humanity)
	_update_visual()
	humanity_changed.emit(self, humanity, max_humanity)

func force_scroller_state() -> void:
	if is_zombie:
		return

	humanity = min(humanity, 40.0)
	_update_visual()
	humanity_changed.emit(self, humanity, max_humanity)

func force_distracted_state() -> void:
	if is_zombie:
		return

	humanity = 62.0
	_update_visual()
	humanity_changed.emit(self, humanity, max_humanity)

func _turn_into_zombie() -> void:
	if is_zombie:
		return

	is_zombie = true
	humanity = 0.0
	_show_speech_line(ZOMBIE_SPEECH_LINE)
	_update_visual()
	_trigger_zombie_flash()
	became_zombie.emit(self)
	humanity_changed.emit(self, humanity, max_humanity)

func _update_visual() -> void:
	var state_name: String = get_state_name_for_scoring()
	var previous_state: String = last_visual_state
	if is_zombie:
		body.color = Color(0.12, 0.16, 0.24, 1.0)
		shirt.color = Color(0.24, 0.32, 0.44, 0.92)
		_update_sprite_for_state("Zombie")
		_update_state_glow(Color(0.24, 0.78, 1.0, 1.0), ZOMBIE_GLOW_SCALE, Vector2(ZOMBIE_GLOW_OFFSET.x * _get_visual_direction(), ZOMBIE_GLOW_OFFSET.y))
		_update_phone_visuals(true, Color(0.28, 0.82, 1.0, 0.95), 1.35)
		_update_humanity_indicator()
		_update_label_positions()
		if _is_state_worse(previous_state, state_name):
			_trigger_state_transition(state_name)
		last_visual_state = state_name
		return

	if state_name == "Human":
		body.color = Color(0.84, 0.86, 0.9, 1.0)
		shirt.color = shirt_color
		_update_state_glow(Color(0.2, 0.4, 1.0, 0.0), 1.0, Vector2.ZERO)
		_update_phone_visuals(false, Color.TRANSPARENT, 1.0)
	elif state_name == "Distracted":
		body.color = Color(0.94, 0.9, 0.68, 1.0)
		shirt.color = shirt_color.lightened(0.06)
		_update_state_glow(Color(0.92, 0.84, 0.34, 0.25), 1.1, Vector2(6.0 * _get_visual_direction(), -2.0))
		_update_phone_visuals(true, Color(0.96, 0.9, 0.34, 0.42), 0.82)
	else:
		body.color = Color(0.42, 0.56, 0.78, 1.0)
		shirt.color = shirt_color.darkened(0.08)
		_update_state_glow(Color(0.2, 0.68, 1.0, 0.78), 1.68, Vector2(12.0 * _get_visual_direction(), 1.0))
		_update_phone_visuals(true, Color(0.24, 0.76, 1.0, 0.9), 1.28)

	_update_sprite_for_state(state_name)
	_update_humanity_indicator()
	_update_label_positions()
	if _is_state_worse(previous_state, state_name):
		_trigger_state_transition(state_name)
	last_visual_state = state_name

func _get_state_name() -> String:
	if humanity >= 75.0:
		return "Human"
	if humanity >= 50.0:
		return "Distracted"
	return "Scroller"

func get_state_name_for_scoring() -> String:
	if is_zombie:
		return "Zombie"
	return _get_state_name()

func _on_feedback_tween_finished() -> void:
	feedback_label.visible = false
	feedback_label.position = feedback_base_position
	feedback_label.modulate = Color(1.0, 1.0, 1.0, 1.0)

func _update_speech(delta: float) -> void:
	if speech_time_left > 0.0:
		speech_time_left = max(speech_time_left - delta, 0.0)
		if speech_time_left <= 0.0:
			speech_label.visible = false
			speech_label.modulate = Color(1.0, 1.0, 1.0, 1.0)

	speech_cooldown = max(speech_cooldown - delta, 0.0)
	if speech_cooldown > 0.0 or speech_time_left > 0.0:
		if is_influencer and not is_zombie and speech_time_left <= 0.0:
			influencer_speech_time_left = max(influencer_speech_time_left - delta, 0.0)
			if influencer_speech_time_left <= 0.0:
				if randf() < 0.92:
					influencer_speech_time_left = randf_range(7.2, 12.6)
					return
				_show_speech_line(INFLUENCER_SPEECH_LINES[randi() % INFLUENCER_SPEECH_LINES.size()])
				influencer_speech_time_left = randf_range(9.0, 14.8)
		return

	if is_zombie:
		if randf() < 0.93:
			speech_cooldown = randf_range(10.5, 16.2)
			return
		_show_speech_line(ZOMBIE_SPEECH_LINE)
	elif is_influencer:
		if randf() < 0.92:
			speech_cooldown = randf_range(9.0, 15.0)
			return
		_show_speech_line(INFLUENCER_SPEECH_LINES[randi() % INFLUENCER_SPEECH_LINES.size()])
		influencer_speech_time_left = randf_range(9.6, 15.2)
	else:
		if randf() < 0.94:
			speech_cooldown = randf_range(10.8, 17.4)
			return
		var speech_lines: PackedStringArray = HUMAN_SPEECH_LINES
		if archetype == Archetype.CRYPTO_BRO:
			speech_lines = CRYPTO_SPEECH_LINES
		elif archetype == Archetype.GRANDMA:
			speech_lines = GRANDMA_SPEECH_LINES
		_show_speech_line(speech_lines[randi() % speech_lines.size()])

func _show_speech_line(line: String) -> void:
	if not speech_label.visible and _count_visible_speech_bubbles() >= 1:
		return

	speech_label.text = line
	speech_label.visible = true
	speech_label.modulate = Color(1.0, 1.0, 1.0, 0.0)
	speech_time_left = SPEECH_DURATION_SECONDS
	if speech_tween != null and speech_tween.is_running():
		speech_tween.kill()
	speech_tween = create_tween()
	speech_tween.tween_property(speech_label, "modulate:a", 1.0, 0.22)
	speech_tween.tween_interval(SPEECH_DURATION_SECONDS * 0.52)
	speech_tween.tween_property(speech_label, "modulate:a", 0.0, SPEECH_DURATION_SECONDS * 0.48)
	if is_zombie:
		speech_cooldown = randf_range(10.8, 16.8)
	elif is_influencer:
		speech_cooldown = randf_range(9.4, 15.0)
	else:
		speech_cooldown = randf_range(11.0, 17.4)

func _update_sprite_for_state(state_name: String) -> void:
	if passenger_texture != null:
		sprite.texture = passenger_texture
		if use_manual_frame_regions:
			sprite.hframes = 1
			sprite.vframes = 1
			sprite.region_enabled = true
			var manual_region: Rect2 = _get_manual_region_for_frame(_get_frame_for_state(state_name))
			sprite.region_rect = manual_region
			sprite.offset = _get_manual_frame_offset_for_state(state_name)
			_apply_sprite_scale(sprite_frame_size)
		elif use_uniform_frame_slicing:
			sprite.region_enabled = false
			sprite.hframes = PASSENGER_SPRITE_FRAMES
			sprite.vframes = PASSENGER_SPRITE_ROWS
			sprite.frame = _get_frame_for_state(state_name)
			sprite.offset = Vector2.ZERO
			_apply_sprite_scale(sprite_frame_size)
		else:
			sprite.hframes = 1
			sprite.vframes = 1
			sprite.region_enabled = true
			var region_rect: Rect2 = _get_frame_region_for_state(state_name)
			sprite.region_rect = region_rect
			sprite.offset = _get_frame_offset_for_state(state_name)
			_apply_sprite_scale(sprite_frame_size)
			sprite.scale *= _get_frame_scale_for_state(state_name)
		sprite.self_modulate = _get_state_sprite_tint(state_name)
		sprite.visible = true
		body.visible = false
		shirt.visible = false
	else:
		sprite.visible = false
		body.visible = true
		shirt.visible = true

func _update_state_glow(glow_color: Color, glow_scale: float, glow_offset: Vector2) -> void:
	state_glow.visible = glow_color.a > 0.0
	state_glow.modulate = glow_color
	state_glow.scale = Vector2.ONE * glow_scale
	state_glow.position = glow_offset

func _get_frame_for_state(state_name: String) -> int:
	if state_name == "Human":
		return 0
	if state_name == "Distracted":
		return 1
	if state_name == "Scroller":
		return 2
	return 3

func _load_sprite_texture() -> void:
	if not ResourceLoader.exists(PASSENGER_SPRITE_PATH):
		passenger_texture = null
		sprite.visible = false
		body.visible = true
		shirt.visible = true
		return

	passenger_texture = load(PASSENGER_SPRITE_PATH) as Texture2D
	if passenger_texture == null:
		sprite.visible = false
		body.visible = true
		shirt.visible = true
		return

	sprite.texture = passenger_texture
	_validate_sprite_sheet_config(passenger_texture)
	if use_manual_frame_regions:
		sprite.hframes = 1
		sprite.vframes = 1
		sprite.region_enabled = true
		sprite_frame_size = _get_manual_canonical_size()
	elif use_uniform_frame_slicing:
		sprite.hframes = PASSENGER_SPRITE_FRAMES
		sprite.vframes = PASSENGER_SPRITE_ROWS
		sprite.region_enabled = false
		sprite_frame_size = Vector2(
			float(passenger_texture.get_width()) / float(max(PASSENGER_SPRITE_FRAMES, 1)),
			float(passenger_texture.get_height()) / float(max(PASSENGER_SPRITE_ROWS, 1))
		)
	else:
		_build_runtime_frame_regions(passenger_texture)
		sprite_frame_size = _get_canonical_frame_size()
	_apply_sprite_scale(sprite_frame_size)
	sprite.visible = true
	body.visible = false
	shirt.visible = false
	state_glow.position = Vector2.ZERO
	state_glow.scale = Vector2.ONE
	state_glow.visible = true

func _apply_sprite_scale(texture_size: Vector2) -> void:
	var largest_dimension: float = max(texture_size.x, texture_size.y)
	if largest_dimension <= 0.0:
		sprite.scale = Vector2.ONE * sprite_scale
		return

	var computed_scale: float = TARGET_SPRITE_SIZE / largest_dimension
	sprite.scale = Vector2(computed_scale * _get_visual_direction(), computed_scale)

func _update_label_positions() -> void:
	var visual_half_height: float = 9.0
	if sprite.visible and passenger_texture != null:
		var frame_size: Vector2 = _get_frame_source_size()
		visual_half_height = frame_size.y * absf(sprite.scale.y) * 0.5

	influencer_label.position = Vector2(-7.0, -visual_half_height - 30.0)
	influencer_sparkle.position = Vector2(12.0, -visual_half_height - 40.0)
	feedback_base_position = Vector2(-30.0, -visual_half_height - 52.0)
	feedback_label.position = feedback_base_position
	speech_label.position = Vector2(-82.0, -visual_half_height - 72.0)
	shirt.position = Vector2.ZERO
	shirt.scale = Vector2(_get_visual_direction() * visual_scale_variation, visual_scale_variation)
	if humanity_indicator != null:
		humanity_indicator.position = Vector2(-20.0, -visual_half_height - 22.0)
	if archetype_icon_label != null:
		archetype_icon_label.position = Vector2(-10.0, -visual_half_height - 42.0)
	if state_transition_label != null:
		state_transition_label.position = Vector2(-52.0, -visual_half_height - 58.0)
	if state_transition_flash != null:
		state_transition_flash.position = Vector2(0.0, -6.0)
	if save_wave_sprite != null:
		save_wave_sprite.position = Vector2(0.0, -2.0)
	if phone_rect != null:
		phone_rect.position = Vector2(13.0 * _get_visual_direction(), 6.0)
	if phone_glow != null:
		phone_glow.position = Vector2(13.0 * _get_visual_direction(), 6.0)
	_influence_particles_position(visual_half_height)

func _count_visible_speech_bubbles() -> int:
	var count: int = 0
	for passenger_node: Node in get_tree().get_nodes_in_group("passengers"):
		if passenger_node is Passenger and (passenger_node as Passenger).speech_label.visible:
			count += 1
	return count

func _sync_cluster_speech(line: String) -> void:
	if _count_visible_speech_bubbles() >= 1:
		return

	for passenger_node: Node in get_tree().get_nodes_in_group("passengers"):
		if passenger_node == self or not passenger_node is Passenger:
			continue
		var other: Passenger = passenger_node as Passenger
		if other.cluster_id != cluster_id:
			continue
		if other.is_zombie or other.speech_label.visible:
			continue
		if global_position.distance_to(other.global_position) > cluster_radius * 1.15:
			continue
		if _count_visible_speech_bubbles() >= 2:
			return
		other._show_speech_line(line)
		return

func _initialize_visual_variation() -> void:
	visual_scale_variation = 1.0
	shirt_color = SHIRT_COLORS[randi() % SHIRT_COLORS.size()]
	shirt.color = shirt_color
	sprite_scale = base_sprite_scale
	var tint_shift: float = randf_range(-0.06, 0.06)
	base_sprite_tint = Color(1.0 + tint_shift, 1.0 + tint_shift * 0.5, 1.0 - tint_shift * 0.35, 1.0)
	sprite.self_modulate = base_sprite_tint
	if randf() < 0.5:
		sprite.flip_h = true
		body.scale.x = -1.0
	else:
		sprite.flip_h = false
		body.scale.x = 1.0

func _create_glow_texture() -> Texture2D:
	var image_size: int = 96
	var image: Image = Image.create(image_size, image_size, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(float(image_size - 1) * 0.5, float(image_size - 1) * 0.5)
	for y: int in range(image_size):
		for x: int in range(image_size):
			var distance: float = center.distance_to(Vector2(float(x), float(y))) / center.x
			var alpha: float = clampf(1.0 - pow(distance, 1.7), 0.0, 1.0)
			image.set_pixel(x, y, Color(0.65, 0.82, 1.0, alpha))
	return ImageTexture.create_from_image(image)

func _create_particle_texture() -> Texture2D:
	var image: Image = Image.create(8, 8, false, Image.FORMAT_RGBA8)
	for y: int in range(8):
		for x: int in range(8):
			var distance: float = Vector2(3.5, 3.5).distance_to(Vector2(float(x), float(y))) / 3.5
			image.set_pixel(x, y, Color(0.83, 0.62, 1.0, clampf(1.0 - distance, 0.0, 1.0)))
	return ImageTexture.create_from_image(image)

func _create_particles_material() -> ParticleProcessMaterial:
	var material: ParticleProcessMaterial = ParticleProcessMaterial.new()
	material.direction = Vector3(0.0, -1.0, 0.0)
	material.spread = 180.0
	material.gravity = Vector3.ZERO
	material.initial_velocity_min = 4.0
	material.initial_velocity_max = 10.0
	material.angular_velocity_min = -25.0
	material.angular_velocity_max = 25.0
	material.scale_min = 0.4
	material.scale_max = 0.75
	var scale_curve_texture: CurveTexture = CurveTexture.new()
	scale_curve_texture.curve = Curve.new()
	material.scale_curve = scale_curve_texture
	return material

func _influence_particles_position(visual_half_height: float) -> void:
	influencer_particles.position = Vector2(0.0, -visual_half_height - 6.0)

func _create_humanity_indicator() -> void:
	humanity_indicator = Node2D.new()
	humanity_indicator.name = "HumanityIndicator"
	humanity_indicator.z_index = 9
	humanity_indicator.z_as_relative = false
	humanity_indicator.visible = false
	add_child(humanity_indicator)

	humanity_segments.clear()
	for index: int in range(HUMANITY_SEGMENT_COUNT):
		var segment: Polygon2D = Polygon2D.new()
		segment.polygon = PackedVector2Array([
			Vector2(0.0, 0.0),
			Vector2(7.0, 0.0),
			Vector2(7.0, 4.0),
			Vector2(0.0, 4.0)
		])
		segment.position = Vector2(float(index) * 8.0, 0.0)
		segment.color = Color(0.08, 0.1, 0.12, 0.58)
		humanity_indicator.add_child(segment)
		humanity_segments.append(segment)

func _create_state_readability_nodes() -> void:
	archetype_outline = Line2D.new()
	archetype_outline.z_index = 7
	archetype_outline.z_as_relative = false
	archetype_outline.width = 2.9
	archetype_outline.closed = true
	archetype_outline.default_color = _get_archetype_outline_color()
	archetype_outline.position = Vector2(0.0, 6.0)
	var outline_points: PackedVector2Array = PackedVector2Array()
	for segment: int in range(24):
		var angle: float = TAU * float(segment) / 24.0
		outline_points.append(Vector2(cos(angle) * 16.0, sin(angle) * 12.0))
	archetype_outline.points = outline_points
	add_child(archetype_outline)

	archetype_icon_label = Label.new()
	archetype_icon_label.z_index = 10
	archetype_icon_label.z_as_relative = false
	archetype_icon_label.add_theme_font_size_override("font_size", 16)
	archetype_icon_label.visible = true
	add_child(archetype_icon_label)

	phone_glow = Sprite2D.new()
	phone_glow.texture = _create_glow_texture()
	phone_glow.centered = true
	phone_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	phone_glow.scale = Vector2.ONE * 0.48
	phone_glow.visible = false
	phone_glow.z_index = 4
	phone_glow.z_as_relative = false
	add_child(phone_glow)

	phone_rect = Polygon2D.new()
	phone_rect.polygon = PackedVector2Array([
		Vector2(-3.0, -6.0),
		Vector2(3.0, -6.0),
		Vector2(3.0, 6.0),
		Vector2(-3.0, 6.0)
	])
	phone_rect.color = Color(0.1, 0.12, 0.16, 0.96)
	phone_rect.visible = false
	phone_rect.z_index = 6
	phone_rect.z_as_relative = false
	add_child(phone_rect)

	save_wave_sprite = Sprite2D.new()
	save_wave_sprite.texture = _create_glow_texture()
	save_wave_sprite.centered = true
	save_wave_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	save_wave_sprite.scale = Vector2.ONE * 0.42
	save_wave_sprite.modulate = Color(0.48, 1.0, 0.62, 0.0)
	save_wave_sprite.visible = false
	save_wave_sprite.z_index = 8
	save_wave_sprite.z_as_relative = false
	add_child(save_wave_sprite)

	state_transition_flash = Sprite2D.new()
	state_transition_flash.texture = _create_glow_texture()
	state_transition_flash.centered = true
	state_transition_flash.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	state_transition_flash.scale = Vector2.ONE * 0.8
	state_transition_flash.visible = false
	state_transition_flash.z_index = 8
	state_transition_flash.z_as_relative = false
	add_child(state_transition_flash)

	state_transition_label = Label.new()
	state_transition_label.z_index = 11
	state_transition_label.z_as_relative = false
	state_transition_label.add_theme_font_size_override("font_size", 16)
	state_transition_label.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0, 1.0))
	state_transition_label.visible = false
	add_child(state_transition_label)

	_update_archetype_outline()

func _update_humanity_indicator() -> void:
	if humanity_segments.is_empty():
		return

	var ratio: float = 0.0
	if max_humanity > 0.0:
		ratio = clampf(humanity / max_humanity, 0.0, 1.0)
	var lit_segments: int = int(ceil(ratio * float(HUMANITY_SEGMENT_COUNT)))
	if ratio <= 0.24 and lit_segments == 0:
		lit_segments = 1
	var active_color: Color = _get_humanity_indicator_color(ratio)

	for index: int in range(HUMANITY_SEGMENT_COUNT):
		var segment: Polygon2D = humanity_segments[index]
		if index < lit_segments:
			segment.color = active_color
		else:
			segment.color = Color(0.08, 0.1, 0.12, 0.58)
	_update_humanity_indicator_visibility()

func _update_humanity_indicator_visibility() -> void:
	if humanity_indicator == null:
		return
	var should_show: bool = in_player_aura or is_zombie
	if max_humanity > 0.0 and humanity / max_humanity < 0.5:
		should_show = true
	humanity_indicator.visible = should_show

func _update_archetype_icon() -> void:
	if archetype_icon_label == null:
		return
	if archetype == Archetype.STUDENT:
		archetype_icon_label.text = "🎒"
		archetype_icon_label.add_theme_color_override("font_color", Color(0.95, 0.86, 0.24, 0.98))
	elif archetype == Archetype.CRYPTO_BRO:
		archetype_icon_label.text = "₿"
		archetype_icon_label.add_theme_color_override("font_color", Color(1.0, 0.74, 0.2, 0.98))
	elif archetype == Archetype.GRANDMA:
		archetype_icon_label.text = "♥"
		archetype_icon_label.add_theme_color_override("font_color", Color(1.0, 0.58, 0.62, 0.98))
	elif archetype == Archetype.INFLUENCER:
		archetype_icon_label.text = "✦"
		archetype_icon_label.add_theme_color_override("font_color", Color(0.89, 0.62, 1.0, 0.98))
	else:
		archetype_icon_label.text = "💼"
		archetype_icon_label.add_theme_color_override("font_color", Color(0.84, 0.9, 0.98, 0.98))

func _update_archetype_outline() -> void:
	if archetype_outline == null:
		return
	archetype_outline.default_color = _get_archetype_outline_color()

func _get_archetype_outline_color() -> Color:
	if archetype == Archetype.GRANDMA:
		return Color(1.0, 0.84, 0.34, 0.98)
	if archetype == Archetype.STUDENT:
		return Color(0.4, 0.94, 0.48, 0.96)
	if archetype == Archetype.CRYPTO_BRO:
		return Color(1.0, 0.62, 0.22, 0.96)
	if archetype == Archetype.INFLUENCER:
		return Color(0.78, 0.46, 1.0, 0.98)
	return Color(0.96, 0.98, 1.0, 0.96)

func _update_phone_visuals(visible: bool, glow_color: Color, glow_scale: float) -> void:
	if phone_rect != null:
		phone_rect.visible = visible
	if phone_glow != null:
		phone_glow.visible = visible and glow_color.a > 0.0
		phone_glow.modulate = glow_color
		phone_glow.scale = Vector2.ONE * glow_scale

func _update_state_animation(_delta: float) -> void:
	var state_name: String = get_state_name_for_scoring()
	var sway_rotation: float = 0.0
	var tilt_rotation: float = 0.0
	var offset_y: float = 0.0
	var phone_rotation: float = 0.0
	if state_name == "Distracted":
		tilt_rotation = sin(posture_time * 1.4) * 0.03
		offset_y = abs(sin(posture_time * 1.1)) * 1.5
		phone_rotation = -0.34 + sin(posture_time * 1.8) * 0.16
	elif state_name == "Scroller":
		tilt_rotation = -0.22
		offset_y = 4.0 + abs(sin(posture_time * 1.2)) * 1.2
		phone_rotation = -0.74
	elif state_name == "Zombie":
		sway_rotation = sin(posture_time * 1.9) * 0.08 + sin(posture_time * 8.2) * 0.024
		tilt_rotation = -0.18
		offset_y = 5.0 + abs(sin(posture_time * 1.4)) * 1.4 + abs(sin(posture_time * 9.6)) * 0.35
		phone_rotation = -0.74

	if sprite.visible:
		sprite.rotation = sway_rotation + tilt_rotation
		sprite.position = Vector2(0.0, offset_y)
	if body.visible:
		body.rotation = sway_rotation + tilt_rotation
		body.position = Vector2(0.0, offset_y)
		shirt.rotation = sway_rotation + tilt_rotation
		shirt.position = Vector2(0.0, offset_y)
	if phone_rect != null:
		phone_rect.rotation = phone_rotation
	if phone_glow != null:
		phone_glow.rotation = phone_rotation

	if humanity_indicator != null and humanity_indicator.visible:
		var ratio: float = 1.0
		if max_humanity > 0.0:
			ratio = clampf(humanity / max_humanity, 0.0, 1.0)
		if ratio < 0.25:
			var low_pulse: float = 0.92 + (sin(posture_time * 2.1) + 1.0) * 0.09
			humanity_indicator.scale = Vector2.ONE * low_pulse
			humanity_indicator.modulate = Color(1.0, 1.0, 1.0, 0.84 + (sin(posture_time * 2.1) + 1.0) * 0.08)
		else:
			humanity_indicator.scale = Vector2.ONE
			humanity_indicator.modulate = Color(1.0, 1.0, 1.0, 1.0)

func _get_humanity_indicator_color(ratio: float) -> Color:
	if ratio >= 0.75:
		return Color(0.24, 0.9, 0.32, 0.95)
	if ratio >= 0.5:
		return Color(0.95, 0.86, 0.24, 0.95)
	if ratio >= 0.25:
		return Color(0.96, 0.56, 0.2, 0.95)
	return Color(0.94, 0.26, 0.24, 0.95)

func _get_visual_direction() -> float:
	if sprite.flip_h:
		return -1.0
	return 1.0

func _get_state_sprite_tint(state_name: String) -> Color:
	var warmth_tint: Color = Color(1.0, 1.0, 1.0, 1.0)
	if archetype == Archetype.GRANDMA:
		warmth_tint = Color(1.1, 1.02, 0.9, 1.0)
	if state_name == "Human":
		return base_sprite_tint.lerp(archetype_tint, 0.08).lerp(warmth_tint, 0.2)
	if state_name == "Distracted":
		return base_sprite_tint.lerp(Color(1.08, 1.0, 0.78, 1.0), 0.24).lerp(archetype_tint, 0.16).lerp(warmth_tint, 0.22)
	if state_name == "Scroller":
		return base_sprite_tint.darkened(0.18).lerp(Color(0.58, 0.78, 1.18, 1.0), 0.56).lerp(archetype_tint, 0.16).lerp(warmth_tint, 0.16)
	if state_name == "Zombie":
		return base_sprite_tint.darkened(0.44).lerp(Color(0.34, 0.54, 1.2, 1.0), 0.8).lerp(archetype_tint, 0.14).lerp(warmth_tint, 0.1)
	return base_sprite_tint.lerp(archetype_tint, 0.14).lerp(warmth_tint, 0.2)

func _is_state_worse(previous_state: String, current_state: String) -> bool:
	if previous_state == "":
		return false
	return _get_state_rank(current_state) > _get_state_rank(previous_state)

func _get_state_rank(state_name: String) -> int:
	if state_name == "Human":
		return 0
	if state_name == "Distracted":
		return 1
	if state_name == "Scroller":
		return 2
	if state_name == "Zombie":
		return 3
	return 0

func _get_frame_source_size() -> Vector2:
	if use_uniform_frame_slicing and passenger_texture != null:
		return Vector2(
			float(passenger_texture.get_width()) / float(max(PASSENGER_SPRITE_FRAMES, 1)),
			float(passenger_texture.get_height()) / float(max(PASSENGER_SPRITE_ROWS, 1))
		)
	if sprite_frame_size != Vector2.ZERO:
		return sprite_frame_size
	if sprite.region_enabled:
		return sprite.region_rect.size
	if passenger_texture == null:
		return Vector2.ZERO
	var width: float = passenger_texture.get_width() / float(max(PASSENGER_SPRITE_FRAMES, 1))
	var height: float = passenger_texture.get_height() / float(max(PASSENGER_SPRITE_ROWS, 1))
	return Vector2(width, height)

func _validate_sprite_sheet_config(texture: Texture2D) -> void:
	if texture == null:
		return
	var width: int = texture.get_width()
	var height: int = texture.get_height()
	if width % PASSENGER_SPRITE_FRAMES != 0:
		push_warning("Passenger sprite sheet width is not divisible by hframes.")
	if height % PASSENGER_SPRITE_ROWS != 0:
		push_warning("Passenger sprite sheet height is not divisible by vframes.")
	if width <= 0 or height <= 0:
		push_warning("Passenger sprite sheet has invalid dimensions.")

func _get_frame_region_for_state(state_name: String) -> Rect2:
	var frame_index: int = _get_frame_for_state(state_name)
	if use_manual_frame_regions:
		return _get_manual_region_for_frame(frame_index)
	if frame_index == 2 and frame3_use_manual_region:
		return frame3_manual_region
	if frame_index == 3 and frame4_use_manual_region:
		return frame4_manual_region
	if runtime_frame_regions.size() == PASSENGER_SPRITE_FRAMES:
		frame_index = clampi(frame_index, 0, runtime_frame_regions.size() - 1)
		return runtime_frame_regions[frame_index]
	return _get_fallback_region_for_frame(frame_index)

func _get_frame_offset_for_state(state_name: String) -> Vector2:
	var frame_index: int = _get_frame_for_state(state_name)
	if use_manual_frame_regions:
		return _get_manual_frame_offset_for_state(state_name)
	if frame_index == 2 and frame3_use_manual_region:
		return frame3_manual_offset
	if frame_index == 3 and frame4_use_manual_region:
		return frame4_manual_offset
	var frame_offset: Vector2 = Vector2.ZERO
	if runtime_frame_offsets.size() == PASSENGER_SPRITE_FRAMES:
		frame_index = clampi(frame_index, 0, runtime_frame_offsets.size() - 1)
		frame_offset = runtime_frame_offsets[frame_index]
	if frame_index == 2:
		frame_offset += frame3_offset_bias
	return frame_offset

func _get_frame_scale_for_state(state_name: String) -> float:
	var frame_index: int = _get_frame_for_state(state_name)
	if frame_index == 2 and frame3_use_manual_region:
		return frame3_manual_scale
	if frame_index == 3 and frame4_use_manual_region:
		return frame4_manual_scale
	var frame_scale: float = 1.0
	if runtime_frame_scale_factors.size() == PASSENGER_SPRITE_FRAMES:
		frame_index = clampi(frame_index, 0, runtime_frame_scale_factors.size() - 1)
		frame_scale = runtime_frame_scale_factors[frame_index]
	if frame_index == 2:
		frame_scale *= frame3_scale_bias
	return frame_scale

func _get_canonical_frame_size() -> Vector2:
	if runtime_canonical_body_size != Vector2.ZERO:
		return runtime_canonical_body_size
	if use_manual_frame_regions:
		return _get_manual_canonical_size()
	if runtime_frame_regions.is_empty():
		return _get_fallback_region_for_frame(0).size
	var max_width: float = 1.0
	var max_height: float = 1.0
	for region_rect: Rect2 in runtime_frame_regions:
		max_width = maxf(max_width, region_rect.size.x)
		max_height = maxf(max_height, region_rect.size.y)
	return Vector2(max_width, max_height)

func _get_manual_region_for_frame(frame_index: int) -> Rect2:
	var clamped_index: int = clampi(frame_index, 0, MANUAL_FRAME_REGIONS.size() - 1)
	return MANUAL_FRAME_REGIONS[clamped_index]

func _get_manual_canonical_size() -> Vector2:
	var max_width: float = 1.0
	var max_height: float = 1.0
	for region_rect: Rect2 in MANUAL_FRAME_REGIONS:
		max_width = maxf(max_width, region_rect.size.x)
		max_height = maxf(max_height, region_rect.size.y)
	return Vector2(max_width, max_height)

func _get_manual_frame_offset_for_state(state_name: String) -> Vector2:
	var frame_index: int = _get_frame_for_state(state_name)
	var current_region: Rect2 = _get_manual_region_for_frame(frame_index)
	var base_region: Rect2 = _get_manual_region_for_frame(0)
	var current_anchor: Vector2 = Vector2(current_region.position.x + current_region.size.x * 0.5, current_region.end.y)
	var base_anchor: Vector2 = Vector2(base_region.position.x + base_region.size.x * 0.5, base_region.end.y)
	return base_anchor - current_anchor

func _build_runtime_frame_regions(texture: Texture2D) -> void:
	runtime_frame_regions.clear()
	runtime_frame_offsets.clear()
	runtime_frame_scale_factors.clear()
	runtime_canonical_body_size = Vector2.ZERO
	if texture == null:
		return

	var image: Image = texture.get_image()
	if image == null:
		return

	var texture_width: int = image.get_width()
	var texture_height: int = image.get_height()
	if texture_width <= 0 or texture_height <= 0:
		return

	var detected_regions: Array[Rect2] = []
	var frame_anchors: Array[Vector2] = []
	var canonical_body_size: Vector2 = Vector2(1.0, 1.0)

	for frame_index: int in range(PASSENGER_SPRITE_FRAMES):
		var fallback_rect: Rect2 = _get_fallback_region_for_frame(frame_index)
		var slice_start_x: int = int(fallback_rect.position.x)
		var slice_end_x: int = int(fallback_rect.end.x) - 1
		var detected_rect: Rect2 = _find_nontransparent_region_in_slice(image, slice_start_x, slice_end_x)
		if detected_rect.size.x <= 0.0 or detected_rect.size.y <= 0.0:
			detected_rect = fallback_rect
		detected_rect = _trim_region_to_body_width(detected_rect, fallback_rect, frame_index)
		detected_regions.append(detected_rect)
		canonical_body_size.x = maxf(canonical_body_size.x, detected_rect.size.x)
		canonical_body_size.y = maxf(canonical_body_size.y, detected_rect.size.y)

		# Keep a full slice region to avoid clipping when source sheets change layout.
		runtime_frame_regions.append(Rect2(fallback_rect.position.x, 0.0, fallback_rect.size.x, float(texture_height)))
		frame_anchors.append(_get_region_anchor(image, detected_rect))

	if detected_regions.size() != PASSENGER_SPRITE_FRAMES:
		return

	var base_anchor_x: float = frame_anchors[0].x
	var base_anchor_y: float = frame_anchors[0].y
	for frame_index: int in range(detected_regions.size()):
		var frame_anchor: Vector2 = frame_anchors[frame_index]
		runtime_frame_offsets.append(Vector2(base_anchor_x - frame_anchor.x, base_anchor_y - frame_anchor.y))

		var frame_size: Vector2 = detected_regions[frame_index].size
		var scale_x: float = canonical_body_size.x / maxf(frame_size.x, 1.0)
		var scale_y: float = canonical_body_size.y / maxf(frame_size.y, 1.0)
		var frame_scale: float = clampf(minf(scale_x, scale_y), 0.86, 1.26)
		runtime_frame_scale_factors.append(frame_scale)

	runtime_canonical_body_size = canonical_body_size

func _get_region_anchor(image: Image, region_rect: Rect2) -> Vector2:
	var min_x: int = int(floor(region_rect.position.x))
	var max_x: int = int(ceil(region_rect.end.x)) - 1
	var min_y: int = int(floor(region_rect.position.y))
	var max_y: int = int(ceil(region_rect.end.y)) - 1
	if max_x < min_x or max_y < min_y:
		return Vector2(region_rect.position.x + region_rect.size.x * 0.5, region_rect.end.y)

	var feet_band_start: int = maxi(min_y, max_y - int(float(max_y - min_y + 1) * 0.22))
	var feet_weighted_x_sum: float = 0.0
	var feet_weight_sum: float = 0.0
	for y: int in range(feet_band_start, max_y + 1):
		for x: int in range(min_x, max_x + 1):
			var alpha_value: float = image.get_pixel(x, y).a * 255.0
			if alpha_value >= SPRITE_ALPHA_THRESHOLD:
				feet_weighted_x_sum += float(x) * alpha_value
				feet_weight_sum += alpha_value

	if feet_weight_sum > 0.0:
		return Vector2(feet_weighted_x_sum / feet_weight_sum, region_rect.end.y)

	var lower_start_y: int = mini(max_y, maxi(min_y, min_y + int(float(max_y - min_y) * 0.55)))
	var weighted_x_sum: float = 0.0
	var weight_sum: float = 0.0
	for y: int in range(lower_start_y, max_y + 1):
		for x: int in range(min_x, max_x + 1):
			var alpha_value: float = image.get_pixel(x, y).a * 255.0
			if alpha_value >= SPRITE_ALPHA_THRESHOLD:
				weighted_x_sum += float(x) * alpha_value
				weight_sum += alpha_value

	var anchor_x: float = region_rect.position.x + region_rect.size.x * 0.5
	if weight_sum > 0.0:
		anchor_x = weighted_x_sum / weight_sum
	return Vector2(anchor_x, region_rect.end.y)

func _fit_rect_inside_bounds(rect: Rect2, bounds: Rect2) -> Rect2:
	var fitted: Rect2 = rect
	if fitted.size.x > bounds.size.x:
		fitted.size.x = bounds.size.x
	if fitted.size.y > bounds.size.y:
		fitted.size.y = bounds.size.y

	if fitted.position.x < bounds.position.x:
		fitted.position.x = bounds.position.x
	if fitted.end.x > bounds.end.x:
		fitted.position.x = bounds.end.x - fitted.size.x
	if fitted.position.y < bounds.position.y:
		fitted.position.y = bounds.position.y
	if fitted.end.y > bounds.end.y:
		fitted.position.y = bounds.end.y - fitted.size.y
	return fitted

func _get_fallback_region_for_frame(frame_index: int) -> Rect2:
	if passenger_texture == null:
		return Rect2()
	var texture_width: float = float(passenger_texture.get_width())
	var texture_height: float = float(passenger_texture.get_height())
	var slice_width: float = texture_width / float(max(PASSENGER_SPRITE_FRAMES, 1))
	var clamped_index: int = clampi(frame_index, 0, PASSENGER_SPRITE_FRAMES - 1)
	return Rect2(slice_width * float(clamped_index), 0.0, slice_width, texture_height)

func _find_nontransparent_region_in_slice(image: Image, x_start: int, x_end: int) -> Rect2:
	var width: int = image.get_width()
	var height: int = image.get_height()
	var clamped_start: int = clampi(x_start, 0, width - 1)
	var clamped_end: int = clampi(x_end, 0, width - 1)
	if clamped_end < clamped_start:
		return Rect2()

	var min_x: int = clamped_end
	var max_x: int = clamped_start
	var min_y: int = height - 1
	var max_y: int = 0
	var found_pixel: bool = false

	for x: int in range(clamped_start, clamped_end + 1):
		for y: int in range(height):
			if image.get_pixel(x, y).a * 255.0 >= SPRITE_ALPHA_THRESHOLD:
				found_pixel = true
				min_x = mini(min_x, x)
				max_x = maxi(max_x, x)
				min_y = mini(min_y, y)
				max_y = maxi(max_y, y)

	if not found_pixel:
		return Rect2()

	var padded_min_x: int = maxi(min_x - int(SPRITE_REGION_PADDING), clamped_start)
	var padded_max_x: int = mini(max_x + int(SPRITE_REGION_PADDING), clamped_end)
	var padded_min_y: int = maxi(min_y - int(SPRITE_REGION_PADDING), 0)
	var padded_max_y: int = mini(max_y + int(SPRITE_REGION_PADDING), height - 1)

	return Rect2(
		float(padded_min_x),
		float(padded_min_y),
		float(padded_max_x - padded_min_x + 1),
		float(padded_max_y - padded_min_y + 1)
	)

func _trim_region_to_body_width(region_rect: Rect2, slice_rect: Rect2, frame_index: int) -> Rect2:
	if region_rect.size.x <= 0.0 or region_rect.size.y <= 0.0:
		return region_rect

	var width_ratio: float = MAX_BODY_WIDTH_RATIO
	if frame_index >= 2:
		width_ratio = LATE_FRAME_WIDTH_RATIO
	var max_allowed_width: float = maxf(1.0, region_rect.size.y * width_ratio)
	if region_rect.size.x <= max_allowed_width:
		return region_rect

	var center_x: float = region_rect.position.x + region_rect.size.x * 0.5
	var half_width: float = max_allowed_width * 0.5
	var min_x: float = center_x - half_width
	var max_x: float = center_x + half_width

	min_x = maxf(min_x, slice_rect.position.x)
	max_x = minf(max_x, slice_rect.end.x)
	var trimmed_width: float = maxf(1.0, max_x - min_x)
	return Rect2(min_x, region_rect.position.y, trimmed_width, region_rect.size.y)

func _trigger_state_transition(state_name: String) -> void:
	if state_transition_flash == null or state_transition_label == null:
		return
	if state_transition_tween != null and state_transition_tween.is_running():
		state_transition_tween.kill()

	var flash_color: Color = Color(0.96, 0.9, 0.42, 0.78)
	var transition_text: String = "⚠ DISTRACTED"
	if state_name == "Scroller":
		flash_color = Color(1.0, 0.62, 0.26, 0.82)
		transition_text = "⚠ DOOMSCROLLING"
	elif state_name == "Zombie":
		flash_color = Color(0.3, 0.76, 1.0, 0.9)
		transition_text = "⚠ CLAIMED"

	state_transition_flash.visible = true
	state_transition_flash.modulate = flash_color
	state_transition_flash.scale = Vector2.ONE * 0.64

	state_transition_label.text = transition_text
	state_transition_label.visible = true
	state_transition_label.modulate = Color(0.92, 0.96, 1.0, 1.0)

	var label_base_position: Vector2 = state_transition_label.position
	state_transition_tween = create_tween()
	state_transition_tween.set_parallel(true)
	state_transition_tween.tween_property(state_transition_flash, "scale", Vector2.ONE * 1.08, STATE_TRANSITION_FLASH_SECONDS)
	state_transition_tween.tween_property(state_transition_flash, "modulate:a", 0.0, STATE_TRANSITION_FLASH_SECONDS)
	state_transition_tween.tween_property(state_transition_label, "position", label_base_position + Vector2(0.0, -18.0), STATE_TRANSITION_FLASH_SECONDS)
	state_transition_tween.tween_property(state_transition_label, "modulate:a", 0.0, STATE_TRANSITION_FLASH_SECONDS)
	state_transition_tween.finished.connect(func() -> void:
		if state_transition_flash != null:
			state_transition_flash.visible = false
			state_transition_flash.modulate.a = 1.0
		if state_transition_label != null:
			state_transition_label.visible = false
			state_transition_label.position = label_base_position
			state_transition_label.modulate.a = 1.0
	, CONNECT_ONE_SHOT)

func _trigger_save_wave() -> void:
	if save_wave_sprite == null:
		return
	if save_wave_tween != null and save_wave_tween.is_running():
		save_wave_tween.kill()

	save_wave_sprite.visible = true
	save_wave_sprite.scale = Vector2.ONE * 0.42
	save_wave_sprite.modulate = Color(0.48, 1.0, 0.62, 0.72)

	save_wave_tween = create_tween()
	save_wave_tween.set_parallel(true)
	save_wave_tween.tween_property(save_wave_sprite, "scale", Vector2.ONE * 1.06, 0.26)
	save_wave_tween.tween_property(save_wave_sprite, "modulate:a", 0.0, 0.26)
	save_wave_tween.finished.connect(func() -> void:
		if save_wave_sprite != null:
			save_wave_sprite.visible = false
	, CONNECT_ONE_SHOT)

func _trigger_save_pulse() -> void:
	if state_transition_flash == null:
		return

	state_transition_flash.visible = true
	state_transition_flash.scale = Vector2.ONE * 0.62
	state_transition_flash.modulate = Color(0.44, 1.0, 0.58, 0.72)
	var pulse_tween: Tween = create_tween()
	pulse_tween.set_parallel(true)
	pulse_tween.tween_property(state_transition_flash, "scale", Vector2.ONE * 1.0, 0.22)
	pulse_tween.tween_property(state_transition_flash, "modulate:a", 0.0, 0.22)

	var sprite_pulse_tween: Tween = create_tween()
	if sprite.visible:
		var base_sprite_scale: Vector2 = sprite.scale
		sprite_pulse_tween.tween_property(sprite, "scale", base_sprite_scale * 1.08, 0.09)
		sprite_pulse_tween.tween_property(sprite, "scale", base_sprite_scale, 0.12)
	elif body.visible:
		var base_body_scale: Vector2 = body.scale
		var base_shirt_scale: Vector2 = shirt.scale
		sprite_pulse_tween.parallel().tween_property(body, "scale", base_body_scale * 1.06, 0.09)
		sprite_pulse_tween.parallel().tween_property(shirt, "scale", base_shirt_scale * 1.06, 0.09)
		sprite_pulse_tween.parallel().tween_property(body, "scale", base_body_scale, 0.12)
		sprite_pulse_tween.parallel().tween_property(shirt, "scale", base_shirt_scale, 0.12)

func _trigger_zombie_flash() -> void:
	if state_transition_flash == null:
		return
	state_transition_flash.visible = true
	state_transition_flash.scale = Vector2.ONE * 0.68
	state_transition_flash.modulate = Color(0.28, 0.76, 1.0, 0.88)
	var zombie_flash_tween: Tween = create_tween()
	zombie_flash_tween.set_parallel(true)
	zombie_flash_tween.tween_property(state_transition_flash, "scale", Vector2.ONE * 1.14, 0.25)
	zombie_flash_tween.tween_property(state_transition_flash, "modulate:a", 0.0, 0.25)

func _get_archetype_decay_scale(archetype_type: Archetype) -> float:
	if archetype_type == Archetype.STUDENT:
		return 0.8
	if archetype_type == Archetype.CRYPTO_BRO:
		return 2.0
	if archetype_type == Archetype.GRANDMA:
		return 0.5
	return 1.0

func _get_archetype_tint(archetype_type: Archetype) -> Color:
	if archetype_type == Archetype.STUDENT:
		return Color(0.95, 0.9, 0.52, 1.0)
	if archetype_type == Archetype.CRYPTO_BRO:
		return Color(1.0, 0.78, 0.3, 1.0)
	if archetype_type == Archetype.GRANDMA:
		return Color(1.0, 0.74, 0.76, 1.0)
	if archetype_type == Archetype.INFLUENCER:
		return Color(0.9, 0.64, 1.0, 1.0)
	return Color(0.88, 0.94, 1.0, 1.0)

func _get_recovery_multiplier() -> float:
	if is_zombie:
		return 0.32
	var state_name: String = _get_state_name()
	if state_name == "Human":
		return 0.18
	if state_name == "Distracted":
		return 0.7
	return 1.28

func _get_avoidance_vector() -> Vector2:
	var avoidance: Vector2 = Vector2.ZERO
	var local_position: Vector2 = global_position
	for passenger_node: Node in get_tree().get_nodes_in_group("passengers"):
		if passenger_node == self or not passenger_node is Passenger:
			continue
		var other: Passenger = passenger_node as Passenger
		if not other.visible:
			continue
		var delta_to_other: Vector2 = local_position - other.global_position
		var distance: float = delta_to_other.length()
		if distance > 0.0 and distance < PASSENGER_SEPARATION_RADIUS:
			avoidance += delta_to_other.normalized() * ((PASSENGER_SEPARATION_RADIUS - distance) / PASSENGER_SEPARATION_RADIUS) * PASSENGER_SEPARATION_WEIGHT

	for bench_rect: Rect2 in BENCH_AVOID_RECTS:
		var expanded_rect: Rect2 = bench_rect.grow(14.0)
		if expanded_rect.has_point(local_position):
			var bench_center: Vector2 = expanded_rect.position + expanded_rect.size * 0.5
			var bench_push: Vector2 = local_position - bench_center
			if bench_push == Vector2.ZERO:
				bench_push = Vector2(0.0, 1.0)
			avoidance += bench_push.normalized() * BENCH_AVOID_WEIGHT

	if local_position.y < playable_bounds.position.y + 28.0:
		avoidance += Vector2(0.0, 1.0) * EDGE_AVOID_WEIGHT
	if local_position.y > playable_bounds.end.y - 20.0:
		avoidance += Vector2(0.0, -1.0) * EDGE_AVOID_WEIGHT
	if local_position.x < playable_bounds.position.x + 24.0:
		avoidance += Vector2(1.0, 0.0) * EDGE_AVOID_WEIGHT
	if local_position.x > playable_bounds.end.x - 24.0:
		avoidance += Vector2(-1.0, 0.0) * EDGE_AVOID_WEIGHT

	if avoidance == Vector2.ZERO:
		return avoidance
	return avoidance.normalized()
