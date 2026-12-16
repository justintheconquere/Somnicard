extends VBoxContainer
## Training room home: one start button, per-topic mastery, the last set's summary and history.
## Depends on host: store, history_directory, status, case_page, open_case, _label.
const UI = preload("res://scripts/ui/style.gd")
const History = preload("res://scripts/poker/history.gd")
const Practice = preload("res://scripts/poker/practice.gd")
const Store = preload("res://scripts/poker/training_store.gd")
const TOPIC_NOTES = {"Preflop entry": "Whether to enter the pot preflop and how", "Facing a bet": "After an opponent bets: call, fold, or raise", "Taking initiative": "When no one has bet: bet or check, and how much", "River decisions": "Value bets and bluff-catching on the last card"}
const TOPIC_ICONS = {"Preflop entry": "topic-preflop", "Facing a bet": "topic-facing", "Taking initiative": "topic-betting", "River decisions": "topic-river"}
const GRADES = {"good": ["✓", "Good choice", Color("7cd7b7")], "ok": ["≈", "Acceptable", Color("dec488")], "miss": ["✗", "Off advice", Color("f2a3a9")], "unscored": ["·", "Not scored", Color("a4b9b4")]}
var host
var home_page: VBoxContainer
var records_page: VBoxContainer
var summary_box: VBoxContainer
var today_title: Label
var today_note: Label
var start_button: Button
var topic_rows: VBoxContainer
## Answered / recent mastery / due figures; empty until the first answer.
var overview: VBoxContainer
var records_list: VBoxContainer
var candidates: Array = []
var records: Array = []
var scan_files: Array = []
var scan_cursor = -1
## Set when a course or topic row asks for a set before the history scan has finished.
var pending_topic = ""
var last_results: Array = []

func build() -> void:
	home_page = VBoxContainer.new()
	home_page.add_theme_constant_override("separation", 14)
	add_child(home_page)
	summary_box = VBoxContainer.new()
	summary_box.add_theme_constant_override("separation", 8)
	home_page.add_child(summary_box)
	var today = UI.card("hero")
	home_page.add_child(today)
	var today_column = VBoxContainer.new()
	today_column.add_theme_constant_override("separation", 10)
	today.add_child(today_column)
	today_title = UI.title("Today · 5 questions")
	today_column.add_child(today_title)
	today_note = UI.caption("")
	today_column.add_child(today_note)
	start_button = UI.primary("Start practice", func(): start_set())
	today_column.add_child(start_button)
	overview = VBoxContainer.new()
	home_page.add_child(overview)
	home_page.add_child(UI.heading("Mastery by topic"))
	home_page.add_child(UI.caption("Tap a topic to practice only that topic."))
	topic_rows = VBoxContainer.new()
	topic_rows.add_theme_constant_override("separation", 8)
	home_page.add_child(topic_rows)
	home_page.add_child(UI.entry("Practice history", "See past questions by date and try them again", show_records, "history"))
	home_page.add_child(UI.caption("Practice results are not counted in table stats. How advice is computed and how far to trust it: see 'Help → Coach & Review'."))
	records_page = VBoxContainer.new()
	records_page.add_theme_constant_override("separation", 10)
	add_child(records_page)
	records_page.add_child(UI.heading("Practice history"))
	records_page.add_child(UI.caption("Tap a question to try it again."))
	records_list = VBoxContainer.new()
	records_list.add_theme_constant_override("separation", 8)
	records_page.add_child(records_list)
	records_page.hide()

func open() -> void:
	show_home()
	start_button.disabled = true
	candidates.clear()
	records.clear()
	for r in Practice.fixtures(): _add_record(r)
	scan_files = History.files(host.history_directory)
	scan_cursor = 0
	_scan()

func show_home() -> void:
	host.close_button.text = host.return_text
	records_page.hide()
	home_page.show()
	if scan_cursor < 0: refresh()

func _add_record(r: Dictionary) -> void:
	var rebuilt = History.replay(r)
	if rebuilt.has("error"): return
	if not r.get("fixture", false): records.append(r)
	for p in Practice.points(rebuilt):
		candidates.append({"record": r, "point": p.point, "topic": p.topic})

func _scan() -> void:
	var deadline = Time.get_ticks_usec() + 4000
	while scan_cursor < scan_files.size() and Time.get_ticks_usec() < deadline:
		var r = History.read_record(host.history_directory.path_join(scan_files[scan_cursor]))
		scan_cursor += 1
		if not r.has("error"): _add_record(r.record)
	host.status.text = "Preparing practice spots %d / %d" % [scan_cursor, scan_files.size()]
	if scan_cursor >= scan_files.size():
		scan_cursor = -1
		host.status.text = host.store.error
		start_button.disabled = false
		refresh()
		if not pending_topic.is_empty():
			var topic = pending_topic
			pending_topic = ""
			start_set(topic)

func _process(_delta: float) -> void:
	if host.visible and host.store != null and host.hub_scroll.visible and scan_cursor >= 0: _scan()

## Rebuild the home page from the store; nothing here asks the player to configure anything.
func refresh() -> void:
	var store = host.store
	var session: Dictionary = store.data.session
	var due: int = store.review_due().size()
	var rates: Dictionary = store.mastery()
	if not session.is_empty():
		today_title.text = "Your last set is not finished"
		today_note.text = "Continue from question %d / %d." % [int(session.cursor) + 1, session.queue.size()]
		start_button.text = "Continue practice"
	else:
		today_title.text = "Today · 5 questions"
		var weakest = ""
		var lowest = 2.0
		for topic in Store.TOPICS:
			if rates[topic].rate >= 0 and rates[topic].rate < lowest:
				lowest = rates[topic].rate
				weakest = topic
		if due > 0: today_note.text = "%d of them are past misses due for review; the rest come from your weakest topic." % mini(due, 2)
		elif not weakest.is_empty(): today_note.text = "Prioritising your weakest topic: %s. Questions come from hands you played when possible." % weakest
		else: today_note.text = "Answer first, then see advice and reasons. Questions come from hands you played when possible."
		start_button.text = "Start another set" if not last_results.is_empty() else "Start practice"
	UI.clear(overview)
	var answered: int = store.data.attempts.size()
	if answered > 0:
		var scored = 0
		var kept = 0
		for topic in Store.TOPICS:
			scored += rates[topic].scored
			kept += rates[topic].kept
		overview.add_child(UI.stat_row([[str(answered), "Questions answered"], ["%d%%" % roundi(100.0 * kept / scored) if scored > 0 else "—", "Recent mastery", UI.GOLD], [str(due), "To review", UI.DANGER if due > 0 else UI.TEXT]]))
	UI.clear(topic_rows)
	for topic in Store.TOPICS:
		var r: Dictionary = rates[topic]
		var line: String = TOPIC_NOTES[topic]
		if r.rate >= 0: line += "\nMastery %d%% · %d answered" % [roundi(r.rate * 100), r.attempts]
		var row = UI.entry(topic, line, func(): start_set(topic), TOPIC_ICONS[topic])
		row.set_progress(r.rate)
		topic_rows.add_child(row)

## Start a set. The selection is automatic; a topic only narrows it.
func start_set(topic: String = "") -> void:
	var store = host.store
	if scan_cursor >= 0:
		pending_topic = topic if not topic.is_empty() else pending_topic
		return
	if topic.is_empty() and not store.data.session.is_empty():
		host.case_page.resume_set()
		return
	var picked: Array = store.pick(candidates, Store.topic_name(topic))
	if picked.is_empty():
		host.status.text = "No practice spots for this topic yet. Play a few hands or pick another topic."
		return
	last_results.clear()
	host.case_page.start(picked)

## Shown on the home page after a set ends; the start button becomes "Start another set".
func show_summary(results: Array) -> void:
	last_results = results.duplicate(true)
	UI.clear(summary_box)
	if scan_cursor < 0: refresh()
	if results.is_empty(): return
	summary_box.add_child(UI.art(preload("res://assets/art/practice-complete.png"), 130))
	var counts = {"good": 0, "ok": 0, "miss": 0, "unscored": 0}
	for r in results: counts[Store.grade(r.feedback)] += 1
	var scored = results.size() - counts.unscored
	summary_box.add_child(UI.heading("Set complete · %d / %d were good choices" % [counts.good, results.size()]))
	if scored > 0: summary_box.add_child(UI.progress(float(counts.good + counts.ok * 0.5) / scored))
	var figures: Array = []
	for grade in ["good", "ok", "miss"]: figures.append([str(counts[grade]), GRADES[grade][1], GRADES[grade][2]])
	if counts.unscored > 0: figures.append([str(counts.unscored), GRADES.unscored[1], GRADES.unscored[2]])
	summary_box.add_child(UI.stat_row(figures))
	# One small card per question: number, topic, a colored result chip.
	for i in range(results.size()):
		var r: Dictionary = results[i]
		var grade = Store.grade(r.feedback)
		var g = GRADES[grade]
		var card = UI.panel(UI.CARD, UI.BUTTON_RADIUS, 10)
		summary_box.add_child(card)
		var row = HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)
		row.add_child(UI.label(str(i + 1), UI.SIZE_BODY, UI.MUTED))
		var text = VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_theme_constant_override("separation", 0)
		row.add_child(text)
		text.add_child(UI.label(Store.topic_name(r.topic), UI.SIZE_BODY, UI.TEXT))
		if grade == "miss": text.add_child(UI.caption("Added to review; it will return later"))
		var chip = UI.label("%s %s" % [g[0], g[1]], UI.SIZE_CAPTION + 1, g[2])
		chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		chip.add_theme_stylebox_override("normal", UI.surface(Color(g[2], 0.14), 10, 6, Color(g[2], 0.45)))
		row.add_child(chip)

func show_records() -> void:
	home_page.hide()
	records_page.show()
	host.close_button.text = "‹ Training Room"
	host.hub_scroll.reset_scroll()
	UI.clear(records_list)
	var attempts: Array = host.store.data.attempts
	if attempts.is_empty():
		records_list.add_child(UI.art(preload("res://assets/art/empty-practice.png"), 170))
		records_list.add_child(host._label("No practice history yet. Your first answered question will appear here.", 18))
		return
	var day = ""
	for i in range(attempts.size() - 1, maxi(-1, attempts.size() - 41), -1):
		var a: Dictionary = attempts[i]
		if str(a.date).left(10) != day:
			day = str(a.date).left(10)
			records_list.add_child(host._label(day, 16, UI.MUTED))
		var g = GRADES[Store.grade(a.feedback)]
		var action = {"fold": "Fold", "call": "Call", "check": "Check", "raise": "Raise"}.get(a.action, a.action)
		var row = UI.button("%s %s · %s\n%s · You chose %s" % [g[0], Store.topic_name(a.topic), g[1], str(a.date).substr(11, 5), action], func():
			for c in candidates:
				if History.hand_id(c.record) == a.hand and int(c.point) == int(a.point):
					host.open_case(c.record, int(a.point))
					return
			host.status.text = "The original hand is not on this device, so this question cannot be replayed.", Color("17313a"), 68)
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		records_list.add_child(row)
