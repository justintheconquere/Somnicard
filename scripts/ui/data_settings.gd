extends VBoxContainer
## Backup operations are immediate file actions, independent of settings drafts.
const UI = preload("res://scripts/ui/style.gd")
const Backup = preload("res://scripts/poker/training_backup.gd")
const History = preload("res://scripts/poker/history.gd")
var store
var history_directory = History.DIRECTORY
var dialog: FileDialog
var writing = false
var status: Label
var export_button: Button
var import_button: Button

func _ready() -> void:
	add_theme_constant_override("separation", 14)
	var note = UI.label("Take your hands and learning records with you", 24, UI.GOLD)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(note)
	var description = UI.label("The backup includes complete hands (with hidden hole cards), favorites, notes, lesson progress, training records, and replay branches.\n\nImport merges records, keeping existing hands with the same name. Device settings and the current regular table are not in this backup.", 19, UI.MUTED)
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(description)
	export_button = UI.button("Export backup file", open_file.bind(true), UI.GREEN, 58)
	import_button = UI.button("Import backup file", open_file.bind(false), Color("243a40"), 58)
	add_child(export_button)
	add_child(import_button)
	status = UI.label("File actions run immediately; no need to tap 'Save settings'. Keep backups safe.", 17, UI.MUTED)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(status)
	dialog = FileDialog.new()
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.use_native_dialog = true
	dialog.filters = PackedStringArray(["*.json ; Somnicard backup"])
	dialog.file_selected.connect(file_selected)
	add_child(dialog)

func open_file(write: bool) -> void:
	if store == null: return
	writing = write
	dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE if write else FileDialog.FILE_MODE_OPEN_FILE
	dialog.current_file = "somnicard-backup-" + Time.get_date_string_from_system() + ".json" if write else ""
	dialog.popup_centered_ratio(0.9)

func file_selected(path: String) -> void:
	if writing:
		var error = Backup.export_file(path, store, history_directory)
		status.text = "Backup exported." if error.is_empty() else error
	else:
		var result = Backup.import_file(path, store, history_directory)
		status.text = result.error if result.has("error") else "Merged %d hands; existing records with the same name were kept." % result.added
