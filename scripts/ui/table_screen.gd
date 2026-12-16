extends Node
var host
const UI = preload("res://scripts/ui/style.gd")
const UnitSwitch = preload("res://scripts/ui/unit_switch.gd")
const TableView = preload("res://scripts/ui/table_view.gd")
const TouchScroll = preload("res://scripts/ui/touch_scroll.gd")
const Sheet = preload("res://scripts/ui/sheet.gd")
const Segmented = preload("res://scripts/ui/segmented.gd")
const Avatar = preload("res://scripts/ui/seat_avatar.gd")
var table_view
var header: Label
var turn_label: Label
var explanation: Label
var log_view: RichTextLabel
var sidebar: PanelContainer
var pause_button: Button
var fold_button: Button
var call_button: Button
var raise_button: Button
var all_in_button: Button
var next_button: Button
var amount_input: SpinBox
var unit_picker
var amount_slider: HSlider
var amount_note: Label
var minus_button: Button
var plus_button: Button
var quick_buttons: Array = []
var sizing_row: HBoxContainer
var quick_row: GridContainer
var speed_picker: OptionButton
var fast_fold: CheckBox
var lobby: ColorRect
var count_picker
var depth_picker
var opponent_grid: GridContainer
var lobby_note: Label
var start_button: Button
var cancel_button: Button
var preset_buttons: Dictionary = {}
var advice_button: Button
var review_hand_button: Button
var safe_root: Control
var margin: MarginContainer
var top: HBoxContainer
var subhead: HBoxContainer
var brand: VBoxContainer
var mark: Control
var dock: PanelContainer
var controls: VBoxContainer
var actions: HBoxContainer
var more_button: Button
var bet_open_button: Button
var bet_sheet
var menu_sheet
var info_sheet
var info_opponent_button: Button
var info_text: RichTextLabel
var sheet_units: OptionButton
var lobby_panel: PanelContainer
var lobby_scroll: ScrollContainer
var lobby_shell: BoxContainer
var lobby_welcome: VBoxContainer
var lobby_art: Control
var lobby_column: VBoxContainer
var lobby_extras: BoxContainer
var lobby_buttons: BoxContainer

func build_table() -> void:
	safe_root = Control.new()
	safe_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.add_child(safe_root)
	margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + edge, 20)
	safe_root.add_child(margin)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	margin.add_child(layout)
	top = row(12)
	layout.add_child(top)
	mark = TextureRect.new()
	mark.texture = load("res://assets/logo-mark.svg")
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.custom_minimum_size = Vector2(42, 42)
	top.add_child(mark)
	brand = VBoxContainer.new()
	var wordmark = TextureRect.new()
	wordmark.texture = load("res://assets/wordmark.svg")
	wordmark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wordmark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wordmark.custom_minimum_size = Vector2(20 * wordmark.texture.get_width() / float(wordmark.texture.get_height()), 20)
	brand.add_child(wordmark)
	brand.add_child(UI.label("Focus on every decision", 13, UI.MUTED))
	top.add_child(brand)
	header = UI.label("Texas Hold'em Practice Room", 20, UI.TEXT)
	header.clip_text = true
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(header)
	unit_picker = UnitSwitch.new()
	unit_picker.select(1 if host.prefs.use_bb else 0)
	unit_picker.custom_minimum_size = Vector2(110, 48)
	unit_picker.tooltip_text = "Switch the display unit for the table and bet input; actual chips stay the same"
	unit_picker.item_selected.connect(host._unit_changed)
	top.add_child(unit_picker)
	pause_button = UI.icon_button("pause", "Pause", host._toggle_pause, UI.BUTTON_M)
	top.add_child(pause_button)
	speed_picker = OptionButton.new()
	speed_picker.custom_minimum_size = Vector2(112, 48)
	for text in ["Slow", "Standard", "Fast"]: speed_picker.add_item(text)
	speed_picker.select(host.prefs.speed_index)
	speed_picker.item_selected.connect(host._speed_changed)
	host.add_child(speed_picker)
	speed_picker.hide()
	advice_button = UI.button("Coach", host._open_advice, UI.GREEN)
	top.add_child(advice_button)
	more_button = UI.icon_button("more", "More", host._open_menu, UI.BUTTON_M)
	top.add_child(more_button)
	subhead = row(12)
	layout.add_child(subhead)
	var content = row(16)
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(content)
	var main := VBoxContainer.new()
	main.add_theme_constant_override("separation", 10)
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(main)
	table_view = TableView.new()
	table_view.effects = true
	table_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_child(table_view)
	table_view.set_preferences(host.prefs.felt_theme, host.prefs.four_color, host.prefs.motion and host.prefs.performance_mode == 0)
	dock = UI.panel(Color("10252d"), 16, 14)
	main.add_child(dock)
	controls = VBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	dock.add_child(controls)
	turn_label = UI.label("Choose a table and start playing", 20, UI.GOLD)
	turn_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls.add_child(turn_label)
	# One large editable amount between −1 BB and +1 BB; tapping it opens the digit pad.
	sizing_row = row(10)
	controls.add_child(sizing_row)
	minus_button = UI.button("−", host.bet.adjust_bb.bind(-1), Color("1d343e"), 64)
	plus_button = UI.button("+", host.bet.adjust_bb.bind(1), Color("1d343e"), 64)
	for button in [minus_button, plus_button]:
		button.custom_minimum_size.x = 64
		button.add_theme_font_size_override("font_size", 30)
	minus_button.tooltip_text = "Decrease 1 BB"
	plus_button.tooltip_text = "Increase 1 BB"
	sizing_row.add_child(minus_button)
	amount_input = SpinBox.new()
	amount_input.custom_minimum_size = Vector2(134, 64)
	amount_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	amount_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	amount_input.value_changed.connect(host.bet.amount_changed)
	# The ± buttons and slider replace the tiny desktop spin arrows.
	var blank = ImageTexture.create_from_image(Image.create(1, 1, false, Image.FORMAT_RGBA8))
	for icon_name in ["updown", "up", "up_hover", "up_pressed", "up_disabled", "down", "down_hover", "down_pressed", "down_disabled"]:
		amount_input.add_theme_icon_override(icon_name, blank)
	var field: LineEdit = amount_input.get_line_edit()
	field.add_theme_font_size_override("font_size", 30)
	field.add_theme_color_override("font_color", UI.GOLD)
	sizing_row.add_child(amount_input)
	sizing_row.add_child(plus_button)
	amount_slider = HSlider.new()
	amount_slider.custom_minimum_size = Vector2(110, 52)
	amount_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	amount_slider.value_changed.connect(func(value): host.bet.set_target(int(value)))
	controls.add_child(amount_slider)
	amount_note = UI.label("", UI.SIZE_CAPTION + 1, UI.MUTED, true)
	amount_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls.add_child(amount_note)
	quick_row = GridContainer.new()
	quick_row.columns = 4
	quick_row.add_theme_constant_override("h_separation", 8)
	quick_row.add_theme_constant_override("v_separation", 8)
	controls.add_child(quick_row)
	# Indices are stable: 0 minimum, 1–4 preflop BB sizes, 5–8 pot fractions.
	add_quick("Min", host.bet.quick_minimum)
	for bb in [2.0, 2.5, 3.0, 4.0]:
		add_quick(("%.1f" % bb).trim_suffix(".0") + " BB", host.bet.quick_bb.bind(bb))
	for pair in [["⅓ pot", 1.0 / 3.0], ["½ pot", 0.5], ["Pot", 1.0], ["⅔ pot", 2.0 / 3.0]]:
		add_quick(pair[0], host.bet.quick_pot.bind(pair[1]))
	quick_row.move_child(quick_buttons[8], quick_buttons[7].get_index())
	actions = row(10)
	controls.add_child(actions)
	fold_button = UI.outline("Fold", func(): host._human_action("fold"), 56)
	call_button = UI.button("Check", func(): host._human_action("check_call"), UI.ACTION_CALL, 56)
	raise_button = UI.button("Raise", host._submit_raise, UI.ACTION_RAISE, 56)
	all_in_button = UI.button("All-in", host._submit_all_in, UI.ACTION_ALL_IN, 56)
	next_button = UI.button("Next hand", host._next_hand, UI.GREEN, 56)
	review_hand_button = UI.secondary("Review hand", host._review_current_hand, 56)
	for button in [fold_button, call_button, raise_button, all_in_button, next_button, review_hand_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(button)
	bet_open_button = UI.button("Raise…", host._open_bet, UI.ACTION_RAISE, 60)
	bet_open_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(bet_open_button)
	bet_open_button.hide()
	fold_button.tooltip_text = "Fold (key F)"
	call_button.tooltip_text = "Check or call (Space)"
	raise_button.tooltip_text = "Commit the target total selected above; press R to focus the amount field"
	sidebar = UI.panel(Color("102027"), 16, 16)
	sidebar.custom_minimum_size.x = 276
	content.add_child(sidebar)
	sidebar.hide()
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 12)
	sidebar.add_child(side)
	side.add_child(UI.label("Hand commentary", 21, UI.GOLD))
	explanation = UI.label("", 17)
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.custom_minimum_size = Vector2(244, 158)
	side.add_child(explanation)
	side.add_child(HSeparator.new())
	side.add_child(UI.label("Hand log", 19, UI.MUTED))
	log_view = RichTextLabel.new()
	log_view.scroll_following = true
	log_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_view.add_theme_font_size_override("normal_font_size", 16)
	log_view.add_theme_color_override("default_color", UI.TEXT)
	side.add_child(log_view)
	fast_fold = CheckBox.new()
	fast_fold.text = "Fast-fold computer actions after I fold"
	fast_fold.button_pressed = host.prefs.fast_fold_enabled
	side.add_child(fast_fold)
	fast_fold.hide()
	side.add_child(UI.label("D dealer · SB small blind · BB big blind\nVirtual chips · Offline computer play", 14, UI.MUTED))

func build_lobby() -> void:
	lobby = ColorRect.new()
	lobby.color = Color("0b1920")
	lobby.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	safe_root.add_child(lobby)
	lobby_panel = UI.panel(UI.PANEL, 22, 20)
	var inset = MarginContainer.new()
	inset.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]: inset.add_theme_constant_override("margin_" + edge, 12)
	lobby.add_child(inset)
	inset.add_child(lobby_panel)
	var outer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", 18)
	lobby_panel.add_child(outer)
	var head = row(12)
	outer.add_child(head)
	cancel_button = UI.outline("‹ Back", host._close_lobby)
	head.add_child(cancel_button)
	head.add_child(UI.label("New Table", 28, UI.GOLD))
	lobby_scroll = TouchScroll.new()
	lobby_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(lobby_scroll)
	lobby_shell = VBoxContainer.new()
	lobby_shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lobby_shell.add_theme_constant_override("separation", 18)
	lobby_scroll.add_child(lobby_shell)
	lobby_welcome = VBoxContainer.new()
	lobby_shell.add_child(lobby_welcome)
	lobby_welcome.add_child(UI.heading("01  Players"))
	lobby_welcome.add_child(UI.caption("Includes you. 2 players is heads-up; 6 players is a common short-handed table."))
	var col = VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	lobby_column = col
	lobby_shell.add_child(col)
	# Every count from 2 to 6 in one row; heads-up and six-max keep their own handles.
	count_picker = Segmented.new()
	for count in range(2, 7): count_picker.add_item("%d" % count)
	count_picker.item_selected.connect(func(index): host._select_count(index + 2))
	col.add_child(count_picker)
	for count in [2, 6]: preset_buttons[count] = count_picker.buttons[count - 2]
	col.add_child(UI.heading("02  Starting stacks"))
	depth_picker = Segmented.new()
	for bb in host.Table.DEPTHS: depth_picker.add_item("%d BB" % bb)
	depth_picker.select(host.Table.DEPTHS.find(host.starting_bb))
	depth_picker.item_selected.connect(func(_i): host._update_table_summary())
	col.add_child(depth_picker)
	col.add_child(UI.caption("15 BB practices short-stack all-in or fold; deeper stacks mean more postflop decisions."))
	col.add_child(UI.heading("03  Computer opponents"))
	lobby_extras = VBoxContainer.new()
	lobby_extras.add_theme_constant_override("separation", 8)
	col.add_child(lobby_extras)
	opponent_grid = GridContainer.new()
	opponent_grid.columns = 5
	opponent_grid.add_theme_constant_override("h_separation", 8)
	opponent_grid.add_theme_constant_override("v_separation", 8)
	lobby_extras.add_child(opponent_grid)
	var configure = UI.link("Set difficulty and style per seat ›", host._open_opponents)
	configure.alignment = HORIZONTAL_ALIGNMENT_LEFT
	lobby_extras.add_child(configure)
	lobby_note = UI.caption("")
	lobby_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outer.add_child(lobby_note)
	lobby_buttons = VBoxContainer.new()
	outer.add_child(lobby_buttons)
	start_button = UI.button("Start game", host._commit_table, UI.GREEN, 64)
	lobby_buttons.add_child(start_button)
	host._select_count(host.selected_count)
	lobby.hide()

## The opponents who will sit at the table: portrait, name and their current level.
func update_lobby_opponents(count: int) -> void:
	if opponent_grid == null: return
	UI.clear(opponent_grid)
	var names = host.Names.normalize(host.seat_names)
	for id in range(1, count):
		var p = host.Profiles.resolve(host.opponent_profiles, id, host.difficulty)
		var cell = UI.button(names[id - 1], host._open_opponents.bind(id), UI.CARD, 104)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.clip_text = true
		cell.tooltip_text = "%s · %s · %s" % [names[id - 1], host.Profiles.LEVELS[p.difficulty], host.Profiles.STYLES[p.aggression]]
		for color in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: cell.add_theme_color_override(color, Color.TRANSPARENT)
		var column = VBoxContainer.new()
		column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		column.alignment = BoxContainer.ALIGNMENT_CENTER
		column.add_theme_constant_override("separation", 2)
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(column)
		var avatar = Avatar.new()
		avatar.custom_minimum_size = Vector2(44, 44)
		avatar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		avatar.setup(id, names[id - 1])
		column.add_child(avatar)
		for line in [[names[id - 1], UI.SIZE_CAPTION + 1, UI.TEXT], [host.Profiles.LEVELS[p.difficulty], UI.SIZE_CAPTION - 2, UI.MUTED]]:
			var label = UI.label(line[0], line[1], line[2], true)
			label.clip_text = true
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			column.add_child(label)
		opponent_grid.add_child(cell)

func build_sheets() -> void:
	bet_sheet = Sheet.new()
	bet_sheet.preferred_height = 500
	safe_root.add_child(bet_sheet)
	bet_sheet.closed.connect(host._close_sheet)
	sheet_units = OptionButton.new()
	sheet_units.add_item("Chips")
	sheet_units.add_item("Big blinds (BB)")
	sheet_units.select(1 if host.prefs.use_bb else 0)
	sheet_units.custom_minimum_size.y = 48
	sheet_units.item_selected.connect(host._unit_changed)
	bet_sheet.content.add_child(sheet_units)
	sheet_units.hide()
	var hint = UI.caption("'Raise to' is your total for this round. Pick an amount, then confirm with the button below.")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bet_sheet.content.add_child(hint)
	menu_sheet = Sheet.new()
	safe_root.add_child(menu_sheet)
	menu_sheet.closed.connect(host._close_sheet)
	menu_sheet.content.add_theme_constant_override("separation", 8)
	for item in [["Table settings", "settings-table", host._open_settings], ["New table", "topic-preflop", host._open_lobby], ["Hand history & review", "review", host._open_history], ["Training Room", "train", host._open_training], ["How to play", "help", host._open_help], ["This hand's action log", "lesson", host._toggle_sidebar], ["Back to Home · keep table", "home", host._open_home]]:
		var entry = UI.entry(item[0], "", func(): menu_sheet.close(); item[2].call(), item[1])
		entry.base_height = 62
		menu_sheet.content.add_child(entry)
	# The display unit is a table preference, not a per-hand control, so it lives here.
	var unit_caption = UI.label("Amount display", UI.SIZE_BODY, UI.MUTED)
	unit_caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	unit_caption.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu_sheet.footer.add_child(unit_caption)
	unit_picker.reparent(menu_sheet.footer)
	menu_sheet.preferred_height = 700
	info_sheet = Sheet.new()
	info_sheet.touch_scroll = true
	safe_root.add_child(info_sheet)
	info_sheet.closed.connect(host._close_sheet)
	info_text = RichTextLabel.new()
	info_text.fit_content = true
	info_text.add_theme_color_override("default_color", UI.TEXT)
	info_text.add_theme_font_size_override("normal_font_size", 22)
	info_sheet.content.add_child(info_text)
	# The sheet is reused for seat details and action records. Keep one action,
	# and update its target on each opening instead of accumulating callbacks.
	info_opponent_button = UI.button("Configure this opponent", func():
		if info_sheet.visible and host.game != null and host.info_opponent_id > 0 and host.info_opponent_id < host.game.seats.size():
			host._open_opponents(host.info_opponent_id), UI.GREEN)
	info_sheet.content.add_child(info_opponent_button)
	info_opponent_button.hide()
	table_view.seat_selected.connect(host._seat_details)
	# Confirmation remains above every sheet, including nested all-in prompts.
	safe_root.move_child(host.confirmation, -1)

func row(separation: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", separation)
	return row

func add_quick(text: String, callback: Callable) -> void:
	var button = UI.button(text, callback, Color("1d343e"), 52)
	button.add_theme_font_size_override("font_size", 18)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.tooltip_text = "Only fills in the total bet for this round; adjusts to a legal amount if needed. Tap Raise to confirm."
	quick_buttons.append(button)
	quick_row.add_child(button)

func move(node: Node, parent: Node, index: int) -> void:
	if node.get_parent() != parent: node.reparent(parent)
	parent.move_child(node, mini(index, parent.get_child_count() - 1))

func arrange() -> void:
	if not host.is_inside_tree(): return
	var previous_focus = host.get_viewport().gui_get_focus_owner()
	safe_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if OS.has_feature("mobile"):
		var safe = DisplayServer.get_display_safe_area()
		var pixels = Vector2(host.get_window().size)
		var scale_factor = host.size / pixels
		safe_root.offset_left = maxf(0, safe.position.x) * scale_factor.x
		safe_root.offset_top = maxf(0, safe.position.y) * scale_factor.y
		safe_root.offset_right = -maxf(0, pixels.x - safe.end.x) * scale_factor.x
		safe_root.offset_bottom = -maxf(0, pixels.y - safe.end.y) * scale_factor.y
	# One portrait surface on every platform. Wide/maximized desktop windows
	# add side gutters instead of changing the table or expanding its overlays.
	var available_width = safe_root.size.x
	var gutter = maxf(0, (available_width - 540) / 2)
	safe_root.offset_left += gutter
	safe_root.offset_right -= gutter
	for edge in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + edge, 12)
	mark.hide()
	brand.hide()
	more_button.show()
	subhead.hide()
	move(header, top, 0)
	advice_button.hide()
	move(sizing_row, bet_sheet.content, 0)
	move(amount_slider, bet_sheet.content, 1)
	move(amount_note, bet_sheet.content, 2)
	move(quick_row, bet_sheet.content, 3)
	move(all_in_button, bet_sheet.footer, 0)
	move(raise_button, bet_sheet.footer, 1)
	quick_row.columns = 4
	bet_open_button.visible = host.game == null or host.game.phase != "complete"
	for button in [fold_button, call_button, bet_open_button, raise_button, all_in_button]: button.custom_minimum_size.y = 72
	sidebar.hide()
	table_view.set_portrait(true)
	host.settings.set_portrait(true)
	host.confirmation.set_portrait(true)
	host.review.set_portrait(true)
	lobby_welcome.custom_minimum_size.x = 0
	for i in range(lobby_welcome.get_child_count()): lobby_welcome.get_child(i).visible = i in [0, 1]
	lobby_note.custom_minimum_size = Vector2(0, 60)
	if host.game != null: host._refresh()
	host.modals.sync_focus()
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree() and previous_focus.focus_mode != Control.FOCUS_NONE:
		previous_focus.grab_focus()

func update_explanation(view: Dictionary) -> void:
	if not host.prefs.live_teaching:
		explanation.text = "Table coaching is off · public action log remains below."
		return
	if view.phase == "complete":
		explanation.text = "Each player makes a best five; main and side pots settle in turn. Equal hands split; odd chips go to the first seat left of the dealer.\nScroll down for each player's hand type and pot results." if view.result.showdown else "Only one player has not folded and wins the pot without a showdown. Uncalled extra bets are returned."
	elif view.actor == 0:
		var legal = view.legal
		explanation.text = "You can check for free." if legal.check else "You need to call %s." % host._money(legal.call_amount)
		explanation.text += "\nBB is the big blind: at this table 1 BB = 10 chips. Quick sizes only pick an amount and never bet automatically.\nPot fractions: the call is added first, then the raise is sized; amounts below a min-raise adjust automatically."
	else:
		explanation.text = "Computers act independently in seat order and do not share hole cards. The gold border marks the active player.\nPreflop, the first player left of the big blind acts; postflop, action starts left of the dealer.\nYou can change speed, or pause and view the log."

func update_log(view: Dictionary) -> void:
	var lines = ["Hand ID  " + host.History.hand_id(host.game.record_state())]
	for event in view.events: lines.append(_event_text(event))
	if view.phase == "complete" and view.result.showdown:
		for id in view.result.ranks:
			var rank = view.result.ranks[id]
			lines.append("%s: %s\nBest five: %s" % [view.seats[id].name, rank.name, host._cards_text(rank.cards)])
		for index in range(view.result.pots.size()):
			var pot = view.result.pots[index]
			var shares = []
			for id in pot.shares: shares.append("%s +%s" % [view.seats[id].name, host._money(pot.shares[id])])
			lines.append("%s %s: %s" % ["Main pot" if index == 0 else "Side pot %d" % index, host._money(pot.amount), ", ".join(shares)])
	log_view.text = "\n\n".join(lines)

func _event_text(event: Dictionary) -> String:
	var name_text = host.game.seats[event.seat].name if event.has("seat") else ""
	match event.kind:
		"start": return "Hand %d · %s is the dealer" % [event.hand, host.game.seats[event.button].name]
		"blind": return "%s posts blind %s" % [name_text, host._money(event.amount)]
		"action":
			var text = name_text + " " + host.ACTIONS[event.action]
			if event.action == "raise": text += " to " + host._money(event.to)
			elif event.action == "call": text += " " + host._money(event.paid)
			if event.all_in: text += " (all-in)"
			return text
		"street": return "%s  %s" % [host.PHASES[event.phase], host._cards_text(event.board)]
		"refund": return "%s takes back uncalled %s" % [name_text, host._money(event.amount)]
		"finish": return "Showdown settlement" if event.showdown else "Hand ends by fold · pots awarded"
	return ""
