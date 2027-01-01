class_name Profile
extends RefCounted
## What stays with the player between nights: rank, today's tasks and the chosen character.
const RANKS := ["שכן חדש", "מציץ מהחלון", "זוכר", "שומר זיכרונות", "בלש לילה", "עד ראייה", "מי שלא נמחק"]
const NEED := [0, 120, 320, 640, 1100, 1800, 2800]
## look, name, rank needed
const LOOKS := [["m08", "עומר", 0], ["n4", "טל", 0], ["f04", "נועה", 0], ["n2", "שיר", 0], ["h10", "עידו", 1], ["h3", "ליאם", 2], ["n6", "אבי", 3], ["h6", "מיכל", 4]]
## id: text, how many, reward
const TASKS := {
	"kill": ["לגרש 20 מוחקים", 20, 90], "wave": ["לעבור 4 גלים", 4, 80], "break": ["לשבור 5 דברים (מוטי לא ישמח)", 5, 50],
	"gap": ["למצוא 6 דברים שנמחקו", 6, 80], "jar": ["להרים 5 זיכרונות בשוק", 5, 50], "seeds": ["לזרוק 6 חופנים של גרעינים", 6, 40],
	"digit": ["לגלות 4 ספרות בחושך", 4, 50], "neighbour": ["להרגיז את מוטי 3 פעמים", 3, 50], "chapter": ["לסיים פרק", 1, 120], "stun": ["לסנוור 3 שומרים", 3, 70],
}

static func xp(g) -> int: return int(g.load_value("profile", "xp", 0))

static func rank(points: int) -> int:
	var r := 0
	for i in NEED.size(): if points >= NEED[i]: r = i
	return r

static func add_xp(g, n: int) -> void:
	var before := rank(xp(g))
	g.save_value("profile", "xp", xp(g) + n)
	var after := rank(xp(g))
	if after > before:
		var t: String = "דרגה חדשה: " + RANKS[after]
		for l in LOOKS: if l[2] == after: t += "  ·  נפתחה דמות: " + l[1]
		g.notice(t)

## The same three tasks for everybody on the same date.
static func today(g) -> Array:
	var r := RandomNumberGenerator.new()
	r.seed = Market.today() * 7 + 3
	var pool := TASKS.keys()
	var out := []
	for i in 3:
		var id: String = pool.pop_at(r.randi() % pool.size())
		var have: int = g.load_value("tasks", "%d_%s" % [Market.today(), id], 0)
		out.append({"id": id, "text": TASKS[id][0], "have": have, "need": TASKS[id][1], "reward": TASKS[id][2]})
	return out

static func track(g, id: String, n := 1) -> void:
	for t in today(g):
		if t.id != id or t.have >= t.need: continue
		var have := mini(t.need, t.have + n)
		g.save_value("tasks", "%d_%s" % [Market.today(), id], have)
		if have >= t.need:
			g.notice("משימה הושלמה: %s  (+%d)" % [t.text, t.reward])
			add_xp(g, t.reward)

static func look(g) -> int:
	var i: int = g.load_value("profile", "look", 0)
	return i if i >= 0 and i < LOOKS.size() and rank(xp(g)) >= LOOKS[i][2] else 0
