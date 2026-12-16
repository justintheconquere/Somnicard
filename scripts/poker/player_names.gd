extends RefCounted
## Stable seat identities shared by offline play and training.
const DEFAULTS = ["Xiaoxia", "Alan", "Milo", "Qinghe", "Noah", "Chengzi", "Ache", "Xingye"]
## One line of character for each seat's portrait. It describes the character, not the
## play: difficulty and style are set per seat and shown next to it.
const BIOS = [
	"A regular in a straw hat, here for the sunshine.",
	"Never takes off the scarf; talks slow and thinks slow.",
	"Plays with headphones on; they say it is their heartbeat.",
	"A fresh sprout, serious about every hand.",
	"A former captain; reads the wind before acting.",
	"Can't stop laughing; hard to read their cards.",
	"Sunglasses on the head; confidence written all over.",
	"A night owl, sharper the later it gets."]

static func for_seat(id: int) -> String:
	return "You" if id == 0 else DEFAULTS[clampi(id - 1, 0, DEFAULTS.size() - 1)]

static func clean(value: Variant, limit: int = 12) -> String:
	if not value is String: return ""
	var out = ""
	for c in value:
		if c.unicode_at(0) >= 32 and c.unicode_at(0) != 127: out += c
	return out.strip_edges().left(limit)

static func normalize(raw: Variant) -> Array:
	var out: Array = []
	for i in range(8):
		var name = clean(raw[i] if raw is Array and i < raw.size() else DEFAULTS[i])
		out.append(name if name != "" else DEFAULTS[i])
	return out
