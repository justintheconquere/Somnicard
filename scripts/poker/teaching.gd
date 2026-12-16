extends RefCounted
## Decision-specific language built only from the advisor's public-information allow-list.
const Advisor = preload("res://scripts/poker/advisor.gd")
const Eval = preload("res://scripts/poker/evaluator.gd")
const Ranges = preload("res://scripts/poker/range_model.gd")
const Feedback = preload("res://scripts/poker/decision_feedback.gd")
const UI = preload("res://scripts/ui/style.gd")

static func cards_text(cards: Array) -> String:
	var names: Array = []
	for card in cards: names.append(Eval.card_text(card))
	return " ".join(names)

static func explain(view: Dictionary, analysis: Dictionary, bb: bool) -> Dictionary:
	var state = Advisor.information(view)
	var money = func(value): return UI.money(int(value), state.big_blind, bb)
	var hero = state.seats[0]
	var action: String = analysis.action
	var cost: int = analysis.cost
	var equity: float = analysis.pot_equity * 100
	var odds: float = analysis.odds * 100
	var strategy: Dictionary = analysis.get("strategy", {})
	var mixed: bool = strategy.get("supported", false) and strategy.get("converged", false)
	var close: bool = cost > 0 and absf(analysis.call_ev) <= analysis.ev_error
	var summary: String
	if mixed:
		var frequency = 0.0
		var chosen: Dictionary = {}
		var call_option: Dictionary = {}
		var active_choices = 0
		for choice in strategy.get("frequencies", []):
			if choice.frequency >= 0.05: active_choices += 1
			if choice.action == "call": call_option = choice
			if choice.action == action and choice.amount == analysis.amount:
				frequency = choice.frequency
				chosen = choice
		var shove = strategy.get("kind", "") == "pushfold" and action == "raise"
		summary = "This %s reference: %s%s, about %.0f%%." % [{"pushfold": "short-stack equilibrium", "preflop": "preflop chart", "turn": "turn"}.get(strategy.get("kind", ""), "river"), "all-in" if shove else {"check": "check", "call": "call", "fold": "fold", "raise": "raise to"}.get(action, action), (" " + money.call(analysis.amount)) if action == "raise" and not shove else "", frequency * 100]
		if action == "fold" and call_option.has("ev"):
			summary += "Calling has a model net value of about %s; folding puts in no more chips." % Feedback.value_text(call_option.ev, state.big_blind, bb)
		elif chosen.has("ev"):
			summary += "This action's model net value is about %s; see the comparison below for alternatives." % Feedback.value_text(chosen.ev, state.big_blind, bb)
		if active_choices > 1: summary += "This is a mixed strategy: several actions have reference frequencies."
	elif action == "fold":
		summary = "Calling costs %s, and your estimated pot share %.1f%% is below the %.1f%% break-even threshold; keeping these chips is preferred." % [money.call(cost), equity, odds]
	elif action == "raise":
		summary = "Your estimated pot share is %.1f%%, an edge over the current range; value betting to %s is preferred, putting in %s more this time." % [equity, money.call(analysis.amount), money.call(analysis.amount - hero.street_bet)]
	elif action == "call":
		summary = "Calling %s has a %.1f%% threshold, and your estimated pot share is %.1f%%; %s" % [money.call(cost), odds, equity, "the two are close, a marginal decision, so avoid increasing the investment first." if close else "the current price is acceptable; calling to control the investment is preferred."]
	else:
		summary = "You can check for free now, with an estimated pot share of %.1f%%; do not grow the pot for now, keep %s." % [equity, "a chance at showdown" if state.phase == "river" else "a chance to see more cards"]
	var context = "Your hand: %s." % cards_text(state.hole)
	var position = Ranges.position(state, 0)
	var position_name: String = {"BTN": "Button", "BTN/SB": "Button/Small Blind", "SB": "Small Blind", "BB": "Big Blind", "CO": "Cutoff", "HJ": "Hijack", "UTG": "Under the Gun", "MP": "Middle Position"}.get(position, position)
	context += "You are in %s; opponents still in the hand: %d." % [position_name, analysis.opponents]
	var hand = "starting hand"
	var board_notes: Array = []
	if state.board.is_empty():
		var pair: bool = state.hole[0] % 13 == state.hole[1] % 13
		context += "This is a %s; before the flop there is no made hand from the board yet." % ["pocket pair" if pair else "suited starting hand" if int(state.hole[0] / 13) == int(state.hole[1] / 13) else "offsuit starting hand"]
	else:
		var ranked = Eval.evaluate(state.hole + state.board)
		hand = ranked.name
		context += "\nBoard: %s. Current best hand: %s." % [cards_text(state.board), hand]
		if state.board.size() == 5 and Eval.evaluate(state.board).score == ranked.score:
			board_notes.append("Your current best hand matches the board, so do not treat the board's high cards as an edge only you have.")
		var suits = [0, 0, 0, 0]
		var ranks = {}
		for card in state.board:
			suits[int(card / 13)] += 1
			ranks[card % 13] = ranks.get(card % 13, 0) + 1
		if ranked.category == 1:
			var pair_rank: int = ranked.kickers[0] - 2
			if ranks.get(pair_rank, 0) == 2:
				board_notes.append("This pair comes from the board; your two hole cards did not pair, so kickers decide the winner.")
			elif state.hole[0] % 13 == state.hole[1] % 13 and pair_rank > ranks.keys().max():
				board_notes.append("You hold an overpair, higher than every rank on the board; it has value, but it is not a guaranteed winner.")
			elif pair_rank == ranks.keys().max():
				board_notes.append("You have top pair; against continued raises, also compare kickers and the chance an opponent has two pair or three of a kind.")
		if suits.max() >= 3: board_notes.append("The board has %d cards of one suit, so an opponent may have a flush; do not ignore that just because of your %s." % [suits.max(), hand])
		if ranks.values().max() >= 2: board_notes.append("The board has a repeated rank; watch for an opponent's three of a kind or full house.")
		if state.board.size() < 5 and ranked.category < 5:
			for suit in range(4):
				var own = state.hole.filter(func(c): return int(c / 13) == suit).size()
				if own > 0 and suits[suit] + own == 4:
					board_notes.append("You have a %s flush draw, but completing the flush does not guarantee a win." % Eval.SUITS[suit])
	if board_notes.is_empty():
		board_notes.append("This hand faces %d opponents; when several stay in, do not copy heads-up calling standards." % analysis.opponents if analysis.opponents > 1 else "Only one opponent remains; focus on comparing this call price with the hands they may put more chips in with.")
	var latest: Dictionary = {}
	for observed in state.actions:
		if observed.seat != 0: latest = observed
	if not latest.is_empty():
		var word: String = {"raise": "raise", "call": "call", "check": "check", "fold": "fold"}.get(latest.action, "action")
		var name: String = view.seats[latest.seat].name
		board_notes.append("The latest opponent action is %s %s%s." % [name, word, ", raising to " + money.call(latest.size) if latest.action == "raise" else ""])
	if cost > 0 and cost == hero.stack: board_notes.append("This call puts in all your remaining chips; afterward you cannot fold to reduce the loss.")
	if analysis.eligible_pot < state.pot + cost: board_notes.append("Part of the pot is not yours to contest; the call price below only compares against chips you are eligible to win.")
	var alternatives: Array = []
	if state.legal.check:
		alternatives.append("Check: puts in 0 this time. %s" % ["Controls the pot, but also lets opponents see more cards for free." if action == "raise" else "No need to bet to continue this hand."])
	else:
		alternatives.append("Call: pay %s more, contesting a pot of %s (including this call). If no one puts in more chips later, you expect to get back about %s; %s" % [money.call(cost), money.call(analysis.eligible_pot), money.call(roundi(analysis.call_ev + cost)), "still below this call's cost." if analysis.call_ev < 0 else "judge again if another bet comes later."])
	if state.legal.get("raise", false):
		var target: int = analysis.amount if action == "raise" else state.legal.min_raise_to
		var additional: int = target - hero.street_bet
		alternatives.append("%s %s: puts in %s more this time, %s more than %s. %s" % ["Reference raise to" if mixed and action == "raise" else "Advice: raise to" if action == "raise" else "Minimum raise to", money.call(target), money.call(additional), money.call(additional - cost), "check" if cost == 0 else "call", "Hope weaker hands call; if reraised, do not go all the way automatically." if action == "raise" and not mixed else "Before growing the pot, consider which weaker hands will call and which stronger hands will continue."])
	if not state.legal.check:
		alternatives.append("Fold: put in nothing more from now on, but chips already invested do not come back; they are not a reason to keep calling.")
	var focus = "Set the price first, then decide whether to continue." if cost > 0 else "Decide the purpose of the bet first, then choose the size."
	if cost > 0:
		focus = "Key point: every %s paid contests %s; about %.1f%% pot share is needed to cover the cost." % [money.call(cost), money.call(analysis.eligible_pot), odds]
	elif action == "raise" and analysis.opponents == 1:
		var risk: int = analysis.amount - hero.street_bet
		focus = "Key point: as a pure bluff with zero showdown value, putting in %s to win %s needs an opponent fold rate above %.1f%% to break even; this is not the suggested frequency for your current hand." % [money.call(risk), money.call(state.pot), 100.0 * risk / maxf(1, state.pot + risk)]
	elif analysis.opponents > 1:
		focus = "Key point: %d opponents remain; betting must account for multiway continuing ranges and cannot copy heads-up defense ratios." % analysis.opponents
	var next_step: String
	if state.phase == "river":
		next_step = "The river is complete, with no more cards to come. Against a new bet, judge again at the new price; do not call all the way just because you called before."
	elif state.phase == "preflop":
		next_step = "After the flop, check first: is the board paired, are there draws, and how many opponents stay in? Do not stick to the end just because you put chips in before the flop."
	else:
		next_step = "After the next community card, compare your %s with the board again: flush cards, connected ranks or higher cards can all change the value of putting in more chips." % hand
	return {"summary": summary, "context": context, "focus": focus, "status": Feedback.status(analysis), "details": "Situation of this hand\n" + context + "\n\nWhat to notice\n" + "\n".join(board_notes) + "\n\nWhat if you play another way\n" + "\n\n".join(alternatives) + "\n\nPractice focus for this hand\n" + focus + "\n\nWhat to watch next\n" + next_step + "\n\nOffline approximate advice; judge with the information available at the time, not by the final win or loss."}
