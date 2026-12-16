extends "res://scripts/ui/sheet.gd"
const Store = preload("res://scripts/poker/training_store.gd")
signal saved
var store
var hand: String
var starred: CheckButton
var pending: CheckButton
var note: TextEdit
var tags: Dictionary = {}
var status: Label

func _ready() -> void:
	super._ready()
	starred = CheckButton.new()
	starred.text = "Favorite this hand"
	starred.custom_minimum_size.y = 48
	content.add_child(starred)
	pending = CheckButton.new()
	pending.text = "Add to review"
	pending.custom_minimum_size.y = 48
	content.add_child(pending)
	var grid = GridContainer.new()
	grid.columns = 2
	content.add_child(grid)
	for tag in Store.TAGS:
		var b = UI.button(tag, func(): pass)
		b.toggle_mode = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tags[tag] = b
		grid.add_child(b)
	note = TextEdit.new()
	note.custom_minimum_size.y = 140
	note.placeholder_text = "Why were you unsure? What do you want to watch next time? (up to 2000 characters)"
	note.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	content.add_child(note)
	status = UI.label("", 16, UI.MUTED)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(status)
	content.add_child(UI.button("Save marks and notes", _save, UI.GREEN))

func edit(value, id: String) -> void:
	store = value
	hand = id
	var m = store.mark(id)
	starred.button_pressed = m.star
	pending.button_pressed = m.pending
	note.text = m.note
	for tag in tags: tags[tag].button_pressed = tag in m.tags
	status.text = "ID " + id
	open("Favorites and notes")

func _save() -> void:
	if note.text.length() > 2000:
		status.text = "Notes can be up to 2000 characters. Shorten it and save again."
		return
	var m = store.mark(hand)
	m.star = starred.button_pressed
	m.pending = pending.button_pressed
	m.note = note.text
	m.tags = tags.keys().filter(func(t): return tags[t].button_pressed)
	if not store.set_mark(hand, m):
		status.text = store.error
		return
	DisplayServer.virtual_keyboard_hide()
	close()
	saved.emit()
