# PILE OF LIFE

A corporate job that means nothing. One person at work who means everything.

You watch the days of an overworked woman on one monitor. You don't play her job, you play the
gaps in it: the tabs that open by themselves, the messages, the meetings, the shops, the late
evenings. Whatever she doesn't deal with lands on the heap in her room.

![The start screen: her head out of the heap, under an office clock at 8:59](docs/screenshots/start.png)

## A day

- **09:00 to 18:00.** Her mood is the frame around the screen, and it drains on its own. At zero, the day stops.
- **Tabs** open by themselves. Closing them helps a little. When she's low, they resist.
- **Ping, Postbox and Secondly** want answers. She can use her own words, or let the hat write it.
- **Meetings.** Listen, watch one particular camera tile, or drift off.
- **Connectinn** for other jobs, **Projects** for hobbies (while she's fixed on someone, the hobby is for them; when it's over, the room goes grey for a few days), and **home** for water, a walk, a meal or a call
  (or the long way round, past whoever it is this week).
- The office story reads differently depending on who she's fixed on.
- **Camera and mirror.** She can check how she looks. It doesn't have to help.
- **Yesly**, if she pays for it: see below.
- **After six:** the room, the heap, and whether she stays online a bit longer.

A run ends in a collapse, a new job, one of the three ways Yesly can end, or simply goes on.

![Her desk, the monitor and the heap](docs/screenshots/room.png)

## New: Yesly

For €89 a week an agent is her at work. It answers, attends, agrees, applies for other jobs and accepts
them. Nobody asks her for anything any more. What's left is the time, and three things to do with it:
look at things, see where a certain person is, or film the morning. Whichever wins is how it ends.
Cancelling is possible. The first time, it answers for her.

![Two of the three endings: the bus stop, the ring light](docs/screenshots/yesly.png)

## New: the company phone

In a tall window the monitor folds into a phone. Every app is laid out again for it, and the heap grows
out from behind. Turn the device and it unfolds, once nothing is waiting for an answer.

![The phone: the feed, a break, Yesly](docs/screenshots/phone.png)

## New: daydreams

If somebody at work was kind to her once, drifting off in a meeting takes her somewhere. There are
eight dreams, from two cups in the office kitchen to an ordinary Tuesday. They come in order, at most
one new one per meeting, and only when she's far enough gone. Each is a small moving picture with two
choices. What she keeps from one can turn up in a later one. The meeting carries on without her, and
if it ends first, the dream waits.

![Four daydreams: the kitchen, the last tram, the speech](docs/screenshots/daydreams.png)

## New: the drawings

Redrawn in [Pixelwright](https://studio.pixelwright.app), a pixel-art studio driven here by scripts:
her face in six states, ten colleagues with three expressions each, the room, the mirror, the things on
the heap, the start screen, the daydreams, the people and rooms in the feed, the hobbies, the breaks, the
perfumes and shop goods, every icon, and the view from her window at six times of day.

- Everything on screen is five inks plus a soft one for small text, with fixed screentone in place of blends. The set changes with her mood.
- One pixel size, whole-number scaling, no smoothing.
- Nobody draws by hand. All art comes from scripts in this repo, and a missing sprite falls back to a plain shape.

## Controls

Mouse for everything. `M` mutes, `F11` toggles full screen.

## Run it

Needs [Godot 4.8](https://godotengine.org). It makes no network calls while running.

```bash
godot --headless --path . --import
```

```bash
godot --path .
```

Web build (needs the Godot web export templates):

```bash
mkdir -p build/web && godot --headless --path . --export-release "Web" build/web/index.html
```

## Check it

```bash
godot --headless --path . res://tests/smoke_test.tscn
```

```bash
python3 tools/lint_text.py
```

```bash
godot --headless --path . res://tests/balance_sim.tscn
```

The last one plays two-week runs with different kinds of players and prints how each of them ends up.

## Where things are

| Path | What |
| --- | --- |
| `scripts/` | the game: `main.gd` runs the day, `autoload/game_state.gd` holds the rules |
| `data/` | every line of text |
| `assets/manifest.json` | the one list of all sprites; `assets/palette.hex` is the palette |
| `tools/pixelwright/studio/` | the studio sheets and the scripts that drew them |
| `tools/paint/` | scripts for the rest of the art, and for packing the heap |
| `docs/DESIGN.md` | the plan and the tone rules |
| `EXPERIMENT_LOG.md` | every prompt, step, failure and fallback |

To rebuild the art (needs Python 3 with Pillow):

```bash
python3 tools/pixelwright/studio_slice.py && python3 tools/make_manifest.py && python3 tools/pixelwright_import.py && python3 tools/pixel_pipeline.py
```

## Not done yet

The last endings. Balance is tuned with simulated players, not real ones.

## Credits

Fonts: Departure Mono, Pixelify Sans and Silkscreen, all under the SIL Open Font License (`assets/fonts/`).
All people, companies and products in the game are invented.
