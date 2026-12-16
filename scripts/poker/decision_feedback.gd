extends RefCounted
## Post-decision comparison only. Never feed the actual choice into the solver.
const UI = preload("res://scripts/ui/style.gd")

static func value_text(value: float, blind: int, bb: bool) -> String:
	return "%+.2f BB" % (value / blind) if bb else "%+.2f chips" % value

static func compare(view: Dictionary, analysis: Dictionary, action: String, amount: int, bb: bool = true) -> Dictionary:
	var s: Dictionary = analysis.get("strategy", {})
	var selected: Dictionary = {}
	if s.get("supported", false) and s.get("converged", false):
		var best = -INF
		for option in s.get("frequencies", []):
			if option.has("ev"): best = maxf(best, float(option.ev))
			# Preflop chart sizes are a ladder, not exact amounts: any raise matches the chart raise.
			if option.action == action and (action != "raise" or option.amount == amount or s.get("kind", "") == "preflop"): selected = option
		if selected.is_empty(): return {"label": "Size not covered", "text": "Your bet size is not in this solve's action tree, so its quality cannot be judged here. Compare with the sizes in the table and replay the spot.", "scored": false}
		var label = "Matches mixed strategy" if selected.frequency >= 0.05 else "Low-frequency choice"
		var text = "The model gives this action a %.1f%% reference frequency; low frequency does not mean it must never be used." % (selected.frequency * 100)
		if selected.has("ev") and is_finite(best):
			var loss = maxf(0.0, best - selected.ev)
			text += "\nThis action's model EV is %s, about %s below the highest value in the table. This gap applies only to the current hand-strength bucket and restricted tree, not to chips actually lost on this hand." % [value_text(selected.ev, view.big_blind, bb), ("%.2f BB" % (loss / view.big_blind) if bb else "%.2f chips" % loss)]
			return {"label": label, "text": text, "scored": true, "loss": loss, "ev": selected.ev}
		return {"label": label, "text": text, "scored": false}
	var close = analysis.cost > 0 and absf(analysis.call_ev) <= maxf(analysis.ev_error, view.big_blind * 0.15)
	if close and action in ["fold", "call"]: return {"label": "Close decision", "text": "The gap between calling and folding is close to estimation error. First check whether the opponent range is reasonable, and do not record this choice as a clear mistake.", "scored": false}
	var label = "Different choice"
	if action == analysis.action: label = "Same action, different size" if action == "raise" and amount != analysis.amount else "Matches advice"
	var text = "The full action tree has not been compared, so no exact loss is given for this action."
	if action in ["fold", "call"] and analysis.cost > 0:
		text += "\nIf no one puts in more chips later, calling's estimated net value is %s, with a sample interval of about %s to %s; folding loses no more chips from now on." % [value_text(analysis.call_ev, view.big_blind, bb), value_text(analysis.call_ev - analysis.ev_error, view.big_blind, bb), value_text(analysis.call_ev + analysis.ev_error, view.big_blind, bb)]
	else:
		text += "Ask yourself: which weaker hands will pay, and which stronger hands will fold? If neither is clear, consider controlling the pot first."
	return {"label": label, "text": text, "scored": false}

static func status(analysis: Dictionary) -> String:
	var strategy: Dictionary = analysis.get("strategy", {})
	if strategy.get("budget_limited", false): return "Time budget reached · using heuristic advice first"
	if strategy.get("kind", "") == "preflop": return "Preflop 100 BB approximate equilibrium · pre-solved"
	if strategy.get("kind", "") == "pushfold": return "Short-stack push-fold equilibrium · pre-solved" + ("" if strategy.spot.exact else " (multiway is approximate)")
	var street = "Turn" if strategy.get("kind", "") == "turn" else "River"
	if strategy.get("supported", false): return "%s abstract strategy · model target reached" % street if strategy.get("converged", false) else "%s solve below target · using heuristic advice first" % street
	return "Heuristic advice · no GTO solve run for this spot"
