extends Control

# Main controller for "Магия Свитков" (9:16 portrait pixel-art rune-crafting shopkeeper game).
# Integrates 1st-person wizard hands, living customers, dynamic shop world & thunderstorm weather,
# animated orange tabby cat hiding under the hearth in storms, Android Main Menu, Save/Load,
# Pause & Back button handling, Settings, Book of Knowledge, and End-of-Day ledger.

@onready var audio: AudioManager = $AudioManager

const CUSTOMERS_PER_DAY := 4

# Persistent game state
var reputation: float = 3.0
var gold: int = 50
var day: int = 1
var customers_served_today: int = 0
var total_customers_served: int = 0
var day_gold_earned: int = 0
var day_rep_delta: float = 0.0
var day_great_count: int = 0
var day_bad_count: int = 0
var customer_queue: Array[Dictionary] = []
var current_customer: Dictionary = {}
var unlocked_runes: Array[String] = []
var scroll_presets: Array[Dictionary] = []
var shop_upgrades: Dictionary = {}
var interior_tiers: Dictionary = SupplyShop.make_default_tiers()
var owned_interior_layers: Dictionary = InteriorLayers.make_default_owned()
var equipped_interior_layers: Dictionary = InteriorLayers.make_default_equipped()
var cat_daily_bonus_claimed: bool = false
var active_theme: String = "default"
var feedback_log: Array[Dictionary] = []
var customer_chapters: Dictionary = {}
var customer_affinity: Dictionary = {}
var customer_history: Dictionary = {}
var today_sales_records: Array = []
var active_town_event: Dictionary = {}
var current_deal_mode: String = NarrativeSystems.DEAL_NORMAL
var last_day_customer_ids: Array[String] = []
var today_customer_ids: Array[String] = []
var seen_night_events: Array[String] = []
var night_weather_override: String = ""
var night_gold_mult_bonus: float = 0.0
var night_tip_bonus: float = 0.0
var night_buff_note: String = ""
var story_act: int = StoryCampaign.ACT_1
var story_intro_seen: bool = false
var story_milestones: Dictionary = {}
var story_choices: Dictionary = {}
var cat_affinity: int = 0
var town_affinity: int = 0
var tutorial_completed: bool = true
var _cat_petted_today: bool = false
var _pending_morning_letters: Array[Dictionary] = []

# Dynamic grid state (4x4, 5x5, or 6x6): each entry is {} or {"id": String, "rot": int}
var grid_dim: int = 4
var grid_state: Array = []
var selected_rune_id: String = "mana_battery"
var last_eval: Dictionary = {}
var is_touch: bool = false
var _in_gameplay: bool = false
var _is_selling: bool = false
var _is_fading: bool = false
var _customer_served_pending_next: bool = false
var _day_summary_pending: bool = false
var _day_summary_upkeep: int = 0
var _hint_used_for_customer: bool = false
var _speech_full_text: String = ""
var _speech_visible_chars: float = 0.0

# Layers & fade transition
var _gameplay_layer: CanvasLayer
var _menu_layer: CanvasLayer
var _modal_layer: CanvasLayer
var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _tutorial_overlay: TutorialOverlay

# Gameplay UI references
var _rep_lbl: Label
var _gold_lbl: Label
var _day_lbl: Label
var _weather_badge: PanelContainer
var _weather_badge_lbl: Label
var _town_event_btn: Button

var _shop_panel: Control
var _layer_walls_rect: TextureRect
var _layer_cabinets_rect: TextureRect
var _layer_ceiling_rect: TextureRect
var _counter_edge: DiegeticPanels.WoodenCounterEdge
var _shop_atmo: ShopAtmosphere
var _shop_world: ShopWorldAnimator
var _shop_decor: SupplyShop.ShopDecorLayer
var _customer_anim: CustomerAnimator
var _cat_anim: ShopCatAnimator
var _bubble_wrap: Control
var _customer_name_lbl: Label
var _customer_role_lbl: Label
var _customer_affinity_lbl: Label
var _speech_lbl: Label

var _work_panel: Control
var _grid_container: GridContainer
var _slot_nodes: Array = []
var _circuit_overlay: CircuitOverlay
var _hands_anim: PlayerHandsAnimator
var _selected_info_lbl: Label
var _tags_panel: PanelContainer
var _tags_flow: HFlowContainer
var _test_toast_panel: PanelContainer
var _test_toast_lbl: Label
var _toast_timer: float = 0.0

var _tray_tiles: Dictionary = {}
var _active_rune_category: String = "all"
var _category_tab_btns: Dictionary = {}
var _deal_mode_btns: Dictionary = {}
var _tray_scroll: RuneTrayTile.KineticRuneTrayScroll
var _tray_rustle_flash: ColorRect
var _test_btn: Button
var _sell_btn: Button

# Screens & Modals
var _main_menu: GameModals.MainMenuScreen
var _pause_modal: GameModals.PauseModal
var _settings_modal: GameModals.SettingsModal
var _feedback_modal: GameModals.FeedbackModal
var _knowledge_modal: GameModals.KnowledgeBookModal
const UpdateManagerScript = preload("res://scripts/update_manager.gd")
var _update_manager: Node
var _update_notice: PanelContainer
var _update_notice_label: Label
var _day_summary_modal: GameModals.DaySummaryModal
var _nocturnal_modal: NocturnalEvents.NocturnalEventModal
var _morning_letters_modal: NarrativeSystems.MorningLettersModal
var _story_letter_modal: StoryCampaign.StoryLetterModal
var _supply_shop_modal: SupplyShop.SupplyShopModal
var _confirm_modal: GameModals.ConfirmModal

var _outcome_overlay: Control
var _outcome_portrait: TextureRect
var _outcome_title: Label
var _outcome_story: Label
var _outcome_rewards: Label
var _outcome_next_btn: Button
var _help_overlay: Control

func _ready() -> void:
	SaveManager.load_settings()
	UITheme.font_scale = UITheme.get_scale_for_index(SaveManager.font_size_index)
	ThemeDB.fallback_font_size = UITheme.fs(16)
	is_touch = DisplayServer.is_touchscreen_available() or OS.has_feature("web_android") or OS.has_feature("web_ios")
	grid_state.resize(16)
	for i in range(16):
		grid_state[i] = {}

	for r in RuneData.get_all_runes():
		unlocked_runes.append(String(r["id"]))

	_build_ui()
	_setup_update_manager()
	_show_main_menu_immediate()
	_maybe_auto_check_updates()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_back_request()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey:
		if event.is_pressed():
			audio.ensure_music_playing()
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_handle_back_request()
			get_viewport().set_input_as_handled()

func _is_gameplay_input_blocked() -> bool:
	if not _in_gameplay or _is_fading:
		return true
	if _pause_modal != null and _pause_modal.visible:
		return true
	if _settings_modal != null and _settings_modal.visible:
		return true
	if _feedback_modal != null and _feedback_modal.visible:
		return true
	if _knowledge_modal != null and _knowledge_modal.visible:
		return true
	if _supply_shop_modal != null and _supply_shop_modal.visible:
		return true
	if _day_summary_modal != null and _day_summary_modal.visible:
		return true
	if _outcome_overlay != null and _outcome_overlay.visible:
		return true
	if _help_overlay != null and _help_overlay.visible:
		return true
	if _confirm_modal != null and _confirm_modal.visible:
		return true
	if _nocturnal_modal != null and _nocturnal_modal.visible:
		return true
	if _morning_letters_modal != null and _morning_letters_modal.visible:
		return true
	if _story_letter_modal != null and _story_letter_modal.visible:
		return true
	return false

func _handle_back_request() -> void:
	if _is_fading:
		return
	if _confirm_modal != null and _confirm_modal.visible:
		_confirm_modal.visible = false
		return
	if _feedback_modal != null and _feedback_modal.visible:
		_feedback_modal.visible = false
		return
	if _supply_shop_modal != null and _supply_shop_modal.visible:
		_supply_shop_modal.visible = false
		return
	if _settings_modal != null and _settings_modal.visible:
		SaveManager.save_settings()
		_settings_modal.visible = false
		return
	if _knowledge_modal != null and _knowledge_modal.visible:
		_knowledge_modal.visible = false
		return
	if _help_overlay != null and _help_overlay.visible:
		_help_overlay.visible = false
		return

	if not _in_gameplay:
		_confirm_modal.ask("Выйти из игры?", "Вы действительно хотите закрыть лавку?", func() -> void:
			get_tree().quit()
		)
	else:
		if _pause_modal.visible:
			_pause_modal.visible = false
		elif not _is_selling and not _outcome_overlay.visible and not _day_summary_modal.visible and (_nocturnal_modal == null or not _nocturnal_modal.visible) and (_morning_letters_modal == null or not _morning_letters_modal.visible) and (_story_letter_modal == null or not _story_letter_modal.visible):
			_pause_modal.visible = true

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0 and _test_toast_panel != null:
			_test_toast_panel.visible = false

	# Typewriter speech reveal respecting Settings ("Обычная" / "Быстрая")
	if _speech_lbl != null and not _speech_full_text.is_empty():
		var target_len: int = _speech_full_text.length()
		if _speech_lbl.visible_characters >= 0 and _speech_lbl.visible_characters < target_len:
			var cps: float = 115.0 if SaveManager.fast_text else 46.0
			_speech_visible_chars += delta * cps
			_speech_lbl.visible_characters = mini(target_len, int(_speech_visible_chars))

func _get_safe_top_px() -> int:
	var safe := DisplayServer.get_display_safe_area()
	var win_sz := DisplayServer.window_get_size()
	if win_sz.y > 0 and safe.position.y > 0:
		return int(clampf(float(safe.position.y) * (1280.0 / float(win_sz.y)), 0.0, 96.0))
	return 0

func _get_safe_bottom_px() -> int:
	var safe := DisplayServer.get_display_safe_area()
	var win_sz := DisplayServer.window_get_size()
	var bottom_inset: int = win_sz.y - safe.end.y
	if win_sz.y > 0 and bottom_inset > 0:
		return int(clampf(float(bottom_inset) * (1280.0 / float(win_sz.y)), 0.0, 84.0))
	return 0

func _fade_transition(mid_action: Callable) -> void:
	if _fade_rect == null:
		if mid_action.is_valid():
			mid_action.call()
		return
	if _is_fading:
		return
	_is_fading = true
	_fade_rect.visible = true
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.tween_property(_fade_rect, "color:a", 1.0, 0.22).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		if mid_action.is_valid():
			mid_action.call()
	)
	tw.tween_interval(0.06)
	tw.tween_property(_fade_rect, "color:a", 0.0, 0.28).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		_is_fading = false
		_fade_rect.visible = false
		_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	)

func _build_ui() -> void:
	var bg_fill := ColorRect.new()
	bg_fill.color = UITheme.COL_BG_DARK
	bg_fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg_fill)

	# 1. GAMEPLAY LAYER
	_gameplay_layer = CanvasLayer.new()
	_gameplay_layer.layer = 10
	add_child(_gameplay_layer)

	var safe_root := Control.new()
	safe_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe_root.mouse_filter = Control.MOUSE_FILTER_PASS
	_gameplay_layer.add_child(safe_root)

	var center_box := HBoxContainer.new()
	center_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center_box.alignment = BoxContainer.ALIGNMENT_CENTER
	center_box.mouse_filter = Control.MOUSE_FILTER_PASS
	safe_root.add_child(center_box)

	var main_col := VBoxContainer.new()
	main_col.custom_minimum_size = Vector2(720, 0)
	main_col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_col.add_theme_constant_override("separation", 0)
	main_col.mouse_filter = Control.MOUSE_FILTER_PASS
	center_box.add_child(main_col)

	var safe_top: int = _get_safe_top_px()
	if safe_top > 0:
		var notch_bar := ColorRect.new()
		notch_bar.color = Color("#24140d")
		notch_bar.custom_minimum_size = Vector2(0, safe_top)
		notch_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		main_col.add_child(notch_bar)

	_build_top_hud(main_col)
	_build_upper_shop(main_col)
	_build_middle_workspace(main_col)
	_build_bottom_panel(main_col)

	var safe_bottom: int = _get_safe_bottom_px()
	if safe_bottom > 0:
		var nav_bar := ColorRect.new()
		nav_bar.color = Color("#24140d")
		nav_bar.custom_minimum_size = Vector2(0, safe_bottom)
		nav_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		main_col.add_child(nav_bar)

	# Interactive onboarding tutorial overlay (only shown on "Новая игра")
	_tutorial_overlay = TutorialOverlay.new()
	_tutorial_overlay.tutorial_finished.connect(func() -> void:
		tutorial_completed = true
		_save_current_game()
	)
	_tutorial_overlay.tutorial_skipped.connect(func() -> void:
		tutorial_completed = true
		audio.play_sfx("paper")
		_save_current_game()
	)
	_gameplay_layer.add_child(_tutorial_overlay)

	# 2. MAIN MENU LAYER (Full-screen animated shop interior without crafting UI)
	_menu_layer = CanvasLayer.new()
	_menu_layer.layer = 15
	add_child(_menu_layer)

	_main_menu = GameModals.MainMenuScreen.new()
	_main_menu.continue_requested.connect(_on_menu_continue)
	_main_menu.new_game_requested.connect(_on_menu_new_game)
	_main_menu.knowledge_requested.connect(_open_knowledge_book)
	_main_menu.settings_requested.connect(_open_settings)
	_main_menu.quit_requested.connect(func() -> void:
		_confirm_modal.ask("Выйти из игры?", "Вы действительно хотите закрыть лавку?", func() -> void:
			get_tree().quit()
		)
	)
	_menu_layer.add_child(_main_menu)

	# 3. MODAL LAYER
	_modal_layer = CanvasLayer.new()
	_modal_layer.layer = 25
	add_child(_modal_layer)
	_build_outcome_modal(_modal_layer)
	_build_help_modal(_modal_layer)

	_day_summary_modal = GameModals.DaySummaryModal.new()
	_day_summary_modal.next_day_requested.connect(_on_start_next_day)
	_day_summary_modal.supply_shop_requested.connect(_open_supply_shop)
	_modal_layer.add_child(_day_summary_modal)

	_nocturnal_modal = NocturnalEvents.NocturnalEventModal.new()
	_nocturnal_modal.event_finished.connect(_on_nocturnal_event_finished)
	_modal_layer.add_child(_nocturnal_modal)

	_morning_letters_modal = NarrativeSystems.MorningLettersModal.new()
	_morning_letters_modal.letters_claimed.connect(_on_morning_letters_claimed)
	_modal_layer.add_child(_morning_letters_modal)

	_story_letter_modal = StoryCampaign.StoryLetterModal.new()
	_story_letter_modal.dismissed.connect(_on_story_letter_dismissed)
	_modal_layer.add_child(_story_letter_modal)

	_supply_shop_modal = SupplyShop.SupplyShopModal.new()
	_supply_shop_modal.item_bought.connect(_on_supply_item_bought)
	_supply_shop_modal.tier_upgraded.connect(_on_supply_tier_upgraded)
	_supply_shop_modal.theme_toggled.connect(_on_supply_theme_toggled)
	_supply_shop_modal.layer_style_bought.connect(_on_supply_layer_style_bought)
	_supply_shop_modal.layer_style_equipped.connect(_on_supply_layer_style_equipped)
	_modal_layer.add_child(_supply_shop_modal)

	_pause_modal = GameModals.PauseModal.new()
	_pause_modal.resume_requested.connect(func() -> void: _pause_modal.visible = false)
	_pause_modal.knowledge_requested.connect(_open_knowledge_book)
	_pause_modal.settings_requested.connect(_open_settings)
	_pause_modal.save_and_menu_requested.connect(_on_save_and_return_to_menu)
	_modal_layer.add_child(_pause_modal)

	_knowledge_modal = GameModals.KnowledgeBookModal.new()
	_knowledge_modal.save_preset_requested.connect(_on_save_current_preset)
	_knowledge_modal.load_preset_requested.connect(_on_load_preset)
	_knowledge_modal.delete_preset_requested.connect(_on_delete_preset)
	_modal_layer.add_child(_knowledge_modal)

	_settings_modal = GameModals.SettingsModal.new()
	_settings_modal.volumes_changed.connect(func(mv: float, sv: float) -> void:
		audio.set_music_volume(mv)
		audio.set_sfx_volume(sv)
	)
	_settings_modal.check_updates_requested.connect(_on_manual_update_check)
	_settings_modal.install_update_requested.connect(_on_install_update_requested)
	_settings_modal.feedback_requested.connect(_open_feedback)
	_modal_layer.add_child(_settings_modal)

	_feedback_modal = GameModals.FeedbackModal.new()
	_modal_layer.add_child(_feedback_modal)

	_confirm_modal = GameModals.ConfirmModal.new()
	_modal_layer.add_child(_confirm_modal)

	# 4. SMOOTH FADE-TO-BLACK TRANSITION LAYER
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 50
	add_child(_fade_layer)

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.03, 0.02, 0.01, 0.0)
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_rect.visible = false
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_layer.add_child(_fade_rect)

func _build_top_hud(parent: Control) -> void:
	var bar_root := Control.new()
	bar_root.custom_minimum_size = Vector2(0, 76)
	bar_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(bar_root)

	var signboard := DiegeticPanels.CarvedSignboard.new()
	signboard.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar_root.add_child(signboard)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	bar_root.add_child(margin)

	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 10)
	margin.add_child(hb)

	var left_pad := Control.new()
	left_pad.custom_minimum_size = Vector2(28, 1)
	left_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(left_pad)

	var hud_font_sz: int = 21 if is_touch else 19

	var rep_plaque := PanelContainer.new()
	rep_plaque.add_theme_stylebox_override("panel", UITheme.make_brass_plaque_style(10, 4))
	rep_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(rep_plaque)

	var rep_box := _make_stat_chip("res://assets/sprites/hud_diegetic_3x1.png", 3, 0, "3.0 / 5.0", UITheme.COL_GOLD, hud_font_sz, 28)
	_rep_lbl = rep_box.get_node("ValueLabel") as Label
	rep_plaque.add_child(rep_box)

	var sp1 := Control.new()
	sp1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(sp1)

	var gold_box := _make_stat_chip("res://assets/sprites/hud_diegetic_3x1.png", 3, 1, "50", UITheme.COL_GOLD, hud_font_sz + 3, 38)
	_gold_lbl = gold_box.get_node("ValueLabel") as Label
	hb.add_child(gold_box)

	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(sp2)

	var day_plaque := PanelContainer.new()
	day_plaque.add_theme_stylebox_override("panel", UITheme.make_brass_plaque_style(9, 3))
	day_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(day_plaque)

	var day_box := _make_stat_chip("res://assets/sprites/hud_diegetic_3x1.png", 3, 2, "День 1", UITheme.COL_TEXT_LIGHT, hud_font_sz - 1, 34)
	_day_lbl = day_box.get_node("ValueLabel") as Label
	day_plaque.add_child(day_box)

	var help_btn := Button.new()
	help_btn.text = "?"
	help_btn.custom_minimum_size = Vector2(46, 46)
	help_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(help_btn, Color("#3a2415"), UITheme.COL_BORDER_GOLD, 20, UITheme.COL_GOLD)
	help_btn.pressed.connect(func() -> void:
		audio.play_sfx("place")
		_help_overlay.visible = true
	)
	hb.add_child(help_btn)

	# Top-right Gear Icon -> Pause Menu
	var gear_btn := Button.new()
	gear_btn.text = "вљ™"
	gear_btn.custom_minimum_size = Vector2(46, 46)
	gear_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(gear_btn, Color("#3a2415"), UITheme.COL_BORDER_GOLD, 22, UITheme.COL_TEXT_LIGHT)
	gear_btn.pressed.connect(func() -> void:
		audio.play_sfx("place")
		_pause_modal.visible = true
	)
	hb.add_child(gear_btn)

func _make_stat_chip(sheet: String, cols: int, idx: int, initial_text: String, col: Color, font_sz: int, icon_px: int = 30) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var icon := TextureRect.new()
	icon.texture = UITheme.get_sheet_cell(sheet, cols, idx)
	icon.custom_minimum_size = Vector2(icon_px, icon_px)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(icon)

	var lbl := Label.new()
	lbl.name = "ValueLabel"
	lbl.text = initial_text
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(lbl, font_sz)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(lbl)
	return hb

func _build_upper_shop(parent: Control) -> void:
	_shop_panel = Control.new()
	_shop_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shop_panel.size_flags_stretch_ratio = 0.31
	_shop_panel.clip_contents = true
	_shop_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_shop_panel.resized.connect(func() -> void:
		if _cat_anim != null:
			_cat_anim.sync_storm_position(_shop_panel.size)
	)
	parent.add_child(_shop_panel)

	var bg := TextureRect.new()
	if ResourceLoader.exists("res://assets/backgrounds/shop_interior_bg.png"):
		bg.texture = load("res://assets/backgrounds/shop_interior_bg.png")
	elif ResourceLoader.exists("res://assets/backgrounds/shop_bg.png"):
		bg.texture = load("res://assets/backgrounds/shop_bg.png")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_panel.add_child(bg)

	# Modular architectural layers (Walls -> Cabinets & Shelves -> Ceiling & Beams)
	# Windows & Door layer is rendered inside _shop_atmo directly above exterior rain/sky
	# so rain/trees/lightning clip pixel-accurately to every window shape.
	_layer_walls_rect = _make_interior_layer_rect("InteriorLayerWalls")
	_shop_panel.add_child(_layer_walls_rect)

	_layer_cabinets_rect = _make_interior_layer_rect("InteriorLayerCabinets")
	_shop_panel.add_child(_layer_cabinets_rect)

	_layer_ceiling_rect = _make_interior_layer_rect("InteriorLayerCeiling")
	_shop_panel.add_child(_layer_ceiling_rect)

	# Dynamic weather, rain/lightning, custom window overlay, hearth bounce light, dust motes, bottle steam
	_shop_atmo = ShopAtmosphere.new()
	_shop_atmo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shop_atmo.weather_changed.connect(_on_weather_changed)
	_shop_atmo.lightning_flashed.connect(_on_lightning_flashed)
	_shop_panel.add_child(_shop_atmo)

	# Animated shop door, swinging brass door bell, and left cozy hearth nook
	_shop_world = ShopWorldAnimator.new()
	_shop_world.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shop_world.door_bell_tapped.connect(func() -> void:
		audio.play_sfx("bell")
	)
	_shop_world.door_tapped.connect(func() -> void:
		_shop_world.play_door_peek(_shop_atmo.is_stormy())
		if _shop_decor != null:
			_shop_decor.trigger_breeze_gust()
		audio.play_sfx("bell")
		audio.play_sfx("breeze_window")
	)
	_shop_panel.add_child(_shop_world)

	# Interactive storefront window hotspot (light shift & breeze / rain reaction)
	_add_shop_hotspot(
		_shop_panel, 0.675, 0.22, 0.86, 0.74,
		Color(0.76, 0.92, 1.0, 0.14), Color("#9be8ff"),
		func() -> void:
			_shop_atmo.trigger_window_breeze()
			if _shop_decor != null:
				_shop_decor.trigger_breeze_gust()
			audio.play_sfx("breeze_window")
			SaveManager.trigger_haptic(14)
	)

	# Interactive hanging herbs bunches along the ceiling beams
	for hb_rect in [Rect2(0.15, 0.06, 0.19, 0.24), Rect2(0.40, 0.06, 0.16, 0.24)]:
		_add_shop_hotspot(
			_shop_panel, hb_rect.position.x, hb_rect.position.y, hb_rect.end.x, hb_rect.end.y,
			Color(0.55, 0.85, 0.42, 0.14), Color("#99d968"),
			func() -> void:
				audio.play_sfx("herb_rustle")
				SaveManager.trigger_haptic(12),
			true
		)

	# Interactive shelf potion bottle clusters on the back wall
	for sh_rect in [Rect2(0.18, 0.38, 0.16, 0.34), Rect2(0.41, 0.34, 0.18, 0.34)]:
		_add_shop_hotspot(
			_shop_panel, sh_rect.position.x, sh_rect.position.y, sh_rect.end.x, sh_rect.end.y,
			Color(0.45, 0.92, 0.98, 0.14), Color("#78f2ff"),
			func() -> void:
				audio.play_sfx("glass_clink")
				SaveManager.trigger_haptic(12)
		)

	# Warm flickering wall sconce glows + clickable candle hotspots (flame flares briefly with warm pulse)
	for sp in [Vector2(0.075, 0.36), Vector2(0.37, 0.42), Vector2(0.625, 0.42)]:
		var sconce := CandleLight.new()
		sconce.anchor_left = sp.x
		sconce.anchor_right = sp.x
		sconce.anchor_top = sp.y
		sconce.anchor_bottom = sp.y
		sconce.offset_left = -52 if sp.x < 0.1 else -74
		sconce.offset_right = 52 if sp.x < 0.1 else 74
		sconce.offset_top = -52 if sp.x < 0.1 else -74
		sconce.offset_bottom = 52 if sp.x < 0.1 else 74
		sconce.glow_radius = 66.0 if sp.x < 0.1 else 72.0
		sconce.glow_color = Color(1.0, 0.64, 0.20, 0.42)
		sconce.core_color = Color(1.0, 0.94, 0.68, 0.48)
		_shop_panel.add_child(sconce)

		var candle_btn := Button.new()
		candle_btn.flat = true
		candle_btn.focus_mode = Control.FOCUS_NONE
		candle_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		candle_btn.anchor_left = sp.x
		candle_btn.anchor_right = sp.x
		candle_btn.anchor_top = sp.y
		candle_btn.anchor_bottom = sp.y
		candle_btn.offset_left = -24
		candle_btn.offset_right = 24
		candle_btn.offset_top = -28
		candle_btn.offset_bottom = 24
		var empty_sb := StyleBoxEmpty.new()
		var c_hover := StyleBoxFlat.new()
		c_hover.bg_color = Color(1.0, 0.78, 0.32, 0.16)
		c_hover.set_corner_radius_all(18)
		candle_btn.add_theme_stylebox_override("normal", empty_sb)
		candle_btn.add_theme_stylebox_override("hover", c_hover)
		candle_btn.add_theme_stylebox_override("pressed", c_hover)

		var c_sparks := CPUParticles2D.new()
		c_sparks.position = Vector2(24, 18)
		c_sparks.emitting = false
		c_sparks.one_shot = true
		c_sparks.amount = 10
		c_sparks.lifetime = 0.6
		c_sparks.explosiveness = 0.75
		c_sparks.direction = Vector2(0, -1)
		c_sparks.spread = 45.0
		c_sparks.initial_velocity_min = 24.0
		c_sparks.initial_velocity_max = 56.0
		c_sparks.gravity = Vector2(0, -18)
		c_sparks.scale_amount_min = 2.0
		c_sparks.scale_amount_max = 3.6
		c_sparks.color = Color("#ffbe45")
		candle_btn.add_child(c_sparks)

		candle_btn.pressed.connect(func() -> void:
			if get_viewport().gui_is_dragging():
				return
			sconce.trigger_flare(1.0, 0.65)
			c_sparks.restart()
			c_sparks.emitting = true
			audio.play_sfx("flame_flare")
			SaveManager.trigger_haptic(14)
		)
		_shop_panel.add_child(candle_btn)

	# Back-wall, ceiling & floor decor layer (behind customer, speech bubble, and counter)
	var decor_back_host := Control.new()
	decor_back_host.name = "DecorBackLayer"
	decor_back_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	decor_back_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_panel.add_child(decor_back_host)

	# Living animated customer across the counter
	_customer_anim = CustomerAnimator.new()
	_customer_anim.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_customer_anim.offset_left = 10
	_customer_anim.offset_right = 258
	_customer_anim.offset_top = -316
	_customer_anim.offset_bottom = -28
	_shop_panel.add_child(_customer_anim)

	# Compact parchment speech bubble next to the customer
	_bubble_wrap = Control.new()
	_bubble_wrap.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_bubble_wrap.offset_left = -454
	_bubble_wrap.offset_right = -18
	_bubble_wrap.offset_top = 10
	_bubble_wrap.offset_bottom = 214
	_bubble_wrap.mouse_filter = Control.MOUSE_FILTER_PASS
	_bubble_wrap.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if _speech_lbl != null and not _speech_full_text.is_empty() and _speech_lbl.visible_characters < _speech_full_text.length():
				_speech_lbl.visible_characters = _speech_full_text.length()
				_speech_visible_chars = float(_speech_full_text.length())
				_bubble_wrap.accept_event()
	)
	_shop_panel.add_child(_bubble_wrap)

	var bubble_frame := DiegeticPanels.SpeechBubbleFrame.new()
	bubble_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bubble_wrap.add_child(bubble_frame)

	var b_margin := MarginContainer.new()
	b_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b_margin.add_theme_constant_override("margin_left", 16)
	b_margin.add_theme_constant_override("margin_right", 14)
	b_margin.add_theme_constant_override("margin_top", 10)
	b_margin.add_theme_constant_override("margin_bottom", 10)
	b_margin.mouse_filter = Control.MOUSE_FILTER_PASS
	_bubble_wrap.add_child(b_margin)

	var b_vb := VBoxContainer.new()
	b_vb.add_theme_constant_override("separation", 4)
	b_vb.mouse_filter = Control.MOUSE_FILTER_PASS
	b_margin.add_child(b_vb)

	var head_hb := HBoxContainer.new()
	head_hb.add_theme_constant_override("separation", 6)
	head_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_vb.add_child(head_hb)

	_customer_name_lbl = Label.new()
	_customer_name_lbl.text = "Борис"
	_customer_name_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_customer_name_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_customer_name_lbl, 19)
	_customer_name_lbl.add_theme_color_override("font_color", Color("#542510"))
	_customer_name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_hb.add_child(_customer_name_lbl)

	_customer_role_lbl = Label.new()
	_customer_role_lbl.text = "— Горожанин"
	_customer_role_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_customer_role_lbl.clip_text = true
	_customer_role_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_customer_role_lbl.add_theme_font_override("font", UITheme.get_font_regular())
	UITheme.set_font_size(_customer_role_lbl, 15)
	_customer_role_lbl.add_theme_color_override("font_color", Color("#6e492e"))
	_customer_role_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_hb.add_child(_customer_role_lbl)

	_customer_affinity_lbl = Label.new()
	_customer_affinity_lbl.text = ""
	_customer_affinity_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_customer_affinity_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_customer_affinity_lbl, 13)
	_customer_affinity_lbl.add_theme_color_override("font_color", Color("#a63c48"))
	_customer_affinity_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head_hb.add_child(_customer_affinity_lbl)

	var div := ColorRect.new()
	div.custom_minimum_size = Vector2(0, 2)
	div.color = Color("#b58f61")
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_vb.add_child(div)

	var speech_scroll := ScrollContainer.new()
	speech_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	speech_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	speech_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	speech_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	b_vb.add_child(speech_scroll)

	_speech_lbl = Label.new()
	_speech_lbl.text = ""
	_speech_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_speech_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_speech_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_speech_lbl.add_theme_font_override("font", UITheme.get_font_regular())
	UITheme.set_font_size(_speech_lbl, 16 if is_touch else 15)
	_speech_lbl.add_theme_color_override("font_color", UITheme.COL_INK)
	_speech_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	speech_scroll.add_child(_speech_lbl)

	# Storm / weather subtle indicator chip in top-left of shop view
	_weather_badge = PanelContainer.new()
	_weather_badge.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_weather_badge.offset_left = 12
	_weather_badge.offset_top = 8
	_weather_badge.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.08, 0.14, 0.22, 0.86), Color("#5ae8ff"), 2, 8, 10, 4))
	_weather_badge.visible = false
	_weather_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_panel.add_child(_weather_badge)

	_weather_badge_lbl = Label.new()
	_weather_badge_lbl.text = "⛈ Гроза: вода и молния усилены!"
	_weather_badge_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_weather_badge_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_weather_badge_lbl, 13)
	_weather_badge_lbl.add_theme_color_override("font_color", Color("#9ef4ff"))
	_weather_badge.add_child(_weather_badge_lbl)

	# Rich pixel-art shop counter foreground edge (customizable countertop layer)
	_counter_edge = DiegeticPanels.WoodenCounterEdge.new()
	_counter_edge.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_counter_edge.offset_top = -48
	_counter_edge.offset_bottom = 0
	_shop_panel.add_child(_counter_edge)

	# Small wooden notice plaque on the counter displaying today's dynamic town event
	_town_event_btn = Button.new()
	_town_event_btn.text = "🎪 Ярмарка"
	_town_event_btn.focus_mode = Control.FOCUS_NONE
	_town_event_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_town_event_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_town_event_btn.offset_left = 318
	_town_event_btn.offset_right = 444
	_town_event_btn.offset_top = -42
	_town_event_btn.offset_bottom = -8
	_town_event_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(_town_event_btn, Color("#3d2515"), UITheme.COL_BORDER_GOLD, 13, UITheme.COL_GOLD)
	_town_event_btn.pressed.connect(func() -> void:
		if get_viewport().gui_is_dragging() or active_town_event.is_empty():
			return
		audio.play_sfx("paper")
		SaveManager.trigger_haptic(14)
		_show_toast("%s %s: %s" % [String(active_town_event["icon"]), String(active_town_event["title"]), String(active_town_event["desc"])], UITheme.COL_GOLD)
	)
	_shop_panel.add_child(_town_event_btn)

	# Counter foreground prop 1: Inkwell with feather quill (interactive wobble + clink)
	var inkwell := TextureButton.new()
	inkwell.texture_normal = UITheme.get_sheet_cell("res://assets/sprites/counter_props_4x1.png", 4, 0)
	inkwell.ignore_texture_size = true
	inkwell.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	inkwell.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	inkwell.focus_mode = Control.FOCUS_NONE
	inkwell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	inkwell.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	inkwell.offset_left = 10
	inkwell.offset_right = 78
	inkwell.offset_top = -96
	inkwell.offset_bottom = -18
	inkwell.pivot_offset = Vector2(34, 66)
	var ink_sparks := _make_prop_particles(Vector2(34, 28), Color("#b5d6ff"), 8)
	inkwell.add_child(ink_sparks)
	_attach_prop_hover_press(inkwell)
	inkwell.pressed.connect(func() -> void:
		if get_viewport().gui_is_dragging():
			return
		_play_prop_wobble(inkwell, false)
		ink_sparks.restart()
		ink_sparks.emitting = true
		audio.play_sfx("glass_clink")
		SaveManager.trigger_haptic(14)
	)
	_shop_panel.add_child(inkwell)

	# Counter foreground prop 2: Small brass shop bell (clickable -> chime wobble, sparks & door bell!)
	var bell_btn := TextureButton.new()
	bell_btn.texture_normal = UITheme.get_sheet_cell("res://assets/sprites/counter_props_4x1.png", 4, 1)
	bell_btn.ignore_texture_size = true
	bell_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	bell_btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bell_btn.focus_mode = Control.FOCUS_NONE
	bell_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bell_btn.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	bell_btn.offset_left = 80
	bell_btn.offset_right = 136
	bell_btn.offset_top = -72
	bell_btn.offset_bottom = -16
	bell_btn.pivot_offset = Vector2(28, 44)
	var bell_sparks := _make_prop_particles(Vector2(28, 16), UITheme.COL_GOLD, 12)
	bell_btn.add_child(bell_sparks)
	_attach_prop_hover_press(bell_btn)
	bell_btn.pressed.connect(func() -> void:
		if get_viewport().gui_is_dragging():
			return
		_play_prop_wobble(bell_btn, true)
		bell_sparks.restart()
		bell_sparks.emitting = true
		_spawn_prop_floating_note(bell_btn, "в™Є", UITheme.COL_GOLD)
		audio.play_sfx("bell")
		SaveManager.trigger_haptic(22)
		_shop_world.play_bell_ring()
	)
	_shop_panel.add_child(bell_btn)

	# Soft ambient glow behind the glowing potion vials on the counter
	var vial_glow := CandleLight.new()
	vial_glow.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	vial_glow.offset_left = -236
	vial_glow.offset_right = -130
	vial_glow.offset_top = -118
	vial_glow.offset_bottom = -8
	vial_glow.glow_radius = 48.0
	vial_glow.glow_color = Color(0.45, 0.90, 0.96, 0.25)
	_shop_panel.add_child(vial_glow)

	# Counter foreground prop 3: Glowing potion vials (wobble, glow brighter, bubble particles & glass clink)
	var vials := TextureButton.new()
	vials.texture_normal = UITheme.get_sheet_cell("res://assets/sprites/counter_props_4x1.png", 4, 2)
	vials.ignore_texture_size = true
	vials.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	vials.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vials.focus_mode = Control.FOCUS_NONE
	vials.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	vials.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	vials.offset_left = -216
	vials.offset_right = -146
	vials.offset_top = -92
	vials.offset_bottom = -16
	vials.pivot_offset = Vector2(35, 62)
	var vial_bubbles := _make_prop_particles(Vector2(35, 22), Color("#7cf4ff"), 14)
	vials.add_child(vial_bubbles)
	_attach_prop_hover_press(vials)
	vials.pressed.connect(func() -> void:
		if get_viewport().gui_is_dragging():
			return
		_play_prop_wobble(vials, true)
		vial_glow.trigger_flare(1.05, 0.70)
		vial_bubbles.restart()
		vial_bubbles.emitting = true
		audio.play_sfx("glass_clink")
		SaveManager.trigger_haptic(16)
	)
	_shop_panel.add_child(vials)

	# Counter & cat-bed decor layer (sits on the counter, UNDER _cat_anim)
	var decor_counter_host := Control.new()
	decor_counter_host.name = "DecorCounterLayer"
	decor_counter_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	decor_counter_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_panel.add_child(decor_counter_host)

	# Animated orange tabby shop cat (sleeping, waking, stretching, watching sparks, hiding in storm)
	_cat_anim = ShopCatAnimator.new()
	_cat_anim.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_cat_anim.offset_left = -148
	_cat_anim.offset_right = -16
	_cat_anim.offset_top = -132
	_cat_anim.offset_bottom = -30
	_cat_anim.cat_reacted.connect(func(reaction_type: String) -> void:
		if reaction_type == "funny":
			audio.play_sfx("cat_funny")
		elif reaction_type == "purr":
			audio.play_sfx("cat_purr")
		else:
			audio.play_sfx("cat_meow")
	)
	_cat_anim.cat_petted.connect(func() -> void:
		if not _cat_petted_today:
			_cat_petted_today = true
			cat_affinity += 1
			_save_current_game()
			_show_toast("🐾 Рыжий сосед одобрительно замурлыкал (+1 к дружбе с котом)", UITheme.COL_GOLD)
	)
	_shop_panel.add_child(_cat_anim)

	# Over-cat decor layer (cat bed canopy draped above the cat)
	var decor_over_cat_host := Control.new()
	decor_over_cat_host.name = "DecorOverCatLayer"
	decor_over_cat_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	decor_over_cat_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shop_panel.add_child(decor_over_cat_host)

	# Purchased Supply Shop decor controller driving the 3 depth-ordered layer hosts
	_shop_decor = SupplyShop.ShopDecorLayer.new()
	_shop_decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shop_decor.setup_layers(decor_back_host, decor_counter_host, decor_over_cat_host)
	_shop_decor.hourglass_clicked.connect(_on_hourglass_hint_clicked)
	_shop_decor.samovar_clicked.connect(func() -> void:
		_show_toast("♨ Самовар уютно зашумел паром — в лавке запахло мятным чаем!", UITheme.COL_GOLD)
	)
	_shop_decor.floating_orbs_clicked.connect(func() -> void:
		_show_toast("✦ Парящие светильники вспыхнули ровным лазурным сиянием!", UITheme.COL_CYAN)
	)
	_shop_decor.map_pin_clicked.connect(func(note_ru: String) -> void:
		_show_toast("🗺 Заметка на карте: " + note_ru, UITheme.COL_GOLD)
	)
	_shop_decor.cat_daily_bonus_clicked.connect(_on_cat_daily_bonus_clicked)
	_shop_decor.prop_interacted.connect(func(sfx_kind: String) -> void:
		audio.play_sfx(sfx_kind)
	)
	_shop_panel.add_child(_shop_decor)

func _make_prop_particles(pos: Vector2, col: Color, amt: int = 10) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.position = pos
	p.emitting = false
	p.one_shot = true
	p.amount = amt
	p.lifetime = 0.65
	p.explosiveness = 0.75
	p.direction = Vector2(0, -1)
	p.spread = 70.0
	p.initial_velocity_min = 18.0
	p.initial_velocity_max = 48.0
	p.gravity = Vector2(0, -10)
	p.scale_amount_min = 2.2
	p.scale_amount_max = 4.0
	p.color = col
	return p

func _attach_prop_hover_press(btn: Control) -> void:
	btn.mouse_entered.connect(func() -> void:
		btn.modulate = Color(1.16, 1.13, 1.04, 1.0)
		btn.scale = Vector2(1.06, 1.06)
	)
	btn.mouse_exited.connect(func() -> void:
		btn.modulate = Color(1, 1, 1, 1)
		btn.scale = Vector2.ONE
	)
	if btn is BaseButton:
		(btn as BaseButton).button_down.connect(func() -> void:
			btn.scale = Vector2(0.93, 0.93)
		)

func _play_prop_wobble(node: Control, bright_flash: bool) -> void:
	var tw := node.create_tween()
	tw.tween_property(node, "rotation", -0.14, 0.07).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(node, "scale", Vector2(1.10, 0.92), 0.07)
	if bright_flash:
		tw.parallel().tween_property(node, "modulate", Color(1.36, 1.30, 1.16, 1.0), 0.08)
	tw.tween_property(node, "rotation", 0.12, 0.09).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(node, "scale", Vector2(0.96, 1.08), 0.09)
	tw.tween_property(node, "rotation", -0.06, 0.09)
	tw.tween_property(node, "rotation", 0.0, 0.10)
	tw.parallel().tween_property(node, "scale", Vector2.ONE, 0.12).set_ease(Tween.EASE_OUT)
	if bright_flash:
		tw.parallel().tween_property(node, "modulate", Color(1, 1, 1, 1), 0.28)

func _spawn_prop_floating_note(parent_ctrl: Control, symbol: String, col: Color) -> void:
	var lbl := Label.new()
	lbl.text = symbol
	lbl.position = Vector2(parent_ctrl.size.x * 0.4, -10.0)
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(lbl, 18)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent_ctrl.add_child(lbl)
	var tw := parent_ctrl.create_tween()
	tw.parallel().tween_property(lbl, "position:y", lbl.position.y - 28.0, 0.75).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.75).set_delay(0.2)
	tw.tween_callback(lbl.queue_free)

func _add_shop_hotspot(
	parent_ctrl: Control, al: float, at: float, ar: float, ab: float,
	hover_col: Color, spark_col: Color, on_tap: Callable, fall_down: bool = false
) -> Button:
	var btn := Button.new()
	btn.flat = true
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.anchor_left = al
	btn.anchor_top = at
	btn.anchor_right = ar
	btn.anchor_bottom = ab
	var empty_sb := StyleBoxEmpty.new()
	var hover_sb := StyleBoxFlat.new()
	hover_sb.bg_color = hover_col
	hover_sb.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", empty_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)

	var sparks := CPUParticles2D.new()
	sparks.emitting = false
	sparks.one_shot = true
	sparks.amount = 10
	sparks.lifetime = 0.7
	sparks.explosiveness = 0.7
	sparks.direction = Vector2(0, 1 if fall_down else -1)
	sparks.spread = 80.0
	sparks.initial_velocity_min = 16.0
	sparks.initial_velocity_max = 42.0
	sparks.gravity = Vector2(0, 22 if fall_down else -8)
	sparks.scale_amount_min = 2.0
	sparks.scale_amount_max = 3.6
	sparks.color = spark_col
	btn.add_child(sparks)

	btn.pressed.connect(func() -> void:
		if get_viewport().gui_is_dragging():
			return
		sparks.position = btn.size * 0.5
		sparks.restart()
		sparks.emitting = true
		if on_tap.is_valid():
			on_tap.call()
	)
	parent_ctrl.add_child(btn)
	return btn

func _build_middle_workspace(parent: Control) -> void:
	_work_panel = Control.new()
	_work_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_work_panel.size_flags_stretch_ratio = 0.46
	_work_panel.clip_contents = true
	parent.add_child(_work_panel)

	var wb_bg := TextureRect.new()
	if ResourceLoader.exists("res://assets/backgrounds/workbench_mat_bg.png"):
		wb_bg.texture = load("res://assets/backgrounds/workbench_mat_bg.png")
	elif ResourceLoader.exists("res://assets/backgrounds/workbench_bg.png"):
		wb_bg.texture = load("res://assets/backgrounds/workbench_bg.png")
	wb_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wb_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wb_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	wb_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	wb_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_work_panel.add_child(wb_bg)

	# Subtle warm desk candlelight pools in top corners of workbench (behind UI, preserving crisp scroll contrast)
	for wp in [Vector2(0.14, 0.16), Vector2(0.86, 0.16)]:
		var desk_candle := CandleLight.new()
		desk_candle.anchor_left = wp.x
		desk_candle.anchor_right = wp.x
		desk_candle.anchor_top = wp.y
		desk_candle.anchor_bottom = wp.y
		desk_candle.offset_left = -95
		desk_candle.offset_right = 95
		desk_candle.offset_top = -80
		desk_candle.offset_bottom = 80
		desk_candle.glow_radius = 96.0
		desk_candle.glow_color = Color(1.0, 0.62, 0.20, 0.24)
		desk_candle.core_color = Color(1.0, 0.88, 0.56, 0.22)
		desk_candle.sway_px = 1.0
		_work_panel.add_child(desk_candle)

	var wb_margin := MarginContainer.new()
	wb_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wb_margin.add_theme_constant_override("margin_left", 24)
	wb_margin.add_theme_constant_override("margin_right", 24)
	wb_margin.add_theme_constant_override("margin_top", 8)
	wb_margin.add_theme_constant_override("margin_bottom", 8)
	_work_panel.add_child(wb_margin)

	var wb_vb := VBoxContainer.new()
	wb_vb.add_theme_constant_override("separation", 6)
	wb_margin.add_child(wb_vb)

	var info_center := CenterContainer.new()
	info_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wb_vb.add_child(info_center)

	var info_panel := PanelContainer.new()
	info_panel.custom_minimum_size = Vector2(560, 0)
	info_panel.add_theme_stylebox_override("panel", UITheme.make_parchment_slip_style(14, 4))
	info_center.add_child(info_panel)

	_selected_info_lbl = Label.new()
	_selected_info_lbl.text = "Выбрана руна: Сосуд маны"
	_selected_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_selected_info_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_selected_info_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_selected_info_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_selected_info_lbl, 15)
	_selected_info_lbl.add_theme_color_override("font_color", UITheme.COL_INK)
	info_panel.add_child(_selected_info_lbl)

	var grid_holder := Control.new()
	grid_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wb_vb.add_child(grid_holder)

	var center_grid := CenterContainer.new()
	center_grid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grid_holder.add_child(center_grid)

	_grid_container = GridContainer.new()
	_grid_container.columns = 4
	_grid_container.add_theme_constant_override("h_separation", 9)
	_grid_container.add_theme_constant_override("v_separation", 7)
	_grid_container.custom_minimum_size = Vector2(400, 336)
	center_grid.add_child(_grid_container)

	_slot_nodes.clear()
	for y in range(4):
		for x in range(4):
			var slot := RuneSlot.new()
			slot.grid_pos = Vector2i(x, y)
			slot.slot_tapped.connect(_on_slot_tapped)
			slot.slot_remove_requested.connect(_on_slot_remove)
			slot.slot_dropped_rune.connect(_on_slot_dropped)
			_grid_container.add_child(slot)
			_slot_nodes.append(slot)

	_circuit_overlay = CircuitOverlay.new()
	_circuit_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_circuit_overlay.slot_nodes = _slot_nodes
	grid_holder.add_child(_circuit_overlay)

	_test_toast_panel = PanelContainer.new()
	_test_toast_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_test_toast_panel.offset_left = 20
	_test_toast_panel.offset_right = -20
	_test_toast_panel.offset_top = -54
	_test_toast_panel.offset_bottom = -6
	_test_toast_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.12, 0.08, 0.06, 0.94), UITheme.COL_CYAN, 2, 8, 12, 6))
	_test_toast_panel.visible = false
	_test_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grid_holder.add_child(_test_toast_panel)

	_test_toast_lbl = Label.new()
	_test_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_test_toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_test_toast_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_test_toast_lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_test_toast_lbl, 16)
	_test_toast_lbl.add_theme_color_override("font_color", UITheme.COL_CYAN)
	_test_toast_panel.add_child(_test_toast_lbl)

	# Bottom row: Live Scroll Output Tags Strip + "Очистить"
	var bottom_wb_hb := HBoxContainer.new()
	bottom_wb_hb.add_theme_constant_override("separation", 10)
	bottom_wb_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	wb_vb.add_child(bottom_wb_hb)

	var tags_panel := PanelContainer.new()
	_tags_panel = tags_panel
	tags_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tags_panel.custom_minimum_size = Vector2(0, 56)
	tags_panel.add_theme_stylebox_override("panel", UITheme.make_parchment_slip_style(10, 5))
	bottom_wb_hb.add_child(tags_panel)

	var tags_hb := HBoxContainer.new()
	tags_hb.add_theme_constant_override("separation", 8)
	tags_panel.add_child(tags_hb)

	var scroll_icon := TextureRect.new()
	scroll_icon.texture = UITheme.get_sheet_cell("res://assets/sprites/icons_hud_4x1.png", 4, 3)
	scroll_icon.custom_minimum_size = Vector2(28, 28)
	scroll_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scroll_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	scroll_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tags_hb.add_child(scroll_icon)

	var tags_vb := VBoxContainer.new()
	tags_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tags_vb.add_theme_constant_override("separation", 2)
	tags_hb.add_child(tags_vb)

	var tags_title := Label.new()
	tags_title.text = "Теги свитка:"
	tags_title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tags_title.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(tags_title, 13)
	tags_title.add_theme_color_override("font_color", Color("#5e361c"))
	tags_vb.add_child(tags_title)

	_tags_flow = HFlowContainer.new()
	_tags_flow.add_theme_constant_override("h_separation", 6)
	_tags_flow.add_theme_constant_override("v_separation", 4)
	tags_vb.add_child(_tags_flow)

	var clear_btn := Button.new()
	clear_btn.text = "Очистить"
	clear_btn.custom_minimum_size = Vector2(116, 46)
	clear_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	clear_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_parchment_button(clear_btn, 16)
	clear_btn.pressed.connect(func() -> void: _clear_grid(true))
	bottom_wb_hb.add_child(clear_btn)

	# 1st-person wizard-robed hands overlay sitting on top of the workbench
	_hands_anim = PlayerHandsAnimator.new()
	_hands_anim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_work_panel.add_child(_hands_anim)

func _build_bottom_panel(parent: Control) -> void:
	var bot := PanelContainer.new()
	bot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bot.size_flags_stretch_ratio = 0.23
	var bot_sb := StyleBoxFlat.new()
	bot_sb.bg_color = Color("#24140d")
	bot_sb.border_color = Color("#7d5232")
	bot_sb.border_width_top = 3
	bot_sb.content_margin_left = 10
	bot_sb.content_margin_right = 10
	bot_sb.content_margin_top = 6
	bot_sb.content_margin_bottom = 8
	bot.add_theme_stylebox_override("panel", bot_sb)
	parent.add_child(bot)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	bot.add_child(vb)

	var cat_tabs_hb := HBoxContainer.new()
	cat_tabs_hb.add_theme_constant_override("separation", 6)
	cat_tabs_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(cat_tabs_hb)

	var categories: Array[Dictionary] = [
		{"id": "all", "label": "Все (%d)" % RuneData.get_category_count("all"), "stretch": 0.80},
		{"id": RuneData.CAT_SOURCE, "label": "Источники (%d)" % RuneData.get_category_count(RuneData.CAT_SOURCE), "stretch": 1.15},
		{"id": RuneData.CAT_MODIFIER, "label": "Модификаторы (%d)" % RuneData.get_category_count(RuneData.CAT_MODIFIER), "stretch": 1.40},
		{"id": RuneData.CAT_EFFECT, "label": "Эффекты (%d)" % RuneData.get_category_count(RuneData.CAT_EFFECT), "stretch": 1.05},
	]
	_category_tab_btns.clear()
	var tab_h: int = 40 if is_touch else 34
	for cat_def in categories:
		var cat_id: String = String(cat_def["id"])
		var tab_btn := Button.new()
		tab_btn.text = String(cat_def["label"])
		tab_btn.focus_mode = Control.FOCUS_NONE
		tab_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_btn.size_flags_stretch_ratio = float(cat_def["stretch"])
		tab_btn.custom_minimum_size = Vector2(0, tab_h)
		tab_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		tab_btn.pressed.connect(func() -> void: _set_rune_category(cat_id, true))
		cat_tabs_hb.add_child(tab_btn)
		_category_tab_btns[cat_id] = tab_btn

	var drawer_wrap := Control.new()
	drawer_wrap.custom_minimum_size = Vector2(0, 122 if is_touch else 114)
	drawer_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drawer_wrap.clip_contents = true
	vb.add_child(drawer_wrap)

	var velvet_bg := DiegeticPanels.VelvetDrawerFrame.new()
	velvet_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	drawer_wrap.add_child(velvet_bg)

	var drawer_margin := MarginContainer.new()
	drawer_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	drawer_margin.add_theme_constant_override("margin_left", 10)
	drawer_margin.add_theme_constant_override("margin_right", 10)
	drawer_margin.add_theme_constant_override("margin_top", 8)
	drawer_margin.add_theme_constant_override("margin_bottom", 8)
	drawer_wrap.add_child(drawer_margin)

	var tray_row := HBoxContainer.new()
	tray_row.add_theme_constant_override("separation", 6)
	tray_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	drawer_margin.add_child(tray_row)

	_tray_scroll = RuneTrayTile.KineticRuneTrayScroll.new()
	_tray_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_tray_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tray_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tray_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tray_scroll.input_blocked_cb = _is_gameplay_input_blocked

	var scroll_step: int = 310
	var left_scroll_btn := Button.new()
	left_scroll_btn.text = "‹"
	left_scroll_btn.custom_minimum_size = Vector2(38 if is_touch else 34, 92)
	left_scroll_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(left_scroll_btn, Color("#3a2216"), UITheme.COL_BORDER_GOLD, 24, UITheme.COL_GOLD)
	left_scroll_btn.pressed.connect(func() -> void:
		_tray_scroll.scroll_horizontal = maxi(0, _tray_scroll.scroll_horizontal - scroll_step)
	)
	tray_row.add_child(left_scroll_btn)
	tray_row.add_child(_tray_scroll)

	var right_scroll_btn := Button.new()
	right_scroll_btn.text = "›"
	right_scroll_btn.custom_minimum_size = Vector2(38 if is_touch else 34, 92)
	right_scroll_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(right_scroll_btn, Color("#3a2216"), UITheme.COL_BORDER_GOLD, 24, UITheme.COL_GOLD)
	right_scroll_btn.pressed.connect(func() -> void:
		_tray_scroll.scroll_horizontal += scroll_step
	)
	tray_row.add_child(right_scroll_btn)

	var tray_hb := HBoxContainer.new()
	tray_hb.add_theme_constant_override("separation", 8)
	_tray_scroll.add_child(tray_hb)

	_tray_tiles.clear()
	for rdata in RuneData.get_all_runes():
		var tile := RuneTrayTile.new()
		tile.setup(rdata, is_touch)
		tile.set_tray_scroll(_tray_scroll)
		tile.tile_selected.connect(_on_tray_rune_selected)
		tray_hb.add_child(tile)
		_tray_tiles[String(rdata["id"])] = tile

	# Grimoire page-turn / paper-rustle wipe overlay across drawer
	_tray_rustle_flash = ColorRect.new()
	_tray_rustle_flash.color = Color("#f2dfb8", 0.0)
	_tray_rustle_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_tray_rustle_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	drawer_wrap.add_child(_tray_rustle_flash)

	# Compact deal bargaining bar before sealing the scroll
	var deal_hb := HBoxContainer.new()
	deal_hb.add_theme_constant_override("separation", 6)
	deal_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_child(deal_hb)

	var deal_defs: Array[Dictionary] = [
		{"id": NarrativeSystems.DEAL_DISCOUNT, "label": "🤝 Скидка для своих"},
		{"id": NarrativeSystems.DEAL_NORMAL, "label": "⚖ Обычная цена"},
		{"id": NarrativeSystems.DEAL_MARKUP, "label": "👑 Наценка мастера"},
	]
	_deal_mode_btns.clear()
	for ddef in deal_defs:
		var did: String = String(ddef["id"])
		var dbtn := Button.new()
		dbtn.text = String(ddef["label"])
		dbtn.focus_mode = Control.FOCUS_NONE
		dbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		dbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dbtn.custom_minimum_size = Vector2(0, 32 if is_touch else 28)
		dbtn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		dbtn.pressed.connect(func() -> void: _set_deal_mode(did, true))
		deal_hb.add_child(dbtn)
		_deal_mode_btns[did] = dbtn

	var btn_hb := HBoxContainer.new()
	btn_hb.add_theme_constant_override("separation", 18)
	btn_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	vb.add_child(btn_hb)

	var btn_h: int = 72 if is_touch else 62
	var btn_fs: int = 21 if is_touch else 19

	_test_btn = _make_diegetic_action_button(
		"Проверить",
		"res://assets/sprites/action_buttons_2x1.png",
		2, 0, Color("#162c34"), UITheme.COL_CYAN, Color("#dffeff"), btn_h, btn_fs
	)
	_test_btn.pressed.connect(_on_test_pressed)
	btn_hb.add_child(_test_btn)

	_sell_btn = _make_diegetic_action_button(
		"Продать свиток",
		"res://assets/sprites/action_buttons_2x1.png",
		2, 1, Color("#4a1816"), Color("#d94c43"), Color("#fff2d6"), btn_h, btn_fs
	)
	_sell_btn.pressed.connect(_on_sell_pressed)
	btn_hb.add_child(_sell_btn)

	_set_deal_mode(NarrativeSystems.DEAL_NORMAL, false)
	_set_rune_category("all", false)
	_on_tray_rune_selected("mana_battery")

func _set_deal_mode(mode_id: String, show_tip: bool) -> void:
	current_deal_mode = mode_id
	for k in _deal_mode_btns.keys():
		var b: Button = _deal_mode_btns[k]
		var active: bool = (String(k) == mode_id)
		var bg := Color("#301c13")
		var border := Color("#6b492e")
		var fg := UITheme.COL_TEXT_MUTED
		if active:
			if mode_id == NarrativeSystems.DEAL_DISCOUNT:
				bg = Color("#1e442c")
				border = UITheme.COL_GOOD
				fg = Color("#d8ffe2")
			elif mode_id == NarrativeSystems.DEAL_MARKUP:
				bg = Color("#593714")
				border = UITheme.COL_GOLD
				fg = Color("#fff4cc")
			else:
				bg = Color("#4a2f1d")
				border = UITheme.COL_BORDER_GOLD
				fg = UITheme.COL_TEXT_LIGHT
		UITheme.style_button(b, bg, border, 13, fg)
	if show_tip:
		audio.play_sfx("place")
		SaveManager.trigger_haptic(12)
		if mode_id == NarrativeSystems.DEAL_DISCOUNT:
			_show_toast("рџ¤ќ Скидка для своих: -25% золота, но +0.15 в… и +1 к дружбе с клиентом.", UITheme.COL_GOOD)
		elif mode_id == NarrativeSystems.DEAL_MARKUP:
			_show_toast("👑 Наценка мастера: +35% золота за чистую схему от 3 рун (за простую или с побочным эффектом клиент поворчит).", UITheme.COL_GOLD)
		else:
			_show_toast("⚖ Обычная цена сделки.", UITheme.COL_BORDER_GOLD)

func _make_diegetic_action_button(
	label_text: String, sheet: String, cols: int, cell_idx: int,
	bg_col: Color, border_col: Color, text_col: Color, btn_h: int, font_sz: int
) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.focus_mode = Control.FOCUS_NONE
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(210, btn_h)

	btn.add_theme_stylebox_override("normal", UITheme.make_panel_style(bg_col, border_col, 3, 28, 14, 6))
	btn.add_theme_stylebox_override("hover", UITheme.make_panel_style(bg_col.lightened(0.14), border_col.lightened(0.18), 3, 28, 14, 6))
	btn.add_theme_stylebox_override("pressed", UITheme.make_panel_style(bg_col.darkened(0.16), UITheme.COL_GOLD, 3, 28, 14, 6))

	var hb := HBoxContainer.new()
	hb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 10)
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(hb)

	var icon := TextureRect.new()
	icon.texture = UITheme.get_sheet_cell(sheet, cols, cell_idx)
	icon.custom_minimum_size = Vector2(60, 60)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(icon)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	lbl.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(lbl, font_sz)
	lbl.add_theme_color_override("font_color", text_col)
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(lbl)
	return btn

func _get_category_accent(cat_id: String) -> Color:
	if RuneData.CAT_COLORS.has(cat_id):
		return RuneData.CAT_COLORS[cat_id]
	return UITheme.COL_GOLD

func _style_category_tab(btn: Button, cat_id: String, is_active: bool) -> void:
	var accent: Color = _get_category_accent(cat_id)
	var font_sz: int = 16 if is_touch else 15
	btn.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(btn, font_sz)
	btn.add_theme_color_override("font_hover_color", Color("#ffffff"))
	btn.add_theme_color_override("font_pressed_color", UITheme.COL_GOLD)
	if is_active:
		var bg_active := Color("#4f301e")
		if cat_id == RuneData.CAT_SOURCE:
			bg_active = Color("#1e3d42")
		elif cat_id == RuneData.CAT_MODIFIER:
			bg_active = Color("#543a1a")
		elif cat_id == RuneData.CAT_EFFECT:
			bg_active = Color("#54291c")
		var n := UITheme.make_panel_style(bg_active, accent, 2, 6, 8, 3)
		n.corner_radius_bottom_left = 2
		n.corner_radius_bottom_right = 2
		btn.add_theme_color_override("font_color", accent.lightened(0.38))
		btn.add_theme_stylebox_override("normal", n)
		btn.add_theme_stylebox_override("hover", UITheme.make_panel_style(bg_active.lightened(0.1), accent.lightened(0.15), 2, 6, 8, 3))
		btn.add_theme_stylebox_override("pressed", UITheme.make_panel_style(bg_active.darkened(0.08), accent, 2, 6, 8, 3))
	else:
		btn.add_theme_color_override("font_color", UITheme.COL_TEXT_MUTED)
		btn.add_theme_stylebox_override("normal", UITheme.make_panel_style(Color("#301c13"), Color("#6b492e"), 2, 6, 8, 3))
		btn.add_theme_stylebox_override("hover", UITheme.make_panel_style(UITheme.COL_WOOD_MID, accent.darkened(0.25), 2, 6, 8, 3))
		btn.add_theme_stylebox_override("pressed", UITheme.make_panel_style(UITheme.COL_WOOD_MID, accent, 2, 6, 8, 3))

func _set_rune_category(cat_id: String, play_page_anim: bool = false) -> void:
	_active_rune_category = cat_id
	if play_page_anim and audio != null:
		audio.play_sfx("paper")
		SaveManager.trigger_haptic(12)
	for key in _category_tab_btns.keys():
		var btn: Button = _category_tab_btns[key]
		_style_category_tab(btn, String(key), String(key) == cat_id)

	var first_visible_id: String = ""
	var selected_visible: bool = false
	var visible_idx: int = 0
	for rdata in RuneData.get_all_runes():
		var rid: String = String(rdata["id"])
		var rcat: String = String(rdata["category"])
		var show_tile: bool = (cat_id == "all" or rcat == cat_id)
		if _tray_tiles.has(rid):
			var tile: RuneTrayTile = _tray_tiles[rid]
			tile.visible = show_tile
			if show_tile and play_page_anim and visible_idx < 8:
				tile.modulate = Color(1, 1, 1, 0.2)
				var tw := create_tween()
				tw.tween_interval(float(visible_idx) * 0.025)
				tw.tween_property(tile, "modulate:a", 1.0, 0.16)
				visible_idx += 1
		if show_tile:
			if first_visible_id.is_empty():
				first_visible_id = rid
			if rid == selected_rune_id:
				selected_visible = true

	# Parchment page-turning sheen flash across the drawer
	if play_page_anim and _tray_rustle_flash != null:
		_tray_rustle_flash.color.a = 0.28
		var ftw := create_tween()
		ftw.tween_property(_tray_rustle_flash, "color:a", 0.0, 0.24).set_ease(Tween.EASE_OUT)

	if _tray_scroll != null:
		_tray_scroll.scroll_horizontal = 0

	if not selected_visible and not first_visible_id.is_empty():
		_on_tray_rune_selected(first_visible_id)

func _build_outcome_modal(parent: CanvasLayer) -> void:
	_outcome_overlay = ColorRect.new()
	_outcome_overlay.color = Color(0.06, 0.03, 0.02, 0.84)
	_outcome_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_outcome_overlay.visible = false
	parent.add_child(_outcome_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_outcome_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 0)
	card.add_theme_stylebox_override("panel", UITheme.make_panel_style(UITheme.COL_PARCHMENT, UITheme.COL_WOOD_LIGHT, 4, 14, 24, 22))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	_outcome_portrait = TextureRect.new()
	_outcome_portrait.custom_minimum_size = Vector2(132, 132)
	_outcome_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_outcome_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_outcome_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vb.add_child(_outcome_portrait)

	_outcome_title = Label.new()
	_outcome_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_outcome_title.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_outcome_title.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_outcome_title, 28)
	_outcome_title.add_theme_color_override("font_color", Color("#5e2c14"))
	vb.add_child(_outcome_title)

	_outcome_story = Label.new()
	_outcome_story.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_outcome_story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outcome_story.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_outcome_story.add_theme_font_override("font", UITheme.get_font_regular())
	UITheme.set_font_size(_outcome_story, 20)
	_outcome_story.add_theme_color_override("font_color", UITheme.COL_INK)
	vb.add_child(_outcome_story)

	_outcome_rewards = Label.new()
	_outcome_rewards.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_outcome_rewards.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_outcome_rewards.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(_outcome_rewards, 22)
	_outcome_rewards.add_theme_color_override("font_color", Color("#2a5e32"))
	vb.add_child(_outcome_rewards)

	_outcome_next_btn = Button.new()
	_outcome_next_btn.text = "Следующий клиент"
	_outcome_next_btn.custom_minimum_size = Vector2(280, 62)
	_outcome_next_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_outcome_next_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(_outcome_next_btn, Color("#5e3916"), UITheme.COL_GOLD, 22, UITheme.COL_TEXT_LIGHT)
	_outcome_next_btn.pressed.connect(_on_next_customer_pressed)
	vb.add_child(_outcome_next_btn)

func _build_help_modal(parent: CanvasLayer) -> void:
	_help_overlay = ColorRect.new()
	_help_overlay.color = Color(0.06, 0.03, 0.02, 0.84)
	_help_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_help_overlay.visible = false
	parent.add_child(_help_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_help_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 0)
	card.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#2a1a13"), UITheme.COL_BORDER_GOLD, 3, 14, 24, 22))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var h := Label.new()
	h.text = "Памятка рунолога"
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	h.add_theme_font_override("font", UITheme.get_font_bold())
	UITheme.set_font_size(h, 28)
	h.add_theme_color_override("font_color", UITheme.COL_GOLD)
	vb.add_child(h)

	var body := Label.new()
	body.text = "1. Выбери руну в лотке внизу и нажми на клетку свитка (или перетащи её).\n2. Соедини ИСТОЧНИК (бирюзовая) → МОДИФИКАТОРЫ (золотые) → ЭФФЕКТ (оранжевые) по стрелкам.\n3. Нажми на уже поставленную руну, чтобы повернуть стрелку на 90В°. Нажми «Г—» (или ПКМ), чтобы убрать её.\n4. Следи за «Тегами свитка» под сеткой — они показывают реальное действие схемы!\n5. Кнопка «Проверить» запускает пробный импульс, а во время грозы руны воды и молнии усиливаются!"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	body.add_theme_font_override("font", UITheme.get_font_regular())
	UITheme.set_font_size(body, 18)
	body.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
	vb.add_child(body)

	var close_btn := Button.new()
	close_btn.text = "Понятно"
	close_btn.custom_minimum_size = Vector2(200, 56)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(close_btn, Color("#5e3916"), UITheme.COL_GOLD, 21, UITheme.COL_TEXT_LIGHT)
	close_btn.pressed.connect(func() -> void: _help_overlay.visible = false)
	vb.add_child(close_btn)

# ==================== MENU, SAVE & DAY FLOW ====================

func _show_main_menu_immediate() -> void:
	_in_gameplay = false
	_is_selling = false
	if _test_btn != null:
		_test_btn.disabled = false
	if _sell_btn != null:
		_sell_btn.disabled = false
	_gameplay_layer.visible = false
	_menu_layer.visible = true
	_pause_modal.visible = false
	_outcome_overlay.visible = false
	_day_summary_modal.visible = false
	if _supply_shop_modal != null:
		_supply_shop_modal.visible = false
	if _help_overlay != null:
		_help_overlay.visible = false
	if _knowledge_modal != null:
		_knowledge_modal.visible = false
	if _settings_modal != null:
		_settings_modal.visible = false
	if _confirm_modal != null:
		_confirm_modal.visible = false
	if _nocturnal_modal != null:
		_nocturnal_modal.visible = false
	if _morning_letters_modal != null:
		_morning_letters_modal.visible = false
	if _story_letter_modal != null:
		_story_letter_modal.visible = false
	if _tutorial_overlay != null:
		_tutorial_overlay.visible = false
		_tutorial_overlay.current_step = TutorialOverlay.Step.NONE
	_main_menu.refresh_save_state()

func _on_menu_continue() -> void:
	audio.ensure_music_playing()
	audio.play_sfx("bell")
	_fade_transition(func() -> void:
		_load_from_save()
		_enter_gameplay()
	)

func _on_menu_new_game() -> void:
	audio.ensure_music_playing()
	var start_fresh := func() -> void:
		audio.play_sfx("bell")
		_fade_transition(func() -> void:
			_start_new_game_state()
			_save_current_game()
			_enter_gameplay()
		)
	if SaveManager.has_save():
		_confirm_modal.ask("Новая игра", "Начать заново? Текущее сохранение лавки будет перезаписано.", start_fresh)
	else:
		start_fresh.call()

func _get_max_presets() -> int:
	return 10 if bool(shop_upgrades.get("extra_presets", false)) else 3

func _open_knowledge_book() -> void:
	audio.play_sfx("paper")
	if not _in_gameplay and SaveManager.has_save():
		var saved: Dictionary = SaveManager.load_game()
		var s_day: int = maxi(1, int(saved.get("story_day", saved.get("day", 1))))
		var s_info_saved: Dictionary = {
			"day": s_day,
			"act": StoryCampaign.deserialize_act(saved.get("story_act", null), s_day),
			"cat_affinity": maxi(0, int(saved.get("cat_affinity", 0))),
			"town_affinity": maxi(0, int(saved.get("town_affinity", 0))),
			"milestones": saved.get("story_milestones", {}) if saved.get("story_milestones", {}) is Dictionary else {},
		}
		var pr_arr: Array = saved.get("scroll_presets", []) if saved.get("scroll_presets", []) is Array else []
		var fb_arr: Array = saved.get("feedback_log", []) if saved.get("feedback_log", []) is Array else []
		var saved_up: Variant = saved.get("shop_upgrades", {})
		var saved_max: int = 10 if (saved_up is Dictionary and bool(saved_up.get("extra_presets", false))) else 3
		_knowledge_modal.open_book(pr_arr, fb_arr, s_info_saved, false, saved_max)
		return
	var s_info: Dictionary = {
		"day": day,
		"act": story_act,
		"cat_affinity": cat_affinity,
		"town_affinity": town_affinity,
		"milestones": story_milestones,
	}
	_knowledge_modal.open_book(scroll_presets, feedback_log, s_info, _in_gameplay and not _is_selling, _get_max_presets())

func _on_save_current_preset() -> void:
	if not _in_gameplay or _is_selling:
		return
	var max_p: int = _get_max_presets()
	if scroll_presets.size() >= max_p:
		audio.play_sfx("fail")
		return
	var tags: Array = last_eval.get("tags", [])
	var active_cells: Array = last_eval.get("active_cells", [])
	if active_cells.is_empty():
		audio.play_sfx("fail")
		_show_toast("На верстаке пока нет активной схемы для сохранения.", UITheme.COL_AMBER)
		return
	var tag_names: Array[String] = []
	for t in tags:
		tag_names.append(String(t["text"]))
	var preset_name: String = tag_names[0] if not tag_names.is_empty() else ("Схема #" + str(scroll_presets.size() + 1))
	var formula_str: String = ", ".join(tag_names) if not tag_names.is_empty() else ("Сетка %d×%d" % [grid_dim, grid_dim])
	scroll_presets.append({
		"name": preset_name,
		"formula": formula_str,
		"dim": grid_dim,
		"grid": CircuitSolver.serialize_grid(grid_state),
	})
	audio.play_sfx("paper")
	SaveManager.trigger_haptic(18)
	_save_current_game()
	_knowledge_modal.refresh_presets(scroll_presets, max_p)

func _on_load_preset(idx: int) -> void:
	if not _in_gameplay or _is_selling or idx < 0 or idx >= scroll_presets.size():
		return
	var p: Dictionary = scroll_presets[idx]
	var saved_grid: Variant = p.get("grid", [])
	if not (saved_grid is Array) or (saved_grid as Array).is_empty():
		return
	var saved_dim: int = int(p.get("dim", CircuitSolver.get_grid_dim(saved_grid)))
	if saved_dim == grid_dim:
		grid_state = CircuitSolver.deserialize_grid(saved_grid, grid_dim)
	else:
		# Remap saved coordinates cleanly into current grid_dim
		var fresh: Array = []
		fresh.resize(grid_dim * grid_dim)
		for i in range(fresh.size()):
			fresh[i] = {}
		var src_grid: Array = CircuitSolver.deserialize_grid(saved_grid, saved_dim)
		var lim: int = mini(saved_dim, grid_dim)
		for y in range(lim):
			for x in range(lim):
				fresh[y * grid_dim + x] = src_grid[y * saved_dim + x]
		grid_state = fresh
	if _pause_modal != null:
		_pause_modal.visible = false
	audio.play_sfx("paper")
	SaveManager.trigger_haptic(20)
	_recalculate_circuit(true)
	_show_toast("в… Выложена заготовка: " + String(p.get("name", "Схема")), UITheme.COL_CYAN)

func _on_delete_preset(idx: int) -> void:
	if idx < 0 or idx >= scroll_presets.size():
		return
	scroll_presets.remove_at(idx)
	audio.play_sfx("remove")
	_save_current_game()
	_knowledge_modal.refresh_presets(scroll_presets, _get_max_presets())

func _setup_update_manager() -> void:
	_update_manager = UpdateManagerScript.new()
	_update_manager.name = "UpdateManager"
	_update_manager.update_checked.connect(_on_update_checked)
	_update_manager.download_progress.connect(_on_update_progress)
	_update_manager.install_result.connect(_on_update_install_result)
	add_child(_update_manager)

	_update_notice = PanelContainer.new()
	_update_notice.name = "UpdateNotice"
	_update_notice.visible = false
	_update_notice.anchor_left = 0.5
	_update_notice.anchor_right = 0.5
	_update_notice.anchor_top = 0.0
	_update_notice.anchor_bottom = 0.0
	_update_notice.offset_left = -300
	_update_notice.offset_right = 300
	_update_notice.offset_top = 18
	_update_notice.offset_bottom = 86
	_update_notice.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.10, 0.16, 0.12, 0.96), UITheme.COL_GOOD, 2, 8, 14, 10))
	_modal_layer.add_child(_update_notice)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	_update_notice.add_child(hb)

	_update_notice_label = Label.new()
	_update_notice_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_update_notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_update_notice_label.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_update_notice_label.add_theme_font_override("font", UITheme.get_font_regular())
	UITheme.set_font_size(_update_notice_label, 16)
	_update_notice_label.add_theme_color_override("font_color", UITheme.COL_TEXT_LIGHT)
	hb.add_child(_update_notice_label)

	var open_btn := Button.new()
	open_btn.text = "Установить"
	open_btn.custom_minimum_size = Vector2(140, 44)
	open_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(open_btn, Color("#2a5a3a"), UITheme.COL_GOOD, 16, UITheme.COL_TEXT_LIGHT)
	open_btn.pressed.connect(_on_install_update_requested)
	hb.add_child(open_btn)
	_update_notice.set_meta("open_btn", open_btn)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(44, 44)
	close_btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	UITheme.style_button(close_btn, Color("#3b261e"), UITheme.COL_BORDER_DIM, 16, UITheme.COL_TEXT_LIGHT)
	close_btn.pressed.connect(func() -> void: _update_notice.visible = false)
	hb.add_child(close_btn)

func _maybe_auto_check_updates() -> void:
	SaveManager.load_settings()
	if SaveManager.silent_updates:
		_update_manager.check_for_updates(true)

func _on_manual_update_check() -> void:
	if _update_manager == null:
		return
	_settings_modal.set_update_available("")
	_settings_modal.set_check_busy(true, "Проверка...")
	_settings_modal.set_update_status("Проверяю обновления...")
	_update_manager.check_for_updates(false)

func _on_update_checked(result: Dictionary) -> void:
	var status := str(result.get("status", "error"))
	var silent := bool(result.get("silent", false))
	if _settings_modal != null:
		_settings_modal.set_check_busy(false)

	var msg := ""
	var is_error := false
	if status == "available":
		pass
	elif _settings_modal != null:
		_settings_modal.set_update_available("")
	match status:
		"available":
			var ver: String = str(result.get("version", ""))
			var cur := str(result.get("current", ""))
			var url := str(result.get("url", ""))
			msg = "Доступно обновление: %s (у вас %s)" % [ver, cur]
			if _settings_modal != null:
				_settings_modal.set_update_available(ver)
			_show_update_notice(msg, url)
		"up_to_date":
			var ver2 := str(result.get("version", ""))
			msg = "У вас актуальная версия (%s)" % ver2
		"no_releases":
			msg = "Релизы на GitHub не найдены (%s)" % str(result.get("channel", SaveManager.update_channel))
		_:
			msg = str(result.get("message", "Ошибка проверки"))
			is_error = true

	if _settings_modal != null and _settings_modal.visible:
		_settings_modal.set_update_status(msg, is_error)
	elif not silent and status != "available":
		# show brief notice for manual checks when settings somehow closed
		_show_update_notice(msg, "")
	elif silent and is_error:
		# silent mode: do not bother user on errors
		pass

func _on_install_update_requested() -> void:
	if _update_manager == null or not _update_manager.has_available_update():
		return
	if not OS.has_feature("android"):
		var u: String = _update_manager.get_available_url()
		if u != "":
			OS.shell_open(u)
		return
	if _update_manager.is_downloading():
		return
	var ver: String = _update_manager.get_available_version()
	if _settings_modal != null:
		_settings_modal.set_check_busy(true, "Загрузка...")
		_settings_modal.set_update_status("Загрузка обновления %s..." % ver)
	if _update_notice != null and _update_notice_label != null and _update_notice.visible:
		_update_notice_label.text = "Загрузка обновления %s..." % ver
		_set_notice_btn_loading(true)
	_update_manager.start_install_update()

func _set_notice_btn_loading(loading: bool) -> void:
	if _update_notice == null or not _update_notice.has_meta("open_btn"):
		return
	var open_btn: Button = _update_notice.get_meta("open_btn")
	if open_btn == null:
		return
	open_btn.disabled = loading
	open_btn.text = "Загрузка" if loading else "Установить"

func _on_update_progress(downloaded: int, total: int) -> void:
	var pct := 0
	var text := ""
	if total > 0:
		pct = clampi(int(float(downloaded) / float(total) * 100.0), 0, 99)
		text = "Загрузка обновления... %d%%" % pct
	else:
		text = "Загрузка обновления... %d МБ" % int(float(downloaded) / 1048576.0)
	if _settings_modal != null:
		_settings_modal.set_check_busy(true, "Загрузка... %d%%" % pct if total > 0 else "Загрузка...")
		_settings_modal.set_update_status(text)
	if _update_notice != null and _update_notice_label != null and _update_notice.visible:
		_update_notice_label.text = text

func _on_update_install_result(result: Dictionary) -> void:
	var status := str(result.get("status", "error"))
	var msg := str(result.get("message", ""))
	if _settings_modal != null:
		_settings_modal.set_check_busy(false)
	if _update_notice != null and _update_notice.visible:
		_set_notice_btn_loading(false)
	match status:
		"installing":
			if _settings_modal != null:
				_settings_modal.set_update_status(msg)
			if _update_notice != null and _update_notice_label != null and _update_notice.visible:
				_update_notice_label.text = msg
		"need_permission":
			if _settings_modal != null:
				_settings_modal.set_update_status(msg)
			_show_update_notice(msg, _update_manager.get_available_url() if _update_manager != null else "")
		"unsupported":
			var u: String = str(result.get("url", ""))
			if u != "":
				OS.shell_open(u)
		_:
			var u2 := str(result.get("url", ""))
			if u2 != "" and not OS.has_feature("android"):
				OS.shell_open(u2)
			if _settings_modal != null:
				_settings_modal.set_update_status(msg, true)
			if _update_notice != null and _update_notice_label != null and _update_notice.visible:
				_update_notice_label.text = msg

func _show_update_notice(text: String, url: String) -> void:
	if _update_notice == null or _update_notice_label == null:
		return
	_update_notice_label.text = text
	_update_notice.visible = true
	if _update_manager != null:
		_update_manager.set_meta("update_url", url)
	var open_btn: Button = _update_notice.get_meta("open_btn") if _update_notice.has_meta("open_btn") else null
	if open_btn != null:
		open_btn.visible = url != ""
		open_btn.disabled = false
		open_btn.text = "Установить"
	# hide non-important notices after a while
	if url == "":
		var t := get_tree().create_timer(4.0)
		t.timeout.connect(func() -> void:
			if _update_notice != null and not (_update_manager != null and str(_update_manager.get_meta("update_url", "")) != ""):
				_update_notice.visible = false
		)

func _open_settings() -> void:
	audio.play_sfx("place")
	_settings_modal.open_panel()

func _open_feedback() -> void:
	audio.play_sfx("paper")
	_feedback_modal.open_panel()

func _on_save_and_return_to_menu() -> void:
	_save_current_game()
	audio.play_sfx("paper")
	_fade_transition(func() -> void:
		_show_main_menu_immediate()
	)

func _get_customers_per_day() -> int:
	return CUSTOMERS_PER_DAY + (1 if SupplyShop.get_tier(interior_tiers, "lighting") >= 2 else 0)

func _get_target_grid_dim() -> int:
	if bool(shop_upgrades.get("workbench_6x6", false)):
		return 6
	if bool(shop_upgrades.get("workbench_5x5", false)):
		return 5
	return 4

func _rebuild_grid_for_dim(new_dim: int) -> void:
	grid_dim = clampi(new_dim, 4, 6)
	grid_state.resize(grid_dim * grid_dim)
	for i in range(grid_state.size()):
		grid_state[i] = {}

	if _grid_container == null:
		return
	for c in _grid_container.get_children():
		_grid_container.remove_child(c)
		c.queue_free()
	_slot_nodes.clear()
	_grid_container.columns = grid_dim
	var sep_h: int = 9 if grid_dim == 4 else (6 if grid_dim == 5 else 4)
	var sep_v: int = 7 if grid_dim == 4 else (5 if grid_dim == 5 else 4)
	_grid_container.add_theme_constant_override("h_separation", sep_h)
	_grid_container.add_theme_constant_override("v_separation", sep_v)
	var slot_w: float = 92.0 if grid_dim == 4 else (74.0 if grid_dim == 5 else 62.0)
	var slot_h: float = 78.0 if grid_dim == 4 else (64.0 if grid_dim == 5 else 54.0)

	for y in range(grid_dim):
		for x in range(grid_dim):
			var slot := RuneSlot.new()
			slot.grid_pos = Vector2i(x, y)
			slot.custom_minimum_size = Vector2(slot_w, slot_h)
			slot.slot_tapped.connect(_on_slot_tapped)
			slot.slot_remove_requested.connect(_on_slot_remove)
			slot.slot_dropped_rune.connect(_on_slot_dropped)
			_grid_container.add_child(slot)
			_slot_nodes.append(slot)

	if _circuit_overlay != null:
		_circuit_overlay.grid_size = grid_dim
		_circuit_overlay.slot_nodes = _slot_nodes
		_circuit_overlay.clear_effects()
		_circuit_overlay.set_links([])

func _make_interior_layer_rect(layer_name: String) -> TextureRect:
	var tr := TextureRect.new()
	tr.name = layer_name
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.visible = false
	return tr

func _set_layer_rect_style(rect: TextureRect, style_id: String) -> void:
	if rect == null:
		return
	var tex_path: String = InteriorLayers.get_texture_path(style_id)
	if not tex_path.is_empty() and ResourceLoader.exists(tex_path):
		rect.texture = load(tex_path)
		rect.visible = true
	else:
		rect.texture = null
		rect.visible = false

func _apply_interior_layers() -> void:
	var walls_id: String = String(equipped_interior_layers.get(InteriorLayers.LAYER_WALLS, "walls_warm_wood"))
	var ceiling_id: String = String(equipped_interior_layers.get(InteriorLayers.LAYER_CEILING, "ceiling_rough_beams"))
	var windows_id: String = String(equipped_interior_layers.get(InteriorLayers.LAYER_WINDOWS, "windows_standard"))
	var cabinets_id: String = String(equipped_interior_layers.get(InteriorLayers.LAYER_CABINETS, "cabinets_simple"))
	var counter_id: String = String(equipped_interior_layers.get(InteriorLayers.LAYER_COUNTERTOP, "countertop_worn_oak"))

	_set_layer_rect_style(_layer_walls_rect, walls_id)
	_set_layer_rect_style(_layer_cabinets_rect, cabinets_id)
	_set_layer_rect_style(_layer_ceiling_rect, ceiling_id)
	if _shop_atmo != null:
		_shop_atmo.set_window_style(windows_id)
		_shop_atmo.set_interior_lighting_context(
			walls_id,
			ceiling_id,
			counter_id,
			active_theme,
			SupplyShop.get_tier(interior_tiers, "lighting")
		)
	if _counter_edge != null:
		_counter_edge.set_countertop_style(counter_id)

func _apply_shop_upgrades() -> void:
	var target_dim: int = _get_target_grid_dim()
	if target_dim != grid_dim or _slot_nodes.size() != target_dim * target_dim:
		_rebuild_grid_for_dim(target_dim)
	_apply_interior_layers()
	if _shop_decor != null:
		_shop_decor.apply_state(shop_upgrades, active_theme, interior_tiers, cat_daily_bonus_claimed)

func _open_supply_shop() -> void:
	audio.play_sfx("bell")
	_supply_shop_modal.open_shop(gold, shop_upgrades, active_theme, interior_tiers, owned_interior_layers, equipped_interior_layers)

func _on_supply_item_bought(item_id: String, price: int) -> void:
	if gold < price or bool(shop_upgrades.get(item_id, false)):
		audio.play_sfx("fail")
		return
	gold -= price
	shop_upgrades[item_id] = true
	if item_id == "theme_observatory" or item_id == "theme_herbalist" or item_id == "theme_capital_study":
		active_theme = item_id
	audio.play_sfx("coin")
	SaveManager.trigger_haptic(30)
	_apply_shop_upgrades()
	_update_hud()
	_save_current_game()
	_supply_shop_modal.update_state(gold, shop_upgrades, active_theme, interior_tiers, owned_interior_layers, equipped_interior_layers)

func _on_supply_tier_upgraded(track_id: String, next_tier: int, price: int) -> void:
	var cur_t: int = SupplyShop.get_tier(interior_tiers, track_id)
	if gold < price or next_tier != cur_t + 1 or next_tier > 4:
		audio.play_sfx("fail")
		return
	gold -= price
	interior_tiers[track_id] = next_tier
	audio.play_sfx("coin")
	SaveManager.trigger_haptic(32)
	_apply_shop_upgrades()
	_update_hud()
	_save_current_game()
	_supply_shop_modal.update_state(gold, shop_upgrades, active_theme, interior_tiers, owned_interior_layers, equipped_interior_layers)

func _on_supply_theme_toggled(theme_id: String) -> void:
	if theme_id != "default" and not bool(shop_upgrades.get(theme_id, false)):
		return
	active_theme = theme_id
	audio.play_sfx("paper")
	SaveManager.trigger_haptic(18)
	_apply_shop_upgrades()
	_save_current_game()
	_supply_shop_modal.update_state(gold, shop_upgrades, active_theme, interior_tiers, owned_interior_layers, equipped_interior_layers)

func _on_supply_layer_style_bought(layer_id: String, style_id: String, price: int) -> void:
	var style_def: Dictionary = InteriorLayers.get_style_by_id(style_id)
	if style_def.is_empty() or String(style_def["layer"]) != layer_id:
		return
	if gold < price or bool(owned_interior_layers.get(style_id, false)):
		audio.play_sfx("fail")
		return
	gold -= price
	owned_interior_layers[style_id] = true
	equipped_interior_layers[layer_id] = style_id
	audio.play_sfx("coin")
	SaveManager.trigger_haptic(30)
	_apply_shop_upgrades()
	_update_hud()
	_save_current_game()
	_supply_shop_modal.update_state(gold, shop_upgrades, active_theme, interior_tiers, owned_interior_layers, equipped_interior_layers)

func _on_supply_layer_style_equipped(layer_id: String, style_id: String) -> void:
	var style_def: Dictionary = InteriorLayers.get_style_by_id(style_id)
	if style_def.is_empty() or String(style_def["layer"]) != layer_id:
		return
	var is_owned: bool = bool(style_def.get("is_default", false)) or bool(owned_interior_layers.get(style_id, false))
	if not is_owned:
		audio.play_sfx("fail")
		return
	equipped_interior_layers[layer_id] = style_id
	audio.play_sfx("paper")
	SaveManager.trigger_haptic(18)
	_apply_shop_upgrades()
	_save_current_game()
	_supply_shop_modal.update_state(gold, shop_upgrades, active_theme, interior_tiers, owned_interior_layers, equipped_interior_layers)

func _on_hourglass_hint_clicked() -> void:
	if current_customer.is_empty():
		return
	audio.play_sfx("hourglass_sand")
	SaveManager.trigger_haptic(22)
	var hint_ru: String = String(current_customer.get("hint", "Попробуйте соединить Источник, Модификатор и Эффект."))
	_hint_used_for_customer = true
	_show_toast("⏳ Подсказка часов: " + hint_ru, UITheme.COL_GOLD)

func _on_cat_daily_bonus_clicked() -> void:
	if cat_daily_bonus_claimed or SupplyShop.get_tier(interior_tiers, "cat_bed") < 4:
		return
	cat_daily_bonus_claimed = true
	var bonus_g: int = randi_range(18, 30)
	gold += bonus_g
	cat_affinity += 1
	audio.play_sfx("cat_purr")
	audio.play_sfx("coin")
	var hint_tail: String = ""
	if not current_customer.is_empty():
		hint_tail = " Совет: " + String(current_customer.get("hint", ""))
	_show_toast("🐾 Подарок рыжего соседа с шёлкового лежака: +%d зол.!%s" % [bonus_g, hint_tail], UITheme.COL_GOLD)
	_apply_shop_upgrades()
	_update_hud()
	_save_current_game()

func _start_new_game_state() -> void:
	reputation = 3.0
	gold = 50
	day = 1
	story_act = StoryCampaign.ACT_1
	story_intro_seen = false
	tutorial_completed = false
	story_milestones.clear()
	story_choices.clear()
	cat_affinity = 0
	town_affinity = 0
	_cat_petted_today = false
	cat_daily_bonus_claimed = false
	_customer_served_pending_next = false
	_day_summary_pending = false
	_day_summary_upkeep = 0
	current_customer = {}
	_pending_morning_letters.clear()
	customers_served_today = 0
	total_customers_served = 0
	day_gold_earned = 0
	day_rep_delta = 0.0
	day_great_count = 0
	day_bad_count = 0
	shop_upgrades = {}
	interior_tiers = SupplyShop.make_default_tiers()
	owned_interior_layers = InteriorLayers.make_default_owned()
	equipped_interior_layers = InteriorLayers.make_default_equipped()
	active_theme = "default"
	scroll_presets.clear()
	feedback_log.clear()
	customer_chapters.clear()
	customer_affinity.clear()
	customer_history.clear()
	today_sales_records.clear()
	active_town_event = NarrativeSystems.pick_town_event(day)
	current_deal_mode = NarrativeSystems.DEAL_NORMAL
	last_day_customer_ids.clear()
	today_customer_ids.clear()
	seen_night_events.clear()
	night_weather_override = ""
	night_gold_mult_bonus = 0.0
	night_tip_bonus = 0.0
	night_buff_note = ""
	_apply_shop_upgrades()
	_refill_day_queue()

func _refill_day_queue() -> void:
	customer_queue = CustomerData.build_day_queue(day, _get_customers_per_day(), customer_chapters, last_day_customer_ids)
	var story_ord: Dictionary = StoryCampaign.get_story_order_for_day(day, story_milestones)
	if not story_ord.is_empty():
		if not customer_queue.is_empty():
			customer_queue.pop_back()
		var insert_idx: int = 0 if (day == 14 or day == 18) else mini(1, customer_queue.size())
		customer_queue.insert(insert_idx, story_ord)

func _enter_gameplay() -> void:
	_in_gameplay = true
	_is_selling = false
	_customer_served_pending_next = false
	if _test_btn != null:
		_test_btn.disabled = false
	if _sell_btn != null:
		_sell_btn.disabled = false
	_menu_layer.visible = false
	_gameplay_layer.visible = true
	_pause_modal.visible = false
	_outcome_overlay.visible = false
	_day_summary_modal.visible = false
	if _nocturnal_modal != null:
		_nocturnal_modal.visible = false
	if _morning_letters_modal != null:
		_morning_letters_modal.visible = false
	if _story_letter_modal != null:
		_story_letter_modal.visible = false
	_supply_shop_modal.visible = false
	if active_town_event.is_empty():
		active_town_event = NarrativeSystems.pick_town_event(day)
	_apply_shop_upgrades()
	_clear_grid(false)
	_update_hud()
	if _day_summary_pending:
		_bubble_wrap.modulate.a = 0.0
		var upkeep: int = _day_summary_upkeep if _day_summary_upkeep > 0 else mini(65, 10 + day * 3)
		var net: int = day_gold_earned - upkeep
		_day_summary_modal.show_summary(
			day, day_gold_earned, upkeep, net, day_rep_delta, reputation,
			_build_day_rumor(),
			StoryCampaign.get_act_short_ru(story_act)
		)
		return
	if customer_queue.is_empty():
		_refill_day_queue()
	if not story_intro_seen and day == 1 and _story_letter_modal != null:
		_bubble_wrap.modulate.a = 0.0
		_story_letter_modal.show_letter(StoryCampaign.get_intro_letter(), "intro")
	else:
		_load_next_customer(true)

func _save_current_game() -> void:
	var q_ids: Array[String] = []
	for c in customer_queue:
		q_ids.append(String(c.get("situation_id", c.get("id", ""))))
	if not current_customer.is_empty() and not _customer_served_pending_next and not _day_summary_pending and customers_served_today < _get_customers_per_day():
		q_ids.push_front(String(current_customer.get("situation_id", current_customer.get("id", ""))))
	var payload := {
		"day": day,
		"story_day": day,
		"story_act": StoryCampaign.serialize_act(story_act),
		"story_intro_seen": story_intro_seen,
		"tutorial_completed": tutorial_completed,
		"story_milestones": story_milestones,
		"story_choices": story_choices,
		"cat_affinity": cat_affinity,
		"town_affinity": town_affinity,
		"cat_petted_today": _cat_petted_today,
		"cat_daily_bonus_claimed": cat_daily_bonus_claimed,
		"day_summary_pending": _day_summary_pending,
		"day_summary_upkeep": _day_summary_upkeep,
		"interior_tiers": interior_tiers,
		"owned_interior_layers": owned_interior_layers,
		"equipped_interior_layers": equipped_interior_layers,
		"gold": gold,
		"reputation": reputation,
		"customers_served_today": customers_served_today,
		"total_customers_served": total_customers_served,
		"day_gold_earned": day_gold_earned,
		"day_rep_delta": day_rep_delta,
		"day_great_count": day_great_count,
		"day_bad_count": day_bad_count,
		"unlocked_runes": unlocked_runes,
		"scroll_presets": scroll_presets,
		"shop_upgrades": shop_upgrades,
		"active_theme": active_theme,
		"feedback_log": feedback_log.slice(maxi(0, feedback_log.size() - 25)),
		"queue_ids": q_ids,
		"customer_chapters": customer_chapters,
		"customer_affinity": customer_affinity,
		"customer_history": customer_history,
		"today_sales_records": today_sales_records,
		"active_town_event_id": String(active_town_event.get("id", "")),
		"last_day_customer_ids": last_day_customer_ids,
		"today_customer_ids": today_customer_ids,
		"seen_night_events": seen_night_events,
		"night_weather_override": night_weather_override,
		"night_gold_mult_bonus": night_gold_mult_bonus,
		"night_tip_bonus": night_tip_bonus,
		"night_buff_note": night_buff_note,
	}
	SaveManager.save_game(payload)
	if _main_menu != null:
		_main_menu.refresh_save_state()

func _load_from_save() -> void:
	var data: Dictionary = SaveManager.load_game()
	if data.is_empty():
		_start_new_game_state()
		return
	day = maxi(1, int(data.get("story_day", data.get("day", 1))))
	story_act = StoryCampaign.deserialize_act(data.get("story_act", null), day)
	story_intro_seen = bool(data.get("story_intro_seen", true))
	# Default to true so existing saves without this field never trigger the onboarding tutorial
	tutorial_completed = bool(data.get("tutorial_completed", true))
	cat_affinity = maxi(0, int(data.get("cat_affinity", 0)))
	town_affinity = maxi(0, int(data.get("town_affinity", 0)))
	cat_daily_bonus_claimed = bool(data.get("cat_daily_bonus_claimed", false))
	_cat_petted_today = bool(data.get("cat_petted_today", false))
	_day_summary_pending = bool(data.get("day_summary_pending", false))
	_day_summary_upkeep = maxi(0, int(data.get("day_summary_upkeep", 0)))
	_customer_served_pending_next = false
	current_customer = {}
	_pending_morning_letters.clear()

	story_milestones = {}
	var saved_ms: Variant = data.get("story_milestones", {})
	if saved_ms is Dictionary:
		for k in saved_ms.keys():
			if bool(saved_ms[k]):
				story_milestones[String(k)] = true

	story_choices = {}
	var saved_chc: Variant = data.get("story_choices", {})
	if saved_chc is Dictionary:
		for k in saved_chc.keys():
			story_choices[String(k)] = String(saved_chc[k])

	gold = maxi(0, int(data.get("gold", 50)))
	reputation = clampf(float(data.get("reputation", 3.0)), 0.5, 5.0)
	total_customers_served = maxi(0, int(data.get("total_customers_served", 0)))
	day_gold_earned = int(data.get("day_gold_earned", 0))
	day_rep_delta = float(data.get("day_rep_delta", 0.0))
	day_great_count = maxi(0, int(data.get("day_great_count", 0)))
	day_bad_count = maxi(0, int(data.get("day_bad_count", 0)))

	shop_upgrades = {}
	var saved_up: Variant = data.get("shop_upgrades", {})
	if saved_up is Dictionary:
		for k in saved_up.keys():
			if bool(saved_up[k]):
				shop_upgrades[String(k)] = true

	interior_tiers = SupplyShop.make_default_tiers()
	var saved_tiers: Variant = data.get("interior_tiers", {})
	if saved_tiers is Dictionary:
		for tk in interior_tiers.keys():
			if saved_tiers.has(tk):
				interior_tiers[tk] = clampi(int(saved_tiers[tk]), 1, 4)
	# Migrate legacy flat upgrades into progressive tiers if present
	if bool(shop_upgrades.get("cat_velvet_bed", false)):
		interior_tiers["cat_bed"] = maxi(int(interior_tiers["cat_bed"]), 2)
	if bool(shop_upgrades.get("interior_sign_lantern", false)):
		interior_tiers["lighting"] = maxi(int(interior_tiers["lighting"]), 2)
	if bool(shop_upgrades.get("interior_rare_potions", false)):
		interior_tiers["shelves"] = maxi(int(interior_tiers["shelves"]), 3)
	if bool(shop_upgrades.get("counter_hourglass", false)):
		interior_tiers["counter"] = maxi(int(interior_tiers["counter"]), 2)
	if bool(shop_upgrades.get("counter_phoenix_quill", false)):
		interior_tiers["counter"] = maxi(int(interior_tiers["counter"]), 3)
	if bool(shop_upgrades.get("interior_herbs_amulets", false)):
		shop_upgrades["decor_herbs"] = true
	if bool(shop_upgrades.get("interior_hearth_rug", false)):
		shop_upgrades["decor_rug"] = true

	owned_interior_layers = InteriorLayers.sanitize_owned(data.get("owned_interior_layers", {}))
	equipped_interior_layers = InteriorLayers.sanitize_equipped(data.get("equipped_interior_layers", {}), owned_interior_layers)

	active_theme = String(data.get("active_theme", "default"))
	if active_theme != "default" and not bool(shop_upgrades.get(active_theme, false)):
		active_theme = "default"
	var max_cust: int = _get_customers_per_day()
	if _day_summary_pending:
		customers_served_today = max_cust
	else:
		customers_served_today = clampi(int(data.get("customers_served_today", 0)), 0, maxi(0, max_cust - 1))

	customer_chapters = {}
	var saved_ch: Variant = data.get("customer_chapters", {})
	if saved_ch is Dictionary:
		for k in saved_ch.keys():
			customer_chapters[String(k)] = maxi(0, int(saved_ch[k]))

	customer_affinity = {}
	var saved_aff: Variant = data.get("customer_affinity", {})
	if saved_aff is Dictionary:
		for k in saved_aff.keys():
			customer_affinity[String(k)] = clampi(int(saved_aff[k]), -3, 5)

	customer_history = {}
	var saved_hist: Variant = data.get("customer_history", {})
	if saved_hist is Dictionary:
		for k in saved_hist.keys():
			if saved_hist[k] is Dictionary:
				customer_history[String(k)] = saved_hist[k]

	today_sales_records.clear()
	var saved_sales: Variant = data.get("today_sales_records", [])
	if saved_sales is Array:
		for item in saved_sales:
			if item is Dictionary:
				today_sales_records.append(item)

	var saved_ev_id: String = String(data.get("active_town_event_id", ""))
	if saved_ev_id.is_empty():
		active_town_event = NarrativeSystems.pick_town_event(day)
	else:
		active_town_event = NarrativeSystems.get_town_event_by_id(saved_ev_id)

	last_day_customer_ids.clear()
	var saved_last: Variant = data.get("last_day_customer_ids", [])
	if saved_last is Array:
		for item in saved_last:
			last_day_customer_ids.append(String(item))

	today_customer_ids.clear()
	var saved_today: Variant = data.get("today_customer_ids", [])
	if saved_today is Array:
		for item in saved_today:
			today_customer_ids.append(String(item))

	seen_night_events.clear()
	var saved_ne: Variant = data.get("seen_night_events", [])
	if saved_ne is Array:
		for item in saved_ne:
			seen_night_events.append(String(item))

	night_weather_override = String(data.get("night_weather_override", ""))
	night_gold_mult_bonus = float(data.get("night_gold_mult_bonus", 0.0))
	night_tip_bonus = float(data.get("night_tip_bonus", 0.0))
	night_buff_note = String(data.get("night_buff_note", ""))

	feedback_log.clear()
	var saved_fb: Variant = data.get("feedback_log", [])
	if saved_fb is Array:
		for item in saved_fb:
			if item is Dictionary:
				feedback_log.append(item)

	scroll_presets.clear()
	var saved_pr: Variant = data.get("scroll_presets", [])
	if saved_pr is Array:
		for p in saved_pr:
			if p is Dictionary:
				scroll_presets.append(p)

	customer_queue.clear()
	var q_ids: Variant = data.get("queue_ids", [])
	if q_ids is Array:
		for cid in q_ids:
			var key := String(cid)
			var visit: Dictionary = CustomerData.get_visit_by_situation_id(key, customer_chapters)
			if not visit.is_empty():
				customer_queue.append(visit)
	if not _day_summary_pending and customer_queue.is_empty():
		_refill_day_queue()
	_apply_shop_upgrades()

func _on_weather_changed(weather_id: String) -> void:
	var stormy: bool = (weather_id == ShopAtmosphere.WEATHER_THUNDERSTORM)
	if _weather_badge != null:
		_weather_badge.visible = stormy
	if _shop_decor != null:
		_shop_decor.set_weather_mood(stormy)
	for rid in _tray_tiles.keys():
		var tile: RuneTrayTile = _tray_tiles[rid]
		tile.set_storm_boost(stormy)
	if _cat_anim != null and _shop_panel != null:
		var shop_sz: Vector2 = _shop_panel.size
		if shop_sz.x < 100.0:
			shop_sz = Vector2(720.0, 380.0)
		_cat_anim.set_storm_mode(stormy, shop_sz)
	if _in_gameplay:
		_recalculate_circuit(false)

func _on_lightning_flashed() -> void:
	if not is_inside_tree() or not _in_gameplay:
		return
	var delay: float = randf_range(0.35, 0.80)
	var t := get_tree().create_timer(delay)
	t.timeout.connect(func() -> void:
		if not is_inside_tree() or not _in_gameplay:
			return
		if _shop_atmo != null and _shop_atmo.is_stormy() and audio != null:
			audio.play_sfx("thunder")
	)

# ==================== RUNE CRAFTING & INTERACTION ====================

func _on_tray_rune_selected(rune_id: String) -> void:
	selected_rune_id = rune_id
	for k in _tray_tiles.keys():
		var tile: RuneTrayTile = _tray_tiles[k]
		tile.set_selected(k == rune_id)
	var rdata: Dictionary = RuneData.get_rune_by_id(rune_id)
	if not rdata.is_empty():
		var cat_lbl: String = RuneData.CAT_LABELS[rdata["category"]]
		_selected_info_lbl.text = "%s (%s): %s" % [rdata["name"], cat_lbl, rdata["desc"]]

func _on_slot_tapped(pos: Vector2i) -> void:
	if _is_selling:
		return
	var idx: int = pos.y * grid_dim + pos.x
	if idx < 0 or idx >= grid_state.size():
		return
	var cell: Dictionary = grid_state[idx]
	if cell.is_empty():
		if selected_rune_id.is_empty():
			return
		_place_rune(pos, selected_rune_id)
	else:
		var rdata: Dictionary = RuneData.get_rune_by_id(String(cell.get("id", "")))
		if rdata.is_empty():
			return
		if String(rdata["category"]) == RuneData.CAT_EFFECT:
			if not selected_rune_id.is_empty() and selected_rune_id != String(cell["id"]):
				_place_rune(pos, selected_rune_id)
			else:
				audio.play_sfx("place")
				if idx < _slot_nodes.size():
					(_slot_nodes[idx] as RuneSlot).play_socket_pop()
		else:
			cell["rot"] = (int(cell["rot"]) + 1) % 4
			grid_state[idx] = cell
			audio.play_sfx("place")
			SaveManager.trigger_haptic(15)
			_circuit_overlay.spawn_burst(pos, UITheme.COL_GOLD, 8)
			var slot: RuneSlot = _slot_nodes[idx]
			_hands_anim.play_place_rune(slot.get_global_rect().get_center(), UITheme.COL_GOLD)
			_recalculate_circuit(true)

func _on_slot_dropped(pos: Vector2i, rune_id: String) -> void:
	if _is_selling:
		return
	_on_tray_rune_selected(rune_id)
	_place_rune(pos, rune_id)

func _place_rune(pos: Vector2i, rune_id: String) -> void:
	var idx: int = pos.y * grid_dim + pos.x
	if idx < 0 or idx >= grid_state.size():
		return
	var rdata: Dictionary = RuneData.get_rune_by_id(rune_id)
	if rdata.is_empty():
		return
	var rot: int = CircuitSolver.suggest_rotation(grid_state, pos.x, pos.y, rune_id)
	grid_state[idx] = {"id": rune_id, "rot": rot}
	audio.play_sfx("place")
	SaveManager.trigger_haptic(22)
	_circuit_overlay.spawn_burst(pos, rdata["color"], 12)
	var slot: RuneSlot = _slot_nodes[idx]
	_hands_anim.play_place_rune(slot.get_global_rect().get_center(), rdata["color"])
	if _cat_anim != null:
		_cat_anim.react_to_magic_sparks()
	_recalculate_circuit(true)

func _on_slot_remove(pos: Vector2i) -> void:
	if _is_selling:
		return
	var idx: int = pos.y * grid_dim + pos.x
	if idx < 0 or idx >= grid_state.size() or grid_state[idx].is_empty():
		return
	grid_state[idx] = {}
	audio.play_sfx("remove")
	SaveManager.trigger_haptic(14)
	_recalculate_circuit(false)

func _clear_grid(play_sound: bool) -> void:
	for i in range(grid_state.size()):
		grid_state[i] = {}
	if play_sound:
		audio.play_sfx("remove")
	_recalculate_circuit(false)

func _recalculate_circuit(check_new_link_sfx: bool) -> void:
	var prev_packets: int = int(last_eval.get("packets", []).size())
	var prev_powered_links: Dictionary = {}
	for plnk in last_eval.get("links", []):
		if bool(plnk.get("powered", false)):
			var pf: Vector2i = plnk["from"]
			var pt: Vector2i = plnk["to"]
			prev_powered_links["%d,%d>%d,%d" % [pf.x, pf.y, pt.x, pt.y]] = true

	var prev_path_sigs: Dictionary = {}
	for ppath in last_eval.get("paths", []):
		var sig: String = _make_path_signature(ppath)
		if not sig.is_empty():
			prev_path_sigs[sig] = true

	var stormy_now: bool = (_shop_atmo != null and _shop_atmo.is_stormy())
	last_eval = CircuitSolver.evaluate(grid_state, stormy_now)

	var active_lookup: Dictionary = {}
	for p in last_eval["active_cells"]:
		active_lookup[p] = true

	for y in range(grid_dim):
		for x in range(grid_dim):
			var idx: int = y * grid_dim + x
			if idx >= _slot_nodes.size() or idx >= grid_state.size():
				continue
			var slot: RuneSlot = _slot_nodes[idx]
			var cell: Dictionary = grid_state[idx]
			if cell.is_empty():
				slot.set_cell_data("", 0, false)
			else:
				slot.set_cell_data(String(cell["id"]), int(cell["rot"]), active_lookup.has(Vector2i(x, y)))

	_circuit_overlay.set_links(last_eval["links"])

	var active_effect_cells: Array[Vector2i] = []
	var seen_eff: Dictionary = {}
	for path in last_eval["paths"]:
		if not path.is_empty():
			var eff_pos: Vector2i = path[path.size() - 1]
			if not seen_eff.has(eff_pos):
				seen_eff[eff_pos] = true
				active_effect_cells.append(eff_pos)
	_circuit_overlay.set_active_effects(active_effect_cells)

	if check_new_link_sfx:
		var any_new_connection: bool = false
		var pulsed_slots: Dictionary = {}
		for lnk in last_eval["links"]:
			if not bool(lnk.get("powered", false)):
				continue
			var fpos: Vector2i = lnk["from"]
			var tpos: Vector2i = lnk["to"]
			var edge_key := "%d,%d>%d,%d" % [fpos.x, fpos.y, tpos.x, tpos.y]
			if not prev_powered_links.has(edge_key):
				any_new_connection = true
				_circuit_overlay.spawn_connection_effects(fpos, tpos)
				for sp_pos in [fpos, tpos]:
					if not pulsed_slots.has(sp_pos):
						pulsed_slots[sp_pos] = true
						var sidx: int = sp_pos.y * grid_dim + sp_pos.x
						if sidx >= 0 and sidx < _slot_nodes.size():
							(_slot_nodes[sidx] as RuneSlot).trigger_connect_pulse(false)

		var newly_activated_effects: Dictionary = {}
		for path in last_eval["paths"]:
			if path.is_empty():
				continue
			var sig: String = _make_path_signature(path)
			if not prev_path_sigs.has(sig):
				var eff_pos: Vector2i = path[path.size() - 1]
				newly_activated_effects[eff_pos] = true

		for eff_pos in newly_activated_effects.keys():
			any_new_connection = true
			var eidx: int = eff_pos.y * grid_dim + eff_pos.x
			var eff_col: Color = UITheme.COL_GOLD
			if eidx >= 0 and eidx < grid_state.size() and not grid_state[eidx].is_empty():
				var erdata: Dictionary = RuneData.get_rune_by_id(String(grid_state[eidx].get("id", "")))
				if not erdata.is_empty():
					eff_col = erdata["color"]
			_circuit_overlay.spawn_effect_activation(eff_pos, eff_col)
			if eidx >= 0 and eidx < _slot_nodes.size():
				(_slot_nodes[eidx] as RuneSlot).trigger_connect_pulse(true)

		var cur_packets: int = int(last_eval["packets"].size())
		if cur_packets > prev_packets:
			audio.play_sfx("connect")
			if _customer_anim != null:
				_customer_anim.play_curious_nod()
		if (any_new_connection or cur_packets > prev_packets) and _cat_anim != null:
			_cat_anim.react_to_magic_sparks()

	_rebuild_output_tags()

	# Advance onboarding tutorial automatically as the player builds their first scroll
	if _tutorial_overlay != null and _tutorial_overlay.is_active():
		var eval_props: Dictionary = last_eval.get("props", {})
		if _tutorial_overlay.current_step == TutorialOverlay.Step.PLACE_SOURCE and bool(eval_props.get("has_source", false)):
			_tutorial_overlay.advance_to_step(TutorialOverlay.Step.CONNECT_CHAIN)
		elif _tutorial_overlay.current_step == TutorialOverlay.Step.CONNECT_CHAIN and bool(eval_props.get("has_effect", false)):
			_tutorial_overlay.advance_to_step(TutorialOverlay.Step.TEST_SCROLL)

func _make_path_signature(path: Array) -> String:
	if path.is_empty():
		return ""
	var parts: PackedStringArray = PackedStringArray()
	for p in path:
		var v: Vector2i = p
		parts.append("%d,%d" % [v.x, v.y])
	return ">".join(parts)

func _rebuild_output_tags() -> void:
	for child in _tags_flow.get_children():
		child.queue_free()

	var tags: Array = last_eval.get("tags", [])
	if tags.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "Соедините Источник → Модификаторы → Эффект"
		empty_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		empty_lbl.add_theme_font_override("font", UITheme.get_font_regular())
		UITheme.set_font_size(empty_lbl, 14)
		empty_lbl.add_theme_color_override("font_color", Color("#664428"))
		_tags_flow.add_child(empty_lbl)
		return

	for t in tags:
		var pill := PanelContainer.new()
		var col: Color = t["color"]
		pill.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color("#3b2316"), col, 1, 6, 8, 2))
		var lbl := Label.new()
		lbl.text = "вњ¦ " + String(t["text"])
		lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		lbl.add_theme_font_override("font", UITheme.get_font_bold())
		UITheme.set_font_size(lbl, 13)
		lbl.add_theme_color_override("font_color", col.lightened(0.35))
		pill.add_child(lbl)
		_tags_flow.add_child(pill)

func _on_test_pressed() -> void:
	if _is_selling:
		return
	var paths: Array = last_eval.get("paths", [])
	var tags: Array = last_eval.get("tags", [])
	var grid_rect: Rect2 = _grid_container.get_global_rect()
	if paths.is_empty():
		audio.play_sfx("fail")
		SaveManager.trigger_haptic(40)
		_hands_anim.play_inspect_scroll(grid_rect, false)
		_show_toast("Схема не замкнута! Проведите стрелку от Источника к Эффекту.", UITheme.COL_BAD)
		return
	audio.play_sfx("test")
	SaveManager.trigger_haptic(25)
	_hands_anim.play_inspect_scroll(grid_rect, true)
	_circuit_overlay.play_test_pulse(paths)
	if _cat_anim != null:
		_cat_anim.react_to_magic_sparks()
	var names: Array[String] = []
	for t in tags:
		names.append(String(t["text"]))
	_show_toast("Проверка свитка: " + ", ".join(names), UITheme.COL_CYAN)
	if _tutorial_overlay != null and _tutorial_overlay.is_active() and _tutorial_overlay.current_step == TutorialOverlay.Step.TEST_SCROLL:
		_tutorial_overlay.advance_to_step(TutorialOverlay.Step.SELL_SCROLL)

func _show_toast(msg: String, border_col: Color) -> void:
	_test_toast_lbl.text = msg
	_test_toast_lbl.add_theme_color_override("font_color", border_col.lightened(0.2))
	_test_toast_panel.add_theme_stylebox_override("panel", UITheme.make_panel_style(Color(0.11, 0.07, 0.05, 0.95), border_col, 2, 8, 12, 6))
	_test_toast_panel.visible = true
	_toast_timer = 3.2

func _on_sell_pressed() -> void:
	if current_customer.is_empty() or _is_selling:
		return
	if _tutorial_overlay != null and _tutorial_overlay.is_active():
		_tutorial_overlay.finish_tutorial()
	_is_selling = true
	_test_btn.disabled = true
	_sell_btn.disabled = true

	var char_id: String = String(current_customer.get("id", ""))
	var cur_aff: int = int(customer_affinity.get(char_id, 0))
	var props: Dictionary = last_eval.get("props", {})
	var base_res: Dictionary = CustomerData.evaluate_sale(current_customer, props)
	var res: Dictionary = NarrativeSystems.enrich_sale_outcome(
		base_res, current_customer, props, last_eval, active_town_event, current_deal_mode, cur_aff
	)

	var earned: int = int(res["gold"])
	var grade: String = String(res["grade"])
	var outcome_kind: String = String(res.get("outcome_kind", grade))
	var rep_delta: float = float(res["rep_delta"])

	# Apply Supply Shop tiered upgrades, decor passive bonuses, storm bonus, cat bond, and nocturnal buffs
	var t_cat: int = SupplyShop.get_tier(interior_tiers, "cat_bed")
	var t_light: int = SupplyShop.get_tier(interior_tiers, "lighting")
	var t_shelves: int = SupplyShop.get_tier(interior_tiers, "shelves")
	var t_counter: int = SupplyShop.get_tier(interior_tiers, "counter")
	var active_cells_cnt: int = (last_eval.get("active_cells", []) as Array).size()
	var has_embossed: bool = bool(shop_upgrades.get("embossed_parchment", false))

	if grade == "great" or grade == "partial":
		if has_embossed and outcome_kind == "side_effect" and grade == "great":
			earned += 4
		var mult: float = 1.0 + night_gold_mult_bonus
		if has_embossed:
			mult += 0.20
		# Shelves Tiers: Tier 2 (+8% all), Tier 3 (+12% complex/wealthy), Tier 4 (+18% Act 3 & Endless)
		if t_shelves >= 2:
			mult += 0.08
		if t_shelves >= 3 and (int(current_customer.get("bonus_gold", 40)) >= 50 or active_cells_cnt >= 4):
			mult += 0.12
		if t_shelves >= 4 and story_act >= StoryCampaign.ACT_3:
			mult += 0.18
		# Counter Tier 3: Samovar & Phoenix Quill (+15% scroll base value)
		if t_counter >= 3:
			mult += 0.15
		# Cat Bed Tiers + Cat Affinity + Cat Toy purr tips on great scrolls
		if grade == "great":
			if t_cat >= 4:
				mult += 0.35
			elif t_cat >= 3:
				mult += 0.25
			elif t_cat >= 2:
				mult += 0.15
			if bool(shop_upgrades.get("decor_cat_toy", false)):
				mult += 0.10
			if cat_affinity >= 7:
				mult += 0.10
			elif cat_affinity >= 3:
				mult += 0.05
			mult += night_tip_bonus
		mult = minf(mult, 2.25)
		earned = int(round(float(earned) * mult))
		# Lighting Tier 3: Crystal chandelier (+10% rep on clean scrolls)
		if t_light >= 3 and outcome_kind == "great" and rep_delta > 0.0:
			rep_delta = snappedf(rep_delta * 1.10, 0.05)
		# Silver Ink: +12% rep and +6 gold on successful scrolls
		if bool(shop_upgrades.get("silver_ink", false)):
			earned += 6
			if rep_delta > 0.0:
				rep_delta = snappedf(rep_delta * 1.12, 0.05)
		# Elemental Synergy bonus (+6 gold per synergy, +8 extra with Brass Rune Compass)
		var syn_cnt: int = int(props.get("synergy_count", 0))
		if syn_cnt > 0:
			var per_syn: int = 14 if bool(shop_upgrades.get("rune_compass", false)) else 6
			var syn_gold: int = syn_cnt * per_syn
			earned += syn_gold
			res["story"] = String(res["story"]) + "\n✦ Синергия стихий (+%d зол.)" % syn_gold
		# Standalone decor bonuses
		if bool(shop_upgrades.get("decor_banners", false)):
			earned += 3
		if bool(shop_upgrades.get("decor_rug", false)) or bool(shop_upgrades.get("interior_hearth_rug", false)):
			earned += 5
		if bool(shop_upgrades.get("decor_terrarium", false)):
			earned += 4
		if bool(shop_upgrades.get("decor_windchime", false)) and _shop_atmo != null and (_shop_atmo.current_weather == ShopAtmosphere.WEATHER_RAIN or _shop_atmo.is_stormy()):
			earned += 4
		if _shop_atmo.is_stormy() and (int(props.get("water", 0)) >= 1 or int(props.get("electric", 0)) >= 1 or bool(props.get("storm_charged", false))):
			earned += 10
			res["story"] = String(res["story"]) + "\n⛈ Грозовое усиление (+10 зол.)"
	else:
		# Embossed parchment, Lighting Tier 4 (floating orbs), Counter Tier 4 (astrolabe) & Herbs soften penalties
		if has_embossed:
			rep_delta = minf(0.0, rep_delta * 0.8)
		if bool(shop_upgrades.get("decor_herbs", false)) or bool(shop_upgrades.get("interior_herbs_amulets", false)):
			rep_delta = minf(0.0, rep_delta * 0.5)
		if t_light >= 4:
			rep_delta = minf(0.0, rep_delta * 0.7)
		if t_counter >= 4:
			earned = maxi(earned, 12)
			rep_delta = minf(0.0, rep_delta * 0.8)
		if reputation < 1.5 and rep_delta < 0.0:
			rep_delta *= 0.5

	gold = maxi(0, gold + earned)
	reputation = clampf(reputation + rep_delta, 0.5, 5.0)
	customers_served_today += 1
	total_customers_served += 1
	_customer_served_pending_next = true
	day_gold_earned += earned
	day_rep_delta += rep_delta
	if grade == "great":
		day_great_count += 1
	elif grade == "bad":
		day_bad_count += 1

	# Advance this customer's story arc, affinity, and order memory
	var is_story_ord: bool = bool(current_customer.get("is_story_order", false))
	if is_story_ord:
		var mkey: String = String(current_customer.get("milestone_key", ""))
		if not mkey.is_empty():
			story_milestones[mkey] = true
		var sid_ord: String = String(current_customer.get("situation_id", ""))
		if sid_ord == "story_cat_circuit":
			cat_affinity += 1
		if grade == "great" or grade == "partial":
			town_affinity += 2 if sid_ord != "story_capital_envoy" else 1
	elif not char_id.is_empty():
		if not (char_id in today_customer_ids):
			today_customer_ids.append(char_id)
		if grade == "great" or grade == "partial":
			customer_chapters[char_id] = int(customer_chapters.get(char_id, 0)) + 1
		var aff_delta: int = int(res.get("affinity_delta", 0))
		customer_affinity[char_id] = clampi(cur_aff + aff_delta, -3, 5)
		if grade == "great" or (grade != "bad" and current_deal_mode == NarrativeSystems.DEAL_DISCOUNT):
			town_affinity += 1
		var prev_hist: Dictionary = customer_history.get(char_id, {})
		var orders_cnt: int = int(prev_hist.get("orders_count", 0)) + 1
		customer_history[char_id] = {
			"last_grade": outcome_kind,
			"last_side_effect": String(res.get("side_effect_short", "")),
			"last_title": String(res.get("title", "")),
			"orders_count": orders_cnt,
		}
		today_sales_records.append({
			"id": char_id,
			"name": String(current_customer.get("name", "")),
			"role": String(current_customer.get("role", "")),
			"sprite": String(current_customer.get("sprite", "")),
			"outcome_kind": outcome_kind,
			"side_effect_short": String(res.get("side_effect_short", "")),
		})

	feedback_log.append({
		"title": "%s — %s" % [String(current_customer.get("name", "Клиент")), String(res["title"])],
		"story": String(res["story"]),
	})

	var grid_rect: Rect2 = _grid_container.get_global_rect()
	var shop_w: float = maxf(_shop_panel.size.x, 720.0)

	var on_exit_door := func() -> void:
		if not _in_gameplay:
			return
		_shop_world.play_door_open_close(_shop_atmo.is_stormy())
		audio.play_sfx("bell")

	var on_stamp := func() -> void:
		if not _in_gameplay:
			return
		audio.play_sfx("stamp")
		SaveManager.trigger_haptic(45)
		if grade == "great" or grade == "partial":
			audio.play_sfx("coin")
			if grade == "great" and _cat_anim != null:
				_cat_anim.celebrate_great_sale()
		else:
			audio.play_sfx("fail")
		_update_hud()
		var anim_grade: String = "partial" if outcome_kind == "side_effect" else grade
		_customer_anim.play_reaction_and_exit(anim_grade, shop_w, on_exit_door)

	var on_done := func() -> void:
		if not _in_gameplay:
			return
		_save_current_game()
		_show_outcome_card(res, earned, rep_delta)

	_hands_anim.play_sell_scroll(grid_rect, grade, on_stamp, on_done)

func _show_outcome_card(res: Dictionary, earned: int, rep_delta: float) -> void:
	var grade: String = String(res["grade"])
	var outcome_kind: String = String(res.get("outcome_kind", grade))
	if outcome_kind == "great":
		_outcome_title.add_theme_color_override("font_color", Color("#1e6e36"))
		_outcome_rewards.add_theme_color_override("font_color", Color("#1e6e36"))
	elif outcome_kind == "side_effect" or grade == "partial":
		_outcome_title.add_theme_color_override("font_color", Color("#8a5414"))
		_outcome_rewards.add_theme_color_override("font_color", Color("#8a5414"))
	else:
		_outcome_title.add_theme_color_override("font_color", Color("#9c221b"))
		_outcome_rewards.add_theme_color_override("font_color", Color("#9c221b"))

	var sp_path: String = String(current_customer.get("sprite", ""))
	if not sp_path.is_empty() and ResourceLoader.exists(sp_path):
		_outcome_portrait.texture = load(sp_path)
	var title_txt: String = String(res["title"])
	if outcome_kind == "side_effect":
		title_txt += " (с побочным эффектом!)"
	_outcome_title.text = title_txt
	_outcome_story.text = String(res["story"])

	var sign_str := "+" if rep_delta >= 0.0 else ""
	_outcome_rewards.text = "+%d зол.   |   %s%.1f в…" % [earned, sign_str, rep_delta]
	var day_done: bool = (customers_served_today >= _get_customers_per_day() or customer_queue.is_empty())
	_outcome_next_btn.text = "Подвести итоги дня" if day_done else "Следующий клиент"
	_outcome_overlay.visible = true

func _on_next_customer_pressed() -> void:
	_outcome_overlay.visible = false
	_is_selling = false
	_test_btn.disabled = false
	_sell_btn.disabled = false
	_clear_grid(false)

	if customers_served_today >= _get_customers_per_day() or customer_queue.is_empty():
		_open_end_of_day_summary()
		return

	audio.play_sfx("paper")
	_hands_anim.play_unroll_parchment(_grid_container.get_global_rect())
	_load_next_customer(true)

func _build_day_rumor() -> String:
	if day == 18:
		return "Всё Тиховодье празднует на площади — говорят, новый мастер остался с нами навсегда!"
	if day_great_count >= 3:
		var great_rumors := [
			"Весь квартал хвалит твои свитки — говорят, даже часовщик Герасим и кукольница Серафима собираются заглянуть!",
			"На переправе Савелий всем рассказывает, что твоя магия работает ровнее башенных часов!",
			"Дуняша уже завела в ратуше отдельную тетрадь под байки о твоих безупречных свитках!",
		]
		return great_rumors[day % great_rumors.size()]
	if day_bad_count >= 2:
		return "Соседи шепчутся, что пара свитков сегодня задымилась... Завтра нужно быть внимательнее!"
	if _shop_atmo != null and _shop_atmo.is_stormy():
		return "Даже в такую грозу в твоей лавке уютно, а рыжий кот сладко грелся под печкой."
	if story_act == StoryCampaign.ACT_ENDLESS:
		var endless_rumors := [
			"Поговаривают, на Шпиле до сих пор гадают, где же пропадает Первый Архимаг — а в Тиховодье только улыбаются.",
			"Пасечник Пахом уверяет, что его пчёлы теперь летают мимо твоей лавки по особому почётному маршруту.",
			"Рыжий кот важно обходит улицу по вечерам — горожане здороваются с ним раньше, чем с бургомистром.",
		]
		return endless_rumors[day % endless_rumors.size()]
	if story_act == StoryCampaign.ACT_3:
		return "В трактире шепчутся о столичной карете на перевале — но всё Тиховодье надеется, что ты останешься здесь."
	if story_act == StoryCampaign.ACT_2:
		return "На площади спорят, что удивительнее: твои хитрые двойные контуры или невозмутимый рыжий кот на прилавке."
	var cozy_rumors := [
		"В лавке рунолога всегда пахнет свечами и тёплым пергаментом.",
		"У переправы говорят, что мягкий свет из твоих окон виден даже сквозь вечерний туман.",
		"Марта хвасталась, что с твоим приездом в переулке стало и теплее, и веселее.",
	]
	return cozy_rumors[day % cozy_rumors.size()]

func _open_end_of_day_summary() -> void:
	var upkeep: int = mini(75, 10 + day * 3)
	gold = maxi(0, gold - upkeep)
	if bool(shop_upgrades.get("cat_glowing_yarn", false)):
		reputation = clampf(reputation + 0.1, 0.5, 5.0)
		day_rep_delta += 0.1
	var net: int = day_gold_earned - upkeep
	var rumor: String = _build_day_rumor()

	_day_summary_pending = true
	_day_summary_upkeep = upkeep
	current_customer = {}
	_customer_served_pending_next = false

	_update_hud()
	_save_current_game()
	_fade_transition(func() -> void:
		_day_summary_modal.show_summary(
			day, day_gold_earned, upkeep, net, day_rep_delta, reputation, rumor,
			StoryCampaign.get_act_short_ru(story_act)
		)
	)

func _on_start_next_day() -> void:
	audio.play_sfx("bell")
	if day == 18 and not bool(story_milestones.get("finale_seen", false)):
		var finale_letter: Dictionary = StoryCampaign.get_finale_letter(story_choices, cat_affinity, town_affinity, reputation)
		_fade_transition(func() -> void:
			_day_summary_modal.visible = false
			_supply_shop_modal.visible = false
			_story_letter_modal.show_letter(finale_letter, "finale")
		)
		return

	var story_night: Dictionary = StoryCampaign.get_story_nocturnal_event(day, story_milestones)
	if not story_night.is_empty():
		_fade_transition(func() -> void:
			_day_summary_modal.visible = false
			_supply_shop_modal.visible = false
			_nocturnal_modal.open_event(story_night, gold, day)
		)
		return

	if NocturnalEvents.should_trigger_event(day):
		var ev: Dictionary = NocturnalEvents.pick_event(seen_night_events)
		_fade_transition(func() -> void:
			_day_summary_modal.visible = false
			_supply_shop_modal.visible = false
			_nocturnal_modal.open_event(ev, gold, day)
		)
	else:
		_begin_next_morning(false)

func _on_nocturnal_event_finished(result: Dictionary) -> void:
	var ev_id: String = String(result.get("event_id", ""))
	if not ev_id.is_empty() and not ev_id.begins_with("story_"):
		if not (ev_id in seen_night_events):
			seen_night_events.append(ev_id)
		if seen_night_events.size() >= NocturnalEvents.get_all_events().size():
			seen_night_events = [ev_id]

	var ch_key: String = String(result.get("story_choice_key", ""))
	var ch_val: String = String(result.get("story_choice_val", ""))
	if not ch_key.is_empty():
		story_choices[ch_key] = ch_val
	var m_key: String = String(result.get("story_milestone", ""))
	if not m_key.is_empty():
		story_milestones[m_key] = true
	cat_affinity = maxi(0, cat_affinity + int(result.get("cat_delta", 0)))
	town_affinity = maxi(0, town_affinity + int(result.get("town_delta", 0)))

	var gd: int = int(result.get("gold_delta", 0))
	var rd: float = float(result.get("rep_delta", 0.0))
	gold = maxi(0, gold + gd)
	reputation = clampf(reputation + rd, 0.5, 5.0)

	night_weather_override = String(result.get("next_weather", ""))
	night_gold_mult_bonus = float(result.get("next_gold_mult", 0.0))
	night_tip_bonus = float(result.get("next_tip_bonus", 0.0))
	night_buff_note = String(result.get("buff_summary", ""))

	var ev_title: String = String(result.get("outcome_title", result.get("event_title", "Ночное событие")))
	var ev_story: String = String(result.get("outcome_story", ""))
	if not ev_story.is_empty():
		feedback_log.append({
			"title": "Ночь %d · %s" % [day, ev_title],
			"story": ev_story,
		})

	audio.play_sfx("paper")
	_begin_next_morning(true)

func _begin_next_morning(keep_night_buffs: bool) -> void:
	var morning_letters: Array[Dictionary] = NarrativeSystems.generate_morning_letters(today_sales_records)
	var next_day_num: int = day + 1
	var story_letter_slip: Dictionary = StoryCampaign.get_story_morning_letter(next_day_num, story_milestones)
	if not story_letter_slip.is_empty():
		morning_letters.push_front(story_letter_slip)

	_fade_transition(func() -> void:
		_day_summary_modal.visible = false
		_supply_shop_modal.visible = false
		if _nocturnal_modal != null:
			_nocturnal_modal.visible = false
		if not keep_night_buffs:
			night_weather_override = ""
			night_gold_mult_bonus = 0.0
			night_tip_bonus = 0.0
			night_buff_note = ""
		last_day_customer_ids = today_customer_ids.duplicate()
		today_customer_ids.clear()
		today_sales_records.clear()
		var prev_act: int = story_act
		day += 1
		story_act = StoryCampaign.get_act_for_day(day)
		_cat_petted_today = false
		cat_daily_bonus_claimed = false
		_day_summary_pending = false
		_day_summary_upkeep = 0
		_customer_served_pending_next = false
		current_customer = {}
		active_town_event = NarrativeSystems.pick_town_event(day)
		customers_served_today = 0
		day_gold_earned = 0
		day_rep_delta = 0.0
		day_great_count = 0
		day_bad_count = 0
		_apply_shop_upgrades()
		_refill_day_queue()
		_update_hud()
		_save_current_game()
		_clear_grid(false)
		_hands_anim.play_unroll_parchment(_grid_container.get_global_rect())
		_load_next_customer(true)

		var act_changed_story: bool = (story_act != prev_act) and (story_act == StoryCampaign.ACT_2 or story_act == StoryCampaign.ACT_3)
		if act_changed_story and _story_letter_modal != null:
			_pending_morning_letters = morning_letters
			var act_letter: Dictionary = StoryCampaign.get_act_transition_letter(story_act)
			_story_letter_modal.show_letter(act_letter, "act_transition")
		elif not morning_letters.is_empty() and _morning_letters_modal != null:
			_morning_letters_modal.show_letters(day, morning_letters)
		elif not night_buff_note.is_empty():
			_show_toast("✦ Ночной знак: " + night_buff_note, UITheme.COL_GOLD)
	)

func _start_onboarding_tutorial() -> void:
	if _tutorial_overlay == null or tutorial_completed:
		return
	var targets := {
		"bubble": _bubble_wrap,
		"tray": _tray_scroll,
		"grid": _grid_container,
		"tags": _tags_panel,
		"test_btn": _test_btn,
		"sell_btn": _sell_btn,
	}
	_tutorial_overlay.start_tutorial(targets)

func _on_story_letter_dismissed(tag: String) -> void:
	audio.play_sfx("paper")
	SaveManager.trigger_haptic(20)
	if tag == "intro":
		story_intro_seen = true
		_save_current_game()
		_hands_anim.play_unroll_parchment(_grid_container.get_global_rect())
		_load_next_customer(true)
		if not tutorial_completed:
			var ttw := create_tween()
			ttw.tween_interval(0.75)
			ttw.tween_callback(func() -> void:
				if _in_gameplay and not tutorial_completed:
					_start_onboarding_tutorial()
			)
	elif tag == "act_transition":
		if not _pending_morning_letters.is_empty() and _morning_letters_modal != null:
			var letters_copy: Array[Dictionary] = _pending_morning_letters.duplicate()
			_pending_morning_letters.clear()
			_morning_letters_modal.show_letters(day, letters_copy)
		elif not night_buff_note.is_empty():
			_show_toast("✦ Ночной знак: " + night_buff_note, UITheme.COL_GOLD)
	elif tag == "finale":
		story_milestones["finale_seen"] = true
		story_act = StoryCampaign.ACT_ENDLESS
		gold += 100
		audio.play_sfx("coin")
		feedback_log.append({
			"title": "Финал · Дом на краю империи",
			"story": "Побег со Шпиля завершён! Тиховодье подарило тебе +100 зол., а впереди — вольная бесконечная жизнь.",
		})
		_update_hud()
		_save_current_game()
		_begin_next_morning(false)

func _on_morning_letters_claimed(total_gold: int, total_rep: float) -> void:
	if total_gold > 0:
		gold += total_gold
		audio.play_sfx("coin")
	else:
		audio.play_sfx("paper")
	if total_rep != 0.0:
		reputation = clampf(reputation + total_rep, 0.5, 5.0)
	SaveManager.trigger_haptic(20)
	_update_hud()
	_save_current_game()
	if not night_buff_note.is_empty():
		_show_toast("✦ Ночной знак: " + night_buff_note, UITheme.COL_GOLD)
	elif not active_town_event.is_empty():
		_show_toast("%s %s — %s" % [String(active_town_event["icon"]), String(active_town_event["title"]), String(active_town_event["short"])], UITheme.COL_GOLD)

func _load_next_customer(play_entrance_anim: bool) -> void:
	if customer_queue.is_empty():
		return
	current_customer = customer_queue.pop_front()
	_customer_served_pending_next = false
	_hint_used_for_customer = false
	_set_deal_mode(NarrativeSystems.DEAL_NORMAL, false)

	var char_id: String = String(current_customer.get("id", ""))
	var aff: int = int(customer_affinity.get(char_id, 0))
	var hist: Dictionary = customer_history.get(char_id, {})
	var prefix: String = NarrativeSystems.get_returning_dialogue_prefix(char_id, hist, aff)

	_customer_name_lbl.text = String(current_customer.get("name", "Горожанин"))
	_customer_role_lbl.text = "— " + String(current_customer.get("role", ""))
	if _customer_affinity_lbl != null:
		_customer_affinity_lbl.text = NarrativeSystems.get_affinity_badge_ru(aff)
	_speech_full_text = "«" + prefix + String(current_customer.get("request", "")) + "»"
	var base_fs: int = 16 if is_touch else 15
	if _speech_full_text.length() > 260:
		base_fs = 13
	elif _speech_full_text.length() > 195:
		base_fs = 14
	UITheme.set_font_size(_speech_lbl, base_fs)
	_speech_lbl.text = _speech_full_text
	_speech_visible_chars = 0.0
	_speech_lbl.visible_characters = 0
	var sp_parent := _speech_lbl.get_parent()
	if sp_parent is ScrollContainer:
		(sp_parent as ScrollContainer).scroll_vertical = 0

	var shop_w: float = maxf(_shop_panel.size.x, 720.0)
	if play_entrance_anim:
		audio.play_sfx("bell")
		SaveManager.trigger_haptic(20)
		_shop_world.play_door_open_close(_shop_atmo.is_stormy())
		if _shop_decor != null:
			_shop_decor.trigger_breeze_gust()
		_bubble_wrap.modulate.a = 0.0
		_customer_anim.play_entrance(current_customer, shop_w, func() -> void:
			if not _in_gameplay or not is_instance_valid(_bubble_wrap):
				return
			var btw := create_tween()
			btw.tween_property(_bubble_wrap, "modulate:a", 1.0, 0.22)
		)
	else:
		_customer_anim.set_customer(current_customer)
		_bubble_wrap.modulate.a = 1.0

func _update_hud() -> void:
	if _rep_lbl != null:
		_rep_lbl.text = "%.1f / 5.0" % reputation
	if _gold_lbl != null:
		_gold_lbl.text = "%d" % gold
	if _day_lbl != null:
		_day_lbl.text = "День %d" % day
	if _town_event_btn != null and not active_town_event.is_empty():
		_town_event_btn.text = "%s %s" % [String(active_town_event["icon"]), String(active_town_event.get("badge", active_town_event["title"]))]
	if _shop_atmo != null:
		var ev_weather: String = String(active_town_event.get("weather_hint", ""))
		if not night_weather_override.is_empty():
			_shop_atmo.set_weather(night_weather_override)
		elif not ev_weather.is_empty():
			_shop_atmo.set_weather(ev_weather)
		else:
			_shop_atmo.set_day_phase(day)
		var total_c: int = _get_customers_per_day()
		var tod: String = ShopAtmosphere.TIME_DAY
		if _day_summary_pending or (_nocturnal_modal != null and _nocturnal_modal.visible):
			tod = ShopAtmosphere.TIME_NIGHT
		elif customers_served_today >= maxi(1, total_c - 1):
			tod = ShopAtmosphere.TIME_NIGHT
		elif customers_served_today >= maxi(1, total_c - 2):
			tod = ShopAtmosphere.TIME_EVENING
		_shop_atmo.set_time_of_day(tod)
