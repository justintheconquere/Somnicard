extends ColorRect
signal closed
signal destination(name: String)
const UI = preload("res://scripts/ui/style.gd")
const DOWNLOAD = "https://somnicard.nightricecake.com/"
## Help sections in a fixed order (the table's help button opens section 1).
## Each section: title, one-line summary, then [question, answer] pairs shown as expandable cards.
const TOPIC_ICONS = ["help-start", "help-table", "help-coach", "help-opponents", "help-privacy", "help-install", "help-about"]
const TOPICS = [
	["Getting Started", "Play, learn, or practice first", [
		["Where should I start?", "If you know the rules: tap 'Start new hand' on Home, choose the player count and stacks, and play.\nNew to Hold'em: start with lesson 1 of the Learning Path. Each lesson has 5 spots; pick an answer, then read why.\nWant to drill decisions: tap 'Start practice' in the Training Room. Each set has 5 questions."],
		["Do I need internet or an account?", "No. The game is fully offline, with no account, ads, or data upload. It uses virtual chips, with no deposits, withdrawals, or cash prizes."]]],
	["Table & Controls", "Betting, units, and pausing", [
		["What does 'Raise to' mean?", "'Raise to' is your total investment for this round, not the amount added on top. For example, if you already put in 10 and pick 'Raise to 30', 20 more is taken from your stack."],
		["Do quick buttons bet right away?", "No. Buttons like Min, 2.5 BB, and Half pot only fill in the amount. You still tap 'Raise to ...' to place the bet."],
		["What is the difference between BB and chips?", "Blinds at this table are 5 / 10, so 1 BB = 10 chips. The top-right toggle only changes the display, not the actual amounts."],
		["Why confirm all-in again?", "To prevent accidental taps. You can turn this off in 'Settings → Table & Controls'."],
		["What happens in the background?", "The hand pauses automatically. Tap 'Resume' when you return; you will not miss your turn."],
		["Can I see opponents' cards?", "Hole cards of players who have not folded are shown only at showdown. Tap a seat to see that player's stack and current-round bet."],
		["Are hands saved automatically?", "Yes. Progress is saved after every action. After restarting, tap 'Resume last table' on Home. Opening a new table replaces the current one; completed hand records are kept."],
		["Are there keyboard shortcuts on desktop?", "F fold, Space check or call, R type an amount, P pause, Esc go back one level."]]],
	["Coach & Review", "Where advice comes from and how to read it", [
		["How does the coach compute advice?", "It uses only what you can see: your hole cards, community cards, public actions, and stacks. The coach first estimates the hands opponents may hold (their range) from their actions, then computes your pot share and call price. Preflop, within 15 BB it uses precomputed push-fold equilibrium charts, and at 70-140 BB a 100 BB approximate opening chart. With only two players left on the turn or river, it runs a simplified equilibrium solve (CFR) on the spot."],
		["Is the advice always right?", "No. Opening charts assume the pot stays heads-up, and postflop value is estimated. Turn and river solves consider only a few bet sizes, and when time runs out the coach falls back to heuristic advice. Multiway flops are estimates, and there is no full multiway GTO. When two choices are very close, either is fine. Treat advice as a reference; the main point is to know your own reasons."],
		["Does losing mean I played wrong?", "No. Single-hand results depend heavily on the deal. Judge a decision by the price and the opponent's possible cards at that moment, not by the final result."],
		["How do I review a hand?", "After a hand ends, tap 'Review hand', or open 'Hand Review' from Home. You can step through the replay, drag the timeline, or jump straight to your decision points to see the analysis."]]],
	["Computer & Training", "How strong opponents are and how questions are chosen", [
		["How strong are the computer opponents?", "There are three levels: Beginner, Standard, and Advanced, stronger in that order in same-deal comparisons. Levels describe decision logic only; they do not map to human ranks. Each seat's difficulty and style can be set in 'Settings → Computer Opponents'."],
		["How does the Training Room pick questions?", "Each set of 5 is chosen automatically: first revisit spots where you left the advice, then add new spots from the topic with your lowest mastery, preferring hands you played yourself. Tap a topic to practice only that topic."],
		["What do the ratings mean?", "Good choice: matches advice, or is one part of a mixed strategy.\nAcceptable: very close, or the right direction with a different size.\nOff advice: differs from advice. The question returns later; two correct answers in a row (on different days) count as mastered."],
		["What does 'Play out this hand with this choice' do?", "It continues the hand against the computer using your chosen action. Unrevealed cards are re-dealt, so the result is one sample, does not show which style is better long-term, and is not counted in table stats."]]],
	["Privacy & Data", "Records stay on this device", [
		["Where are my records stored?", "Only on this phone. Uninstalling the app or clearing app data deletes all records."],
		["How do I back up and migrate?", "Export a backup file in 'Settings → Data & Backup', then import it from the same place on a new phone or after reinstalling. Backups include complete hands (including opponents' hole cards), learning, and training records, so keep them safe. Device settings and the table in progress are not in the backup."]]],
	["Install & Troubleshooting", "Updates, install failures, and feedback", [
		["How do I update?", "Download the new version from the website or GitHub and install it over the old one. Records are kept."],
		["What if installation fails?", "Check the system version, free space, and that the download is complete, and whether the phone has an older build with the same package name but a different signature. If you must uninstall the old version, export a backup first."],
		["The download stopped?", "Reopen the download page and try again. The page lists the file size and SHA-256 so you can check completeness."],
		["How do I report a problem?", "Tap 'Copy diagnostic summary' below (version, system, and screen info only; nothing is sent automatically), then add the steps, whether it repeats, and a screenshot."]]],
	["About Somnicard", "Your private poker practice room", [
		["What kind of game is this?", "A portrait Texas Hold'em practice game for 2-6 players, with local computer opponents, a table coach, hand review, a Training Room, and a Learning Path."],
		["What does it not include?", "No tournament rules (dead button, rising blinds), accounts, leaderboards, or real-person play. Practice helps you understand decisions; it does not guarantee real-world profit."],
		["Art and licenses", "Code and assets are released under the MIT license; some illustrations and icons are AI-generated. Licenses for the Godot engine and third-party components are listed below."]]]
]
var body: VBoxContainer
var scroll
var title: Label
var back_button: Button
var topic = -1
var status: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color = UI.BACKGROUND
	var margin = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + edge, 20)
	add_child(margin)
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 16)
	margin.add_child(column)
	var header = HBoxContainer.new()
	column.add_child(header)
	back_button = UI.outline("‹ Back", back_action)
	header.add_child(back_button)
	title = UI.label("Help & About", 27, UI.GOLD)
	header.add_child(title)
	scroll = preload("res://scripts/ui/touch_scroll.gd").new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	scroll.add_child(body)
	status = UI.label("", 16, UI.MUTED)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status)
	hide()

func open() -> void:
	show()
	_overview()
	back_button.grab_focus()

func _label(value: String, font: int = 20, tint: Color = UI.TEXT) -> void:
	var label = UI.label(value, font, tint)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(label)

func _button(text: String, callback: Callable) -> void:
	var button = UI.button(text, func():
		if scroll.can_activate(): callback.call(), Color("1b3039"), 60)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(button)

func _overview() -> void:
	topic = -1
	UI.clear(body)
	title.text = "Help & About"
	body.add_child(UI.heading("SOMNICARD  " + str(ProjectSettings.get_setting("application/config/version"))))
	body.add_child(UI.caption("Pick a topic and tap a question to see the answer."))
	for i in range(TOPICS.size()):
		var index = i
		# Each topic has its own icon once the artwork exists; until then the shared one.
		var icon_name = TOPIC_ICONS[i] if ResourceLoader.exists("res://assets/icons/%s.png" % TOPIC_ICONS[i]) else "help"
		body.add_child(UI.entry(TOPICS[i][0], TOPICS[i][1], func():
			if scroll.can_activate(): show_topic(index), icon_name))
	_button("Engine & third-party licenses", _licenses)
	_button("Website · Downloads & version notes ↗", func(): OS.shell_open(DOWNLOAD))
	_button("Copy diagnostic summary", func():
		DisplayServer.clipboard_set(diagnostics())
		status.text = "Version and system summary copied. Please add the steps to reproduce.")
	status.text = "The game is offline; the website link opens in your browser."
	scroll.reset_scroll()

func show_topic(index: int) -> void:
	if index < 0 or index >= TOPICS.size(): return
	topic = index
	UI.clear(body)
	title.text = TOPICS[index][0]
	body.add_child(UI.caption(TOPICS[index][1]))
	var pairs: Array = TOPICS[index][2]
	for i in range(pairs.size()): body.add_child(_question(pairs[i][0], pairs[i][1], i == 0))
	if index == 0: _button("Go to Learning Path", func(): destination.emit("academy"))
	if index == 4 or index == 5: _button("Open Data & Backup", func(): destination.emit("data"))
	scroll.reset_scroll()
	status.text = ""

## A question card; tapping the question shows or hides its answer.
func _question(question: String, answer: String, expanded: bool) -> PanelContainer:
	var card = UI.card()
	var column = VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	card.add_child(column)
	var header = UI.button("", func(): pass, UI.CARD, 52)
	header.alignment = HORIZONTAL_ALIGNMENT_LEFT
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for state in ["normal", "hover", "pressed"]: header.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	header.add_theme_font_size_override("font_size", UI.SIZE_BODY + 1)
	column.add_child(header)
	var reply = UI.body(answer)
	reply.add_theme_color_override("font_color", UI.TEXT.darkened(0.08))
	column.add_child(reply)
	var render = func():
		header.text = ("-  " if reply.visible else "+  ") + question
	reply.visible = expanded
	render.call()
	header.pressed.connect(func():
		if not scroll.can_activate(): return
		reply.visible = not reply.visible
		render.call())
	return card

func _licenses() -> void:
	topic = TOPICS.size()
	UI.clear(body)
	title.text = "Open-source licenses"
	_label(Engine.get_license_text(), 17)
	# The bundled interface font; its full OFL 1.1 text is in assets/fonts/OFL.txt.
	_label("Interface font · Noto Sans CJK SC (subset)", 20, UI.GOLD)
	_label(FileAccess.get_file_as_string("res://assets/fonts/OFL.txt"), 15, UI.MUTED)
	for component in Engine.get_copyright_info():
		_label(str(component.get("name", "")), 20, UI.GOLD)
		for part in component.get("parts", []):
			_label("\n".join(part.get("copyright", [])) + "\n" + str(part.get("license", "")), 15, UI.MUTED)
	for name in Engine.get_license_info(): _label(name + "\n" + str(Engine.get_license_info()[name]), 15, UI.MUTED)
	scroll.reset_scroll()

static func diagnostics() -> String:
	return "Somnicard %s\nOS: %s %s\nEngine: %s\nRenderer: %s\nDisplay: %s\n\nSteps to reproduce:\nExpected result:\nActual result:" % [ProjectSettings.get_setting("application/config/version"), OS.get_name(), OS.get_version(), Engine.get_version_info().string, ProjectSettings.get_setting("rendering/renderer/rendering_method"), DisplayServer.window_get_size()]

func back_action() -> void:
	if topic >= 0: _overview()
	else:
		hide()
		closed.emit()
