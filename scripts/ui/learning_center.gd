extends ColorRect
signal closed
signal practice_requested(topic: String)
const UI = preload("res://scripts/ui/style.gd")
const Academy = preload("res://scripts/product/academy.gd")
var store
var scroll
var body: VBoxContainer
var title: Label
var subtitle: Label
var back_button: Button
var next_button: Button
var lesson = -1
var question = 0
var answer_buttons: Array = []
var feedback: Label
var answered = false
var review_queue: Array = []
var review_cursor = 0
var question_attempted = false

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
	title = UI.label("Learning Path", 28, UI.GOLD)
	header.add_child(title)
	subtitle = UI.label("", 18, UI.MUTED)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(subtitle)
	scroll = preload("res://scripts/ui/touch_scroll.gd").new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	body = VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 16)
	scroll.add_child(body)
	next_button = UI.button("", _next, UI.GREEN, 60)
	column.add_child(next_button)
	hide()

func open() -> void:
	if store == null: return
	show()
	_overview()
	back_button.grab_focus()

func _text(value: String, size: int = 21, tint: Color = UI.TEXT) -> Label:
	var label = UI.label(value, size, tint)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(label)
	return label

func _overview() -> void:
	lesson = -1
	review_queue.clear()
	UI.clear(body)
	title.text = "Learning Path"
	var progress = Academy.progress(store.data)
	subtitle.text = "Learn at your own pace and return to the table anytime."
	var pending = Academy.missed(store.data)
	body.add_child(UI.stat_row([["%d/%d" % [progress.lessons, Academy.LESSONS.size()], "Lessons completed"], ["%d/%d" % [progress.questions, Academy.question_ids().size()], "Concepts mastered", UI.GOLD], [str(pending.size()), "Missed to review", UI.DANGER if not pending.is_empty() else UI.TEXT]]))
	_text("From reading a hand to explaining a decision.", 25)
	_text("Each lesson has a few spots: choose first, then read why. Progress is saved on this device and included in learning backups.", 17, UI.MUTED)
	if not pending.is_empty():
		body.add_child(UI.entry("Review mistakes · %d" % pending.size(), "Try missed questions again; each leaves the list when answered right", func():
			if scroll.can_activate(): start_review(), "review-mistakes"))
	for i in range(Academy.LESSONS.size()):
		var course = Academy.LESSONS[i]
		var correct = 0
		for q in range(course.questions.size()):
			if store.data.get("academy", {}).get(course.id + ":" + str(q), {}).get("correct", false): correct += 1
		var finished = correct == course.questions.size()
		var button = UI.entry("%02d  %s" % [i + 1, course.title], ("Done · " if finished else "%d / %d · " % [correct, course.questions.size()]) + course.subtitle, func():
			if scroll.can_activate(): start_lesson(i), "lesson-done" if finished else "lesson")
		body.add_child(button)
	next_button.text = "Go to topic training" if progress.lessons == Academy.LESSONS.size() else "Continue · " + Academy.LESSONS[progress.next].title
	next_button.disabled = false
	scroll.reset_scroll()

func start_lesson(index: int) -> void:
	if index < 0 or index >= Academy.LESSONS.size(): return
	review_queue.clear()
	lesson = index
	question = 0
	_render_question()

func start_review() -> void:
	review_queue = Academy.missed(store.data).slice(0, 5)
	if review_queue.is_empty():
		_overview()
		return
	review_cursor = 0
	_review_question()

func _review_question() -> void:
	var id: String = review_queue[review_cursor]
	for i in range(Academy.LESSONS.size()):
		if Academy.LESSONS[i].id == id.get_slice(":", 0):
			lesson = i
			break
	question = int(id.get_slice(":", 1))
	_render_question()

func _render_question() -> void:
	UI.clear(body)
	answer_buttons.clear()
	answered = false
	question_attempted = false
	var course = Academy.LESSONS[lesson]
	var item = course.questions[question]
	title.text = "Review mistakes" if not review_queue.is_empty() else course.title
	subtitle.text = "Spot %d / %d · %s" % [review_cursor + 1, review_queue.size(), course.title] if not review_queue.is_empty() else "Spot %d / %d · %s" % [question + 1, course.questions.size(), course.subtitle]
	_text("Think first", 17, UI.GOLD)
	_text(item.prompt, 25)
	for i in range(item.choices.size()):
		var button = UI.button(["A", "B", "C"][i] + "   " + item.choices[i], func():
			if scroll.can_activate(): choose(i), Color("1d343e"), 76)
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		body.add_child(button)
		answer_buttons.append(button)
	feedback = _text("Pick an answer to see the full reasoning.", 19, UI.MUTED)
	if not review_queue.is_empty(): next_button.text = "Next question" if review_cursor < review_queue.size() - 1 else "Finish review"
	else: next_button.text = "Next question" if question < course.questions.size() - 1 else "Finish lesson"
	next_button.disabled = true
	scroll.reset_scroll()

func choose(index: int) -> void:
	if answered: return
	var result = Academy.answer(store, lesson, question, index, not review_queue.is_empty() and not question_attempted)
	if result.has("error"): return
	question_attempted = true
	answered = result.correct
	feedback.text = ("Correct\n\n" if result.correct else "Think again from another angle\n\n") + result.reason
	if not result.saved: feedback.text += "\n\nProgress was not saved to disk: " + store.error
	feedback.add_theme_color_override("font_color", UI.TEXT if result.correct else UI.GOLD)
	for i in range(answer_buttons.size()):
		answer_buttons[i].disabled = result.correct or i == index
	next_button.disabled = not result.correct
	if result.correct: next_button.grab_focus()
	scroll.ensure_control_visible(feedback)

func _next() -> void:
	if lesson < 0:
		var progress = Academy.progress(store.data)
		if progress.lessons == Academy.LESSONS.size(): practice_requested.emit("Preflop entry")
		else: start_lesson(progress.next)
	elif answered:
		if not review_queue.is_empty():
			if review_cursor < review_queue.size() - 1:
				review_cursor += 1
				_review_question()
			else: _overview()
		elif question < Academy.LESSONS[lesson].questions.size() - 1:
			question += 1
			_render_question()
		else:
			var topic: String = Academy.LESSONS[lesson].topic
			UI.clear(body)
			title.text = "Lesson complete"
			subtitle.text = "%s · %d concepts completed" % [Academy.LESSONS[lesson].title, Academy.LESSONS[lesson].questions.size()]
			_text("Take this understanding into real decisions.", 27, UI.GOLD)
			_text("Next, try a '%s' practice set: choose an action first, then see the coach's advice. Results may have model error; the goal is to explain your reasoning." % topic)
			body.add_child(UI.button("Practice · " + topic, func():
				if scroll.can_activate(): practice_requested.emit(topic), UI.GREEN, 66))
			body.add_child(UI.outline("Back to Learning Path", _overview, 60))
			next_button.disabled = true
			next_button.text = "Lesson complete"
			scroll.reset_scroll()

func back_action() -> void:
	if lesson >= 0: _overview()
	else:
		hide()
		closed.emit()
