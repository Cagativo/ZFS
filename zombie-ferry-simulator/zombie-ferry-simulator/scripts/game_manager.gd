extends Node2D

const MAX_DAY: int = 5

@export var ride_duration_seconds: float = 60.0
@export var base_aura_radius: float = 174.0

const SAVE_PATH: String = "user://save.cfg"
const COMBO_TIMEOUT_SECONDS: float = 3.0
const MAX_COMBO: int = 5
const PANIC_STEP_SECONDS: float = 10.0
const PANIC_INCREASE_PER_STEP: float = 0.11
const DAY5_LATE_PANIC_INCREASE_PER_STEP: float = 0.18
const DAY5_LATE_PANIC_WINDOW_SECONDS: float = 15.0
const MIN_AURA_RADIUS: float = 130.0
const EVENT_INTERVAL_MIN_SECONDS: float = 20.0
const EVENT_INTERVAL_MAX_SECONDS: float = 30.0
const EVENT_BANNER_DURATION: float = 2.0
const DEPARTURE_CLOCK_MINUTES: int = (7 * 60) + 42
const ARRIVAL_CLOCK_MINUTES: int = (8 * 60) + 3
const PROGRESS_SEGMENTS: int = 10
const ROUTE_TRACK_SEGMENTS: int = 8
const DEPARTURE_OVERLAY_DURATION: float = 2.6
const END_OVERLAY_DURATION: float = 2.0
const AURA_VISUAL_RADIUS_SCALE: float = 0.82
const BENCH_LIGHT_POSITIONS: Array[Vector2] = [
	Vector2(-194.0, -140.0),
	Vector2(194.0, -140.0),
	Vector2(-194.0, 140.0),
	Vector2(194.0, 140.0)
]
const INFLUENCER_DECAY_RADIUS: float = 120.0
const GRANDMA_SUPPORT_RADIUS: float = 112.0
const GRANDMA_SUPPORT_RESTORE_AMOUNT: float = 12.0
const ZOMBIE_PRESSURE_RADIUS: float = 96.0
const ZOMBIE_PRESSURE_MULTIPLIER: float = 1.35
const ZOMBIE_PRESSURE_AURA_MULTIPLIER: float = 1.08
const CAMERA_BASE_POSITION: Vector2 = Vector2(480.0, 326.0)
const CAMERA_BASE_PLAYER_POSITION: Vector2 = Vector2(480.0, 300.0)
const CAMERA_FOLLOW_STIFFNESS: float = 5.4
const CAMERA_MAX_OFFSET: Vector2 = Vector2(26.0, 18.0)
const CAMERA_PLAYER_WEIGHT: float = 0.22
const CAMERA_MIN_ZOOM: float = 1.26
const CAMERA_MAX_ZOOM: float = 1.55
const CAMERA_BASE_ZOOM: float = 1.34
const LINKEDIN_GURU_EVENT: String = "LINKEDIN GURU"
const CRYPTO_PUMP_EVENT: String = "CRYPTO PUMP"
const VIRAL_CAT_VIDEO_EVENT: String = "VIRAL CAT VIDEO"
const BAD_WIFI_EVENT: String = "BAD WIFI"
const AURA_SEGMENTS: int = 32
const FERRY_DECK_LEFT: float = 170.0
const FERRY_DECK_RIGHT: float = 790.0
const FERRY_DECK_TOP: float = 130.0
const FERRY_DECK_BOTTOM: float = 470.0
const PLAYABLE_DECK_MARGIN: float = 40.0
const PLAYABLE_DECK_RECT: Rect2 = Rect2(
	FERRY_DECK_LEFT + PLAYABLE_DECK_MARGIN,
	FERRY_DECK_TOP + PLAYABLE_DECK_MARGIN,
	(FERRY_DECK_RIGHT - FERRY_DECK_LEFT) - PLAYABLE_DECK_MARGIN * 2.0,
	(FERRY_DECK_BOTTOM - FERRY_DECK_TOP) - PLAYABLE_DECK_MARGIN * 2.0
)
const DANGER_COLORS: Dictionary = {
	"Calm": Color(0.2, 0.9, 0.34, 1.0),
	"Bad Signal": Color(0.95, 0.86, 0.25, 1.0),
	"Doomscroll Surge": Color(0.96, 0.58, 0.21, 1.0),
	"Algorithm Takeover": Color(0.28, 0.62, 1.0, 1.0)
}
const CLUSTER_PATTERNS: Array = [
	[Vector2(0, 0)],
	[Vector2(-14, 0), Vector2(14, 0)],
	[Vector2(-15, -8), Vector2(0, 10), Vector2(15, -8)],
	[Vector2(-18, -8), Vector2(16, -6), Vector2(-6, 12), Vector2(10, 10)],
	[Vector2(-20, -8), Vector2(0, -2), Vector2(20, -8), Vector2(-10, 12), Vector2(12, 12)]
]
const PASSENGER_LAYOUTS_6: Array = [
	[
		{"center": Vector2(286, 178), "radius": 26.0, "count": 2},
		{"center": Vector2(660, 192), "radius": 36.0, "count": 3},
		{"center": Vector2(512, 404), "radius": 18.0, "count": 1}
	],
	[
		{"center": Vector2(270, 410), "radius": 24.0, "count": 2},
		{"center": Vector2(660, 180), "radius": 42.0, "count": 3},
		{"center": Vector2(466, 228), "radius": 18.0, "count": 1}
	],
	[
		{"center": Vector2(276, 188), "radius": 24.0, "count": 2},
		{"center": Vector2(472, 304), "radius": 44.0, "count": 3},
		{"center": Vector2(688, 412), "radius": 18.0, "count": 1}
	],
	[
		{"center": Vector2(470, 286), "radius": 42.0, "count": 4},
		{"center": Vector2(700, 188), "radius": 24.0, "count": 1},
		{"center": Vector2(266, 420), "radius": 20.0, "count": 1}
	]
]
const PASSENGER_LAYOUTS_8: Array = [
	[
		{"center": Vector2(282, 178), "radius": 26.0, "count": 2},
		{"center": Vector2(654, 188), "radius": 44.0, "count": 4},
		{"center": Vector2(278, 420), "radius": 24.0, "count": 1},
		{"center": Vector2(506, 404), "radius": 22.0, "count": 1}
	],
	[
		{"center": Vector2(272, 186), "radius": 28.0, "count": 2},
		{"center": Vector2(472, 284), "radius": 48.0, "count": 4},
		{"center": Vector2(694, 184), "radius": 24.0, "count": 1},
		{"center": Vector2(686, 418), "radius": 20.0, "count": 1}
	],
	[
		{"center": Vector2(476, 290), "radius": 50.0, "count": 5},
		{"center": Vector2(272, 180), "radius": 24.0, "count": 2},
		{"center": Vector2(694, 176), "radius": 18.0, "count": 1}
	],
	[
		{"center": Vector2(278, 180), "radius": 24.0, "count": 2},
		{"center": Vector2(672, 190), "radius": 44.0, "count": 3},
		{"center": Vector2(276, 420), "radius": 24.0, "count": 1},
		{"center": Vector2(500, 414), "radius": 26.0, "count": 2}
	]
]
const TARGET_SELECTION_RADIUS: float = 128.0

@onready var player: Player = $Player
@onready var gameplay_camera: Camera2D = $MainCamera
@onready var passengers_root: Node2D = $Passengers
@onready var aura_visual: Polygon2D = $AuraVisual
@onready var aura_visual_outline: Line2D = $AuraVisual/AuraVisualOutline
@onready var ferry_visual: Node2D = $Ferry
@onready var ride_timer: Timer = $RideTimer
@onready var route_header: Control = $CanvasLayer/RouteHeader
@onready var sky: ColorRect = $WorldVisuals/Sky
@onready var fog_band: ColorRect = $WorldVisuals/FogBand
@onready var horizon_glow: ColorRect = $WorldVisuals/HorizonGlow
@onready var river_fog: ColorRect = $WorldVisuals/RiverFog
@onready var skyline: Polygon2D = $WorldVisuals/LisbonSkyline
@onready var bridge_deck: Line2D = $WorldVisuals/BridgeDeck
@onready var bridge_tower_left: Polygon2D = $WorldVisuals/BridgeTowerLeft
@onready var bridge_tower_right: Polygon2D = $WorldVisuals/BridgeTowerRight
@onready var bridge_cable_left: Line2D = $WorldVisuals/BridgeCableLeft
@onready var bridge_cable_right: Line2D = $WorldVisuals/BridgeCableRight
@onready var bridge_silhouette: Polygon2D = $WorldVisuals/PonteSilhouette
@onready var cristo_pedestal: Polygon2D = $WorldVisuals/CristoReiPedestal
@onready var cristo_body: Polygon2D = $WorldVisuals/CristoReiBody
@onready var cristo_arms: Line2D = $WorldVisuals/CristoReiArms
@onready var water_highlight_far: Line2D = $WorldVisuals/WaterHighlightFar
@onready var water_highlight_mid: Line2D = $WorldVisuals/WaterHighlightMid
@onready var water_highlight_near: Line2D = $WorldVisuals/WaterHighlightNear
@onready var water_highlight_haze: Line2D = $WorldVisuals/WaterHighlightHaze
@onready var water_highlight_ripples: Line2D = $WorldVisuals/WaterHighlightRipples
@onready var river: ColorRect = $WorldVisuals/River
@onready var event_banner: Control = $CanvasLayer/EventBanner
@onready var event_banner_backdrop: ColorRect = $CanvasLayer/EventBanner/Backdrop
@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var day_select_overlay: Control = $CanvasLayer/DaySelectOverlay
@onready var day_button_1: Button = $CanvasLayer/DaySelectOverlay/Panel/DayButtons/Day1Button
@onready var day_button_2: Button = $CanvasLayer/DaySelectOverlay/Panel/DayButtons/Day2Button
@onready var day_button_3: Button = $CanvasLayer/DaySelectOverlay/Panel/DayButtons/Day3Button
@onready var day_button_4: Button = $CanvasLayer/DaySelectOverlay/Panel/DayButtons/Day4Button
@onready var day_button_5: Button = $CanvasLayer/DaySelectOverlay/Panel/DayButtons/Day5Button
@onready var route_time_label: Label = $CanvasLayer/RouteHeader/RouteTimeLabel
@onready var route_path_label: Label = $CanvasLayer/RouteHeader/RoutePathLabel
@onready var route_progress_label: Label = $CanvasLayer/RouteHeader/RouteProgressLabel
@onready var ui_root: Control = $CanvasLayer/UI
@onready var left_panel: ColorRect = $CanvasLayer/UI/LeftPanel
@onready var right_panel: ColorRect = $CanvasLayer/UI/RightPanel
@onready var score_panel: ColorRect = $CanvasLayer/UI/ScorePanel
@onready var danger_panel: ColorRect = $CanvasLayer/UI/DangerPanel
@onready var aura_title_label: Label = $CanvasLayer/UI/AuraTitleLabel
@onready var danger_title_label: Label = $CanvasLayer/UI/DangerTitleLabel
@onready var score_title_label: Label = $CanvasLayer/UI/ScoreTitleLabel
@onready var timer_label: Label = $CanvasLayer/UI/TimerLabel
@onready var day_label: Label = $CanvasLayer/UI/DayLabel
@onready var status_label: Label = $CanvasLayer/UI/StatusLabel
@onready var objective_label: Label = $CanvasLayer/UI/ObjectiveLabel
@onready var objective_progress_label: Label = $CanvasLayer/UI/ObjectiveProgressLabel
@onready var aura_bar: ProgressBar = $CanvasLayer/UI/HumanityMeter
@onready var danger_badge_label: Label = $CanvasLayer/UI/DangerBadgeLabel
@onready var event_banner_label: Label = $CanvasLayer/EventBanner/EventBannerLabel
@onready var score_label: Label = $CanvasLayer/UI/ScoreLabel
@onready var best_score_label: Label = $CanvasLayer/UI/BestScoreLabel
@onready var combo_label: Label = $CanvasLayer/UI/ComboLabel
@onready var danger_label: Label = $CanvasLayer/UI/DangerLabel
@onready var danger_icon_1: Label = $CanvasLayer/UI/DangerIcon1
@onready var danger_icon_2: Label = $CanvasLayer/UI/DangerIcon2
@onready var danger_icon_3: Label = $CanvasLayer/UI/DangerIcon3
@onready var danger_icon_4: Label = $CanvasLayer/UI/DangerIcon4
@onready var danger_icon_5: Label = $CanvasLayer/UI/DangerIcon5
@onready var humans_label: Label = $CanvasLayer/UI/HumansLabel
@onready var zombies_label: Label = $CanvasLayer/UI/ZombiesLabel
@onready var end_screen: Control = $CanvasLayer/UI/EndScreen
@onready var result_label: Label = $CanvasLayer/UI/EndScreen/ResultLabel
@onready var final_score_label: Label = $CanvasLayer/UI/EndScreen/FinalScoreLabel
@onready var best_score_end_label: Label = $CanvasLayer/UI/EndScreen/BestScoreEndLabel
@onready var passengers_saved_label: Label = $CanvasLayer/UI/EndScreen/PassengersSavedLabel
@onready var day_reached_label: Label = $CanvasLayer/UI/EndScreen/DayReachedLabel
@onready var restart_hint_label: Label = $CanvasLayer/UI/EndScreen/RestartHintLabel
@onready var day_select_panel: Panel = $CanvasLayer/DaySelectOverlay/Panel

var passengers: Array[Passenger] = []
var ride_finished: bool = false
var run_active: bool = false
var score: int = 0
var best_score: int = 0
var unlocked_day: int = 1
var combo_multiplier: int = 1
var combo_time_left: float = 0.0
var far_wave_offset: float = 0.0
var mid_wave_offset: float = 0.0
var near_wave_offset: float = 0.0
var haze_wave_offset: float = 0.0
var ripple_wave_offset: float = 0.0
var next_event_elapsed_time: float = EVENT_INTERVAL_MIN_SECONDS
var active_event_name: String = ""
var active_event_time_left: float = 0.0
var extra_decay_multiplier: float = 1.0
var banner_tween: Tween = null
var passenger_state_cache: Dictionary = {}
var passenger_archetype_score_granted: Dictionary = {}
var influencer_passenger: Passenger = null
var influencer_passengers: Array[Passenger] = []
var influence_feedback_cache: Dictionary = {}
var current_day: int = 1
var aura_radius: float = 0.0
var aura_pulse_time: float = 0.0
var world_motion_time: float = 0.0
var current_atmosphere_state: String = ""
var atmosphere_tween: Tween = null
var danger_icons: Array[Label] = []
var bench_lights: Array[Sprite2D] = []
var transit_overlay: Control = null
var transit_overlay_time_label: Label = null
var transit_overlay_title_label: Label = null
var transit_overlay_subtitle_label: Label = null
var transit_overlay_tween: Tween = null
var vignette_rect: TextureRect = null
var atmosphere_tint_rect: ColorRect = null
var mist_bands: Array[ColorRect] = []
var water_particles: Array[ColorRect] = []
var seagull_shadow: Polygon2D = null
var seagull_timer: float = 0.0
var seagull_active: bool = false
var water_particle_time: float = 0.0
var current_target_passenger: Passenger = null
var zombie_signal_root: Node2D = null
var current_base_decay_multiplier: float = 1.0
var required_objective_count: int = 3
var day_buttons: Array[Button] = []
var aura_effectiveness_multiplier: float = 1.0
var responsive_camera_zoom: Vector2 = Vector2.ONE * CAMERA_BASE_ZOOM
var crossing_darkness_rect: ColorRect = null
var objective_feedback_backdrop: ColorRect = null
var objective_feedback_shown: bool = false
var screen_shake_time_left: float = 0.0
var screen_shake_duration: float = 0.0
var screen_shake_strength: float = 0.0

func _ready() -> void:
	_load_progress()
	_setup_mobile_presentation()
	day_buttons = [day_button_1, day_button_2, day_button_3, day_button_4, day_button_5]
	for day_index: int in range(day_buttons.size()):
		var button: Button = day_buttons[day_index]
		button.pressed.connect(_on_day_button_pressed.bind(day_index + 1))
		button.disabled = day_index + 1 > unlocked_day
		if button.disabled:
			button.modulate = Color(0.62, 0.66, 0.74, 0.72)
		else:
			button.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_apply_day_aura_scaling()
	_update_aura_visual_shape()
	_setup_environment_lighting()
	_setup_ambient_effects()
	_setup_vignette_overlay()
	_setup_transit_overlay()
	_setup_zombie_signal_root()
	_setup_objective_feedback_backdrop()
	day_select_overlay.visible = true
	aura_bar.max_value = 100.0
	aura_bar.value = 0.0
	danger_icons = [danger_icon_1, danger_icon_2, danger_icon_3, danger_icon_4, danger_icon_5]
	player.set_playable_bounds(PLAYABLE_DECK_RECT)
	if gameplay_camera != null:
		gameplay_camera.global_position = CAMERA_BASE_POSITION
		gameplay_camera.zoom = responsive_camera_zoom
	for child: Node in passengers_root.get_children():
		if child is Passenger:
			var passenger: Passenger = child as Passenger
			passenger.visible = false
			passenger.set_process(false)
	player.set_physics_process(false)
	ride_timer.stop()
	ride_timer.timeout.connect(_on_ride_timer_timeout)
	aura_visual.color = Color(0.3, 0.95, 0.44, 0.03)
	aura_visual_outline.default_color = Color(0.62, 1.0, 0.74, 0.86)
	aura_visual_outline.width = 2.4

	status_label.text = "Stay near passengers to restore humanity"
	end_screen.visible = false
	event_banner.visible = false
	route_path_label.text = "Barreiro → Terreiro do Paço"
	route_time_label.text = "07:42 AM"
	route_progress_label.text = _build_route_progress_track(0.0)
	objective_label.text = "Objective: Save 3 commuters"
	objective_progress_label.text = "Saved: 0/3"
	objective_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	objective_progress_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	_update_environment_lighting("Calm")
	_update_crossing_atmosphere(0.0)
	timer_label.text = "Time Left: --"
	_update_passenger_counts()
	_apply_responsive_layout()

func _process(delta: float) -> void:
	if screen_shake_time_left > 0.0:
		screen_shake_time_left = max(screen_shake_time_left - delta, 0.0)
		if screen_shake_time_left <= 0.0:
			screen_shake_strength = 0.0
			screen_shake_duration = 0.0

	if not run_active:
		_update_camera_frame(delta)
		_animate_world_visuals(delta)
		_animate_ambient_effects(delta)
		return

	if combo_time_left > 0.0:
		combo_time_left = max(combo_time_left - delta, 0.0)
		if combo_time_left <= 0.0 and combo_multiplier != 1:
			combo_multiplier = 1
			_update_hud_labels()

	_update_random_events(delta)
	_update_aura_effects(delta)
	_update_aura_visual(delta)

	_animate_world_visuals(delta)
	_animate_ambient_effects(delta)
	_update_camera_frame(delta)
	_update_panic_scaling()
	_update_route_progress_ui()
	_update_crossing_atmosphere(_get_crossing_progress())
	_update_timer_label()
	_update_passenger_counts()

func _update_camera_frame(delta: float) -> void:
	if gameplay_camera == null:
		return

	var desired_center: Vector2 = CAMERA_BASE_POSITION
	if run_active:
		var offset_from_center: Vector2 = player.global_position - CAMERA_BASE_PLAYER_POSITION
		var weighted_offset: Vector2 = offset_from_center * CAMERA_PLAYER_WEIGHT
		desired_center += Vector2(
			clampf(weighted_offset.x, -CAMERA_MAX_OFFSET.x, CAMERA_MAX_OFFSET.x),
			clampf(weighted_offset.y, -CAMERA_MAX_OFFSET.y, CAMERA_MAX_OFFSET.y)
		)

	var blend: float = 1.0 - exp(-CAMERA_FOLLOW_STIFFNESS * delta)
	gameplay_camera.global_position = gameplay_camera.global_position.lerp(desired_center, blend)
	if screen_shake_time_left > 0.0 and screen_shake_duration > 0.0:
		var shake_t: float = screen_shake_time_left / screen_shake_duration
		var current_strength: float = screen_shake_strength * shake_t
		gameplay_camera.global_position += Vector2(
			randf_range(-current_strength, current_strength),
			randf_range(-current_strength, current_strength)
		)
	gameplay_camera.zoom = gameplay_camera.zoom.lerp(responsive_camera_zoom, blend)

# Mobile scaling is handled here: we lock landscape on handhelds, listen for
# viewport changes, and recompute both HUD anchors and camera zoom.
func _setup_mobile_presentation() -> void:
	if OS.get_name() == "Android" or OS.get_name() == "iOS":
		if DisplayServer.has_feature(DisplayServer.FEATURE_ORIENTATION):
			DisplayServer.screen_set_orientation(DisplayServer.SCREEN_SENSOR_LANDSCAPE)
	get_viewport().size_changed.connect(_on_viewport_size_changed)
	_refresh_responsive_camera_zoom()

func _on_viewport_size_changed() -> void:
	_apply_responsive_layout()
	_refresh_responsive_camera_zoom()
	_update_camera_frame(0.0)

# Safe-area aware HUD layout is recomputed from the current viewport so the UI
# stays pinned to the visible screen edges on phones with notches/cutouts.
func _apply_responsive_layout() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return

	if ui_root != null:
		ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)

	var safe_rect: Rect2 = _get_mobile_safe_rect(viewport_size)
	var edge_padding: float = clampf(min(viewport_size.x, viewport_size.y) * 0.018, 12.0, 24.0)
	var panel_gap: float = clampf(viewport_size.x * 0.012, 10.0, 18.0)
	var top_strip_height: float = clampf(viewport_size.y * 0.12, 86.0, 106.0)
	var bottom_strip_height: float = clampf(viewport_size.y * 0.11, 78.0, 96.0)
	var top_strip_y: float = safe_rect.position.y + edge_padding
	var bottom_strip_y: float = safe_rect.end.y - edge_padding - bottom_strip_height
	var top_strip_center_y: float = top_strip_y + top_strip_height * 0.5
	var bottom_strip_center_y: float = bottom_strip_y + bottom_strip_height * 0.5
	var safe_center_x: float = safe_rect.position.x + safe_rect.size.x * 0.5

	var left_panel_size: Vector2 = Vector2(clampf(viewport_size.x * 0.20, 230.0, 300.0), top_strip_height)
	var score_panel_size: Vector2 = Vector2(clampf(viewport_size.x * 0.16, 178.0, 232.0), top_strip_height)
	var right_panel_size: Vector2 = Vector2(clampf(viewport_size.x * 0.14, 146.0, 194.0), top_strip_height)
	var route_panel_size: Vector2 = Vector2(clampf(viewport_size.x * 0.34, 320.0, 560.0), top_strip_height)
	var top_strip_gap: float = clampf(viewport_size.x * 0.008, 8.0, 14.0)
	var top_strip_total_width: float = left_panel_size.x + route_panel_size.x + score_panel_size.x + right_panel_size.x + top_strip_gap * 3.0
	if top_strip_total_width > safe_rect.size.x - edge_padding * 2.0:
		var shrink_factor: float = (safe_rect.size.x - edge_padding * 2.0) / top_strip_total_width
		left_panel_size.x *= shrink_factor
		route_panel_size.x *= shrink_factor
		score_panel_size.x *= shrink_factor
		right_panel_size.x *= shrink_factor
		left_panel_size.x = clampf(left_panel_size.x, 200.0, 300.0)
		route_panel_size.x = clampf(route_panel_size.x, 290.0, 560.0)
		score_panel_size.x = clampf(score_panel_size.x, 160.0, 232.0)
		right_panel_size.x = clampf(right_panel_size.x, 130.0, 194.0)
	var route_panel_rect: Rect2 = Rect2(Vector2(safe_center_x - route_panel_size.x * 0.5, top_strip_y), route_panel_size)
	var left_panel_rect: Rect2 = Rect2(Vector2(safe_rect.position.x + edge_padding, top_strip_y), left_panel_size)
	var score_panel_rect: Rect2 = Rect2(Vector2(safe_rect.end.x - edge_padding - score_panel_size.x, top_strip_y), score_panel_size)
	var right_panel_rect: Rect2 = Rect2(Vector2(score_panel_rect.position.x - top_strip_gap - right_panel_size.x, top_strip_y), right_panel_size)
	var danger_panel_rect: Rect2 = Rect2(Vector2(safe_rect.position.x + edge_padding, bottom_strip_y), Vector2(safe_rect.size.x - edge_padding * 2.0, bottom_strip_height))
	var event_banner_size: Vector2 = Vector2(min(viewport_size.x * 0.46, 560.0), clampf(viewport_size.y * 0.10, 64.0, 84.0))
	var event_banner_rect: Rect2 = Rect2(Vector2(safe_center_x - event_banner_size.x * 0.5, top_strip_y + top_strip_height + 8.0), event_banner_size)

	_set_top_left_rect(left_panel, left_panel_rect)
	_set_top_right_rect(right_panel, viewport_size, viewport_size.x - right_panel_rect.end.x, top_strip_y, right_panel_rect.size)
	_set_top_right_rect(score_panel, viewport_size, viewport_size.x - score_panel_rect.end.x, top_strip_y, score_panel_rect.size)
	_set_top_center_rect(route_header, viewport_size, safe_center_x, top_strip_y, route_panel_rect.size)
	_set_top_center_rect(event_banner, viewport_size, safe_center_x, event_banner_rect.position.y, event_banner_rect.size)
	_set_bottom_left_rect(danger_panel, viewport_size, danger_panel_rect.position.x, viewport_size.y - danger_panel_rect.end.y, danger_panel_rect.size)

	_set_top_left_rect(aura_title_label, Rect2(left_panel_rect.position + Vector2(12.0, 10.0), Vector2(left_panel_rect.size.x - 104.0, 20.0)))
	_set_top_left_rect(danger_badge_label, Rect2(left_panel_rect.position + Vector2(left_panel_rect.size.x - 86.0, 10.0), Vector2(70.0, 20.0)))
	_set_top_left_rect(aura_bar, Rect2(left_panel_rect.position + Vector2(12.0, 34.0), Vector2(left_panel_rect.size.x - 24.0, 18.0)))
	_set_top_left_rect(status_label, Rect2(left_panel_rect.position + Vector2(12.0, 56.0), Vector2(left_panel_rect.size.x - 24.0, 30.0)))

	_set_top_left_rect(day_label, Rect2(right_panel_rect.position + Vector2(10.0, 10.0), Vector2(right_panel_rect.size.x - 20.0, 16.0)))
	_set_top_left_rect(timer_label, Rect2(right_panel_rect.position + Vector2(10.0, 30.0), Vector2(right_panel_rect.size.x - 20.0, 20.0)))

	_set_top_left_rect(score_title_label, Rect2(score_panel_rect.position + Vector2(10.0, 10.0), Vector2(score_panel_rect.size.x - 20.0, 16.0)))
	_set_top_left_rect(score_label, Rect2(score_panel_rect.position + Vector2(10.0, 22.0), Vector2(score_panel_rect.size.x - 20.0, 38.0)))
	_set_top_left_rect(best_score_label, Rect2(score_panel_rect.position + Vector2(10.0, 60.0), Vector2(score_panel_rect.size.x - 20.0, 16.0)))
	_set_top_left_rect(combo_label, Rect2(score_panel_rect.position + Vector2(10.0, 76.0), Vector2(score_panel_rect.size.x - 20.0, 16.0)))

	_set_top_left_rect(danger_title_label, Rect2(danger_panel_rect.position + Vector2(12.0, 10.0), Vector2(160.0, 18.0)))
	_set_top_left_rect(danger_label, Rect2(danger_panel_rect.position + Vector2(12.0, 30.0), Vector2(170.0, 18.0)))
	for icon_index: int in range(danger_icons.size()):
		_set_top_left_rect(danger_icons[icon_index], Rect2(danger_panel_rect.position + Vector2(12.0 + float(icon_index) * 28.0, 40.0), Vector2(22.0, 22.0)))
	_set_top_right_rect(objective_label, viewport_size, viewport_size.x - (danger_panel_rect.position.x + danger_panel_rect.size.x - 12.0) - danger_panel_rect.position.x, danger_panel_rect.position.y + 10.0, Vector2(190.0, 18.0))
	_set_top_right_rect(objective_progress_label, viewport_size, viewport_size.x - (danger_panel_rect.position.x + danger_panel_rect.size.x - 12.0) - danger_panel_rect.position.x, danger_panel_rect.position.y + 30.0, Vector2(190.0, 18.0))
	objective_label.anchor_left = 1.0
	objective_label.anchor_right = 1.0
	objective_progress_label.anchor_left = 1.0
	objective_progress_label.anchor_right = 1.0
	objective_label.offset_left = -(danger_panel_rect.size.x * 0.42)
	objective_label.offset_top = danger_panel_rect.position.y + 10.0
	objective_label.offset_right = -12.0
	objective_label.offset_bottom = danger_panel_rect.position.y + 28.0
	objective_progress_label.offset_left = -(danger_panel_rect.size.x * 0.42)
	objective_progress_label.offset_top = danger_panel_rect.position.y + 30.0
	objective_progress_label.offset_right = -12.0
	objective_progress_label.offset_bottom = danger_panel_rect.position.y + 48.0
	_set_top_left_rect(route_time_label, Rect2(Vector2(0.0, 3.0), Vector2(route_panel_rect.size.x, 18.0)))
	_set_top_left_rect(route_path_label, Rect2(Vector2(0.0, 21.0), Vector2(route_panel_rect.size.x, 20.0)))
	_set_top_left_rect(route_progress_label, Rect2(Vector2(0.0, 42.0), Vector2(route_panel_rect.size.x, 20.0)))

	var modal_size: Vector2 = Vector2(
		clampf(viewport_size.x * 0.34, 320.0, 420.0),
		clampf(viewport_size.y * 0.48, 280.0, 360.0)
	)
	_set_center_rect(day_select_panel, viewport_size, safe_center_x, safe_rect.position.y + safe_rect.size.y * 0.5, modal_size)
	_set_center_rect(end_screen, viewport_size, safe_center_x, safe_rect.position.y + safe_rect.size.y * 0.5, Vector2(clampf(viewport_size.x * 0.36, 360.0, 480.0), clampf(viewport_size.y * 0.40, 232.0, 300.0)))
	_set_top_left_rect(result_label, Rect2(Vector2(28.0, 22.0), Vector2(end_screen.size.x - 56.0, 36.0)))
	_set_top_left_rect(final_score_label, Rect2(Vector2(28.0, 72.0), Vector2(end_screen.size.x - 56.0, 28.0)))
	_set_top_left_rect(best_score_end_label, Rect2(Vector2(28.0, 102.0), Vector2(end_screen.size.x - 56.0, 28.0)))
	_set_top_left_rect(passengers_saved_label, Rect2(Vector2(28.0, 132.0), Vector2(end_screen.size.x - 56.0, 28.0)))
	_set_top_left_rect(day_reached_label, Rect2(Vector2(28.0, 162.0), Vector2(end_screen.size.x - 56.0, 28.0)))
	_set_top_left_rect(restart_hint_label, Rect2(Vector2(28.0, end_screen.size.y - 38.0), Vector2(end_screen.size.x - 56.0, 26.0)))

func _refresh_responsive_camera_zoom() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return

	var viewport_scale: float = minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
	var zoom_scale: float = clampf(CAMERA_BASE_ZOOM * viewport_scale, CAMERA_MIN_ZOOM, CAMERA_MAX_ZOOM)
	responsive_camera_zoom = Vector2.ONE * zoom_scale

func _get_mobile_safe_rect(viewport_size: Vector2) -> Rect2:
	if OS.get_name() != "Android" and OS.get_name() != "iOS":
		return Rect2(Vector2.ZERO, viewport_size)

	var safe_area: Rect2i = DisplayServer.get_display_safe_area()
	if safe_area.size.x <= 0 or safe_area.size.y <= 0:
		return Rect2(Vector2.ZERO, viewport_size)

	var safe_position: Vector2 = Vector2(maxf(float(safe_area.position.x), 0.0), maxf(float(safe_area.position.y), 0.0))
	var safe_size: Vector2 = Vector2(
		minf(float(safe_area.size.x), viewport_size.x - safe_position.x),
		minf(float(safe_area.size.y), viewport_size.y - safe_position.y)
	)
	if safe_size.x <= 0.0 or safe_size.y <= 0.0:
		return Rect2(Vector2.ZERO, viewport_size)
	return Rect2(safe_position, safe_size)

func _set_top_left_rect(control: Control, rect: Rect2) -> void:
	control.anchor_left = 0.0
	control.anchor_right = 0.0
	control.anchor_top = 0.0
	control.anchor_bottom = 0.0
	control.offset_left = rect.position.x
	control.offset_top = rect.position.y
	control.offset_right = rect.position.x + rect.size.x
	control.offset_bottom = rect.position.y + rect.size.y

func _set_top_right_rect(control: Control, viewport_size: Vector2, right_margin: float, top_margin: float, size: Vector2) -> void:
	control.anchor_left = 1.0
	control.anchor_right = 1.0
	control.anchor_top = 0.0
	control.anchor_bottom = 0.0
	control.offset_left = -right_margin - size.x
	control.offset_top = top_margin
	control.offset_right = -right_margin
	control.offset_bottom = top_margin + size.y

func _set_bottom_left_rect(control: Control, viewport_size: Vector2, left_margin: float, bottom_margin: float, size: Vector2) -> void:
	control.anchor_left = 0.0
	control.anchor_right = 0.0
	control.anchor_top = 1.0
	control.anchor_bottom = 1.0
	control.offset_left = left_margin
	control.offset_top = -bottom_margin - size.y
	control.offset_right = left_margin + size.x
	control.offset_bottom = -bottom_margin

func _set_top_center_rect(control: Control, viewport_size: Vector2, center_x: float, top_margin: float, size: Vector2) -> void:
	var center_offset: float = center_x - viewport_size.x * 0.5
	control.anchor_left = 0.5
	control.anchor_right = 0.5
	control.anchor_top = 0.0
	control.anchor_bottom = 0.0
	control.offset_left = center_offset - size.x * 0.5
	control.offset_top = top_margin
	control.offset_right = center_offset + size.x * 0.5
	control.offset_bottom = top_margin + size.y

func _set_center_rect(control: Control, viewport_size: Vector2, center_x: float, center_y: float, size: Vector2) -> void:
	var center_offset_x: float = center_x - viewport_size.x * 0.5
	var center_offset_y: float = center_y - viewport_size.y * 0.5
	control.anchor_left = 0.5
	control.anchor_right = 0.5
	control.anchor_top = 0.5
	control.anchor_bottom = 0.5
	control.offset_left = center_offset_x - size.x * 0.5
	control.offset_top = center_offset_y - size.y * 0.5
	control.offset_right = center_offset_x + size.x * 0.5
	control.offset_bottom = center_offset_y + size.y * 0.5

func _on_ride_timer_timeout() -> void:
	if ride_finished or not run_active:
		return

	var non_zombie_count: int = _count_non_zombie_passengers()
	if non_zombie_count >= required_objective_count:
		_finish_run("Arrived at Terreiro do Paco", true)
	else:
		_finish_run("Objective failed.")

func _on_passenger_became_zombie(_passenger: Passenger) -> void:
	if _count_non_zombie_passengers() == 0:
		_finish_run("Connection lost.")
		return

	_trigger_screen_shake(4.6, 0.22)
	_play_zombie_sound_hook_placeholder()

	status_label.text = "A passenger has been claimed by the Algorithm."
	var message_timer: SceneTreeTimer = get_tree().create_timer(1.8)
	await message_timer.timeout
	if not ride_finished:
		status_label.text = "Stay near passengers to restore humanity"

func _update_timer_label() -> void:
	if not run_active:
		timer_label.text = "Time Left: --"
		route_time_label.text = "07:42 AM"
		return

	var seconds_left: int = int(ceil(ride_timer.time_left))
	if ride_finished:
		seconds_left = 0
	timer_label.text = "Time Left: %02d" % seconds_left
	route_time_label.text = _get_clock_text_for_progress(_get_crossing_progress())

func _update_passenger_counts() -> void:
	if not run_active:
		objective_progress_label.text = "Saved: 0/%d" % required_objective_count
		return

	var non_zombie_count: int = _count_non_zombie_passengers()
	var zombie_count: int = passengers.size() - non_zombie_count
	humans_label.text = "Humans: %d/%d" % [non_zombie_count, passengers.size()]
	zombies_label.text = "Zombies: %d/%d" % [zombie_count, passengers.size()]
	objective_progress_label.text = "Saved: %d/%d" % [non_zombie_count, required_objective_count]
	if not objective_feedback_shown and non_zombie_count >= required_objective_count:
		objective_feedback_shown = true
		_trigger_objective_complete_feedback()

func _get_nearest_passenger(origin: Vector2) -> Passenger:
	var closest: Passenger = null
	var closest_distance: float = 999999.0

	for passenger: Passenger in passengers:
		var distance_to_player: float = origin.distance_to(passenger.global_position)
		if distance_to_player <= closest_distance:
			closest = passenger
			closest_distance = distance_to_player

	return closest

func _count_non_zombie_passengers() -> int:
	var count: int = 0
	for passenger: Passenger in passengers:
		if not passenger.is_zombie:
			count += 1
	return count

func _apply_passenger_layout(active_passenger_count: int) -> Dictionary:
	var layouts: Array = _get_layout_variants_for_count(active_passenger_count)
	var layout: Array = layouts[randi() % layouts.size()]
	var shuffled_passengers: Array[Passenger] = passengers.duplicate()
	shuffled_passengers.shuffle()

	var candidate_data: Dictionary = {
		"isolated": [],
		"center": []
	}

	var passenger_index: int = 0
	for cluster_index: int in range(layout.size()):
		var cluster_spec: Dictionary = layout[cluster_index]
		var cluster_center: Vector2 = cluster_spec["center"]
		var cluster_radius: float = float(cluster_spec["radius"])
		var member_count: int = int(cluster_spec["count"])
		var positions: Array[Vector2] = _build_cluster_positions(cluster_center, member_count, cluster_radius)
		var cluster_members: Array[Passenger] = []
		for member_position: Vector2 in positions:
			if passenger_index >= shuffled_passengers.size():
				break
			var passenger: Passenger = shuffled_passengers[passenger_index]
			passenger.visible = true
			passenger.set_process(true)
			passenger.global_position = _clamp_to_deck(member_position)
			passenger.set_cluster_home(cluster_index, cluster_center, cluster_radius)
			cluster_members.append(passenger)
			passenger_index += 1

		if member_count == 1 and not cluster_members.is_empty():
			candidate_data["isolated"].append(cluster_members[0])
		elif not cluster_members.is_empty():
			var center_candidate: Passenger = _get_cluster_center_candidate(cluster_members, cluster_center)
			candidate_data["center"].append(center_candidate)

	for index: int in range(passenger_index, shuffled_passengers.size()):
		var hidden_passenger: Passenger = shuffled_passengers[index]
		hidden_passenger.visible = false
		hidden_passenger.set_process(false)

	return candidate_data

func _get_layout_variants_for_count(active_passenger_count: int) -> Array:
	if active_passenger_count >= 8:
		return PASSENGER_LAYOUTS_8
	return PASSENGER_LAYOUTS_6

func _build_cluster_positions(center: Vector2, member_count: int, radius: float) -> Array[Vector2]:
	var pattern: Array = CLUSTER_PATTERNS[min(member_count - 1, CLUSTER_PATTERNS.size() - 1)]
	var rotation_steps: int = randi() % 4
	var rotation: float = float(rotation_steps) * PI * 0.5
	var scale: float = randf_range(0.92, 1.08)
	var positions: Array[Vector2] = []
	for i: int in range(member_count):
		var offset: Vector2 = pattern[i].rotated(rotation) * scale
		offset += Vector2(randf_range(-4.0, 4.0), randf_range(-3.0, 3.0))
		positions.append(_clamp_to_deck(center + offset))
	return positions

func _get_cluster_center_candidate(cluster_members: Array[Passenger], center: Vector2) -> Passenger:
	var closest: Passenger = cluster_members[0]
	var closest_distance: float = closest.global_position.distance_to(center)
	for passenger: Passenger in cluster_members:
		var distance: float = passenger.global_position.distance_to(center)
		if distance < closest_distance:
			closest = passenger
			closest_distance = distance
	return closest

func _clamp_to_deck(position: Vector2) -> Vector2:
	return Vector2(
		clampf(position.x, PLAYABLE_DECK_RECT.position.x, PLAYABLE_DECK_RECT.end.x),
		clampf(position.y, PLAYABLE_DECK_RECT.position.y, PLAYABLE_DECK_RECT.end.y)
	)

func _update_aura_effects(delta: float) -> void:
	if ride_finished:
		return

	var player_position: Vector2 = player.global_position
	var aura_radius_squared: float = aura_radius * aura_radius
	var influencer_decay_radius_squared: float = INFLUENCER_DECAY_RADIUS * INFLUENCER_DECAY_RADIUS
	var zombie_pressure_radius_squared: float = ZOMBIE_PRESSURE_RADIUS * ZOMBIE_PRESSURE_RADIUS
	var has_influencer: bool = not influencer_passengers.is_empty()
	var zombie_signal_pairs: Array[Dictionary] = []

	for passenger: Passenger in passengers:
		var in_aura: bool = player_position.distance_squared_to(passenger.global_position) <= aura_radius_squared
		passenger.set_aura_focus(in_aura)
		passenger.set_aura_effectiveness_multiplier(aura_effectiveness_multiplier)
		var decay_multiplier: float = current_base_decay_multiplier * extra_decay_multiplier
		var influenced_now: bool = false
		if has_influencer and passenger not in influencer_passengers:
			for influencer: Passenger in influencer_passengers:
				if passenger.global_position.distance_squared_to(influencer.global_position) <= influencer_decay_radius_squared:
					influenced_now = true
					break
		if influenced_now:
			decay_multiplier *= 1.2
			if not bool(influence_feedback_cache.get(passenger, false)):
				passenger.show_humanity_feedback("Influenced")
			influence_feedback_cache[passenger] = true
		else:
			influence_feedback_cache[passenger] = false

		if active_event_name == CRYPTO_PUMP_EVENT and passenger.is_crypto_bro():
			decay_multiplier *= 1.5

		if not passenger.is_zombie:
			var closest_zombie: Passenger = null
			var closest_zombie_distance_squared: float = zombie_pressure_radius_squared
			for other_passenger: Passenger in passengers:
				if not other_passenger.is_zombie:
					continue
				var zombie_distance_squared: float = passenger.global_position.distance_squared_to(other_passenger.global_position)
				if zombie_distance_squared <= closest_zombie_distance_squared:
					closest_zombie = other_passenger
					closest_zombie_distance_squared = zombie_distance_squared
			if closest_zombie != null:
				if in_aura:
					decay_multiplier *= ZOMBIE_PRESSURE_AURA_MULTIPLIER
				else:
					decay_multiplier *= ZOMBIE_PRESSURE_MULTIPLIER
				zombie_signal_pairs.append({
					"zombie": closest_zombie,
					"target": passenger,
					"protected": in_aura
				})
		passenger.set_decay_multiplier(decay_multiplier)
		passenger.apply_humanity_aura(in_aura, delta)

	_update_targeted_passenger(player_position)
	_update_zombie_signals(zombie_signal_pairs)

func _on_passenger_humanity_changed(passenger: Passenger, _current_value: float, _max_value: float) -> void:
	var previous_state: String = passenger_state_cache.get(passenger, passenger.get_state_name_for_scoring())
	var current_state: String = passenger.get_state_name_for_scoring()
	var feedback_points: int = 0

	if not ride_finished and _is_state_upgrade(previous_state, current_state):
		var points: int = _get_points_for_state(current_state)
		_advance_combo()
		var combo_points: int = points * combo_multiplier
		_add_score(combo_points)
		feedback_points += combo_points

	if not ride_finished and current_state == "Human" and previous_state != "Human":
		if not bool(passenger_archetype_score_granted.get(passenger, false)):
			var archetype_points: int = passenger.get_archetype_score_value()
			_add_score(archetype_points)
			feedback_points += archetype_points
			passenger_archetype_score_granted[passenger] = true
			if passenger.is_grandma():
				_apply_grandma_support(passenger)

	if feedback_points > 0:
		passenger.play_save_feedback(feedback_points)

	passenger_state_cache[passenger] = current_state

func _is_state_upgrade(previous_state: String, current_state: String) -> bool:
	if previous_state == "Zombie" and current_state == "Scroller":
		return true
	if previous_state == "Scroller" and current_state == "Distracted":
		return true
	if previous_state == "Distracted" and current_state == "Human":
		return true
	return false

func _unhandled_input(event: InputEvent) -> void:
	if not ride_finished:
		return

	if event is InputEventKey and event.pressed and not event.echo:
		var key_event: InputEventKey = event as InputEventKey
		if key_event.keycode == KEY_SPACE:
			get_tree().reload_current_scene()

func _get_points_for_state(state_name: String) -> int:
	if state_name == "Scroller":
		return 5
	if state_name == "Distracted":
		return 3
	return 1

func _add_score(points: int) -> void:
	score += points
	if score > best_score:
		best_score = score
		_save_progress()
	_update_hud_labels()

func _update_hud_labels() -> void:
	day_label.text = "Day %d/%d" % [current_day, MAX_DAY]
	score_label.text = "%d" % score
	best_score_label.text = "Best: %d" % best_score
	combo_label.text = "Combo x%d" % combo_multiplier
	aura_bar.value = _get_aura_hud_value()
	objective_label.text = "Objective: Save %d commuters" % required_objective_count

func _advance_combo() -> void:
	if combo_time_left > 0.0:
		combo_multiplier = min(combo_multiplier + 1, MAX_COMBO)
	else:
		combo_multiplier = 1

	combo_time_left = COMBO_TIMEOUT_SECONDS
	_update_hud_labels()

func _load_progress() -> void:
	var config: ConfigFile = ConfigFile.new()
	var err: Error = config.load(SAVE_PATH)
	if err != OK:
		best_score = 0
		unlocked_day = 1
		current_day = 1
		return

	best_score = int(config.get_value("score", "best", 0))
	var legacy_day: int = int(config.get_value("progress", "day", 1))
	unlocked_day = clampi(int(config.get_value("progress", "unlocked_day", legacy_day)), 1, MAX_DAY)
	current_day = 1

func _save_progress() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("score", "best", best_score)
	config.set_value("progress", "day", current_day)
	config.set_value("progress", "unlocked_day", unlocked_day)
	var _save_err: Error = config.save(SAVE_PATH)

func _update_panic_scaling() -> void:
	var elapsed: float = max(ride_duration_seconds - ride_timer.time_left, 0.0)
	var panic_steps: int = int(floor(elapsed / PANIC_STEP_SECONDS))
	var panic_increase_per_step: float = PANIC_INCREASE_PER_STEP
	if current_day >= 5 and elapsed >= ride_duration_seconds - DAY5_LATE_PANIC_WINDOW_SECONDS:
		panic_increase_per_step = DAY5_LATE_PANIC_INCREASE_PER_STEP
	current_base_decay_multiplier = pow(1.0 + panic_increase_per_step, panic_steps)

	var danger_state: String = _get_danger_level_text(elapsed)
	_update_danger_hud(danger_state)
	_update_atmosphere(danger_state)

func _get_danger_level_text(elapsed_seconds: float) -> String:
	if elapsed_seconds < 10.0:
		return "Calm"
	if elapsed_seconds < 20.0:
		return "Bad Signal"
	if elapsed_seconds < 35.0:
		return "Doomscroll Surge"
	return "Algorithm Takeover"

func _get_aura_hud_value() -> float:
	if base_aura_radius <= 0.0:
		return 0.0
	return clampf((aura_radius / base_aura_radius) * 100.0, 0.0, 100.0)

func _update_danger_hud(danger_state: String) -> void:
	var danger_color: Color = DANGER_COLORS.get(danger_state, Color(0.82, 0.9, 0.96, 1.0))
	danger_badge_label.text = danger_state.to_upper()
	danger_badge_label.modulate = danger_color
	danger_label.text = danger_state
	danger_label.modulate = danger_color

	var intensity: int = _get_danger_intensity(danger_state)
	for icon_index: int in range(danger_icons.size()):
		if icon_index < intensity:
			danger_icons[icon_index].modulate = danger_color
		else:
			danger_icons[icon_index].modulate = Color(0.22, 0.28, 0.35, 0.7)

func _get_danger_intensity(danger_state: String) -> int:
	if danger_state == "Calm":
		return 1
	if danger_state == "Bad Signal":
		return 2
	if danger_state == "Doomscroll Surge":
		return 4
	if danger_state == "Algorithm Takeover":
		return 5
	return 1

func _update_atmosphere(danger_state: String) -> void:
	if danger_state == current_atmosphere_state:
		return

	current_atmosphere_state = danger_state
	var target_sky: Color = Color(0.5, 0.65, 0.82, 1.0)
	var target_fog: Color = Color(0.72, 0.8, 0.88, 0.28)
	var target_glow: Color = Color(0.9, 0.82, 0.6, 0.18)
	var target_river_fog: Color = Color(0.62, 0.74, 0.84, 0.1)
	var target_river: Color = Color(0.14, 0.23, 0.34, 1.0)
	var target_tint: Color = Color(0.2, 0.34, 0.55, 0.0)

	if danger_state == "Bad Signal":
		target_sky = Color(0.42, 0.53, 0.64, 1.0)
		target_fog = Color(0.56, 0.65, 0.73, 0.4)
		target_glow = Color(0.64, 0.7, 0.76, 0.16)
		target_river_fog = Color(0.48, 0.58, 0.68, 0.16)
		target_river = Color(0.12, 0.2, 0.3, 1.0)
	elif danger_state == "Doomscroll Surge":
		target_sky = Color(0.22, 0.3, 0.46, 1.0)
		target_fog = Color(0.36, 0.46, 0.6, 0.5)
		target_glow = Color(0.32, 0.46, 0.6, 0.22)
		target_river_fog = Color(0.28, 0.4, 0.56, 0.22)
		target_river = Color(0.1, 0.16, 0.25, 1.0)
	elif danger_state == "Algorithm Takeover":
		target_sky = Color(0.08, 0.16, 0.33, 1.0)
		target_fog = Color(0.18, 0.32, 0.54, 0.62)
		target_glow = Color(0.22, 0.48, 0.88, 0.5)
		target_river_fog = Color(0.16, 0.3, 0.58, 0.28)
		target_river = Color(0.08, 0.13, 0.22, 1.0)
		target_tint = Color(0.3, 0.5, 0.92, 0.22)

	if atmosphere_tween != null and atmosphere_tween.is_running():
		atmosphere_tween.kill()

	atmosphere_tween = create_tween()
	atmosphere_tween.set_parallel(true)
	atmosphere_tween.tween_property(sky, "color", target_sky, 1.25)
	atmosphere_tween.tween_property(fog_band, "color", target_fog, 1.25)
	atmosphere_tween.tween_property(horizon_glow, "color", target_glow, 1.25)
	atmosphere_tween.tween_property(river_fog, "color", target_river_fog, 1.25)
	atmosphere_tween.tween_property(river, "color", target_river, 1.25)
	if atmosphere_tint_rect != null:
		atmosphere_tween.tween_property(atmosphere_tint_rect, "color", target_tint, 1.25)
	_update_environment_lighting(danger_state)

func _animate_world_visuals(delta: float) -> void:
	world_motion_time += delta
	far_wave_offset = fposmod(far_wave_offset + delta * 2.8, 120.0)
	mid_wave_offset = fposmod(mid_wave_offset + delta * 4.4, 140.0)
	near_wave_offset = fposmod(near_wave_offset + delta * 6.2, 160.0)
	haze_wave_offset = fposmod(haze_wave_offset + delta * 2.1, 150.0)
	ripple_wave_offset = fposmod(ripple_wave_offset + delta * 5.1, 130.0)
	var ferry_sway: float = sin(world_motion_time * 0.32) * 3.2
	var ferry_bob: float = sin(world_motion_time * 0.41) * 1.3
	var skyline_drift_x: float = sin(world_motion_time * 0.11) * 0.9
	var skyline_drift_y: float = sin(world_motion_time * 0.15) * 0.45
	var bridge_drift_x: float = sin(world_motion_time * 0.13) * 1.1
	var bridge_drift_y: float = sin(world_motion_time * 0.18) * 0.5
	var cristo_drift_x: float = sin(world_motion_time * 0.12) * 0.95
	var cristo_drift_y: float = sin(world_motion_time * 0.16) * 0.44
	ferry_visual.position = Vector2(480.0 + ferry_sway, 326.0 + ferry_bob)
	skyline.position = Vector2(skyline_drift_x, -56.0 + skyline_drift_y)
	bridge_deck.position = Vector2(bridge_drift_x, -62.0 + bridge_drift_y)
	bridge_tower_left.position = Vector2(bridge_drift_x, -62.0 + bridge_drift_y)
	bridge_tower_right.position = Vector2(bridge_drift_x, -62.0 + bridge_drift_y)
	bridge_cable_left.position = Vector2(bridge_drift_x, -62.0 + bridge_drift_y)
	bridge_cable_right.position = Vector2(bridge_drift_x, -62.0 + bridge_drift_y)
	bridge_silhouette.position = Vector2(bridge_drift_x, -62.0 + bridge_drift_y)
	cristo_pedestal.position = Vector2(cristo_drift_x, -64.0 + cristo_drift_y)
	cristo_body.position = Vector2(cristo_drift_x, -64.0 + cristo_drift_y)
	cristo_arms.position = Vector2(cristo_drift_x, -64.0 + cristo_drift_y)

	water_highlight_far.position.x = -far_wave_offset
	water_highlight_far.position.y = sin(world_motion_time * 0.28) * 0.6
	water_highlight_mid.position.x = -mid_wave_offset
	water_highlight_mid.position.y = sin(world_motion_time * 0.36) * 0.9
	water_highlight_near.position.x = -near_wave_offset
	water_highlight_near.position.y = sin(world_motion_time * 0.52) * 1.2
	water_highlight_haze.position.x = -haze_wave_offset
	water_highlight_haze.position.y = sin(world_motion_time * 0.24) * 0.45
	water_highlight_ripples.position.x = -ripple_wave_offset
	water_highlight_ripples.position.y = sin(world_motion_time * 0.44) * 0.95

func _update_random_events(delta: float) -> void:
	if ride_finished:
		return

	if active_event_time_left > 0.0:
		active_event_time_left = max(active_event_time_left - delta, 0.0)
		if active_event_time_left <= 0.0:
			_end_active_event()

	var elapsed: float = max(ride_duration_seconds - ride_timer.time_left, 0.0)
	if active_event_name == "" and elapsed >= next_event_elapsed_time:
		_trigger_random_event()
		next_event_elapsed_time += randf_range(EVENT_INTERVAL_MIN_SECONDS, EVENT_INTERVAL_MAX_SECONDS)

func _trigger_random_event() -> void:
	var event_names: PackedStringArray = [
		LINKEDIN_GURU_EVENT,
		CRYPTO_PUMP_EVENT,
		VIRAL_CAT_VIDEO_EVENT,
		BAD_WIFI_EVENT
	]
	var event_name: String = event_names[randi() % event_names.size()]
	active_event_name = event_name
	_show_event_banner(event_name)

	if event_name == LINKEDIN_GURU_EVENT:
		_force_random_passengers_to_distracted(2)
		active_event_time_left = EVENT_BANNER_DURATION
		status_label.text = "LinkedIn Guru distracted commuters"
		return

	if event_name == CRYPTO_PUMP_EVENT:
		extra_decay_multiplier = 1.0
		active_event_time_left = 10.0
		status_label.text = "Crypto Bros are pumping"
		return

	if event_name == VIRAL_CAT_VIDEO_EVENT:
		_force_random_passenger_to_scroller()
		active_event_time_left = EVENT_BANNER_DURATION
		status_label.text = "A commuter got hooked"
		return

	aura_effectiveness_multiplier = 0.75
	active_event_time_left = 8.0
	status_label.text = "Signal is weak"

func _end_active_event() -> void:
	active_event_name = ""
	extra_decay_multiplier = 1.0
	aura_effectiveness_multiplier = 1.0
	if not ride_finished:
		status_label.text = "Stay near passengers to restore humanity"

func _force_random_passengers_to_distracted(count: int) -> void:
	var eligible_passengers: Array[Passenger] = []
	for passenger: Passenger in passengers:
		if not passenger.is_zombie:
			eligible_passengers.append(passenger)

	if eligible_passengers.is_empty():
		return

	eligible_passengers.shuffle()
	for index: int in range(min(count, eligible_passengers.size())):
		eligible_passengers[index].force_distracted_state()

func _force_random_passenger_to_scroller() -> void:
	var eligible_passengers: Array[Passenger] = []
	for passenger: Passenger in passengers:
		if not passenger.is_zombie:
			eligible_passengers.append(passenger)

	if eligible_passengers.is_empty():
		return

	var target: Passenger = eligible_passengers[randi() % eligible_passengers.size()]
	target.force_scroller_state()

func _show_event_banner(event_name: String) -> void:
	if banner_tween != null and banner_tween.is_running():
		banner_tween.kill()

	event_banner_label.text = event_name
	if event_name == LINKEDIN_GURU_EVENT:
		event_banner_backdrop.color = Color(0.19, 0.36, 0.68, 0.82)
		event_banner_label.add_theme_color_override("font_color", Color(0.92, 0.97, 1.0, 1.0))
	elif event_name == CRYPTO_PUMP_EVENT:
		event_banner_backdrop.color = Color(0.52, 0.34, 0.08, 0.82)
		event_banner_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5, 1.0))
	elif event_name == VIRAL_CAT_VIDEO_EVENT:
		event_banner_backdrop.color = Color(0.52, 0.12, 0.42, 0.82)
		event_banner_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.98, 1.0))
	else:
		event_banner_backdrop.color = Color(0.14, 0.2, 0.28, 0.82)
		event_banner_label.add_theme_color_override("font_color", Color(0.78, 0.9, 1.0, 1.0))
	event_banner.visible = true
	event_banner.modulate = Color(1.0, 1.0, 1.0, 0.0)
	event_banner.scale = Vector2(0.9, 0.9)
	banner_tween = create_tween()
	banner_tween.parallel().tween_property(event_banner, "modulate:a", 1.0, 0.18)
	banner_tween.parallel().tween_property(event_banner, "scale", Vector2(1.0, 1.0), 0.2)
	banner_tween.tween_interval(EVENT_BANNER_DURATION - 0.45)
	banner_tween.tween_property(event_banner, "modulate:a", 0.0, 0.27)
	banner_tween.finished.connect(_on_event_banner_finished, CONNECT_ONE_SHOT)

func _show_objective_complete_banner() -> void:
	if banner_tween != null and banner_tween.is_running():
		banner_tween.kill()
	event_banner_label.text = "OBJECTIVE COMPLETE"
	event_banner_backdrop.color = Color(0.18, 0.52, 0.28, 0.86)
	event_banner_label.add_theme_color_override("font_color", Color(0.88, 1.0, 0.9, 1.0))
	event_banner.visible = true
	event_banner.modulate = Color(1.0, 1.0, 1.0, 0.0)
	event_banner.scale = Vector2(0.92, 0.92)
	banner_tween = create_tween()
	banner_tween.parallel().tween_property(event_banner, "modulate:a", 1.0, 0.16)
	banner_tween.parallel().tween_property(event_banner, "scale", Vector2(1.0, 1.0), 0.2)
	banner_tween.tween_interval(1.2)
	banner_tween.tween_property(event_banner, "modulate:a", 0.0, 0.24)
	banner_tween.finished.connect(_on_event_banner_finished, CONNECT_ONE_SHOT)

func _on_event_banner_finished() -> void:
	event_banner.visible = false

func _trigger_objective_complete_feedback() -> void:
	_show_objective_complete_banner()
	objective_label.modulate = Color(0.76, 1.0, 0.82, 1.0)
	objective_progress_label.modulate = Color(0.76, 1.0, 0.82, 1.0)
	if objective_feedback_backdrop != null:
		objective_feedback_backdrop.color = Color(0.18, 0.58, 0.3, 0.0)
		objective_feedback_backdrop.visible = true
	var pulse_tween: Tween = create_tween()
	pulse_tween.set_parallel(true)
	pulse_tween.tween_property(objective_label, "scale", Vector2.ONE * 1.06, 0.14)
	pulse_tween.tween_property(objective_progress_label, "scale", Vector2.ONE * 1.06, 0.14)
	pulse_tween.tween_property(objective_label, "scale", Vector2.ONE, 0.2)
	pulse_tween.tween_property(objective_progress_label, "scale", Vector2.ONE, 0.2)
	if objective_feedback_backdrop != null:
		pulse_tween.tween_property(objective_feedback_backdrop, "color:a", 0.42, 0.16)
		pulse_tween.tween_property(objective_feedback_backdrop, "color:a", 0.18, 0.26)

func _trigger_screen_shake(strength: float, duration: float) -> void:
	screen_shake_strength = max(strength, 0.0)
	screen_shake_duration = max(duration, 0.0)
	screen_shake_time_left = screen_shake_duration

func _play_zombie_sound_hook_placeholder() -> void:
	# Placeholder hook for future zombie stinger SFX.
	return

func _setup_objective_feedback_backdrop() -> void:
	if danger_panel == null:
		return
	objective_feedback_backdrop = ColorRect.new()
	objective_feedback_backdrop.color = Color(0.18, 0.58, 0.3, 0.0)
	objective_feedback_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	objective_feedback_backdrop.anchor_left = 0.57
	objective_feedback_backdrop.anchor_right = 0.99
	objective_feedback_backdrop.anchor_top = 0.12
	objective_feedback_backdrop.anchor_bottom = 0.9
	objective_feedback_backdrop.offset_left = 0.0
	objective_feedback_backdrop.offset_top = 0.0
	objective_feedback_backdrop.offset_right = 0.0
	objective_feedback_backdrop.offset_bottom = 0.0
	objective_feedback_backdrop.visible = true
	danger_panel.add_child(objective_feedback_backdrop)
	danger_panel.move_child(objective_feedback_backdrop, 0)

func _finish_run(result_text: String, advance_day: bool = false) -> void:
	if ride_finished:
		return

	ride_finished = true
	run_active = false
	if advance_day and current_day < MAX_DAY:
		unlocked_day = max(unlocked_day, current_day + 1)
		_save_progress()
	player.set_physics_process(false)
	for passenger: Passenger in passengers:
		passenger.set_process(false)
	var saved_count: int = _count_non_zombie_passengers()

	result_label.text = result_text
	final_score_label.text = "Final Score: %d" % score
	best_score_end_label.text = "Best Score: %d" % best_score
	passengers_saved_label.text = "Passengers Saved: %d" % saved_count
	day_reached_label.text = "Day Reached: %d/%d" % [current_day, MAX_DAY]
	end_screen.visible = true
	status_label.text = "Ride ended."
	event_banner.visible = false
	active_event_name = ""
	active_event_time_left = 0.0
	extra_decay_multiplier = 1.0
	aura_effectiveness_multiplier = 1.0
	if advance_day:
		end_screen.visible = false
		status_label.text = "Objective complete."
		_show_end_overlay(true, saved_count)
		var return_timer: SceneTreeTimer = get_tree().create_timer(END_OVERLAY_DURATION + 1.05)
		return_timer.timeout.connect(_return_to_day_select, CONNECT_ONE_SHOT)
	else:
		_show_end_overlay(false)
	_update_timer_label()
	_update_hud_labels()

func _return_to_day_select() -> void:
	ride_finished = false
	run_active = false
	day_select_overlay.visible = true
	end_screen.visible = false
	status_label.text = "Pick a day and start another crossing"
	for passenger: Passenger in passengers:
		passenger.visible = false
		passenger.set_process(false)
	if transit_overlay != null:
		transit_overlay.visible = false
		transit_overlay.modulate.a = 0.0
	for day_index: int in range(day_buttons.size()):
		var button: Button = day_buttons[day_index]
		button.disabled = day_index + 1 > unlocked_day
		if button.disabled:
			button.modulate = Color(0.62, 0.66, 0.74, 0.72)
		else:
			button.modulate = Color(1.0, 1.0, 1.0, 1.0)

func _get_crossing_progress() -> float:
	if ride_timer.wait_time <= 0.0:
		return 1.0
	if ride_finished:
		return 1.0
	return clampf(1.0 - (ride_timer.time_left / ride_timer.wait_time), 0.0, 1.0)

func _get_clock_text_for_progress(progress: float) -> String:
	var clamped_progress: float = clampf(progress, 0.0, 1.0)
	var minutes_total: int = DEPARTURE_CLOCK_MINUTES + int(round(float(ARRIVAL_CLOCK_MINUTES - DEPARTURE_CLOCK_MINUTES) * clamped_progress))
	var hour_24: int = int(floor(float(minutes_total) / 60.0))
	var minute: int = minutes_total % 60
	var am_pm: String = "AM"
	var hour_12: int = hour_24
	if hour_24 == 0:
		hour_12 = 12
	elif hour_24 >= 12:
		am_pm = "PM"
		hour_12 = hour_24 - 12
		if hour_12 == 0:
			hour_12 = 12
	return "%02d:%02d %s" % [hour_12, minute, am_pm]

func _update_route_progress_ui() -> void:
	if not run_active:
		route_progress_label.text = _build_route_progress_track(0.0)
		return

	var progress: float = _get_crossing_progress()
	route_progress_label.text = _build_route_progress_track(progress)

func _build_route_progress_track(progress: float) -> String:
	var marker_index: int = clampi(int(round(clampf(progress, 0.0, 1.0) * float(ROUTE_TRACK_SEGMENTS))), 0, ROUTE_TRACK_SEGMENTS)
	var track_text: String = ""
	for index: int in range(ROUTE_TRACK_SEGMENTS + 1):
		if index == marker_index:
			track_text += "●"
		else:
			track_text += "─"
	return "Barreiro %s Terreiro" % track_text

func _setup_transit_overlay() -> void:
	transit_overlay = Control.new()
	transit_overlay.name = "TransitOverlay"
	transit_overlay.visible = false
	transit_overlay.modulate = Color(1.0, 1.0, 1.0, 0.0)
	transit_overlay.z_index = 20
	transit_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas_layer.add_child(transit_overlay)

	var backdrop: ColorRect = ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.08, 0.78)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	transit_overlay.add_child(backdrop)

	transit_overlay_time_label = Label.new()
	transit_overlay_time_label.position = Vector2(0.0, 214.0)
	transit_overlay_time_label.size = Vector2(960.0, 48.0)
	transit_overlay_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	transit_overlay_time_label.add_theme_font_size_override("font_size", 36)
	transit_overlay_time_label.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0, 1.0))
	transit_overlay.add_child(transit_overlay_time_label)

	transit_overlay_title_label = Label.new()
	transit_overlay_title_label.position = Vector2(0.0, 264.0)
	transit_overlay_title_label.size = Vector2(960.0, 42.0)
	transit_overlay_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	transit_overlay_title_label.add_theme_font_size_override("font_size", 27)
	transit_overlay_title_label.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0, 1.0))
	transit_overlay.add_child(transit_overlay_title_label)

	transit_overlay_subtitle_label = Label.new()
	transit_overlay_subtitle_label.position = Vector2(0.0, 308.0)
	transit_overlay_subtitle_label.size = Vector2(960.0, 42.0)
	transit_overlay_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	transit_overlay_subtitle_label.add_theme_font_size_override("font_size", 22)
	transit_overlay_subtitle_label.add_theme_color_override("font_color", Color(0.9, 0.94, 0.99, 0.94))
	transit_overlay.add_child(transit_overlay_subtitle_label)

func _setup_zombie_signal_root() -> void:
	zombie_signal_root = Node2D.new()
	zombie_signal_root.name = "ZombieSignals"
	zombie_signal_root.z_index = 6
	zombie_signal_root.z_as_relative = false
	add_child(zombie_signal_root)

func _show_departure_overlay() -> void:
	if transit_overlay == null:
		return
	transit_overlay_time_label.text = _get_clock_text_for_progress(0.0)
	transit_overlay_title_label.text = "Barreiro → Terreiro do Paço"
	transit_overlay_subtitle_label.text = "The ferry departs."
	transit_overlay.visible = true
	transit_overlay.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if transit_overlay_tween != null and transit_overlay_tween.is_running():
		transit_overlay_tween.kill()
	transit_overlay_tween = create_tween()
	transit_overlay_tween.tween_property(transit_overlay, "modulate:a", 1.0, 0.55)
	transit_overlay_tween.tween_interval(DEPARTURE_OVERLAY_DURATION)
	transit_overlay_tween.tween_property(transit_overlay, "modulate:a", 0.0, 0.7)
	transit_overlay_tween.finished.connect(func() -> void:
		if transit_overlay != null:
			transit_overlay.visible = false
	, CONNECT_ONE_SHOT)

func _show_end_overlay(victory: bool, saved_count: int = 0) -> void:
	if transit_overlay == null:
		return
	if transit_overlay_tween != null and transit_overlay_tween.is_running():
		transit_overlay_tween.kill()
	transit_overlay.visible = true
	transit_overlay.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if victory:
		transit_overlay_time_label.text = _get_clock_text_for_progress(1.0)
		transit_overlay_title_label.text = "Arrived at Terreiro do Paço"
		transit_overlay_subtitle_label.text = "Saved: %d commuters" % saved_count
	else:
		transit_overlay_time_label.text = "Connection lost."
		transit_overlay_title_label.text = ""
		transit_overlay_subtitle_label.text = "The ferry has been claimed by the feed."
	transit_overlay_tween = create_tween()
	transit_overlay_tween.tween_property(transit_overlay, "modulate:a", 1.0, 0.5)
	transit_overlay_tween.tween_interval(END_OVERLAY_DURATION)

func _setup_environment_lighting() -> void:
	var light_texture: Texture2D = _create_soft_light_texture(128, Color(1.0, 0.84, 0.58, 1.0))
	for bench_pos: Vector2 in BENCH_LIGHT_POSITIONS:
		var bench_light: Sprite2D = Sprite2D.new()
		bench_light.texture = light_texture
		bench_light.centered = true
		bench_light.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		bench_light.modulate = Color(1.0, 0.88, 0.64, 0.3)
		bench_light.position = bench_pos
		bench_light.scale = Vector2.ONE * 1.15
		bench_light.z_index = 1
		bench_light.z_as_relative = true
		ferry_visual.add_child(bench_light)
		bench_lights.append(bench_light)

	atmosphere_tint_rect = ColorRect.new()
	atmosphere_tint_rect.color = Color(0.2, 0.34, 0.55, 0.0)
	atmosphere_tint_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	atmosphere_tint_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	atmosphere_tint_rect.z_index = 6
	atmosphere_tint_rect.z_as_relative = false
	$WorldVisuals.add_child(atmosphere_tint_rect)

	crossing_darkness_rect = ColorRect.new()
	crossing_darkness_rect.color = Color(0.07, 0.11, 0.2, 0.0)
	crossing_darkness_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crossing_darkness_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	crossing_darkness_rect.z_index = 7
	crossing_darkness_rect.z_as_relative = false
	$WorldVisuals.add_child(crossing_darkness_rect)

func _setup_vignette_overlay() -> void:
	vignette_rect = TextureRect.new()
	vignette_rect.texture = _create_vignette_texture(960, 600)
	vignette_rect.stretch_mode = TextureRect.STRETCH_SCALE
	vignette_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette_rect.modulate = Color(1.0, 1.0, 1.0, 0.3)
	vignette_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette_rect.z_index = 8
	vignette_rect.z_as_relative = false
	canvas_layer.add_child(vignette_rect)

func _setup_ambient_effects() -> void:
	for band_index: int in range(3):
		var mist_band: ColorRect = ColorRect.new()
		mist_band.color = Color(0.86, 0.91, 0.96, 0.08 - float(band_index) * 0.016)
		mist_band.position = Vector2(-120.0 * float(band_index), 246.0 + float(band_index) * 38.0)
		mist_band.size = Vector2(1180.0, 24.0 + float(band_index) * 8.0)
		mist_band.z_index = 3
		mist_band.z_as_relative = false
		$WorldVisuals.add_child(mist_band)
		mist_bands.append(mist_band)

	for _index: int in range(18):
		var particle: ColorRect = ColorRect.new()
		particle.size = Vector2(2.0, 2.0)
		particle.color = Color(0.9, 0.97, 1.0, randf_range(0.15, 0.36))
		particle.position = Vector2(randf_range(0.0, 960.0), randf_range(278.0, 566.0))
		particle.z_index = 3
		particle.z_as_relative = false
		$WorldVisuals.add_child(particle)
		water_particles.append(particle)

	seagull_shadow = Polygon2D.new()
	seagull_shadow.polygon = PackedVector2Array([
		Vector2(-26.0, 0.0),
		Vector2(-7.0, -6.0),
		Vector2(0.0, -2.0),
		Vector2(7.0, -6.0),
		Vector2(26.0, 0.0),
		Vector2(7.0, -1.0),
		Vector2(0.0, 3.0),
		Vector2(-7.0, -1.0)
	])
	seagull_shadow.color = Color(0.03, 0.05, 0.08, 0.0)
	seagull_shadow.position = Vector2(-100.0, 180.0)
	seagull_shadow.z_index = 3
	seagull_shadow.z_as_relative = false
	$WorldVisuals.add_child(seagull_shadow)
	seagull_timer = randf_range(8.0, 14.0)

func _animate_ambient_effects(delta: float) -> void:
	water_particle_time += delta
	for particle: ColorRect in water_particles:
		particle.position.x = fposmod(particle.position.x - delta * randf_range(4.0, 8.0) + 960.0, 960.0)
		particle.position.y += sin((water_particle_time * 0.8) + particle.position.x * 0.03) * 0.18

	for band_index: int in range(mist_bands.size()):
		var mist_band: ColorRect = mist_bands[band_index]
		mist_band.position.x = sin(water_particle_time * (0.07 + float(band_index) * 0.02)) * (8.0 + float(band_index) * 5.0)

	if seagull_shadow == null:
		return

	if seagull_active:
		seagull_shadow.position.x += delta * 118.0
		seagull_shadow.position.y = 174.0 + sin(water_particle_time * 1.4) * 6.0
		seagull_shadow.color.a = min(seagull_shadow.color.a + delta * 0.5, 0.22)
		if seagull_shadow.position.x > 1030.0:
			seagull_active = false
			seagull_shadow.color.a = 0.0
			seagull_timer = randf_range(8.0, 16.0)
	else:
		seagull_timer = max(seagull_timer - delta, 0.0)
		if seagull_timer <= 0.0:
			seagull_active = true
			seagull_shadow.position = Vector2(-90.0, randf_range(158.0, 220.0))

func _update_environment_lighting(danger_state: String) -> void:
	var bench_color: Color = Color(1.0, 0.88, 0.62, 0.3)
	var vignette_alpha: float = 0.3
	if danger_state == "Bad Signal":
		bench_color = Color(0.94, 0.84, 0.64, 0.26)
		vignette_alpha = 0.36
	elif danger_state == "Doomscroll Surge":
		bench_color = Color(0.82, 0.8, 0.72, 0.24)
		vignette_alpha = 0.44
	elif danger_state == "Algorithm Takeover":
		bench_color = Color(0.67, 0.82, 1.0, 0.24)
		vignette_alpha = 0.5

	for bench_light: Sprite2D in bench_lights:
		bench_light.modulate = bench_color

	if vignette_rect != null:
		vignette_rect.modulate.a = vignette_alpha

func _update_crossing_atmosphere(progress: float) -> void:
	var clamped_progress: float = clampf(progress, 0.0, 1.0)
	var danger_state: String = current_atmosphere_state
	if danger_state == "":
		danger_state = "Calm"
	var danger_weight: float = float(_get_danger_intensity(danger_state)) / 5.0
	var darkness_alpha: float = (0.03 + clamped_progress * 0.13) * (0.65 + danger_weight * 0.35)
	var mood_alpha: float = clamped_progress * 0.1 * (0.45 + danger_weight * 0.55)

	if crossing_darkness_rect != null:
		crossing_darkness_rect.color = Color(0.07, 0.11, 0.2, darkness_alpha)
	if atmosphere_tint_rect != null:
		var tint_color: Color = atmosphere_tint_rect.color
		tint_color.a = max(tint_color.a, mood_alpha)
		atmosphere_tint_rect.color = tint_color

func _create_soft_light_texture(size: int, color_hint: Color) -> Texture2D:
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(float(size - 1) * 0.5, float(size - 1) * 0.5)
	for y: int in range(size):
		for x: int in range(size):
			var distance: float = center.distance_to(Vector2(float(x), float(y))) / center.x
			var alpha: float = clampf(1.0 - pow(distance, 2.0), 0.0, 1.0)
			image.set_pixel(x, y, Color(color_hint.r, color_hint.g, color_hint.b, alpha))
	return ImageTexture.create_from_image(image)

func _create_vignette_texture(width: int, height: int) -> Texture2D:
	var image: Image = Image.create(width, height, false, Image.FORMAT_RGBA8)
	var center: Vector2 = Vector2(float(width - 1) * 0.5, float(height - 1) * 0.5)
	var max_distance: float = center.length()
	for y: int in range(height):
		for x: int in range(width):
			var distance: float = center.distance_to(Vector2(float(x), float(y))) / max_distance
			var edge_alpha: float = clampf(pow(distance, 2.25) * 1.15, 0.0, 0.86)
			image.set_pixel(x, y, Color(0.01, 0.02, 0.03, edge_alpha))
	return ImageTexture.create_from_image(image)

func _get_active_passenger_count() -> int:
	if current_day >= 2:
		return 8
	return 6

func _get_influencer_count() -> int:
	return 1

func _get_ride_duration_seconds() -> float:
	if current_day >= 3:
		return 90.0
	return ride_duration_seconds

func _get_day_aura_scale() -> float:
	if current_day == 2:
		return 0.95
	if current_day == 3:
		return 0.90
	if current_day == 4:
		return 0.85
	if current_day >= 5:
		return 0.80
	return 1.0

func _get_day_save_requirement() -> int:
	if current_day <= 1:
		return 3
	if current_day == 2:
		return 4
	if current_day == 3:
		return 5
	if current_day == 4:
		return 5
	return 6

func _on_day_button_pressed(selected_day: int) -> void:
	if selected_day > unlocked_day:
		return
	_start_run(selected_day)

func _start_run(selected_day: int) -> void:
	current_day = clampi(selected_day, 1, MAX_DAY)
	required_objective_count = _get_day_save_requirement()
	ride_finished = false
	run_active = false
	ride_timer.stop()
	player.global_position = Vector2(480.0, 300.0)
	if gameplay_camera != null:
		gameplay_camera.global_position = CAMERA_BASE_POSITION
		gameplay_camera.zoom = responsive_camera_zoom
	world_motion_time = 0.0
	aura_pulse_time = 0.0
	far_wave_offset = 0.0
	mid_wave_offset = 0.0
	near_wave_offset = 0.0
	haze_wave_offset = 0.0
	ripple_wave_offset = 0.0
	next_event_elapsed_time = randf_range(EVENT_INTERVAL_MIN_SECONDS, EVENT_INTERVAL_MAX_SECONDS)
	score = 0
	combo_multiplier = 1
	combo_time_left = 0.0
	active_event_name = ""
	active_event_time_left = 0.0
	extra_decay_multiplier = 1.0
	aura_effectiveness_multiplier = 1.0
	current_base_decay_multiplier = 1.0
	objective_feedback_shown = false
	objective_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	objective_progress_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	objective_label.scale = Vector2.ONE
	objective_progress_label.scale = Vector2.ONE
	if objective_feedback_backdrop != null:
		objective_feedback_backdrop.color = Color(0.18, 0.58, 0.3, 0.0)
	passengers.clear()
	passenger_state_cache.clear()
	passenger_archetype_score_granted.clear()
	influence_feedback_cache.clear()
	influencer_passengers.clear()
	if current_target_passenger != null and is_instance_valid(current_target_passenger):
		current_target_passenger.set_targeted(false)
	current_target_passenger = null
	if zombie_signal_root != null:
		for child: Node in zombie_signal_root.get_children():
			child.queue_free()

	_apply_day_aura_scaling()
	_update_aura_visual_shape()
	day_select_overlay.visible = false
	end_screen.visible = false
	event_banner.visible = false
	if transit_overlay != null:
		transit_overlay.visible = false
		transit_overlay.modulate.a = 0.0
	if transit_overlay_tween != null and transit_overlay_tween.is_running():
		transit_overlay_tween.kill()
	status_label.text = "Stay near passengers to restore humanity"

	var active_passenger_count: int = _get_active_passenger_count()
	var influencer_count: int = _get_influencer_count()
	for child: Node in passengers_root.get_children():
		if child is Passenger:
			var passenger: Passenger = child as Passenger
			var is_active: bool = passengers.size() < active_passenger_count
			passenger.visible = is_active
			passenger.set_process(is_active)
			if is_active:
				passengers.append(passenger)
		if child is Passenger and not (child as Passenger) in passengers:
			(child as Passenger).visible = false
			(child as Passenger).set_process(false)

	for passenger: Passenger in passengers:
		if not passenger.became_zombie.is_connected(_on_passenger_became_zombie):
			passenger.became_zombie.connect(_on_passenger_became_zombie)
		if not passenger.humanity_changed.is_connected(_on_passenger_humanity_changed):
			passenger.humanity_changed.connect(_on_passenger_humanity_changed)
		passenger.set_influencer(false)
		passenger.influencer_bonus_granted = false
		passenger_state_cache[passenger] = passenger.get_state_name_for_scoring()

	var layout_candidates: Dictionary = _apply_passenger_layout(active_passenger_count)
	_assign_influencers(influencer_count, layout_candidates)
	_assign_archetypes()
	_randomize_starting_humanity()

	for passenger: Passenger in passengers:
		passenger.set_playable_bounds(PLAYABLE_DECK_RECT)
		passenger.set_aura_focus(false)
		passenger.set_targeted(false)
		passenger_archetype_score_granted[passenger] = false
		influence_feedback_cache[passenger] = false

	player.set_physics_process(true)
	ride_timer.wait_time = _get_ride_duration_seconds()
	ride_timer.one_shot = true
	ride_timer.start()
	run_active = true
	_update_hud_labels()
	_update_panic_scaling()
	_show_departure_overlay()
	_update_route_progress_ui()
	_update_timer_label()
	_update_passenger_counts()

func _apply_day_aura_scaling() -> void:
	aura_radius = max(base_aura_radius * _get_day_aura_scale(), MIN_AURA_RADIUS)
	player.set_aura_radius(aura_radius)
	_update_aura_visual_shape()

func _update_aura_visual_shape() -> void:
	var aura_points: PackedVector2Array = PackedVector2Array()
	for segment: int in range(AURA_SEGMENTS + 1):
		var angle: float = TAU * float(segment) / float(AURA_SEGMENTS)
		aura_points.append(Vector2(cos(angle), sin(angle)) * (aura_radius * AURA_VISUAL_RADIUS_SCALE))
	aura_visual.polygon = aura_points
	aura_visual_outline.points = aura_points

func _update_aura_visual(delta: float) -> void:
	aura_visual.global_position = player.global_position
	aura_pulse_time += delta
	var pulse: float = 1.0 + sin(aura_pulse_time * 1.8) * 0.032
	aura_visual.scale = Vector2.ONE * pulse
	aura_visual_outline.scale = Vector2.ONE * (1.0 + sin(aura_pulse_time * 1.8) * 0.018)
	aura_visual.color.a = 0.016 + (sin(aura_pulse_time * 1.8) + 1.0) * 0.005
	aura_visual_outline.default_color.a = 0.78 + (sin(aura_pulse_time * 1.8) + 1.0) * 0.045

func _update_targeted_passenger(player_position: Vector2) -> void:
	var nearest: Passenger = _get_nearest_passenger(player_position)
	if current_target_passenger != null and is_instance_valid(current_target_passenger):
		current_target_passenger.set_targeted(false)
	current_target_passenger = null
	if nearest == null:
		return
	if player_position.distance_to(nearest.global_position) > TARGET_SELECTION_RADIUS:
		return
	current_target_passenger = nearest
	current_target_passenger.set_targeted(true)

func _update_zombie_signals(signal_pairs: Array[Dictionary]) -> void:
	if zombie_signal_root == null:
		return

	for child: Node in zombie_signal_root.get_children():
		child.queue_free()

	for pair: Dictionary in signal_pairs:
		var zombie_passenger: Passenger = pair.get("zombie", null)
		var target_passenger: Passenger = pair.get("target", null)
		if zombie_passenger == null or target_passenger == null:
			continue
		if not is_instance_valid(zombie_passenger) or not is_instance_valid(target_passenger):
			continue
		var signal_line: Line2D = Line2D.new()
		signal_line.width = 1.6
		signal_line.default_color = Color(0.34, 0.78, 1.0, 0.34)
		if bool(pair.get("protected", false)):
			signal_line.default_color = Color(0.4, 0.86, 1.0, 0.18)
		signal_line.z_index = 6
		signal_line.z_as_relative = false
		signal_line.points = PackedVector2Array([
			zombie_passenger.global_position,
			target_passenger.global_position
		])
		zombie_signal_root.add_child(signal_line)

func _assign_archetypes() -> void:
	var non_influencers: Array[Passenger] = []
	for passenger: Passenger in passengers:
		if passenger in influencer_passengers:
			passenger.set_archetype(Passenger.Archetype.INFLUENCER)
			continue
		non_influencers.append(passenger)

	non_influencers.shuffle()
	var remaining: int = non_influencers.size()
	if remaining <= 0:
		return

	var crypto_count: int = 1
	var grandma_count: int = 0
	if remaining >= 6 and randf() < 0.6:
		grandma_count = 1
	elif remaining >= 5 and randf() < 0.35:
		grandma_count = 1

	var student_count: int = 1
	if remaining >= 6 and randf() < 0.58:
		student_count = 2

	while crypto_count + grandma_count + student_count > remaining:
		if student_count > 1:
			student_count -= 1
		elif grandma_count > 0:
			grandma_count = 0
		else:
			crypto_count = max(0, crypto_count - 1)

	var archetype_pool: Array[Passenger.Archetype] = []
	for _index: int in range(crypto_count):
		archetype_pool.append(Passenger.Archetype.CRYPTO_BRO)
	for _index: int in range(student_count):
		archetype_pool.append(Passenger.Archetype.STUDENT)
	for _index: int in range(grandma_count):
		archetype_pool.append(Passenger.Archetype.GRANDMA)
	while archetype_pool.size() < remaining:
		archetype_pool.append(Passenger.Archetype.OFFICE_WORKER)

	archetype_pool.shuffle()
	for index: int in range(non_influencers.size()):
		non_influencers[index].set_archetype(archetype_pool[index])

func _randomize_starting_humanity() -> void:
	if passengers.is_empty():
		return

	var low_index: int = randi() % passengers.size()
	for index: int in range(passengers.size()):
		var passenger: Passenger = passengers[index]
		var start_humanity: float = randf_range(60.0, 100.0)
		if index == low_index:
			start_humanity = randf_range(35.0, 50.0)
		if current_day == 1:
			start_humanity = max(start_humanity, 35.0)
		passenger.set_initial_humanity(start_humanity)

func _apply_grandma_support(grandma_passenger: Passenger) -> void:
	for passenger: Passenger in passengers:
		if passenger == grandma_passenger:
			continue
		if passenger.is_zombie:
			continue
		if passenger.global_position.distance_to(grandma_passenger.global_position) <= GRANDMA_SUPPORT_RADIUS:
			passenger.restore_humanity_amount(GRANDMA_SUPPORT_RESTORE_AMOUNT)
			passenger.show_humanity_feedback("+ Grandma")

func _assign_influencers(influencer_count: int, candidate_data: Dictionary) -> void:
	influencer_passengers.clear()
	if passengers.is_empty():
		return

	var available_passengers: Array[Passenger] = passengers.duplicate()
	var preferred_passengers: Array[Passenger] = []
	preferred_passengers.append_array(candidate_data.get("isolated", []))
	preferred_passengers.append_array(candidate_data.get("center", []))
	for _index: int in range(min(influencer_count, available_passengers.size())):
		var selected_passenger: Passenger = null
		for candidate: Passenger in preferred_passengers:
			if candidate in available_passengers:
				selected_passenger = candidate
				preferred_passengers.erase(candidate)
				break
		if selected_passenger == null:
			var selected_index: int = randi() % available_passengers.size()
			selected_passenger = available_passengers[selected_index]
		else:
			preferred_passengers.erase(selected_passenger)

		var selected_index: int = available_passengers.find(selected_passenger)
		available_passengers.remove_at(selected_index)
		influencer_passengers.append(selected_passenger)
		selected_passenger.set_influencer(true)
