extends Node
## Mood, clock, stats and the top-level state machine.
##
## DESKTOP_IDLE -> INTERRUPT_TRANSITION -> MINIGAME -> DESKTOP_IDLE ... -> DAY_SUMMARY -> DESKTOP_IDLE
## Any state except BOOT may go to COLLAPSE_ENDING. COLLAPSE_ENDING -> BOOT restarts the run.

enum State { BOOT, DESKTOP_IDLE, INTERRUPT_TRANSITION, MINIGAME, DAY_SUMMARY, COLLAPSE_ENDING, NEW_JOB }
enum Game { NONE, PING, POSTBOX, REPACK, RESALE, BREAK, JOBS, PROJECTS, LATE, MEET, AGENT }

const TRANSITIONS := {
	State.BOOT: [State.DESKTOP_IDLE],
	State.DESKTOP_IDLE: [State.INTERRUPT_TRANSITION, State.DAY_SUMMARY, State.COLLAPSE_ENDING, State.BOOT],
	State.INTERRUPT_TRANSITION: [State.MINIGAME, State.COLLAPSE_ENDING],
	State.MINIGAME: [State.DESKTOP_IDLE, State.DAY_SUMMARY, State.COLLAPSE_ENDING, State.NEW_JOB],
	State.DAY_SUMMARY: [State.DESKTOP_IDLE, State.COLLAPSE_ENDING],
	State.COLLAPSE_ENDING: [State.BOOT],
	State.NEW_JOB: [State.BOOT],
}

# ---- tuning -------------------------------------------------------------
const MOOD_MAX := 100.0
const MOOD_START := 78.0
const TIER_FLOORS := [0.0, 0.0, 30.0, 50.0, 70.0]   # tier n starts at TIER_FLOORS[n]
const TIER_NAMES := ["collapsed", "rotting", "bruised", "frayed", "steady"]
const DAY_START_MIN := 9 * 60
const DAY_END_MIN := 18 * 60
const DAY_REAL_SECONDS := 150.0                    # one workday of desktop time
const DRAIN_BASE := 0.175                          # mood / s on the desktop
const DRAIN_PER_DAY := 0.015
const DRAIN_PER_TAB := 0.02
const DRAIN_PER_PILE_ITEM := 0.001
const DEAL_SECONDS := 60.0                         # a CartGrave flash deal
const DROP_SECONDS := 25.0                         # a ScentVault price drop
const BUY_LIFT := 3.0                              # the hit of buying, now
const BUY_DEBT := 3.0                              # and what it costs tomorrow
const BUY_USES := 2                                # a purchase lifts you twice more, the next two mornings
const USE_LIFT := 0.75
const DRAIN_PER_CLUTTER := 0.01                   # then it is clutter: 4x a heap item's drain
const DRAIN_PER_GONE_PROP := 0.008                # (M1-41) a prop for someone who's gone: the heaviest thing on the heap
const PROP_WAIT_LIFT := 0.5                       # each morning, per prop still waiting for its day
const PROP_WAIT_LIFT_MAX := 2.0
const PROP_GONE_DOOR_LIFT := 4.0                  # letting go of a prop for someone gone (Repack)
const DRAIN_PER_SHOWN_PROP := 0.004               # (M1-42) it had its day and nothing happened
const MEET_LISTEN := -0.35                        # (M1-43) per slide: meetings are dull
const MEET_WATCH := 0.4                           # per slide, watching their tile
const MEET_DRIFT := 0.5                           # per slide, somewhere else entirely
const DREAM_LIFT := 2.0                            # (M1-44) finishing a daydream, more for each further one
const DREAM_LIFT_STEP := 0.5
const DREAM_DEBT := 1.0                            # and tomorrow is a bit further from it
const DREAM_AGAIN := 0.5                           # the same dream with somebody else in it: half
const MEET_CUE := 0.6                            # chance her name reaches her on the key slide, if she is away
const MEET_CUE_PER_HEAT := 0.04                   # ...less the deeper she is in it
const MEET_CUE_MIN := 0.25
const MEET_DISCUSSED_STING := 1.2                 # a missed ask lands harder than it reads
const MEET_DOUBT_EVERY := 3                       # every third ask she missed leaves a doubt for the rest of the run
const MEET_GLIMMER := 0.15                        # per slide watched: they nodded, they laughed
const MEET_GLIMMER_LIFT := 3.0
const YES_LIFT := 1.0                             # (M1-47) agreeing to something because they might be there
const YES_DEBT := 3.0
const HUNT_MIN := 10.0                            # the long way past them, on a break
const HUNT_ODDS := 0.4                            # that they're there, less each time today
const HUNT_LESS := 0.12
const HUNT_MAX := 3                               # a day
const HUNT_KEEP := 0.3                            # chance a lucky one leaves something for the heap
const HUNT_STING := 0.5
const GLIMMER_LIFT := 2.0                         # a small thing that arrives by itself
const GLIMMER_DAY := 0.6                          # chance of one, each day
const JONAS_GONE := 10                            # his last day was yesterday
const MEET_SLOTS := {"standup": 570, "filler": 660, "story": 840, "late": 960}   # minutes of the day
const REVEAL_DAYS := [1, 3]                       # a promise comes due this many days after the prop
const REVEAL_CRUMB := 0.25                        # the odds of a crumb; blow below; nothing the rest
const REVEAL_BLOW := 0.05
const REVEAL_BLOW_PER_HEAT := 0.01                # hotter, the more there is to crack (above heat 5)
const REVEAL_CRUMB_LIFT := 6.0
const REVEAL_NOTHING_STING := 1.5
const REVEAL_BLOW_DROP := 5.0
const DRAIN_PER_DOUBT := 0.004                     # each time a buyer made her doubt herself (M1-29)
const HABIT_EASE := 0.03                           # each self-care habit (a 2+ day streak) eases the drain 3% (M1-31, M1-37)
const HABITS := ["water", "walk", "cook", "call"]
# the mood economy of a workday (M1-37): one place, so the balance sim and the game agree
const TAB_CLOSE_LIFT := [0.0, 0.15, 0.3, 0.4, 0.4]   # closing a tab, by tier
const ANSWER_LIFT := 0.3                            # answering a notification yourself
const MISS_HIT := -3.0                              # letting it time out
const PING_CALM := 1.0                              # a calm reply in her own words, per round
const PING_FOLD := -2.0
const PING_BACKFIRE := -5.0                         # at tier 2, calm can come out short
const PING_SHARP := -8.0
const MAIL_OWN := 2.0                               # a mail in her own words
const MAIL_HEDGED := 0.5
const RESTORE := 26.0                               # a night's sleep
const RESTORE_PER_PILE := 0.12                      # less of it for each thing on the heap
const RESTORE_MIN := 4.0
## a night can only bring her back so far; the rest of a good day is spent
const MORNING_CAP := 0.8                            # no morning starts above this
const AWAY_FREE := 30.0                             # minutes a day away from work that nobody notices
const AWAY_DEBT := 0.08                             # past that, each minute waits for her tomorrow
const REJECT_HIT := {"own": -2.0, "hat": -1.0, "easy": -0.5}   # a no hurts more the more of her was in it
# money (M1-33): a small balance, rent before payday, an overdraft that weighs on her
const BALANCE_START := 520.0
const RENT := 420.0                                # rent and bills, day 3 and every 7 days after
const PAY := 700.0                                 # pay, day 5 and every 7 days after
const RENT_DAY := 3
const PAY_DAY := 5
const OVERDRAFT_LIMIT := -250.0                    # past this the card is declined
const OVERDRAFT_FEE := 8.0                         # each morning in the red
const DRAIN_IN_RED := 0.012                        # the drain while the balance is below zero
# hobbies (M1-35): five stages; past the gear (stage 3+) it takes more than it gives
const HOBBY_SMALL_LIFT := [3.0, 3.0, 2.0, 0.0, -1.0]   # "a little", by stage
const HOBBY_DEEP_LIFT := [4.0, 4.0, 5.0, 2.0, -3.0]    # "go deeper", by the stage it leaves
const HOBBY_SMALL_MIN := 20.0
const HOBBY_DEEP_MIN := 45.0
const HOBBY_LINE := 3                               # the thin line: from here it drains
const HOBBY_TOP := 4                                # deeper than this is the crash
const DRAIN_PER_HOBBY_STAGE := 0.02                 # per stage past the line's eve
const HOBBY_HERS_DAYS := 3                          # kept small this many days: it's hers
const HOBBY_AUDIENCE_LIFT := 1.0                    # (M1-45) extra per session while it is for someone
const HOBBY_ALONE_DAYS := 2                         # its audience is gone: left alone this long, it collapses
const HOBBY_OWN_LIFT := 6.0                         # it was for someone, and now it is hers
const HOBBY_COLLAPSE_DROP := 5.0
const HOBBY_NIGHT_PULL := 0.6                       # chance a night pulls her a stage deeper
# crushes (M1-36): a kind word grows in her head. nothing ever happens.
const CRUSH_SEED := 0.6                             # chance a kind word sticks, if no crush yet
const CRUSH_MAX := 10
const CRUSH_REALITY := 0.3                          # chance a night at heat 5+ brings reality
# the fire (M1-46): the heat of a crush is what she has against the office. It multiplies the drain.
const FIRE_WARM := 0.045                            # less drain per heat, up to FIRE_HOT - 1
const FIRE_HOT := 8                                 # from here it burns her too
const FIRE_BURN := 0.03                             # more drain per heat from FIRE_HOT
const FIRE_SLEEP := 1.0                             # sleep lost each night per heat from FIRE_HOT
const FIRE_REALITY := 0.03                          # and reality comes sooner, per heat from FIRE_HOT
const FIRE_COLD_FREE := 2                           # days without anyone before it gets colder
const FIRE_COLD := 0.08                             # more drain per cold day; each habit, and a hobby of her own, is a day less
const FIRE_COLD_MAX := 0.5
const GAP_DRAIN := [1.6, 1.3, 1.1]                  # the grey days after someone: the drain by day, then the colour is back
const GAP_SEED := 0.95                              # chance a kind word sticks on a grey day
const GAP_RELIGHT := 4.0                            # and what it lifts, on top
const GAP_THAW := 4.0                               # what it lifts when the colour comes back by itself

const AGENT_EVERY := 7                               # (M1-49) Yesly bills her once a week
const AGENT_EASE := 0.8                              # nobody asks her for anything: the drain is lighter
const DRAIN_PER_COMPANY := 0.006                     # but somebody works at all these places
const AGENT_PAY := 240.0                             # payday, per extra job it got her
const AGENT_USES := 3                                # how often a day the free time can be spent
const AGENT_LIFT := [3.0, 1.5, 0.0]                  # and what each time does, less and less
const AGENT_MINUTES := 40.0
const AGENT_YES_PILE := 3                            # every third yes lands on the heap
const AGENT_END_DAYS := 5                            # the soonest it can end, in days since she hired it
const AGENT_END_AT := 9                              # and how far into one thing she has to be

signal state_changed(from: int, to: int)
signal mood_changed(value: float, tier: int)
signal tier_changed(old_tier: int, new_tier: int)
signal pile_added(item_id: String)
signal pile_changed                 # something came off the heap (M1-24): redraw it
signal clock_changed(minutes: int)
signal balance_changed(eur: float)
signal hobby_started(id: String)

var state: int = State.BOOT
var game: int = Game.NONE
var mood: float = MOOD_START
var tier: int = 4
var day: int = 1
var clock_min: float = DAY_START_MIN
var pile: Array[String] = []
var next_day_debt: float = 0.0   # mood owed tomorrow (e.g. an AI reply that agreed to Saturday)
var debug_freeze_mood := false
var shop := {}        # FOMO state of the two shops (M1-22), see start_day() and buy()
var listings: Array = []   # Secondly (M1-29): {"id", "name", "price"}, waiting for a buyer
var doubt := 0             # times a buyer made her doubt herself; it never resets in a run
var habits := {}           # self-care streaks in days (M1-31): {"walk": 3, ...}
var last_call_day := 0
var applications: Array = []   # Connectinn (M1-32): {"job", "style", "due", "status", "score"}
var job_news: Array = []       # what Connectinn has to tell her this morning
var balance := BALANCE_START   # euros (M1-33)
var money_news: Array = []     # this morning's rent, pay and fees: [kind, eur]
var hobby := {}                # (M1-35) {"id", "stage", "gear", "small_days", "done_day", "since", "hers", "for", "was_for", "alone"}
var hobbies_dropped: Array = []   # ids she burned out on; they don't come back this run
var hobby_news: Array = []     # this morning's lines from her project
var hobby_cool := 0            # no new hobby before this day (the day after a crash)
var _hobby_defs := {}
var _hobby_extra := {}         # (M1-45) mirror, adopt, reaim
var crush := {}                # (M1-36) {"name", "role", "word", "heat", "since", "fed_day", "lurks_day", "lurks"}
var crushes_over: Array = []   # names: once it's over, it's over
var crush_news: Array = []
var forum := {"thread": 0, "shown": 0, "read": []}   # Threadbare: which thread, how many replies she's read
var _crush_data := {}
var _eyes := {}                # (M1-47) data/eyes.json
var gap := 0                   # (M1-46) which grey day after a crush it is, 0 for none
var gap_for := ""              # who it is after
var cold := 0                  # nights in a row without anyone, outside the gap
var chain: Array = []          # everyone it has been this run: {"name", "word", "since", "until"}
var _bags := {}                # (M1-38) no-repeat line pools: key -> indices not drawn yet
var seen_story := {}           # (M1-38) ping/postbox ids already played this run, in order
var ping_recent: Array = []    # (M1-38) [contact, role] of recent Ping threads, newest first
const APPLY_ODDS := {"own": 0.15, "hat": 0.04, "easy": 0.012}   # chance of an interview
const OFFER_ODDS := [0.05, 0.25, 0.5]                          # by own answers in the interview
var props := {}        # (M1-41) uid -> {"uid", "item", "name", "for", "promise", "day", "state", "source"}
var pile_prop: Array = []   # parallel to `pile`: the prop uid of each heap item, 0 if it is just stuff
var _next_prop := 1
var _props_data := {}
var as_discussed: Array = []   # (M1-43) asks she missed in meetings; they land later as messages
var _meet_data := {}
var dreamt := {}              # (M1-44) dream id -> the first name she dreamt it with
var dream_keep := {}          # dream id -> the phrase she took out of it
var dream_used := false       # one new dream per meeting
var dream_flat := false       # what she's looking at now has nothing left in it
var _dream_data := {}
var reveal_news: Array = []   # (M1-42) this morning's reveal: [{"uid", "outcome", "line", "who"}]
var owned: Array = []  # purchases: {"uses": mornings of lift left, "lift": per use}; 0 uses = clutter

var agent := {}        # (M1-49) {"since", "on", "bill", "yes", "companies", "cancel", "today", "free": {"things", "live", "film"}}
var agent_news: Array = []
var _agent_data := {}
var stats := {}       # per-day counters, reset by start_day()
var run_stats := {}   # whole-run counters


func _ready() -> void:
	reset_run()


func reset_run() -> void:
	mood = MOOD_START
	tier = tier_for(mood)
	day = 1
	pile.clear()
	pile_prop.clear()
	props = {}
	_next_prop = 1
	reveal_news.clear()
	as_discussed.clear()
	dreamt = {}
	dream_keep = {}
	dream_used = false
	dream_flat = false
	next_day_debt = 0.0
	run_stats = _blank_stats()
	shop = {}
	owned.clear()
	listings.clear()
	doubt = 0
	habits = {}
	for h in HABITS:
		habits[h] = 0
	last_call_day = 0
	applications.clear()
	job_news.clear()
	money_news.clear()
	hobby = {}
	hobbies_dropped.clear()
	hobby_news.clear()
	hobby_cool = 0
	crush = {}
	crushes_over.clear()
	crush_news.clear()
	gap = 0
	gap_for = ""
	cold = 0
	chain.clear()
	agent = {}
	agent_news.clear()
	forum = {"thread": 0, "shown": 0, "read": []}
	_bags = {}
	seen_story = {}
	ping_recent.clear()
	set_balance(BALANCE_START)
	start_day()


func _blank_stats() -> Dictionary:
	return {"tabs_closed": 0, "tabs_left": 0, "replies_self": 0, "replies_ai": 0,
		"conflicts": 0, "folded": 0, "drafts_abandoned": 0, "notifications_missed": 0,
		"items_binned": 0, "items_kept": 0, "items_piled": 0, "pile_added": 0, "mood_start": 0.0,
		"purchases": 0, "deals_missed": 0, "spent": 0.0, "things_used": 0, "things_to_clutter": 0,
		"resold": 0, "earned": 0, "doubts": 0, "blocked": 0, "breaks": 0, "applied": 0, "rejections": 0, "interviews": 0}


func start_day() -> void:
	stats = _blank_stats()
	stats["mood_start"] = mood
	clock_min = DAY_START_MIN
	# the deal carousel keeps its place across days; stock and price drops are new every morning
	shop = {"deal": shop.get("deal", 0), "edition_bought": shop.get("edition_bought", {}), "has_it": shop.get("has_it", false), "it_in": 60.0, "deal_left": DEAL_SECONDS, "warned": false,
		"stock": 3, "stock_in": 9.0, "drops": {}, "bought": {}, "drop_in": 20.0, "v": 0}


# ---- state machine --------------------------------------------------------
func can_transition(to: int) -> bool:
	return to in TRANSITIONS.get(state, [])


func transition(to: int, minigame: int = Game.NONE) -> bool:
	if not can_transition(to):
		push_warning("illegal transition %s -> %s" % [State.keys()[state], State.keys()[to]])
		return false
	var from := state
	state = to
	if to == State.INTERRUPT_TRANSITION or to == State.MINIGAME:
		if minigame != Game.NONE:
			game = minigame
	elif to != State.COLLAPSE_ENDING:
		game = Game.NONE
	state_changed.emit(from, to)
	return true


func state_name(s: int = -1) -> String:
	return State.keys()[state if s < 0 else s]


# ---- mood -----------------------------------------------------------------
static func tier_for(v: float) -> int:
	if v <= 0.0:
		return 0
	for t in range(4, 0, -1):
		if v >= TIER_FLOORS[t]:
			return t
	return 1


func add_mood(delta: float) -> void:
	if debug_freeze_mood and delta < 0.0:
		return
	set_mood(mood + delta)


func set_mood(v: float) -> void:
	mood = clampf(v, 0.0, MOOD_MAX)
	var t := tier_for(mood)
	if t != tier:
		var old := tier
		tier = t
		tier_changed.emit(old, t)
	mood_changed.emit(mood, tier)


func mood01() -> float:
	return mood / MOOD_MAX


func tick_desktop(delta: float, open_tabs: int) -> void:
	var drain := DRAIN_BASE + DRAIN_PER_DAY * (day - 1) + DRAIN_PER_TAB * open_tabs \
		+ DRAIN_PER_PILE_ITEM * pile.size() + DRAIN_PER_CLUTTER * clutter() + DRAIN_PER_DOUBT * doubt \
		+ DRAIN_PER_GONE_PROP * props_in("gone") + DRAIN_PER_SHOWN_PROP * props_in("shown") \
		+ (DRAIN_IN_RED if balance < 0.0 else 0.0) \
		+ DRAIN_PER_HOBBY_STAGE * maxf(0.0, hobby_stage() - (HOBBY_LINE - 1)) 
	drain *= (1.0 - HABIT_EASE * habits_kept()) * fire_mult()
	if agent_on():
		drain = drain * AGENT_EASE + DRAIN_PER_COMPANY * agent["companies"].size()
	add_mood(-drain * delta)
	var before := int(clock_min)
	clock_min = minf(clock_min + delta * (DAY_END_MIN - DAY_START_MIN) / DAY_REAL_SECONDS, DAY_END_MIN)
	if int(clock_min) != before:
		clock_changed.emit(int(clock_min))


## Time away from work (M1-37): a break, her hobby, an application, a profile. The clock jumps;
## past AWAY_FREE minutes a day the work waits, and tomorrow starts with it.
func spend_minutes(m: float) -> void:
	var before := float(stats.get("away_min", 0.0))
	stats["away_min"] = before + m
	var over := maxf(0.0, before + m - AWAY_FREE) - maxf(0.0, before - AWAY_FREE)
	next_day_debt += over * AWAY_DEBT
	clock_min = minf(clock_min + m, DAY_END_MIN)
	clock_changed.emit(int(clock_min))


func day_over() -> bool:
	return clock_min >= DAY_END_MIN


func clock_text() -> String:
	var m := int(clock_min)
	return "%02d:%02d" % [m / 60, m % 60]


## Night: sleep restores some mood, less with a bigger pile, minus any debt.
func end_day_and_sleep() -> float:
	var before := mood
	var restore := maxf(RESTORE_MIN, RESTORE - pile.size() * RESTORE_PER_PILE)
	restore -= FIRE_SLEEP * maxi(0, crush_heat() - FIRE_HOT + 1)   # too hot to sleep
	set_mood(minf(mood + restore - next_day_debt, MOOD_MAX * MORNING_CAP))
	next_day_debt = 0.0
	# self-care streaks (M1-31): a day with it adds a day, a day without breaks the streak
	for h in HABITS:
		habits[h] = habits.get(h, 0) + 1 if stats.get("care_" + h, 0) > 0 else 0
	if not hobby.is_empty():   # kept small and done today: a day closer to being hers
		if int(hobby["stage"]) >= HOBBY_LINE:
			hobby["small_days"] = 0
			hobby["hers"] = false
			_hobby_audience()
		elif _hobby_for() != "":   # (M1-45) for someone: it can't become hers yet
			hobby["small_days"] = 0
		elif int(hobby["done_day"]) == day:
			hobby["small_days"] = int(hobby["small_days"]) + 1
			if int(hobby["small_days"]) >= HOBBY_HERS_DAYS:
				_hobby_hers()
		if hobby_was_for() != "":
			hobby["alone"] = 0 if int(hobby["done_day"]) == day else int(hobby["alone"]) + 1
	day += 1
	start_day()
	resolve_jobs()
	settle_money()
	_agent_night()
	_hobby_night()
	if hobby_was_for() != "" and int(hobby["alone"]) >= HOBBY_ALONE_DAYS:
		_hobby_collapse()
	_fire_night()
	_crush_night()   # it may end tonight, and the hobby with it
	if hobby_news.is_empty() and not hobby.is_empty():
		hobby_news.append(hobby_muse())
	_props_reveal()
	_props_morning()
	# the morning: each new thing gets used once more; after its second use it is just stuff
	for o in owned:
		if o["uses"] > 0:
			o["uses"] -= 1
			add_mood(o["lift"])
			count("things_used")
			if o["uses"] == 0:
				count("things_to_clutter")
	return mood - before


# ---- stats / pile -----------------------------------------------------------
func count(key: String, n: int = 1) -> void:
	stats[key] = stats.get(key, 0) + n
	run_stats[key] = run_stats.get(key, 0) + n


## Money (M1-33) -------------------------------------------------------------
func set_balance(v: float) -> void:
	balance = v
	balance_changed.emit(balance)


func can_afford(price: float) -> bool:
	return balance - price >= OVERDRAFT_LIMIT


## Pay for something. Past the overdraft limit the card is declined, and that stings.
func pay(price: float) -> bool:
	if not can_afford(price):
		count("declined")
		add_mood(-2.0)
		return false
	set_balance(balance - price)
	return true


## Mornings: rent and bills, payday, and the fee for a night in the red.
func settle_money() -> void:
	if day % 7 == RENT_DAY % 7:
		set_balance(balance - RENT)
		add_mood(-2.0)
		money_news.append(["rent", RENT])
	if day % 7 == PAY_DAY % 7:
		var pay_in: float = PAY + (AGENT_PAY * agent["companies"].size() if agent_on() else 0.0)
		set_balance(balance + pay_in)
		add_mood(4.0)
		money_news.append(["pay", pay_in])
	if balance < 0.0:
		set_balance(balance - OVERDRAFT_FEE)
		add_mood(-1.0)
		count("fees", int(OVERDRAFT_FEE))
		money_news.append(["fee", OVERDRAFT_FEE])


## Days until the next payday, for the dock and the shops.
func days_to_pay() -> int:
	return posmod(PAY_DAY - day, 7)


## Buying (M1-22): mood up now, a little debt on tomorrow, the thing on the heap.
## Callers check can_afford() first; buy() returns false when the card is declined (M1-33).
## `prop_key` names what it is (a gear hobby id, a CartGrave thumbnail): while a crush runs it
## becomes a prop with a name and a promise (M1-41).
func buy(pile_id: String, price: float, lift: float = BUY_LIFT, prop_key: String = "") -> bool:
	if not pay(price):
		return false
	add_mood(lift)
	next_day_debt += BUY_DEBT
	count("purchases")
	stats["spent"] = stats.get("spent", 0.0) + price
	run_stats["spent"] = run_stats.get("spent", 0.0) + price
	var uid := make_prop(pile_id, prop_key, "shop")
	add_to_pile(pile_id, uid)
	owned.append({"id": pile_id, "uses": BUY_USES, "lift": USE_LIFT * lift / BUY_LIFT, "uid": uid})
	shop["v"] = shop.get("v", 0) + 1
	return true


## Purchases whose lift is used up: they only weigh on the room now.
func clutter() -> int:
	var n := 0
	for o in owned:
		if o["uses"] <= 0 and not prop_state(int(o.get("uid", 0))) in ["waiting", "crumb", "mine"]:   # hope, luck and what is hers aren't clutter
			n += 1
	return n


## Something leaves the heap (M1-24). If it was a purchase, that purchase stops being clutter.
## `uid` names the exact prop; without one, plain stuff goes before props.
func take_from_pile(item_id: String, uid: int = 0) -> void:
	var i := pile_prop.find(uid) if uid > 0 else -1
	if i < 0:
		for k in range(pile.size() - 1, -1, -1):
			if pile[k] == item_id and (i < 0 or (int(pile_prop[k]) == 0 and int(pile_prop[i]) != 0)):
				i = k
	if i < 0 or pile[i] != item_id:
		return
	uid = int(pile_prop[i])
	pile.remove_at(i)
	pile_prop.remove_at(i)
	props.erase(uid)
	var best := -1
	for k in owned.size():
		if owned[k].get("id", "") == item_id and int(owned[k].get("uid", 0)) == uid \
				and (best < 0 or owned[k]["uses"] < owned[best]["uses"]):
			best = k
	if best >= 0:
		owned.remove_at(best)
	count("repacked")
	pile_changed.emit()


## Connectinn (M1-32): send an application. It is answered a day or two later, in the morning.
func apply_job(job: Dictionary, style: String) -> Dictionary:
	var a := {"job": job, "style": style, "due": day + 1 + (randi() % 2), "status": "sent", "score": 0, "day": day}
	applications.append(a)
	count("applied")
	return a


## Mornings: applications that are due get their answer. `roll` < 0 rolls the dice; tests pass one.
func resolve_jobs(roll: float = -1.0) -> void:
	for a in applications:
		if int(a["due"]) > day:
			continue
		var r := randf() if roll < 0.0 else roll
		match a["status"]:
			"sent":
				if r < float(APPLY_ODDS.get(a["style"], 0.05)):
					a["status"] = "interview"
					count("interviews")
					add_mood(5.0)
					job_news.append(["interview", a])
				else:
					a["status"] = "rejected"
					count("rejections")
					add_mood(float(REJECT_HIT.get(a["style"], -1.0)))
					job_news.append(["rejected", a])
			"waiting":
				if r < float(OFFER_ODDS[clampi(int(a["score"]), 0, 2)]):
					a["status"] = "offer"
					add_mood(8.0)
					job_news.append(["offer", a])
				else:
					a["status"] = "no_offer"
					add_mood(-3.0)
					job_news.append(["no_offer", a])


## Habits: self-care done two or more days running (M1-31). Each eases the drain.
func habits_kept() -> int:
	var n := 0
	for h in HABITS:
		if habits.get(h, 0) >= 2:
			n += 1
	if hobby.get("hers", false):   # a hobby kept small counts like a habit (M1-35)
		n += 1
	return n


# ---- hobbies (M1-35) ----------------------------------------------------------
func hobby_defs() -> Dictionary:
	if _hobby_defs.is_empty():
		var f := FileAccess.open("res://data/hobbies.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_hobby_extra = d
				for h in d.get("hobbies", []):
					_hobby_defs[h["id"]] = h
	return _hobby_defs


func hobby_def() -> Dictionary:
	return hobby_defs().get(hobby.get("id", ""), {})


func hobby_stage() -> int:
	return int(hobby.get("stage", 0)) if not hobby.is_empty() else 0


## Ids a feed video could still plant: not the current one, not one she burned out on.
func hobby_open_ids() -> Array:
	if not hobby.is_empty() or day < hobby_cool:
		return []
	return hobby_defs().keys().filter(func(k): return not hobbies_dropped.has(k))


## A video planted it. She takes to it at once.
func start_hobby(id: String) -> bool:
	if not hobby_open_ids().has(id):
		return false
	hobby = {"id": id, "stage": 0, "gear": false, "small_days": 0, "done_day": 0, "since": day, "hers": false,
		"for": "", "was_for": "", "alone": 0}
	_hobby_audience()
	count("hobbies")
	add_mood(2.0)
	hobby_started.emit(id)
	return true


# ---- the audience (M1-45) ------------------------------------------------------
## While a crush runs, her hobby is for them: the feed plants the one that mirrors what they do,
## and a hobby she already had (unless it is hers) finds an audience. When the crush is over, the
## hobby is left without one. Kept small for three days it becomes hers; left alone for two, it goes.
func _hobby_file() -> Dictionary:
	hobby_defs()
	return _hobby_extra


func _hobby_for() -> String:
	return String(hobby.get("for", ""))


func hobby_was_for() -> String:
	return String(hobby.get("was_for", ""))


## What a video can plant now: the crush's own thing if it is still open, else anything open.
func hobby_seed_ids() -> Array:
	var open := hobby_open_ids()
	if not crush.is_empty():
		for id in _hobby_file().get("mirror", {}).get(crush["name"], {}).get("hobbies", []):
			if open.has(id):
				return [id]
	return open


func hobby_mirrors(id: String) -> bool:
	return not crush.is_empty() and _hobby_file().get("mirror", {}).get(crush["name"], {}).get("hobbies", []).has(id)


func hobby_seed_titles(id: String) -> Array:
	return _hobby_file()["mirror"][crush["name"]]["seed"] if hobby_mirrors(id) else hobby_defs()[id]["seed"]


func hobby_seeded_line(id: String) -> String:
	if hobby_mirrors(id):
		return fill(pick("hobby.mirror." + String(crush["name"]), _hobby_file()["mirror"][crush["name"]]["seeded"]))
	return pick("hobby.seeded", hobby_defs().get(id, {}).get("seeded", ""))


## A line about the person it was for ({for}) and, if there is one, the person now ({first}).
func _hobby_line(key: String, pool, who: String) -> String:
	var line := fill(pick(key, pool).replace("{for}", who.get_slice(" ", 0)))
	return People.pronouns(line, who)


func _hobby_after(key: String, who: String) -> String:
	return _hobby_line("hobby.%s.after.%s" % [hobby["id"], key], hobby_def()["after"][key], who)


func _hobby_audience() -> void:
	if hobby.is_empty() or crush.is_empty() or hobby.get("hers", false) or _hobby_for() == crush["name"]:
		return
	hobby["for"] = crush["name"]
	hobby["was_for"] = ""
	hobby["alone"] = 0
	hobby["small_days"] = 0


## The crush is over. Whatever is hers stays hers; the rest has lost its audience.
func _hobby_lost(who: String) -> void:
	if hobby.is_empty() or _hobby_for() != who:
		return
	hobby["for"] = ""
	hobby["was_for"] = who
	hobby["small_days"] = 0
	hobby["alone"] = 0
	hobby_news.append(_hobby_after("lost", who))


func _hobby_hers() -> void:
	var first: bool = not hobby.get("hers", false)
	hobby["hers"] = true
	var who := hobby_was_for()
	if who == "":
		return
	hobby["was_for"] = ""
	if first:
		hobby_news.append(_hobby_after("hers", who))
		add_mood(HOBBY_OWN_LIFT)
		count("hobbies_own")
	var kinds := [hobby["id"], hobby["id"] + "_deep"] + (["boxes"] if hobby["id"] == "organizing" else [])
	for u in props:   # the gear stops being for anyone, and stops weighing
		if props[u]["for"] == who and props[u]["state"] == "gone" and kinds.has(props[u]["kind"]):
			props[u]["state"] = "mine"
	pile_changed.emit()


func _hobby_collapse() -> void:
	hobby_news.append(_hobby_after("collapse", hobby_was_for()))
	hobbies_dropped.append(hobby["id"])
	hobby = {}
	hobby_cool = day + 1
	add_mood(-HOBBY_COLLAPSE_DROP)
	count("hobbies_collapsed")


## Whether today's session is still open, and whether going deeper needs the gear first.
func hobby_free_today() -> bool:
	return not hobby.is_empty() and int(hobby["done_day"]) != day


func hobby_needs_gear() -> bool:
	return hobby_stage() == HOBBY_LINE - 1 and not hobby.get("gear", false)


## One session a day. Returns the line for it, or "" if there's none to have.
func hobby_session(deep: bool) -> String:
	if not hobby_free_today() or (deep and hobby_needs_gear()):
		return ""
	var st := hobby_stage()
	var d := hobby_def()
	var stg: Dictionary = d["stages"][st]
	hobby["done_day"] = day
	count("hobby_sessions")
	spend_minutes(HOBBY_DEEP_MIN if deep else HOBBY_SMALL_MIN)
	var key := "hobby.%s.%d." % [hobby["id"], st]
	var aud: bool = _hobby_for() != ""
	if aud:
		add_mood(HOBBY_AUDIENCE_LIFT)
	if not deep:
		add_mood(HOBBY_SMALL_LIFT[st])
		if hobby_was_for() != "" and st < HOBBY_LINE:
			return _hobby_after("small", hobby_was_for())
		if aud and randf() < 0.5:
			return fill(pick("hobby.%s.audience.small" % hobby["id"], d["audience"]["small"]))
		return pick(key + "small", stg["small"])
	add_mood(HOBBY_DEEP_LIFT[st])
	if st >= HOBBY_TOP:
		var line := pick(key + "deep", stg["deep"])
		hobby_burnout()
		return line
	hobby["stage"] = st + 1
	var nxt: Dictionary = d["stages"][st + 1]
	if nxt.has("eur"):          # trading: small wins early, real losses later (M1-38)
		set_balance(balance + float(nxt["eur"]))
	if nxt.has("pile"):         # organizing: every system needs more boxes
		add_to_pile(String(nxt["pile"]), make_prop(String(nxt["pile"]), "boxes", "hobby"))
	if aud:
		feed_crush(1)            # every step deeper is a step towards them
		if st + 1 == HOBBY_LINE:   # past the line it makes something to show
			add_to_pile(String(d["deep_prop"]), make_prop(String(d["deep_prop"]), String(hobby["id"]) + "_deep", "hobby"))
		if randf() < 0.5:
			return fill(pick("hobby.%s.audience.deep" % hobby["id"], d["audience"]["deep"]))
	return pick("hobby.%s.%d.deep" % [hobby["id"], st + 1], nxt["deep"])


## Tonight's thought about her project (M1-38), from her stage; it leans towards the next one.
func hobby_muse() -> String:
	if hobby.is_empty():
		return ""
	if _hobby_for() != "" and randf() < 0.6:
		return fill(pick("hobby.%s.audience.muse" % hobby["id"], hobby_def()["audience"]["muse"]))
	var stg: Dictionary = hobby_def()["stages"][hobby_stage()]
	return pick("hobby.%s.%d.muse" % [hobby["id"], hobby_stage()], stg.get("muse", []))


## The gear: money, onto the pile, a rush. It opens the next stage.
func buy_hobby_gear() -> bool:
	if not hobby_needs_gear():
		return false
	var g: Dictionary = hobby_def()["gear"]
	if not buy(g["pile"], float(g["price"]), 4.0, String(hobby["id"])):
		return false
	hobby["gear"] = true
	return true


## She puts it down a little: one stage back, and that costs something too.
func hobby_put_down() -> bool:
	if not hobby_free_today() or hobby_stage() == 0:
		return false
	hobby["stage"] = hobby_stage() - 1
	hobby["done_day"] = day
	add_mood(-1.0)
	return true


## Nights: past the line, it can pull her a stage deeper on its own.
func _hobby_night(roll: float = -1.0) -> void:
	if hobby.is_empty() or hobby_stage() < HOBBY_LINE:
		return
	var r := randf() if roll < 0.0 else roll
	if r >= HOBBY_NIGHT_PULL:
		return
	var d := hobby_def()
	hobby_news.append(pick("hobby.%s.night" % hobby["id"], d.get("night", [""])))
	if d.has("night_eur"):
		set_balance(balance + float(d["night_eur"]))
	add_mood(-3.0)
	next_day_debt += 2.0
	if hobby_stage() >= HOBBY_TOP:
		hobby_burnout()
	else:
		hobby["stage"] = hobby_stage() + 1


## The crash: she drops it. The gear stays on the pile; nothing comes of the rest.
func hobby_burnout() -> void:
	if hobby.is_empty():
		return
	hobby_news.append(pick("hobby.%s.burnout" % hobby["id"], hobby_def().get("burnout", "")))
	hobbies_dropped.append(hobby["id"])
	hobby = {}
	hobby_cool = day + 1
	add_mood(-10.0)
	count("burnouts")


## Secondly (M1-29): a thing from the resale box waits for a buyer. It is already off the heap.
func list_item(item_id: String, name: String, price: int) -> void:
	listings.append({"id": item_id, "name": name, "price": price})


## A buyer paid: the listing is gone and the money counts.
func sell(listing: Dictionary, eur: int) -> void:
	listings.erase(listing)
	count("resold")
	count("earned", eur)
	set_balance(balance + eur)


## A buyer's remark landed: she doubts herself a little more, for the rest of the run.
func add_doubt() -> void:
	doubt += 1
	count("doubts")


func add_to_pile(item_id: String, uid: int = 0) -> void:
	pile.append(item_id)
	pile_prop.append(uid)
	count("pile_added")
	pile_added.emit(item_id)


# ---- the text vault (M1-38) ---------------------------------------------------
## A line from a pool, never the same twice until the pool is spent (then reshuffled, and
## never the one just drawn). `key` names the pool for the run. A String passes through.
func pick(key: String, pool) -> String:
	if pool is String:
		return pool
	if not (pool is Array) or pool.is_empty():
		return ""
	return String(pool[pick_i(key, pool.size())])


## The index form of pick(), for pools of dictionaries.
func pick_i(key: String, n: int) -> int:
	if n <= 1:
		return 0
	var bag: Array = _bags.get(key, [])
	if bag.is_empty() or bag.max() >= n:
		bag = range(n)
		bag.shuffle()
		if bag[-1] == _bags.get(key + "#last", -1):
			bag.push_front(bag.pop_back())   # drawn from the back: the last one never comes first
	var i: int = bag.pop_back()
	_bags[key] = bag
	_bags[key + "#last"] = i
	return i


## The next Ping thread or Postbox mail. Story items wait for their day and go stale after
## their "until"; the oldest story item due comes first, then anything unplayed, then the
## least recently played. `kind` is "ping" or "mail".
func next_story(kind: String, items: Array) -> Dictionary:
	if items.is_empty():
		return {}
	var seen: Array = seen_story.get(kind, [])
	var due := items.filter(func(t): return int(t.get("day", 1)) <= day and int(t.get("until", 99)) >= day)
	var fresh := due.filter(func(t): return not seen.has(t["id"]))
	var story := fresh.filter(func(t): return t.get("arc", false))
	var t: Dictionary
	if not story.is_empty():
		story.sort_custom(func(a, b): return int(a.get("day", 1)) < int(b.get("day", 1)))
		t = story[0]
	elif not fresh.is_empty():
		t = fresh[randi() % fresh.size()]
	else:
		var old := due.filter(func(x): return not x.get("arc", false))
		if old.is_empty():
			old = due if not due.is_empty() else items
		old.sort_custom(func(a, b): return seen.find(a["id"]) < seen.find(b["id"]))
		t = old[0]
	seen.erase(t["id"])
	seen.append(t["id"])
	seen_story[kind] = seen
	return t


## Fill {name} {first} {word} {role}, the pronouns ({they} {them} {their} {theirs}, M2-02) and the crush's details ({coffee}, {weekend}...).
func fill(line: String) -> String:
	if crush.is_empty() or line.find("{") < 0:
		return line
	var n := String(crush.get("name", ""))
	var p: Dictionary = crush_data().get("people", {}).get(n, {})
	for q in dreams():   # (M1-44) what she kept from earlier dreams
		var kk := "{k_%s}" % q["id"]
		if line.contains(kk):
			line = line.replace(kk, String(dream_keep.get(q["id"], q["a"][0].get("keep", ""))))
	line = line.replace("{name}", n).replace("{first}", n.get_slice(" ", 0)) \
		.replace("{word}", String(crush.get("word", "great"))).replace("{role}", String(crush.get("role", "")))
	for k in p.get("details", {}):
		line = line.replace("{" + k + "}", String(p["details"][k]))
	return People.pronouns(line, n)


# ---- crushes (M1-36) ----------------------------------------------------------
## A line for the end of something (M2-04), from data/lines.json; "day_end.worse" goes one level down.
var _lines := {}
func line_of(key: String) -> String:
	return pick("lines." + key, lines_at(key))


func lines_at(key: String):
	if _lines.is_empty():
		var f := FileAccess.open("res://data/lines.json", FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f else null
		_lines = d if d is Dictionary else {"none": []}
	var pool = _lines
	for k in key.split("."):
		pool = pool.get(k, []) if pool is Dictionary else []
	return pool


func crush_data() -> Dictionary:
	if _crush_data.is_empty():
		var f := FileAccess.open("res://data/crushes.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_crush_data = d
	return _crush_data


func crush_heat() -> int:
	return int(crush.get("heat", 0)) if not crush.is_empty() else 0


func crush_line(key: String) -> String:
	return fill(pick("crush." + key, crush_data().get(key, [""])))


func crush_person() -> Dictionary:
	return crush_data().get("people", {}).get(String(crush.get("name", "")), {})


## What she reads tonight (M1-38): a new thought each night, from the rung of the ladder
## her heat has reached: noticing (2), orbiting (4), consumed (6), the story (8).
func crush_moment_line() -> String:
	var ladder: Dictionary = crush_data().get("moments", {})
	var rung := ""
	for k in ladder:
		if int(k) <= crush_heat() and (rung == "" or int(k) > int(rung)):
			rung = k
	return fill(pick("crush.moments." + rung, ladder.get(rung, []))) if rung != "" else ""


## Their posts up to today, newest first (M1-38): a profile has something new most days.
func crush_posts(n: int = 3) -> Array:
	var out: Array = crush_person().get("posts", []).filter(func(p): return p.size() < 3 or int(p[2]) <= day)
	out.reverse()
	return out.slice(0, n)


## The kind word in a reply, if any ("legend", "thank you!"), longest match first, whole words only.
func kind_word(text: String) -> String:
	var t := " " + text.to_lower() + " "
	for p in ".,!?:;()'\"":
		t = t.replace(p, " ")
	var words: Array = crush_data().get("kind_words", []).duplicate()
	words.sort_custom(func(a, b): return a.length() > b.length())
	for w in words:
		if t.contains(" " + String(w).replace("'", " ") + " "):
			return w
	return ""


## A reply from a person. Returns what it does to her:
## "seed" (a kind word that could stick: the window asks), "fed", "cold", or "".
func notice_reply(name: String, text: String) -> String:
	if name.begins_with("#") or not crush_data().get("people", {}).has(name):
		return ""
	var w := kind_word(text)
	if crush.get("name", "") == name:
		crush["fed_day"] = day
		if w != "":
			crush["word"] = w
			crush["heat"] = mini(crush_heat() + 1, CRUSH_MAX)
			add_mood(2.0)
			count("crush_fed")
			return "fed"
		add_mood(-2.0)
		return "cold"
	if w != "" and crush.is_empty() and not crushes_over.has(name) and randf() < (GAP_SEED if gap > 0 else CRUSH_SEED):
		return "seed"
	return ""


## She read it again. Now it's a thing.
func start_crush(name: String, word: String) -> bool:
	if not crush.is_empty() or crushes_over.has(name):
		return false
	var p: Dictionary = crush_data().get("people", {}).get(name, {})
	crush = {"name": name, "role": p.get("role", ""), "word": word, "heat": 2, "since": day, "fed_day": day, "lurks_day": 0, "lurks": 0}
	count("crushes")
	add_mood(3.0 + (GAP_RELIGHT if gap > 0 else 0.0))   # (M1-46) the colour is back, and it has a name
	gap = 0
	cold = 0
	chain.append({"name": name, "word": word, "since": day, "until": 0})
	if not hobby.is_empty() and not hobby.get("hers", false):   # (M1-45) her hobby finds an audience
		var was := hobby_was_for()
		var k := "adopt" if was == "" else "reaim"
		hobby_news.append(_hobby_line("hobby." + k, _hobby_file()[k], was if was != "" else name))
		_hobby_audience()
	return true


# ---- the fire (M1-46) ----------------------------------------------------------
## What the fire does to everything the office takes from her: a kept fire eases it, one that is
## too hot adds to it, and with nobody there it slowly gets colder. After someone, it is grey:
## a much heavier drain at first, less each day, and then the colour comes back by itself, unless a
## kind word brings it back sooner.
func fire_mult() -> float:
	if gap > 0:
		return GAP_DRAIN[mini(gap, GAP_DRAIN.size()) - 1]
	var h := crush_heat()
	if h >= FIRE_HOT:
		return 1.0 + FIRE_BURN * (h - FIRE_HOT + 1)
	if h > 0:
		return 1.0 - FIRE_WARM * h
	return 1.0 + minf(FIRE_COLD_MAX, FIRE_COLD * maxi(0, cold - FIRE_COLD_FREE - habits_kept()))


func _fire_night() -> void:
	if not crush.is_empty():
		return
	if gap > 0:
		gap += 1
		if gap > GAP_DRAIN.size():
			gap = 0
			crush_news.append(_gap_line("thaw", crush_data().get("thaw", [""])))
			add_mood(GAP_THAW)
			count("thaws")
		else:
			_gap_news()
		return
	if agent_on():   # (M1-49) her days are already filled with something
		cold = 0
		return
	cold += 1
	if cold > FIRE_COLD_FREE + habits_kept() and randf() < 0.5:
		crush_news.append(crush_line("cold"))


func _gap_line(key: String, pool) -> String:
	return People.pronouns(pick("crush." + key, pool).replace("{for}", gap_for.get_slice(" ", 0)), gap_for)


func _gap_news() -> void:
	var days: Array = crush_data().get("gap", [])
	if gap > 0 and gap <= days.size():
		crush_news.append(_gap_line("gap.%d" % gap, days[gap - 1]))


## The names of the week, oldest first: "it was Teo. then Ruth. then Mara."
func chain_line() -> String:
	var names: Array = chain.map(func(c): return String(c["name"]).get_slice(" ", 0))
	if names.is_empty():
		return "it was nobody. I'd have noticed."
	if names.size() > 4:
		return "it was %s. then %d more. then %s." % [names[0], names.size() - 2, names[-1]]
	return "it was " + ". then ".join(names) + "."


func feed_crush(n: int = 1) -> void:
	if crush.is_empty():
		return
	crush["heat"] = mini(crush_heat() + n, CRUSH_MAX)
	crush["fed_day"] = day


## Private mode on Connectinn: 15 minutes, a rush that gets smaller each time today, more heat.
func lurk() -> String:
	if crush.is_empty():
		return ""
	if int(crush["lurks_day"]) != day:
		crush["lurks_day"] = day
		crush["lurks"] = 0
	crush["lurks"] = int(crush["lurks"]) + 1
	spend_minutes(15.0)
	add_mood(maxf(-1.0, 3.0 - crush["lurks"]))
	next_day_debt += 0.5
	feed_crush(1)
	count("lurked")
	var own: Array = []   # a reading of a post waits for the post: [line, first day] (M2-04)
	for r in crush_person().get("readings", []):
		if r is String:
			own.append(r)
		elif int(r[1]) <= day:
			own.append(r[0])
	if not own.is_empty() and day >= 4 and randf() < 0.4:   # their own posts need a few days to exist
		return fill(pick("crush.readings." + String(crush["name"]), own))
	return fill(pick("crush.readings", crush_data().get("readings", [""])))


## 18:00 and they're still online. Staying is unpaid time for a feeling.
func stay_late(stay: bool) -> String:
	var late: Dictionary = crush_data().get("late", {})
	if not stay:
		if not crush.is_empty():
			crush["heat"] = maxi(crush_heat() - 1, 1)
		return fill(pick("crush.leave", late.get("leave", "")))
	count("late")
	next_day_debt += 3.0
	feed_crush(1)
	var outs: Array = late.get("stay", [])
	var o: Dictionary = outs[pick_i("crush.late", outs.size())]
	add_mood(1.0 + float(o["m"]))
	return fill(String(o["t"]))


## Threadbare: one more reply. Hope feeds it, cold cools it, toxic makes her doubt herself,
## and a spiral sends her somewhere worse. Returns the reply, or {} when the thread has run out.
func forum_thread() -> Dictionary:
	var ts: Array = crush_data().get("forum", {}).get("threads", [])
	return ts[int(forum["thread"]) % ts.size()] if not ts.is_empty() else {}


func forum_read_more() -> Dictionary:
	var t := forum_thread()
	var rs: Array = t.get("replies", [])
	if int(forum["shown"]) >= rs.size():
		return {}
	var rep: Dictionary = rs[int(forum["shown"])]
	forum["shown"] = int(forum["shown"]) + 1
	spend_minutes(5.0)
	count("forum_read")
	match rep["k"]:
		"hope":
			add_mood(1.5)
			feed_crush(1)
		"cold":
			add_mood(-0.5)
			if not crush.is_empty():
				crush["heat"] = maxi(crush_heat() - 1, 1)
		"toxic":
			add_mood(-2.0)
			add_doubt()
		"spiral":
			add_mood(0.5)
			feed_crush(1)
	return rep


func forum_open(i: int) -> void:
	var read: Array = forum.get("read", [])
	if not read.has(i):
		read.append(i)
	forum = {"thread": i, "shown": 0, "read": read}


## The thread the forum offers her (M1-38): the hottest one she hasn't read that her heat has
## reached, on `board` if given. The forum gets darker as the crush grows.
func forum_pick(board: String = "") -> int:
	var ts: Array = crush_data().get("forum", {}).get("threads", [])
	var read: Array = forum.get("read", [])
	var best := -1
	var heat := maxi(crush_heat(), 2)
	for i in ts.size():
		if board != "" and ts[i]["board"] != board:
			continue
		if int(ts[i].get("heat", 2)) > heat or read.has(i):
			continue
		if best < 0 or int(ts[i].get("heat", 2)) > int(ts[best].get("heat", 2)):
			best = i
	if best < 0 and board != "":   # the board's all read: the one she read last there
		for i in ts.size():
			if ts[i]["board"] == board and int(ts[i].get("heat", 2)) <= heat:
				best = i
	return best


## Opening the forum tab: a fresh thread if the one she was on has run out.
func forum_fresh() -> void:
	var t := forum_thread()
	if int(forum["shown"]) < t.get("replies", []).size() and forum.get("read", []).has(int(forum["thread"])):
		return
	var i := forum_pick()
	if i >= 0:
		forum_open(i)


## Nights: unfed, it cools; cold enough, it fades. Hot, it can meet a small piece of reality.
func _crush_night(roll: float = -1.0) -> void:
	if crush.is_empty():
		return
	var r := randf() if roll < 0.0 else roll
	if crush_heat() >= 5 and r < CRUSH_REALITY + FIRE_REALITY * maxi(0, crush_heat() - FIRE_HOT + 1):
		var own: Array = crush_person().get("reality", [])
		crush_news.append(fill(pick("crush.reality." + String(crush["name"]), own)) if not own.is_empty() and randf() < 0.6 else crush_line("reality"))
		add_mood(-6.0)
		add_doubt()
		_end_crush()
		return
	if int(crush["fed_day"]) < day - 1:
		crush["heat"] = crush_heat() - 1
		if crush_heat() <= 0:
			crush_news.append(crush_line("fade"))
			add_mood(1.0)
			_end_crush(true)
			return
	var m := crush_line("hot") if crush_heat() >= FIRE_HOT and randf() < 0.5 else crush_moment_line()   # every night it survives, it has a new thought for her
	if m != "":
		crush_news.append(m)


## `faded`: it went out by itself, so only the last, lightest grey day follows.
func _end_crush(faded: bool = false) -> void:
	crushes_over.append(crush["name"])
	for u in props:   # (M1-41) the show closed; its props stay on the heap
		if props[u]["for"] == crush["name"] and props[u]["state"] != "gone":
			props[u]["state"] = "gone"
	var who := String(crush["name"])
	crush = {}
	if not chain.is_empty():
		chain[-1]["until"] = day
	gap = GAP_DRAIN.size() if faded else (2 if hobby.get("hers", false) else 1)   # something of her own: a day less
	gap_for = who
	cold = 0
	_gap_news()
	_hobby_lost(who)
	pile_changed.emit()


# ---- the stage (M1-41) ---------------------------------------------------------
## Props: what she buys or makes for someone's imagined eyes. While a crush runs, a thing that
## lands on the heap remembers who it was for and what it promised. Waiting, it weighs nothing and
## lifts a little each morning; once that person is gone, it is the heaviest thing on the heap.
func props_data() -> Dictionary:
	if _props_data.is_empty():
		var f := FileAccess.open("res://data/props.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_props_data = d
	return _props_data


## Make a prop for the current crush, or return 0 when there is no one to make it for.
func make_prop(item_id: String, key: String = "", source: String = "shop") -> int:
	if crush.is_empty():
		return 0
	var d := props_data()
	var names: Dictionary = d.get("names", {})
	var nm := String(names.get(key, names.get(item_id, "it")))
	var pr: Dictionary = d.get("promise", {})
	var pool: Array = pr.get(key, pr.get(item_id, pr.get("any", ["{prop}."])))
	var uid := _next_prop
	_next_prop += 1
	var rv: Dictionary = d.get("reveal", {}).get("nothing", {})
	props[uid] = {"uid": uid, "item": item_id, "name": nm, "for": String(crush["name"]),
		"promise": fill(pick("prop.promise." + (key if pr.has(key) else item_id), pool).replace("{prop}", nm)),
		"day": day, "state": "waiting", "source": source, "kind": key if rv.has(key) else item_id,
		"reveal_day": day + randi_range(REVEAL_DAYS[0], REVEAL_DAYS[1])}
	count("props")
	return uid


func prop_state(uid: int) -> String:
	return String(props[uid]["state"]) if props.has(uid) else ""


func props_in(state: String) -> int:
	var n := 0
	for u in props:
		if props[u]["state"] == state:
			n += 1
	return n


## The heap's tag on item i: "on" for the current crush, "off" for someone gone, "" for stuff.
func prop_tag_at(i: int) -> String:
	if i < 0 or i >= pile_prop.size():
		return ""
	match prop_state(int(pile_prop[i])):
		"waiting", "crumb", "keepsake":
			return "on"
		"shown":
			return "shown"
		"gone":
			return "off"
	return ""


## A prop's line with its name, its person's first name and the current crush filled in.
func prop_line(uid: int, line: String) -> String:
	if not props.has(uid):
		return line
	var p: Dictionary = props[uid]
	return fill(line.replace("{prop}", String(p["name"])).replace("{for}", String(p["for"]).get_slice(" ", 0)) \
		.replace("{promise}", String(p["promise"])))


## The reveal (M1-42): the oldest waiting prop whose day has come has it. Mostly nothing, sometimes
## a crumb (and a keepsake lands on the heap), rarely a blow, more often when she is burning hot.
func _props_reveal(roll: float = -1.0) -> void:
	reveal_news.clear()
	if crush.is_empty():
		return
	var due := 0
	for u in props:
		var p: Dictionary = props[u]
		if p["state"] == "waiting" and p["for"] == crush["name"] and int(p.get("reveal_day", 99)) <= day \
				and (due == 0 or int(p["reveal_day"]) < int(props[due]["reveal_day"])):
			due = u
	if due > 0:
		reveal(due, roll)


func reveal_odds() -> Dictionary:
	return {"crumb": REVEAL_CRUMB, "blow": REVEAL_BLOW + REVEAL_BLOW_PER_HEAT * maxi(0, crush_heat() - 5)}


## Resolve one prop's reveal. `roll` 0..1 picks the outcome (crumb, then blow, then nothing).
func reveal(uid: int, roll: float = -1.0) -> String:
	if not props.has(uid) or crush.is_empty():
		return ""
	var r := randf() if roll < 0.0 else roll
	var odds := reveal_odds()
	var outcome := "crumb" if r < odds["crumb"] else ("blow" if r < odds["crumb"] + odds["blow"] else "nothing")
	var p: Dictionary = props[uid]
	var pools: Dictionary = props_data().get("reveal", {}).get(outcome, {})
	var pool: Array = []
	pool.append_array(pools.get(String(p.get("kind", "")), []))
	pool.append_array(pools.get("any", []))
	var line := prop_line(uid, pick("prop.reveal.%s.%s" % [outcome, p.get("kind", "")], pool))
	match outcome:
		"crumb":
			p["state"] = "crumb"
			add_mood(REVEAL_CRUMB_LIFT)
			feed_crush(2)
			_keepsake()
		"blow":
			p["state"] = "shown"
			add_mood(-REVEAL_BLOW_DROP)
			add_doubt()
			crush["heat"] = maxi(1, crush_heat() - 3)
		_:
			p["state"] = "shown"
			add_mood(-REVEAL_NOTHING_STING)
	count("reveal_" + outcome)
	reveal_news.append({"uid": uid, "outcome": outcome, "line": line, "who": String(crush["name"]).get_slice(" ", 0)})
	pile_changed.emit()
	return outcome


## A crumb leaves something behind: their coffee lid, a post-it. It is a prop for them too.
func _keepsake() -> void:
	var ks: Array = props_data().get("keepsakes", [])
	if ks.is_empty():
		return
	var k: Array = ks[pick_i("prop.keepsake", ks.size())]
	var uid := _next_prop
	_next_prop += 1
	props[uid] = {"uid": uid, "item": k[0], "name": fill(String(k[1])), "for": String(crush["name"]), "promise": "",
		"day": day, "state": "keepsake", "source": "crumb", "kind": k[0], "reveal_day": 0}
	count("keepsakes")
	add_to_pile(String(k[0]), uid)


## Mornings: props still waiting lift her a little; one of them gets a thought. A prop for
## someone gone sometimes gets one instead.
func _props_morning(roll: float = -1.0) -> void:
	var waiting: Array = []
	var gone: Array = []
	for u in props:
		if props[u]["state"] == "waiting":
			waiting.append(u)
		elif props[u]["state"] == "gone":
			gone.append(u)
	var r := randf() if roll < 0.0 else roll
	var d := props_data()
	if not waiting.is_empty():
		add_mood(minf(PROP_WAIT_LIFT * waiting.size(), PROP_WAIT_LIFT_MAX))
		if r < 0.6 and reveal_news.is_empty():   # a reveal morning has enough to think about
			crush_news.append(prop_line(waiting[randi() % waiting.size()], pick("prop.waiting", d.get("waiting", []))))
	elif not gone.is_empty() and r < 0.4:
		crush_news.append(prop_line(gone[randi() % gone.size()], pick("prop.gone", d.get("gone", []))))


## Repack (M1-41): the card text and the backstage line for a prop going into a box.
func prop_card(uid: int) -> String:
	var c: Dictionary = props_data().get("card", {})
	return prop_line(uid, String(c.get(prop_state(uid), "{promise}")))


func prop_backstage(uid: int, where: String) -> String:
	var b: Dictionary = props_data().get("backstage", {}).get(prop_state(uid), {})
	return prop_line(uid, String(b.get(where, "")))


# ---- the office through her eyes (M1-47) ---------------------------------------
func eyes_data() -> Dictionary:
	if _eyes.is_empty():
		var f := FileAccess.open("res://data/eyes.json", FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f else null
		_eyes = d if d is Dictionary else {}
	return _eyes


## What she makes of a story thread or mail while she's fixed on someone. `kind`: "ping" or "mail".
func eyes_line(kind: String, id: String) -> String:
	if crush.is_empty():
		return ""
	var e: Dictionary = eyes_data().get(kind, {}).get(id, {})
	return fill(String(e.get("who", {}).get(crush["name"], e.get("any", ""))))


## Whether agreeing in this round would be for them.
func eyes_yes(kind: String, id: String, round_i: int = 0) -> bool:
	return not crush.is_empty() and int(eyes_data().get(kind, {}).get(id, {}).get("yes", -1)) == round_i


## She agrees, for the wrong reason. It feels fine today.
func say_yes() -> String:
	add_mood(YES_LIFT)
	next_day_debt += YES_DEBT
	feed_crush(1)
	count("yes_for_them")
	return fill(pick("eyes.yes", eyes_data().get("yes", [""])))


func _eyes_person() -> Dictionary:
	return eyes_data().get("people", {}).get(String(crush.get("name", "")), {})


func _eyes_pool(key: String) -> String:
	var pool: Array = (_eyes_person().get(key, []) as Array) + (eyes_data().get(key, []) as Array)
	return fill(pick("eyes.%s.%s" % [key, crush.get("name", "")], pool))


func crush_left() -> bool:
	return crush.get("name", "") == "Jonas Beck" and day >= JONAS_GONE


func hunt_label() -> String:
	return "%s · %dm" % [_eyes_person().get("way", "the long way round"), int(HUNT_MIN)]


func can_hunt() -> bool:
	return not crush.is_empty() and int(stats.get("hunts", 0)) < HUNT_MAX


## The hunt: the long way round, in case. Returns {"hit", "line"}, or {} when she can't.
func hunt(roll: float = -1.0) -> Dictionary:
	if not can_hunt():
		return {}
	var n := int(stats.get("hunts", 0))
	count("hunts")
	spend_minutes(HUNT_MIN)
	var r := randf() if roll < 0.0 else roll
	if crush_left():
		add_mood(-HUNT_STING * 2.0)
		return {"hit": false, "line": pick("eyes.left", _eyes_person().get("left", [""]))}
	if r >= HUNT_ODDS - HUNT_LESS * n:
		add_mood(-HUNT_STING)
		return {"hit": false, "line": _eyes_pool("miss")}
	add_mood(MEET_GLIMMER_LIFT)
	feed_crush(1)
	count("glimmers")
	if randf() < HUNT_KEEP:
		_keepsake()
	return {"hit": true, "line": _eyes_pool("hit")}


## A small thing that arrives by itself: a thumb, a door held, her phrase in someone's mail.
func day_glimmer() -> String:
	if crush.is_empty() or crush_left():
		return ""
	add_mood(GLIMMER_LIFT)
	feed_crush(1)
	count("glimmers")
	return _eyes_pool("day")


# ---- meetings (M1-43) ----------------------------------------------------------
func meetings_data() -> Dictionary:
	if _meet_data.is_empty():
		var f := FileAccess.open("res://data/meetings.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_meet_data = d
	return _meet_data


## Today's meetings, in order, each with "at" (minute of the day): the stand-up every day, the
## week's story meeting when one is due, a filler sync some days. One to three.
func meetings_today() -> Array:
	var out: Array = [standup()]
	out[0]["at"] = MEET_SLOTS["standup"]
	var ms: Array = meetings_data().get("meetings", [])
	var seen: Array = seen_story.get("meeting", [])
	var story := {}
	for m in ms:
		if m.get("arc", false) and int(m.get("day", 1)) <= day and int(m.get("until", 99)) >= day and not seen.has(m["id"]):
			story = m.duplicate(true)
			break
	if day % 2 == 0 or (day >= 5 and day % 3 == 2) or story.is_empty():
		var fill_ms: Array = ms.filter(func(m): return not m.get("arc", false))
		var f := next_story("meeting_filler", fill_ms)
		if not f.is_empty() and day >= int(f.get("day", 1)):
			f = f.duplicate(true)
			f["at"] = MEET_SLOTS["filler"] if not story.is_empty() or day % 2 == 0 else MEET_SLOTS["late"]
			out.append(f)
	if not story.is_empty():
		story["at"] = MEET_SLOTS["story"]
		out.append(story)
	out.sort_custom(func(a, b): return int(a["at"]) < int(b["at"]))
	for m in out:
		_with_crush(m)
	return out


## They're in it. Of course they're in it.
func _with_crush(m: Dictionary) -> void:
	if crush.is_empty():
		return
	var cast: Array = m.get("cast", [])
	if not cast.has(crush["name"]):
		cast.insert(mini(1, cast.size()), String(crush["name"]))
	m["cast"] = cast


## The stand-up: three updates and the ask at the end.
func standup() -> Dictionary:
	var sd: Dictionary = meetings_data().get("standup", {})
	var cast: Array = (sd.get("cast", []) as Array).duplicate()
	if day > 6:
		cast.erase("Jonas Beck")   # he left on Friday
	if not crush.is_empty() and not cast.has(crush["name"]):
		cast.insert(1, String(crush["name"]))
	var slides: Array = []
	for i in mini(3, cast.size()):
		var who: String = cast[i]
		slides.append({"title": "%s · update" % who.get_slice(" ", 0), "who": who,
			"bullets": ["yesterday: " + pick("meet.y", sd.get("yesterday", [""])), "today: " + pick("meet.t", sd.get("today", [""])),
				"blockers: " + pick("meet.b", sd.get("blockers", [""]))],
			"says": pick("meet.says", sd.get("says", [""]))})
	var asks: Array = sd.get("asks", [])
	var a: Dictionary = asks[pick_i("meet.ask", asks.size())] if not asks.is_empty() else {}
	slides.append({"title": "anything else?", "bullets": ["(there's always something else)"], "who": "Hendrik Vos",
		"says": String(a.get("says", ""))})
	return {"id": "standup", "title": String(sd.get("title", "stand-up")), "min": int(sd.get("min", 15)), "cast": cast,
		"slides": slides, "key": slides.size() - 1,
		"discussed": {"noted": a.get("noted", ""), "from": a.get("from", "Hendrik Vos"), "line": a.get("line", ""),
			"debt": float(a.get("debt", 2)), "mood": float(a.get("mood", 1))}}


## One slide's worth of meeting in a mode: "listen", "watch" or "drift". Returns a glimmer line
## when watching them paid off.
func meeting_slide(mode: String) -> String:
	match mode:
		"watch":
			add_mood(MEET_WATCH)
			if not crush.is_empty() and randf() < MEET_GLIMMER:
				add_mood(MEET_GLIMMER_LIFT)
				feed_crush(1)
				count("glimmers")
				return fill(pick("meet.glimmer", meetings_data().get("glimmers", [])))
		"drift":
			add_mood(0.0 if dream_flat else MEET_DRIFT)
			count("drifted")
		_:
			add_mood(MEET_LISTEN * fire_mult())
	return ""


## The key slide, and she's elsewhere: does her name reach her? (One roll per key slide.)
func meeting_cue() -> bool:
	return randf() < maxf(MEET_CUE_MIN, MEET_CUE - MEET_CUE_PER_HEAT * crush_heat())


func meeting_cue_line(who: String) -> String:
	return pick("meet.cue", meetings_data().get("cue", [""])).replace("{who}", who.get_slice(" ", 0))


## Where her head goes without anyone in it.
func meeting_drift_line() -> String:
	return pick("meet.drift.none", meetings_data().get("drift", {}).get("none", [""]))


# ---- daydreams (M1-44) ---------------------------------------------------------
## A ladder of eight, climbed in order: at most one new dream a meeting, and only once her heat
## allows it. An unfinished one waits in crush["dream"]; a finished one has nothing left in it.
func dream_data() -> Dictionary:
	if _dream_data.is_empty():
		var f := FileAccess.open("res://data/dreams.json", FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f else null
		_dream_data = d if d is Dictionary else {"dreams": []}
	return _dream_data


func dreams() -> Array:
	return dream_data().get("dreams", [])


## What she sees when she drifts off: {"id", "title", "text", "options": [], "beat"}.
## beat: "none" (nobody in it), "a", "b" (choose), "end" (go on), "back", "flat".
func dream_view() -> Dictionary:
	dream_flat = false
	if crush.is_empty():
		return {"id": "none", "title": "somewhere else", "text": meeting_drift_line(), "options": [], "beat": "none"}
	var cur: Dictionary = crush.get("dream", {})
	if not cur.is_empty():
		return _dream_beat(cur)
	var step := int(crush.get("dreams", 0))
	var ds := dreams()
	if not dream_used and step < ds.size() and crush_heat() >= int(ds[step]["need"]):
		dream_used = true
		var q: Dictionary = ds[step]
		var ex := String(dreamt.get(q["id"], ""))
		cur = {"i": step, "beat": "a", "text": fill(String(q["again"]).replace("{ex}", ex) if ex != "" else String(q["open"])), "again": ex != "", "heat": 0}
		crush["dream"] = cur
		return _dream_beat(cur)
	dream_flat = true
	var last: Dictionary = ds[maxi(0, step - 1)]
	var stuck := step < ds.size() and not dream_used
	return {"id": last["id"], "title": last["title"], "options": [], "beat": "flat",
		"text": fill(pick("dream.not_yet", dream_data().get("not_yet", [""])) if stuck else String(last["flat"]))}


func _dream_beat(cur: Dictionary) -> Dictionary:
	var q: Dictionary = dreams()[int(cur["i"])]
	var opts: Array = []
	if cur["beat"] in ["a", "b"]:
		for o in q[cur["beat"]]:
			opts.append(fill(String(o["t"])))
	return {"id": q["id"], "title": q["title"], "text": cur["text"], "turn": cur.get("turn", ""), "options": opts, "beat": cur["beat"]}


func dream_choose(i: int) -> Dictionary:
	var cur: Dictionary = crush.get("dream", {})
	if cur.is_empty() or not cur["beat"] in ["a", "b"]:
		return dream_view()
	var q: Dictionary = dreams()[int(cur["i"])]
	var o: Dictionary = q[cur["beat"]][i]
	if o.has("keep"):
		dream_keep[q["id"]] = o["keep"]
	if o.get("bold", false):
		cur["heat"] = 1
	cur["text"] = fill(String(o["out"]))
	cur["turn"] = fill(String(q["turn"] if cur["beat"] == "a" else q["end"]))
	cur["beat"] = "b" if cur["beat"] == "a" else "end"
	return _dream_beat(cur)


## Out of the last picture and back into the room: the lift, the heat, and what was really going on.
func dream_finish() -> Dictionary:
	var cur: Dictionary = crush.get("dream", {})
	if cur.is_empty() or cur["beat"] != "end":
		return dream_view()
	var q: Dictionary = dreams()[int(cur["i"])]
	var by := DREAM_AGAIN if cur["again"] else 1.0
	add_mood((DREAM_LIFT + DREAM_LIFT_STEP * int(cur["i"])) * by)
	next_day_debt += DREAM_DEBT * by
	crush["heat"] = mini(crush_heat() + 1 + int(cur["heat"]), CRUSH_MAX)
	crush["dreams"] = int(cur["i"]) + 1
	crush.erase("dream")
	dreamt[q["id"]] = String(crush["name"]).get_slice(" ", 0)
	count("dreams")
	dream_flat = true
	return {"id": q["id"], "title": q["title"], "text": fill(String(q["back"])), "options": [], "beat": "back"}


## The call ended in the middle of it.
func dream_cut_line() -> String:
	return "" if crush.get("dream", {}).is_empty() else pick("dream.cut", dream_data().get("cut", [""]))


## The meeting is over: the clock moves on (work, not time away), and a missed ask waits to land.
func meeting_done(m: Dictionary, missed: bool) -> String:
	clock_min = minf(clock_min + float(m.get("min", 30)), DAY_END_MIN)
	clock_changed.emit(int(clock_min))
	count("meetings")
	dream_used = false
	var seen: Array = seen_story.get("meeting", [])
	seen.append(m.get("id", ""))
	seen_story["meeting"] = seen
	var d: Dictionary = m.get("discussed", {})
	var after: Dictionary = meetings_data().get("after", {})
	if missed:
		count("asks_missed")
		as_discussed.append(d)
		return String(after.get("missed", "")).replace("{n}", str(int(m.get("key", 0)) + 1))
	return String(after.get("caught", "")).replace("{noted}", String(d.get("noted", "")))


## "As discussed": the ask she missed lands, with a sting now and a debt on tomorrow.
func land_discussed() -> Dictionary:
	if as_discussed.is_empty():
		return {}
	var d: Dictionary = as_discussed.pop_front()
	next_day_debt += float(d.get("debt", 2))
	add_mood(-float(d.get("mood", 1)) * MEET_DISCUSSED_STING)
	count("as_discussed")
	if int(stats.get("as_discussed", 0)) % MEET_DOUBT_EVERY == 0:
		add_doubt()   # "they'll have noticed." they hadn't. it stays anyway
	add_to_pile("pile_notif")
	return d


# ---- the agent (M1-49) ------------------------------------------------------
## Yesly: she pays, it works. It says yes to everyone, sits in her meetings, applies, interviews and
## accepts. What is left over is time, and the run ends on whatever she did with it.
func agent_data() -> Dictionary:
	if _agent_data.is_empty():
		var f := FileAccess.open("res://data/agent.json", FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text()) if f else null
		_agent_data = d if d is Dictionary else {}
	return _agent_data


func agent_on() -> bool:
	return bool(agent.get("on", false))


func agent_hire() -> bool:
	if agent_on() or not pay(float(agent_data().get("price", 89))):
		return false
	if agent.is_empty():
		agent = {"since": day, "yes": 0, "companies": [], "today": 0, "free": {"things": 0, "live": 0, "film": 0}}
	agent["on"] = true
	agent["cancel"] = 0
	agent["bill"] = day + AGENT_EVERY
	return true


## The first try, it answers for her. The second one works.
func agent_cancel() -> String:
	agent["cancel"] = int(agent.get("cancel", 0)) + 1
	agent["on"] = int(agent["cancel"]) < 2
	return agent_data()["cancel"][int(agent["cancel"]) - 1]


## Somebody wants something ("ping", "mail") or a meeting starts ("meet"). It says yes.
func agent_handle(kind: String, who: String) -> String:
	agent["yes"] = int(agent["yes"]) + 1
	count("agent_yes")
	if int(agent["yes"]) % AGENT_YES_PILE == 0:
		add_to_pile("pile_mail")
	return pick("agent." + kind, agent_data()[kind]).replace("{who}", who.get_slice(" ", 0)).replace("{title}", who)


func agent_free_left() -> int:
	return AGENT_USES - int(agent.get("today", 0))


func agent_followers() -> int:
	var f: Array = agent_data()["followers"]
	return int(f[mini(int(agent["free"]["film"]), f.size()) - 1]) if int(agent["free"]["film"]) > 0 else 0


## Her free time: "things", "live" or "film". Returns her line, or "" if it can't be done.
func agent_spend(what: String) -> String:
	if not agent_on() or agent_free_left() <= 0 or (what == "live" and crush.is_empty()):
		return ""
	var d := agent_data()
	var lift: float = AGENT_LIFT[int(agent["today"])]
	var n := int(agent["free"][what])
	if what == "things":
		var g: Array = d["goods"][pick_i("agent.goods", d["goods"].size())]
		if not buy(g[0], float(g[1]), lift):
			return "card declined. I looked at it for a bit longer."
	else:
		add_mood(lift)
		next_day_debt += 1.0
		if what == "live":
			feed_crush(1)
	agent["today"] = int(agent["today"]) + 1
	agent["free"][what] = n + 1
	count("agent_" + what)
	clock_min = minf(clock_min + AGENT_MINUTES, DAY_END_MIN)   # nobody misses her: no debt for being away
	clock_changed.emit(int(clock_min))
	var pool: Array = d[what]
	return fill(pick("agent.things", pool) if what == "things" else String(pool[mini(n, pool.size() - 1)]))


## Nights: it bills her, applies, takes the interviews and says yes to the offers.
func _agent_night() -> void:
	if not agent_on():
		return
	var d := agent_data()
	agent["today"] = 0
	if day >= int(agent["bill"]):
		var price := float(d["price"])
		if not can_afford(price):
			agent["on"] = false
			agent_news.append(d["declined"])
			return
		set_balance(balance - price)
		agent["bill"] = day + AGENT_EVERY
		agent_news.append(String(d["renewed"]).replace("{n}", str(int(price))))
	for a in applications:   # hers too: it's very thorough
		if a["status"] == "interview":
			a["status"] = "waiting"
			a["score"] = 2
			a["due"] = day + 1
		elif a["status"] == "offer":
			a["status"] = "taken"
			_agent_company(String(a["job"]["company"]))
	job_news = job_news.filter(func(n): return not n[0] in ["interview", "offer"])
	var since := day - int(agent["since"])
	if since % 2 == 1:
		var n := 6 + since * 5
		count("applied", n)
		agent_news.append(pick("agent.applied", d["applied"]).replace("{n}", str(n)))
	else:
		var open: Array = ConnectinnGame.data().get("openings", []).map(func(o): return String(o["company"])).filter(func(c): return not agent["companies"].has(c))
		if not open.is_empty():
			_agent_company(open[randi() % open.size()])


func _agent_company(company: String) -> void:
	if agent["companies"].has(company):
		return
	agent["companies"].append(company)
	agent_news.append(pick("agent.company", agent_data()["company"]).replace("{company}", company))


## What the free time turned into: "things", "live", "film", or "" while it is still only free time.
func agent_ending() -> String:
	if not agent_on() or day - int(agent["since"]) < AGENT_END_DAYS:
		return ""
	var best := ""
	for k in ["things", "live", "film"]:
		if int(agent["free"][k]) >= AGENT_END_AT and (best == "" or int(agent["free"][k]) > int(agent["free"][best])):
			best = k
	return "" if best == "live" and crush.is_empty() else best
