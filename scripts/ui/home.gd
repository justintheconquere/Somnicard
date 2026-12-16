extends ColorRect
## The app's stable starting point. Table setup is a separate destination.
signal destination(name: String)
const UI = preload("res://scripts/ui/style.gd")
const Scroll = preload("res://scripts/ui/touch_scroll.gd")
var primary: Button
var new_table: Button
var session_note: Label
var status: Label
var scroll
var entries: Dictionary = {}
var learning
var learning_note: Label
var recent: VBoxContainer

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = Color("0b1920")
	var margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + edge, 22)
	add_child(margin)
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	margin.add_child(column)
	var head = HBoxContainer.new()
	column.add_child(head)
	var brand = HBoxContainer.new()
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand.add_theme_constant_override("separation", 10)
	head.add_child(brand)
	var mark = TextureRect.new()
	mark.texture = load("res://assets/logo-mark.svg")
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.custom_minimum_size = Vector2(34 * mark.texture.get_width() / float(mark.texture.get_height()), 34)
	brand.add_child(mark)
	var wordmark = TextureRect.new()
	wordmark.texture = load("res://assets/wordmark.svg")
	wordmark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wordmark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wordmark.custom_minimum_size = Vector2(22 * wordmark.texture.get_width() / float(wordmark.texture.get_height()), 22)
	brand.add_child(wordmark)
	head.add_child(UI.label("Private practice room", 16, UI.MUTED))
	scroll = Scroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	var body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 12)
	scroll.add_child(body)
	var hero = UI.card("hero")
	body.add_child(hero)
	var inner = VBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	hero.add_child(inner)
	inner.add_child(UI.title("Every hand, clearer"))
	inner.add_child(UI.caption("Free play · Instant coach · Revisit key decisions"))
	inner.add_child(UI.art(preload("res://assets/art/home-hero.png"), 150))
	session_note = UI.caption("2–6 player computer play · Adjustable opponent strength")
	inner.add_child(session_note)
	primary = UI.primary("Start new hand  →", func(): destination.emit("play"), 64)
	inner.add_child(primary)
	new_table = UI.secondary("Open another table", func(): destination.emit("new"), 50)
	inner.add_child(new_table)
	body.add_child(UI.heading("Today, master one decision"))
	learning = UI.entry("Learning Path", "", func():
		if scroll.can_activate(): destination.emit("academy"), "learn")
	body.add_child(learning)
	entries["academy"] = learning
	learning_note = UI.caption("")
	body.add_child(learning_note)
	var paths = HBoxContainer.new()
	paths.add_theme_constant_override("separation", 12)
	body.add_child(paths)
	for spec in [["training", "Training Room", "Answer first, then see rating and reasons", "train"], ["history", "Hand Review", "Replay, favorite, and replay decisions", "review"]]:
		var id: String = spec[0]
		var button = UI.entry(spec[1], spec[2], func():
			if scroll.can_activate(): destination.emit(id), spec[3], true)
		paths.add_child(button)
		entries[id] = button
	# Filled by update_recent(): how the last hands and practice went.
	recent = VBoxContainer.new()
	recent.add_theme_constant_override("separation", 8)
	body.add_child(recent)
	status = UI.caption("Virtual chips · Records saved on this device")
	body.add_child(status)
	var utility = HBoxContainer.new()
	utility.add_theme_constant_override("separation", 12)
	column.add_child(utility)
	for spec in [["settings", "Settings"], ["help", "Help & About"]]:
		var b = UI.secondary(spec[1], func(): destination.emit(spec[0]), 54)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		utility.add_child(b)
		entries[spec[0]] = b
	column.add_child(UI.label("SOMNICARD  " + str(ProjectSettings.get_setting("application/config/version")), 13, UI.MUTED, true))
	hide()

func update_session(active: bool, saved: bool, detail: String) -> void:
	primary.text = "Resume game  →" if active else "Resume last table  →" if saved else "Start new hand  →"
	new_table.visible = active or saved
	session_note.text = detail if active else "Your last table is saved on this device and resumes paused." if saved else "2–6 player computer play · Adjustable opponent strength"
	status.text = "Current table is kept. Return to the table to continue." if active else "Virtual chips · Records saved on this device"

## summary: {hands, net_bb, vpip, mastery (-1 when unknown), streak}.
func update_recent(summary: Dictionary) -> void:
	UI.clear(recent)
	recent.add_child(UI.heading("Recent performance"))
	var hands: int = summary.get("hands", 0)
	if hands == 0 and summary.get("mastery", -1.0) < 0:
		recent.add_child(UI.caption("Play a few hands or answer training questions to see your recent results here."))
		return
	var net: float = summary.get("net_bb", 0.0)
	var items: Array = []
	if hands > 0:
		items.append(["%+.1f" % net, "Last %d hands BB" % hands, UI.SUCCESS if net > 0 else UI.DANGER if net < 0 else UI.TEXT])
		items.append(["%.0f%%" % (100.0 * summary.get("vpip", 0.0)), "VPIP"])
	var mastery: float = summary.get("mastery", -1.0)
	items.append(["%.0f%%" % (100 * mastery) if mastery >= 0 else "—", "Training mastery"])
	recent.add_child(UI.stat_row(items))
	var streak: int = summary.get("streak", 0)
	recent.add_child(UI.caption("Played or practiced %d days in a row. Keep the rhythm." % streak if streak >= 2 else "Play a hand today too." if streak == 0 else "You practiced today."))

func update_learning(data: Dictionary) -> void:
	var academy = preload("res://scripts/product/academy.gd")
	var p = academy.progress(data)
	var pending = academy.missed(data)
	var detail = "%d missed questions to review" % pending.size() if not pending.is_empty() else "Basics complete - review anytime" if p.lessons == academy.LESSONS.size() else "Up next: " + academy.LESSONS[p.next].title
	learning.set_lines("Learning Path · %d/%d lessons" % [p.lessons, academy.LESSONS.size()], detail)
	learning_note.text = "Today's goal of 3 questions is done. A break is fine too." if p.today >= 3 else "%d / 3 questions today. Answer first, then see the coach." % p.today
