extends RefCounted
## Incremental Monte Carlo job. Input is an allow-list of public state and hero cards.
## Neither the shuffled deck, opponent hole cards nor future events enter this job.
const Rank = preload("res://scripts/poker/fast_rank.gd")
const Sizing = preload("res://scripts/ui/bet_sizing.gd")
const Ranges = preload("res://scripts/poker/range_model.gd")
const River = preload("res://scripts/poker/river_cfr.gd")
const Turn = preload("res://scripts/poker/turn_cfr.gd")
const Pushfold = preload("res://scripts/poker/pushfold.gd")
const Chart = preload("res://scripts/poker/preflop_chart.gd")
var ranges
var solver
var precision = 0
var solver_started_ms = 0
var solver_budget_ms = 0
var solver_timed_out = false
var solve_enabled: bool = true
var attempts: int = 0
var state: Dictionary
var rng := RandomNumberGenerator.new()
var unknown: Array = []
var opponents: Array = []
var tiers: Array = []
var samples: int = 0
var target: int = 1600
var wins: int = 0
var ties: int = 0
var equity_sum: float = 0.0
var return_sum: float = 0.0
var return_square_sum: float = 0.0
var eligible_pot: int = 0
var cost: int = 0
var error: String = ""

static func information(view: Dictionary) -> Dictionary:
	var seats: Array = []
	for seat in view.seats:
		# "loose": the player configured this seat as an entry-level bot, shown on its badge.
		seats.append({"id": seat.id, "stack": seat.stack, "street_bet": seat.street_bet,
			"total_bet": seat.total_bet, "in_hand": seat.in_hand, "folded": seat.folded, "loose": str(seat.get("style", "")).begins_with("Beginner"),
			"charted": str(seat.get("style", "")).begins_with("Advanced")})
	return {"seats": seats, "hole": view.seats[0].hole.duplicate(), "board": view.board.duplicate(),
		"phase": view.phase, "actor": view.actor, "big_blind": view.big_blind, "pot": view.pot,
		"current_bet": view.current_bet, "legal": view.legal.duplicate(true),
		"button": view.get("button", 0), "actions": Ranges.public_actions(view), "model": Ranges.VERSION, "solver_version": River.VERSION + "+" + Turn.VERSION}

static func cache_key(view: Dictionary) -> String:
	return JSON.stringify(information(view))

func _init(view: Dictionary, sample_count: int = 1600, with_solver: bool = true, detail: int = 0) -> void:
	precision = clampi(detail, 0, 1)
	state = information(view)
	solve_enabled = with_solver
	target = maxi(1, sample_count)
	if state.actor != 0 or state.legal.is_empty() or state.hole.size() != 2 or state.phase == "complete":
		error = "Choose a decision point where it is your turn to act"
		return
	rng.seed = JSON.stringify(state).hash()
	var known = state.hole + state.board
	for card in range(52):
		if card not in known: unknown.append(card)
	for seat in state.seats:
		if seat.id != 0 and seat.in_hand and not seat.folded: opponents.append(seat.id)
	if opponents.is_empty():
		error = "No opponents to compare against"
		return
	ranges = Ranges.new(state, opponents, known)
	cost = state.legal.call_amount
	# Snapshot pots after hero calls, with no further contributions assumed.
	# Hero cannot win tiers above their own contribution cap.
	var contributions: Array = []
	var levels: Array = []
	for seat in state.seats:
		var amount: int = seat.total_bet + (cost if seat.id == 0 else 0)
		contributions.append(amount)
		if amount > 0 and amount not in levels: levels.append(amount)
	levels.sort()
	var previous: int = 0
	for level in levels:
		var amount: int = 0
		var eligible: Array = []
		for seat in state.seats:
			if contributions[seat.id] >= level:
				amount += level - previous
				if seat.in_hand and not seat.folded: eligible.append(seat.id)
		previous = level
		if 0 in eligible:
			tiers.append({"amount": amount, "eligible": eligible})
			eligible_pot += amount

func step(batch: int = 12) -> void:
	if error != "": return
	if not ranges.ready:
		ranges.prepare_step(maxi(12, batch))
		return
	if samples >= target:
		if solve_enabled:
			if solver == null:
				# Turn abstraction on the turn, river abstraction on the river.
				if state.board.size() == 4: solver = Turn.new(state, 1200 if precision else 600, precision)
				else: solver = River.new(state, 2400 if precision else 1200, precision)
				solver_started_ms = Time.get_ticks_msec()
			# UI may set a wall-clock budget. Headless numerical tests have no time cutoff.
			if solver_budget_ms > 0 and Time.get_ticks_msec() - solver_started_ms >= solver_budget_ms:
				solver_timed_out = true
				return
			solver.step()
		return
	for iteration in range(mini(batch, target - samples)):
		var holes: Array = []
		for retry in range(64):
			attempts += 1
			holes = ranges.draw_joint(rng)
			if not holes.is_empty(): break
		if holes.is_empty():
			if attempts > target * 500:
					error = "Too many range conflicts; not enough valid samples. No advice for this spot."
			return
		var used: Array = []
		for hole in holes: used.append_array(hole)
		var pool = unknown.filter(func(c): return c not in used)
		var missing: int = 5 - state.board.size()
		for index in range(missing):
			var other = rng.randi_range(index, pool.size() - 1)
			var card = pool[index]
			pool[index] = pool[other]
			pool[other] = card
		var board: Array = state.board + pool.slice(0, missing)
		var scores = {0: Rank.score(state.hole + board)}
		for i in range(opponents.size()): scores[opponents[i]] = Rank.score(holes[i] + board)
		var best: int = scores.values().max()
		var tied: int = scores.values().count(best)
		if scores[0] == best:
			equity_sum += 1.0 / tied
			if tied == 1: wins += 1
			else: ties += 1
		var returned: float = 0.0
		for tier in tiers:
			var top: int = -1
			var count: int = 0
			for id in tier.eligible:
				if scores[id] > top:
					top = scores[id]
					count = 1
				elif scores[id] == top: count += 1
			if scores[0] == top: returned += float(tier.amount) / count
		return_sum += returned
		return_square_sum += returned * returned
		samples += 1

func is_done() -> bool:
	return error != "" or (samples >= target and (not solve_enabled or solver_timed_out or (solver != null and (not solver.supported or solver.iterations >= solver.target))))

func progress_text() -> String:
	if ranges != null and not ranges.ready: return "Updating opponent range · %d / %d combos" % [ranges.cursor, ranges.combos.size()]
	if samples < target: return "Estimating range equity · %d / %d" % [samples, target]
	var street = "turn" if state.board.size() == 4 else "river"
	if solver != null and solver.ready: return "Solving %s abstract strategy · %d / %d" % [street, solver.iterations, solver.target]
	return "Preparing public ranges for both sides for %s strategy..." % street

func result() -> Dictionary:
	if error != "": return {"error": error}
	if samples == 0: return {}
	var equity: float = equity_sum / samples
	var expected_return: float = return_sum / samples
	var variance: float = maxf(0.0, return_square_sum / samples - expected_return * expected_return)
	var ev: float = expected_return - cost
	var uncertainty: float = 1.96 * sqrt(variance / samples)
	var action: String = "check" if state.legal.check else "call"
	var reason: String
	var amount: int = 0
	if cost > 0 and ev < -maxf(uncertainty, state.big_blind * 0.15):
		action = "fold"
		reason = "Against the opponent range inferred from public actions, the expected return is not enough to cover the call cost; folding is preferred."
	elif cost > 0:
		reason = "The call cost is compatible with the expected return; control the investment first and watch for later betting pressure."
		if absf(ev) <= uncertainty: reason = "This decision is near the margin; within simulation error, calling and folding are hard to tell apart. Control the investment and judge with the opponent's actual range."
	else:
		reason = "You can see more cards for free; when the strength edge is not clear enough for a value bet, check to control the pot."
	# Conservative teaching heuristic, NOT a solver or an optimal EV comparison.
	var strong: bool = equity > maxf(0.60, 1.0 / (opponents.size() + 1) + 0.20)
	if strong and state.legal.get("raise", false) and ev >= uncertainty:
		action = "raise"
		amount = Sizing.from_bb(3.0, state.big_blind, state.legal) if state.phase == "preflop" and state.current_bet <= state.big_blind else Sizing.from_pot(0.5, state)
		reason = "This hand has a strength edge over the inferred range, so a value bet is reasonable. This amount is a heuristic size; still consider the opponent's continuing range. It is not the optimal raise EV."
	var strategy: Dictionary = solver.result() if solver != null else {"supported": false, "reason": "This spot teaches range equity and pot odds; no equilibrium solve was run."}
	# Precomputed preflop tables replace the heuristic wherever the spot is covered.
	var short: Dictionary = Pushfold.strategy(state, 0, state.hole)
	if short.is_empty(): short = Chart.strategy(state, 0, state.hole)
	if not short.is_empty(): strategy = short
	if strategy.is_empty() and solver != null:
		strategy = {"supported": false, "preparing": solver.supported, "precision": precision, "reason": "The abstract tree is still preparing; no strategy frequencies are available yet."}
	if solver_timed_out:
		strategy["budget_limited"] = true
		strategy["converged"] = false
		strategy["reason"] = "This calculation reached its time budget; current frequencies are for observation only. More budget allows a finer calculation. " + strategy.get("reason", "")
	if strategy.get("supported", false) and strategy.converged:
		var most = strategy.frequencies[0]
		for choice in strategy.frequencies:
			if choice.frequency > most.frequency: most = choice
		action = most.action
		amount = most.amount
		reason = short.reason if not short.is_empty() else "Frequencies come from a restricted game over both ranges: a bet may gain value or use weak hands to earn folds. The EV below compares your hand-strength bucket; do not decide on raw equity alone, and do not always pick the highest-frequency action."
	return {"equity": equity, "win": float(wins) / samples, "tie": float(ties) / samples,
		"pot_equity": expected_return / eligible_pot if eligible_pot > 0 else 0.0,
		"cost": cost, "eligible_pot": eligible_pot, "odds": float(cost) / eligible_pot if eligible_pot > 0 else 0.0,
		"call_ev": ev, "ev_error": uncertainty, "samples": samples, "opponents": opponents.size(),
		"action": action, "amount": amount, "reason": reason, "ranges": ranges.summaries,
		"strategy": strategy, "model": Ranges.VERSION, "acceptance": float(samples) / maxi(1, attempts),
		"equity_error": 0.98 / sqrt(float(samples))}
