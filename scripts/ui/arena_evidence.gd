extends VBoxContainer
const UI = preload("res://scripts/ui/style.gd")
var published: Label

func _ready() -> void:
	add_theme_constant_override("separation", 12)
	_note("Measured results for the three computer levels on fixed card order. Use them to see level differences, not to map to real-player ranks.")
	add_child(UI.button("View this version's completed local tests", func(): published.visible = not published.visible, UI.GREEN))
	published = UI.label(_published_summary(), 17, UI.TEXT)
	published.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(published)
	published.hide()

func _note(text: String, font_size: int = 18) -> void:
	var label = UI.label(text, font_size, UI.MUTED)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(label)

func _published_summary() -> String:
	var path = "res://data/arena-evidence.json"
	if not FileAccess.file_exists(path): return "Evaluation data missing"
	var evidence = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not evidence is Dictionary: return "Evaluation data missing"
	var lines: Array = ["%s · %s hands completed\nBalanced levels: 128 independent card-order blocks per table size and depth; two leaning styles: 6P / 100 BB, 32 blocks each." % [str(evidence.version), int(evidence.hands)], "\nNet BB/100 for balanced style (95% interval in brackets):"]
	for level_id in range(3):
		lines.append("\n" + ["Beginner", "Standard", "Advanced"][level_id])
		var r: Dictionary = evidence.reports["level%d-style0" % level_id]
		for depth in [50, 100, 200]:
			for count in [2, 4, 6]:
				var group = "%dP/%dBB" % [count, depth]
				var g: Dictionary = r.groups[group]
				lines.append("%s: %+.1f [%+.1f, %+.1f]" % [group, g.bb100, g.low, g.high])
	lines.append("\nStyle measurements (6P / 100 BB · VPIP / PFR):")
	for level_id in range(3):
		for style_id in range(3):
			var b: Dictionary = evidence.reports["level%d-style%d" % [level_id, style_id]].groups["6P/100BB"].behavior
			lines.append("%s · %s: %.1f%% / %.1f%%" % [["Beginner", "Standard", "Advanced"][level_id], ["Balanced", "Passive-leaning", "Aggressive-leaning"][style_id], 100.0 * int(b.vpip) / int(b.hands), 100.0 * int(b.pfr) / int(b.hands)])
	# Summarise the paired advanced-minus-standard intervals instead of a fixed verdict.
	var above = 0
	var spanning = 0
	var below = 0
	for key in evidence.get("paired", {}):
		if not key.ends_with(":2-1"): continue
		var d: Dictionary = evidence.paired[key]
		if d.low > 0: above += 1
		elif d.high < 0: below += 1
		else: spanning += 1
	lines.append("\nPaired intervals for Advanced minus Standard: %d above zero, %d include zero, %d below zero. Levels describe decision logic, not validated real-player ranks. Ranges, card order, and the Standard opponent all affect results; style samples are smaller." % [above, spanning, below])
	return "\n".join(lines)
