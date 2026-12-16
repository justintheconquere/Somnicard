extends ColorRect
## A draft editor: controls never mutate the running game until Apply is pressed.
signal applied(values: Dictionary)
signal cancelled
const UI = preload("res://scripts/ui/style.gd")
const TouchScroll = preload("res://scripts/ui/touch_scroll.gd")
const OpponentEditor = preload("res://scripts/ui/opponent_editor.gd")
const DataPage = preload("res://scripts/ui/data_settings.gd")
const Segmented = preload("res://scripts/ui/segmented.gd")
var evidence_page
const CATEGORIES = ["Table & Controls", "Appearance & Sound", "Coach & Teaching", "Computer Opponents", "Data & Backup"]
var index_page: VBoxContainer
var heading: Label
var context: Label
var back_button: Button
var reset_button: Button
var data_page
var current_page: int = -1
var opponent_editor
var player_count: int = 2
var controls: Dictionary = {}
var pages: Array = []
var tabs: Array = []
var apply_button: Button
var cancel_button: Button
var summary: Label
var initial: Dictionary = {}
var panel: PanelContainer
var rows: Array = []
var scroll: ScrollContainer
var portrait: bool = false
var keyboard_inset: float = 0.0
var keyboard_focus: Control
const DEFAULTS = preload("res://scripts/ui/preferences.gd").DEFAULTS

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color(0.025, 0.04, 0.065, 0.96)
	panel = UI.panel(UI.PANEL, 22, 24)
	add_child(panel)
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	panel.add_child(column)
	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	column.add_child(header)
	back_button = UI.outline("‹ Back", back_action)
	header.add_child(back_button)
	heading = UI.label("Settings", 28, UI.GOLD)
	header.add_child(heading)
	context = UI.label("Applies to all practice tables on this device", 17, UI.MUTED)
	context.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(context)
	scroll = TouchScroll.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	index_page = VBoxContainer.new()
	index_page.add_theme_constant_override("separation", 12)
	body.add_child(index_page)
	var descriptions = ["Action timing, fast-fold after folding, all-in confirm", "Theme, BB unit, suits, animations, sounds, and battery saver", "Floating coach, hint timing, and review teaching", "Default difficulty, each opponent, and local benchmarks", "Import and export hands and learning records"]
	for i in range(CATEGORIES.size()):
		var tab = UI.entry(CATEGORIES[i], descriptions[i], func():
			if scroll.can_activate(): _select_page(i), ["settings-table", "settings-look", "settings-coach", "settings-opponents", "settings-data"][i])
		index_page.add_child(tab)
		tabs.append(tab)
	for i in range(CATEGORIES.size()):
		var page = VBoxContainer.new()
		page.add_theme_constant_override("separation", 10)
		page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		body.add_child(page)
		pages.append(page)
	_add_option(0, "speed", "Pace", "Changes only the delay between computer actions, not decision difficulty.", ["Slow", "Standard", "Fast"])
	_add_toggle(0, "fast_fold", "Fast-fold after folding", "Speeds up the remaining computer actions after you fold.")
	_add_toggle(0, "sidebar", "Show commentary and action log", "Open commentary and the action log from 'More'.")
	# Retain the legacy preference for compatibility, but remove its obsolete switch.
	controls.sidebar.get_parent().get_parent().hide()
	var more_note = UI.label("Commentary and action log: open them from 'More' on the table.", 18, UI.MUTED)
	more_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pages[0].add_child(more_note)
	_add_toggle(0, "confirm_all_in", "Confirm all-in", "Applies to the all-in button, calling all-in, and raising all-in.")
	var note = UI.label("Starting a new table always asks for confirmation.\nCancelling a table change keeps your chips and starting player count; hand history is kept.\n\nEsc / Android Back: go back one level.\nSwitch to background: the hand pauses; resume manually when you return.", 19, UI.MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pages[0].add_child(note)
	_add_option(1, "text_size", "Display size", "Text and buttons scale together; the layout stays the same.", ["Small", "Standard", "Large"])
	_add_option(1, "felt", "Table theme", "Keeps cards and chips clearly contrasted.", ["Classic green", "Midnight blue"])
	_add_option(1, "bb", "Chip display unit", "1 BB = 10 chips; input and review switch together.", ["Chips", "Big blinds (BB)"])
	_add_toggle(1, "four_color", "Four-color suits", "Spades black, hearts red, diamonds blue, clubs green.")
	_add_toggle(1, "motion", "Table animations", "Dealing, chip, and result animations; when off, results show at once. Off in Battery Saver.")
	_add_option(1, "sound", "Table sounds", "Short cues for dealing, chips, your turn, and settlement; no background music.", ["Muted", "Soft", "Standard"])
	_add_toggle(1, "haptics", "Vibrate on my turn", "Only on phones with vibration support; no cue in background or while paused.")
	_add_option(1, "performance", "Frame rate", "Battery Saver caps at 30 fps; Standard allows up to 60 fps. Rules and computer difficulty do not change.", ["Standard · 60 fps", "Battery Saver · 30 fps"])
	_add_toggle(2, "live_teaching", "Show table coach", "Shows the floating avatar; tap it to see advice on the table. Turn off to hide the avatar.")
	_add_toggle(2, "coach_after", "Act first, then coach", "Pauses after your action and explains your decision; advice is not shown in advance.")
	_add_toggle(2, "coach_auto", "Auto hint on my turn", "When off, analysis runs only after you tap the avatar; advice is not revealed automatically.")
	_add_option(2, "coach_detail", "Hint detail", "Brief mode gives the action and key reasons first; Detailed shows the full reasoning.", ["Brief", "Detailed"])
	_add_option(2, "coach_side", "Floating avatar position", "Placed at the lower left or right of the table, away from your cards and bet buttons.", ["Left", "Right"])
	_add_toggle(2, "review_teaching", "Teaching in review", "Shows analysis entry points at your past decision points. When off, you can still replay and see actions and settlement.")
	var scope_note = UI.label("Table coach and review teaching are saved separately, and review teaching can be toggled on the review page. How advice is computed and how far to trust it: see 'Help → Coach & Review'.", 18, UI.MUTED)
	scope_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pages[2].add_child(scope_note)
	_add_option(3, "difficulty", "Default computer difficulty", "Seats that follow the default update with it; seats with their own difficulty keep their setting. Configure each seat below.", ["Beginner", "Standard", "Advanced"])
	opponent_editor = OpponentEditor.new()
	pages[3].add_child(opponent_editor)
	opponent_editor.changed.connect(_changed)
	controls.difficulty.item_selected.connect(func(index): opponent_editor.default_level = index; opponent_editor._render())
	evidence_page = preload("res://scripts/ui/arena_evidence.gd").new()
	pages[3].add_child(evidence_page)
	data_page = DataPage.new()
	pages[4].add_child(data_page)
	summary = UI.caption("")
	column.add_child(summary)
	var footer = HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	column.add_child(footer)
	reset_button = UI.button("Restore all defaults", func(): _fill(DEFAULTS); _changed())
	index_page.add_child(reset_button)
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	cancel_button = UI.outline("Cancel", cancel)
	footer.add_child(cancel_button)
	apply_button = UI.button("Save settings", func(): applied.emit(values()), UI.GREEN)
	apply_button.custom_minimum_size.x = 180
	footer.add_child(apply_button)
	_select_page(-1)
	resized.connect(_layout)
	_layout()
	hide()

func _add_row(page: int, title: String, hint: String) -> BoxContainer:
	var panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UI.surface(UI.CARD, 14, 14))
	pages[page].add_child(panel)
	var row = BoxContainer.new()
	rows.append(row)
	row.add_theme_constant_override("separation", 12)
	panel.add_child(row)
	var labels = VBoxContainer.new()
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(labels)
	labels.add_child(UI.label(title, UI.SIZE_BODY + 1, UI.TEXT))
	labels.add_child(UI.caption(hint))
	return row

func _add_option(page: int, key: String, title: String, hint: String, choices: Array) -> void:
	var row = _add_row(page, title, hint)
	# Two or three short choices are shown side by side instead of behind a popup.
	var picker = Segmented.new()
	for choice in choices: picker.add_item(choice)
	picker.custom_minimum_size = Vector2(170, 48)
	picker.item_selected.connect(func(_value): _changed())
	row.add_child(picker)
	controls[key] = picker

func _add_toggle(page: int, key: String, title: String, hint: String) -> void:
	var row = _add_row(page, title, hint)
	# A switch sits beside its text even in portrait, so this row never stacks.
	rows.erase(row)
	var toggle = CheckButton.new()
	toggle.custom_minimum_size = Vector2(72, 48)
	toggle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	toggle.add_theme_icon_override("checked", UI.switch_icon(true))
	toggle.add_theme_icon_override("unchecked", UI.switch_icon(false))
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		toggle.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	UI._focus(toggle)
	toggle.toggled.connect(func(_value): _style_toggle(toggle); _changed())
	row.add_child(toggle)
	controls[key] = toggle

func _style_toggle(toggle: Button) -> void:
	toggle.tooltip_text = "On" if toggle.button_pressed else "Off"

func _select_page(index: int) -> void:
	current_page = index
	if scroll != null: scroll.reset_scroll()
	index_page.visible = index < 0
	for i in range(pages.size()): pages[i].visible = i == index
	heading.text = "Settings" if index < 0 else CATEGORIES[index]
	back_button.text = "‹ Back" if index < 0 else "‹ Categories"
	if is_visible_in_tree(): back_button.grab_focus()

func back_action() -> void:
	if data_page.dialog.visible:
		data_page.dialog.hide()
	elif current_page >= 0:
		_select_page(-1)
		back_button.grab_focus()
	else: cancel()

func open(current: Dictionary) -> void:
	_fill(current)
	initial = values().duplicate(true)
	_select_page(-1)
	_changed()
	show()
	_layout.call_deferred()
	cancel_button.grab_focus()

func _fill(data: Dictionary) -> void:
	opponent_editor.seat_names = preload("res://scripts/poker/player_names.gd").normalize(data.get("seat_names", []))
	opponent_editor.fill(data.get("opponents", []), player_count, int(data.get("difficulty", 1)))
	for key in controls:
		var control = controls[key]
		if control is Segmented: control.select(int(data.get(key, DEFAULTS[key])))
		else:
			control.set_pressed_no_signal(bool(data.get(key, DEFAULTS[key])))
			_style_toggle(control)

func values() -> Dictionary:
	var out: Dictionary = {}
	for key in controls:
		var control = controls[key]
		out[key] = control.selected if control is Segmented else control.button_pressed
	out["opponents"] = opponent_editor.profiles.duplicate(true)
	out["seat_names"] = opponent_editor.seat_names.duplicate()
	out.bb = bool(out.bb)
	return out

func _changed() -> void:
	if apply_button == null: return
	var dirty = values() != initial
	summary.text = "Unsaved changes · Cancel discards them" if dirty else "No unsaved changes"
	apply_button.disabled = not dirty
	cancel_button.text = "Discard changes" if dirty else "Back"

func cancel() -> void:
	hide()
	cancelled.emit()


func set_portrait(value: bool) -> void:
	portrait = value
	for row in rows: row.vertical = portrait
	_layout()

func _layout(inset: float = -1.0) -> void:
	if panel == null: return
	if inset < 0: inset = _keyboard_inset()
	keyboard_inset = inset
	var available = Vector2(size.x, maxf(300, size.y - inset))
	panel.size = available - Vector2(24, 24) if portrait else Vector2(920, minf(760, available.y - 24))
	panel.position = (available - panel.size) / 2

func _keyboard_inset() -> float:
	if not OS.has_feature("mobile"): return 0.0
	# The safe-area panel is shorter than the viewport; use the viewport scale.
	return DisplayServer.virtual_keyboard_get_height() * get_viewport().get_visible_rect().size.y / maxf(1, get_window().size.y)

func _reveal_editor(editor: Control) -> void:
	if is_instance_valid(editor) and scroll.is_ancestor_of(editor): scroll.ensure_control_visible(editor)

func _process(_delta: float) -> void:
	if not visible or not OS.has_feature("mobile"): return
	var inset = _keyboard_inset()
	var changed_height = absf(inset - keyboard_inset) > 1
	if changed_height: _layout(inset)
	var focused = get_viewport().gui_get_focus_owner()
	if inset > 0 and (focused is LineEdit or focused is TextEdit):
		if changed_height or focused != keyboard_focus: _reveal_editor.call_deferred(focused)
		keyboard_focus = focused
	else: keyboard_focus = null
