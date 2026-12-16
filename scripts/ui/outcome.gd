extends RefCounted
const UI = preload("res://scripts/ui/style.gd")

static func net(view: Dictionary, id: int) -> int:
	return int(view.result.payouts.get(id, 0)) - int(view.result.contributions[id])

static func net_text(view: Dictionary, id: int, bb: bool) -> String:
	var amount = net(view, id)
	return ("Net win +" if amount > 0 else "Net loss " if amount < 0 else "Even ") + UI.money(absi(amount), view.big_blind, bb)

static func summary(view: Dictionary) -> String:
	var shared: Array = []
	for i in range(view.result.pots.size()):
		if view.result.pots[i].winners.size() > 1:
			shared.append("Pot" if view.result.pots.size() == 1 else "Main pot" if i == 0 else "Side pot %d" % i)
	if not shared.is_empty(): return "Split " + ", ".join(shared)
	if view.result.pots.size() > 1: return "Main pot / side pots awarded"
	var names: Array = []
	for id in view.result.payouts:
		if view.result.payouts[id] > 0: names.append(view.seats[id].name)
	return ", ".join(names) + (" wins the pot" if names.size() == 1 else " win the pot")
