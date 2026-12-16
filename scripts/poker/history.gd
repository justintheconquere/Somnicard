extends RefCounted
## Versioned local records. Rebuild through the rules engine before trusting a file.
const Table = preload("res://scripts/poker/table.gd")
const DIRECTORY = "user://hands"
const MAX_BYTES = 3 * 1024 * 1024

static func hand_id(record: Dictionary) -> String:
	# Stable across JSON roundtrips, partial sessions and older records. Not a deck encoding.
	if not record.get("starting_stacks") is Array or not record.get("deck") is Array: return "Pending check"
	var stacks: Array = []
	var deck: Array = []
	for chips in record.get("starting_stacks", []): stacks.append(int(chips) if chips is float or chips is int else str(chips))
	for card in record.get("deck", []): deck.append(int(card) if card is float or card is int else str(card))
	var identity = [int(record.get("hand", 0)), int(record.get("button", 0)), int(record.get("small_blind", 5)), int(record.get("big_blind", 10)), stacks, deck]
	return "SC-" + JSON.stringify(identity).sha256_text().left(16).to_upper()

static func save(record: Dictionary, filename: String, directory: String = DIRECTORY) -> Error:
	if filename.get_file() != filename or not filename.ends_with(".json"): return ERR_INVALID_PARAMETER
	var err = DirAccess.make_dir_recursive_absolute(directory)
	if err != OK: return err
	var path = directory.path_join(filename)
	var file = FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null: return FileAccess.get_open_error()
	file.store_string(JSON.stringify(record))
	file.flush()
	err = file.get_error()
	file.close()
	if err != OK: return err
	return DirAccess.rename_absolute(path + ".tmp", path)

static func files(directory: String = DIRECTORY) -> Array:
	var found: Array = []
	if not DirAccess.dir_exists_absolute(directory): return found
	for name in DirAccess.get_files_at(directory):
		if name.ends_with(".json"): found.append(name)
	found.sort()
	found.reverse()
	return found

static func read_record(path: String) -> Dictionary:
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null: return {"error": "Cannot read hand file"}
	if file.get_length() > MAX_BYTES: return {"error": "Hand file is too large"}
	var parser = JSON.new()
	if parser.parse(file.get_as_text()) != OK or not parser.data is Dictionary: return {"error": "Record format is corrupt"}
	return {"record": parser.data}

static func _integer(value, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value == int(value) and value >= low and value <= high

static func replay(record: Dictionary, require_complete: bool = true) -> Dictionary:
	if record.get("schema_version") != 1: return {"error": "Unsupported record version"}
	var stacks = record.get("starting_stacks")
	var deck = record.get("deck")
	var events = record.get("events")
	if not stacks is Array or stacks.size() < 2 or stacks.size() > Table.MAX_SEATS: return {"error": "Invalid seat data"}
	for chips in stacks:
		if not _integer(chips, 0, 100000000): return {"error": "Invalid chip data"}
	if not _integer(record.get("small_blind"), 1, 1000000) or not _integer(record.get("big_blind"), 1, 1000000): return {"error": "Invalid blind data"}
	if record.big_blind < record.small_blind: return {"error": "Invalid blind sizes"}
	if not _integer(record.get("button"), 0, stacks.size() - 1) or not _integer(record.get("hand"), 1, 100000000): return {"error": "Invalid hand number"}
	if not deck is Array or deck.size() != 52: return {"error": "Invalid deck data"}
	var cards: Array = []
	for card in deck:
		if not _integer(card, 0, 51): return {"error": "Invalid deck data"}
		cards.append(int(card))
	if not events is Array or events.size() > 1000: return {"error": "Invalid action log"}
	var game = Table.new(stacks, int(record.small_blind), int(record.big_blind))
	if record.get("seat_names") is Array:
		for i in range(mini(stacks.size(), record.seat_names.size())):
			var name = preload("res://scripts/poker/player_names.gd").clean(record.seat_names[i], 12)
			if name != "": game.seats[i].name = name
	game.hand_number = int(record.hand) - 1
	var frames: Array = []
	game.event_observer = func(event, snapshot):
		# An event may be emitted between rule transitions: only explicit decision
		# frames are actionable. Public runout streets remain separate visible steps.
		snapshot.actor = -1
		snapshot.legal = {}
		frames.append({"event": event, "view": snapshot, "decision": false})
	var err = game.start_hand(int(record.button), cards)
	if err != "": return {"error": err}
	for event in events:
		if not event is Dictionary: return {"error": "Action format is corrupt"}
		if event.get("kind") != "action": continue
		if not _integer(event.get("seat"), 0, stacks.size() - 1) or not _integer(event.get("to"), 0, 900000000): return {"error": "Bet format is corrupt"}
		if event.get("action") not in ["fold", "check", "call", "raise"]: return {"error": "Unknown action"}
		frames.append({"event": {"kind": "decision", "seat": game.actor}, "view": game.view_for(0), "decision": true})
		err = game.act(int(event.seat), event.action, int(event.to))
		if err != "": return {"error": "Cannot rebuild hand: " + err}
	game.event_observer = Callable()
	if require_complete and game.phase != "complete": return {"error": "Record is not complete"}
	# JSON normalization makes integer dictionary keys comparable after loading.
	var actual = JSON.parse_string(JSON.stringify(game.record_state()))
	var expected = JSON.parse_string(JSON.stringify(record))
	if actual.events != expected.events or actual.result != expected.get("result"): return {"error": "Record does not match rules replay"}
	return {"frames": frames, "record": record, "net": game.seats[0].stack - int(stacks[0]), "final": game.view_for(0), "game": game}
