# The Loot Goblin — Design Brief

> **What this file owns:** the *what* and the *why* — game identity, story,
> world, inspirations, scope, and open design questions. **How** we build (art
> standards, pixel rules, code style, engine settings) lives in `conventions.md`;
> agent workflow rules live in `AGENTS.md`. The files never repeat each other:
> design intent lives here, build rules live there.
>
> Status: **living draft.** Owner's handwritten brief integrated 2026-12-23
> (concept/story, zones, combat, progression, target, USP, art intent).
> **Art direction resolved 2026-12-23:** hi-res "fake pixel art" + dynamic
> lighting — `conventions.md` was rewritten to match (native 1920×1080 render
> over the 480×270 logical pixel grid). See §9, §13.6.

## 1. Concept & one-liner (working)

A top-down 2D action-adventure: a little goblin becomes an adventurer and item
collector, clearing gated zones and dungeons for gear and glory — with a
world-shaking twist waiting at the end of his journey.

*(Working hypothesis from the owner's paper brief — refine as identity firms up.)*

## 2. Story & setting

Recorded faithfully from the owner's paper brief (2026-12-23):

- **Protagonist:** a little goblin who decides to become an adventurer/hunter
  and item collector.
- **Journey:** he explores the world in search of items, finding enemies and
  dungeons across different zones and places.
- **Setup for the twist:** at the end of his journey — after finishing *all*
  the dungeons and becoming a great adventurer — …
- **The twist:** … he discovers the whole world he lives in is a **fake world
  created by humans to trap them and make them work for free.**
- **The shift:** from that point the game's main goal becomes **beating the
  humans** — the final zone with a final dungeon.
- **Ending:** the little goblin **frees his people and starts a new world.**

*This delivers the "great plot twist and ending" listed in the USP (§8). The
twist recontextualizes the collector/adventurer loop as a path to liberation.*

## 3. Core identity & pillars

- **Genre:** top-down action-adventure (Zelda lineage) with action-RPG combat
  depth (Sephiria) and Diablo II-style inventory/loot (§10.5).
- **View:** top-down / overhead, single-player. Camera follows the character.
- **Art & render:** dark medieval pixel art with **hi-res dynamic lighting**
  ("fake pixel art", §9) — implementation rules in `conventions.md`.
- **Structure:** hub town + connected overworld of zones + discrete dungeons,
  cleared **in order** with structured, item-gated progression — *decided
  2026-12-23; not free-roam open world (paper brief confirms).*
- **Tone:** dark medieval fantasy *(paper brief; resolves the earlier
  "cute-vs-gritty" question — it's dark, not cute)*.
- **Pillars:**
  1. **Exploration & zone progression** — overworld + dungeons, ability/item-
     gated, zones cleared in order *(from the Zelda games)*.
  2. **Combat depth** — a real weapon/skill system with variety and upgrades
     *(from Sephiria)*.
  3. **A roster worth fighting** — many distinct enemies, memorable bosses,
     hordes that attack in numbers *(from Sephiria)*.
  4. **Loot & inventory worth chasing** — Diablo II-style tiered drops and
     inventory *(direction confirmed 2026-12-23)*.
  5. **A story with a twist** — the fake-world reveal and liberation ending
     *(new pillar from the paper brief)*.

## 4. World: zones & progression

From the paper brief:

- **Hub:** the game starts **next to a town** that has everything the player
  needs — stores, and a big plaza to sell/buy (commercialize).
- **The map expands as you explore.** Named zones/biomes:
  1. Woods
  2. Deserts (with oasis)
  3. Wastelands
  4. Ice lands
  5. Beautiful greenish + flowerish lands
  6. Watery lands
- **Each zone has a different difficulty and is meant to be cleared in order**,
  with a **final dungeon in every zone.**
- **Final zone:** after the journey's dungeons, the human-confrontation final
  zone + final dungeon (§2).
- This is the structured, item-gated progression confirmed in §13.2: the
  Minish-Cap-style "living hub" + Zelda-style gated zones.

## 5. Gameplay & combat design

From the paper brief (design intent — *not yet implemented*; the current build
has a single `Attack1State` and a `DashState` without i-frames):

- **Start:** the character begins **without weapons**, then **discovers a
  sword** and has only **one basic attack.**
- **Sword combo:** the main sword attack is **spammable**; on the **3rd swing
  it swings 360° with improved damage.**
- **Sustained-spin ability:** an ability to **swing 360° for 3–4 seconds** for
  maximum damage.
- **Dash i-frames:** a **dash with invincibility frames** to escape enemy
  attacks and reposition.
- **More attacks / weapons / abilities: TBD** (owner: "more
  attacks/weapons/abilites TBD").
- **Enemies:** lots of monsters spawn in the zones and **attack in numbers**
  (hordes).
- **Camera:** follows the character.

## 6. Progression & loot

From the paper brief:

- **XP / levels:** an experience/level system that **helps base statistics and
  unlocks new abilities.**
- **Loot:** new loot **dropped by monsters** — armor, rings, "and some other
  things."
- **Rarities:** "lots of different items of different rarity" (USP, §8) —
  i.e. the Diablo II-style quality tiers (§10.5).
- **Inventory:** Diablo II-style inventory + loot system *(direction confirmed
  2026-12-23; Sephiria's Artifacts+Tablets grid stays out)*. **Confirmed
  systems (2026-12-23):** quality tiers (normal → magic → rare → unique →
  set), equipment drops (armor, rings, "and some other things"), **sockets +
  gems**, and **currency/economy** (feeds the town shops/plaza, §4). **Not
  adopted for now:** Horadric Cube crafting (a *Lord of Destruction* expansion
  feature, not original D2) and Normal/Nightmare/Hell difficulty tiers.

## 7. Target audience & platform

From the paper brief:

- **Audience:** players who enjoy good combat + upgrading/collecting items, and
  players who enjoy top-down pixel-art games.
- **Platform:** PC — more specifically **Steam.**

## 8. Unique selling points

From the paper brief (verbatim intent):

1. Progress system by zones.
2. Lots of different items of different rarity.
3. Very good combat and great dungeon design.
4. A very good story with a great plot twist and ending.

## 9. Art direction

- **Tone / setting:** dark medieval fantasy; pixel art.
- **Style (owner's words, paper brief 2026-12-23):**
  > "Fake pixel art, treat tiles as 'pixels' as a real pixel art game would. So
  > its not necessarly developed in low resolution, this allows high resolution
  > dynamic lighting that gives the game a much better look."
- **Resolved 2026-12-23 — hi-res "fake pixel art":** the owner chose hi-res over
  the old low-res canvas. The world stays on the **480×270 logical pixel grid**
  (32px tiles, 64px hero — unchanged totals), shown 4× at a **1920×1080** native
  render (`canvas_items` stretch), so **lighting, shadows, and shaders run at
  native 1080p** while art keeps its pixel-art rhythm. The former contradiction
  is closed; the implementation rules live in `conventions.md` §1–5 (revised
  2026-12-23).

## 10. Inspirations

Each entry: what the game is (verified), what Loot Goblin draws from it, and
what it deliberately does **not** draw.

### 10.1 Sephiria — TEAM HORAY (2026)
- **Verified facts** (Steam store page, fetched 2026-12-23): top-down action
  roguelite; a bunny saves Bunnyville from a demon horde. 6 weapons × 50+
  upgrades each; 60+ enemy types; 10+ bosses; 6 chapters; strategic inventory
  (Artifacts + Tablets); online co-op up to 4 players. Released 31 Jul 2026.
  <https://store.steampowered.com/app/2436940/Sephiria>
- **We draw:** the weapon/skill system (breadth × upgrade depth) and the
  enemies-and-bosses approach (large roster, distinct set-piece bosses).
- **We do NOT draw:** roguelite runs, co-op, or the inventory system (the
  Artifacts + Tablets grid — that role goes to the Diablo II-style loot /
  inventory, §10.5).

### 10.2 The Legend of Zelda (1986) — the original
- **Verified facts** (Wikipedia, fetched 2026-12-23): series debut 21 Feb 1986
  (Famicom Disk System, Japan; NES worldwide). Created by Shigeru Miyamoto and
  Takashi Tezuka; fixed top-down perspective; action-adventure. Its structure —
  overworld exploration into discrete dungeons, items gating deeper areas — is
  the template for the whole series.
  <https://en.wikipedia.org/wiki/The_Legend_of_Zelda_(video_game)>
- **We draw:** the explore → gain item → unlock new areas loop; dungeons as
  set-piece challenges; item-gated progression.

### 10.3 The Legend of Zelda: The Minish Cap (2004/2005) — GBA
- **Verified facts** (Wikipedia, fetched 2026-12-23): developed by Capcom +
  Flagship, published by Nintendo; Game Boy Advance; twelfth series entry and
  prequel to *Four Swords* (tells the origin of the Four Sword and Vaati).
  Top-down overworld + dungeons; Link collects items/abilities (Mole Mitts,
  Gust Jar, Cane of Pacci) and can shrink to Minish size via the talking cap
  Ezlo; Kinstone side-content; Hyrule Town built as a "living" hub; cartoonish
  fairy-tale style. GameSpot's 2005 GBA Game of the Year.
  <https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_The_Minish_Cap>
- **We draw:** the overworld + dungeon structure; ability-acquisition loops;
  the living-hub-town idea (the paper brief's starting town, §4).
- **Maybe:** the size-change / access-gating mechanic (§13.4).

### 10.4 The Legend of Zelda: Link's Awakening (1993) — Game Boy, original
- **Verified facts** (Wikipedia, fetched 2026-12-23): Nintendo EAD / Nintendo;
  Game Boy; JP 6 Jun 1993 (NA Aug 1993). First handheld Zelda; set outside
  Hyrule on Koholint Island — no Princess Zelda, no Triforce. Overhead
  overworld + dungeons that grow larger and harder, each sealed by a
  "Nightmare" boss; collecting the eight instruments of the Wind Fish ends the
  game. First Zelda with a **trading sequence** (hand an item to an NPC, get
  another, trade onward); first overhead Zelda with jumping; fishing and
  ocarina songs debut here (the mechanic fed straight into *Ocarina of
  Time*). Items gate access to areas and dungeons. Grew out of an *A Link to
  the Past* port attempt; Tezuka wanted the world to feel like *Twin Peaks*.
  Sold ~4 million. **Note:** the 2019 Switch remake changed the story — the
  owner cites the **original**.
  <https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Link%27s_Awakening>
- **We draw** *(owner, 2026-12-23)*: **interconnected-world density** — a
  compact, densely connected map full of secrets rather than huge empty space —
  and **the original's art style in general** (owner: "the artstyle in general
  is precious"). Art-style influence means mood/palette/character, not copied
  dimensions; all art still passes `conventions.md`.

### 10.5 Diablo II — Blizzard North (2000)
- **Verified facts** (Wikipedia, fetched 2026-12-23): action RPG / hack and
  slash, **isometric** view, dark fantasy; Windows, NA 28 Jun 2000. Four acts
  on predetermined paths, but the wilderness and dungeons *between* key areas
  are **randomly generated**; three sequential difficulties (Normal /
  Nightmare / Hell) with better loot and elemental resistances/immunities at
  higher tiers. Item system: randomly generated gear in quality tiers —
  normal, magic, rare, unique, set (with set bonuses) — plus sockets/gems, and
  Horadric Cube crafting (added by the 2001 *Lord of Destruction* expansion,
  which also added Act V). Five classes with distinct skill sets (level cap
  99); hardcore permadeath mode; Battle.net online play. Cited among the
  greatest games of all time.
  <https://en.wikipedia.org/wiki/Diablo_II>
- **We draw:** the **inventory and loot system** — the owner's paper brief
  (2026-12-23) states the design is inspired by the **original Diablo II
  (2000)**, and confirms **rarity tiers** and **equipment drops** (armor,
  rings). Owner confirmed 2026-12-23: **sockets + gems** and
  **currency/economy** (feeds the town plaza shops, §4). *(Note: D2 is
  isometric, not top-down — we borrow its **systems**, never its camera.)*
- **We do NOT draw (for now):** Horadric Cube crafting (a *Lord of Destruction*
  expansion feature, 2001 — not in the original D2 cited) and the
  Normal/Nightmare/Hell difficulty tiers.

## 11. How the inspirations combine

Zelda (§10.2–10.4) supplies the **exploration skeleton** (overworld → dungeon →
item → deeper areas); Sephiria supplies the **combat muscle** (weapon variety,
upgrades, enemy/boss roster); Minish Cap supplies the **texture** (living hub,
ability-driven access); Diablo II supplies the **loot/inventory layer** (tiered
drops, inventory management); the **story/twist** (§2) is its own axis. Working
formula: Loot Goblin = Zelda's journey × Sephiria's fights × D2's loot × a
story that flips the world.

Inspiration here is about mechanics and feel, **not** about copying any of these
games' pixel dimensions, palettes, or tile sizes — all art must still pass the
intake and cohesion rules in `conventions.md` *once the §13.6 art fork is
resolved.*

## 12. Scope

### In (current plan)
- Top-down 2D adventure, single-player, PC/Steam.
- Hub town + connected overworld of zones + discrete dungeons; structured,
  item-gated progression; zones cleared in order.
- Story with the fake-world twist + liberation ending (§2).
- Weapon/skill system: starts with a discovered sword, one basic attack,
  growing into a combo + abilities kit (§5).
- Enemy roster + bosses + hordes that attack in numbers.
- XP/levels → base stats + ability unlocks.
- Art: **hi-res "fake pixel art"** — 480×270 logical pixel grid rendered at
  1920×1080 with native-res dynamic lighting (§9).
- Diablo II-style inventory + loot: rarity tiers, equipment drops (armor,
  rings), sockets + gems, currency/economy (§6).

### Out (explicitly deferred — not forbidden)
- Free-roam open world *(superseded by the structured-progression decision;
  "for now" per the owner)*.
- Roguelite run structure (procedural meta-runs, death loops).
- Co-op / multiplayer.
- **Sephiria's** inventory system (the Artifacts + Tablets grid) — *owner
  clarification 2026-12-23: this excludes Sephiria's system, not inventory in
  general; the Diablo II-style inventory/loot takes its place.*

*These are out "for now" per the owner. Revisit only if the identity demands
them; do not build toward them speculatively (YAGNI — see `AGENTS.md`).*

### Undecided
- Procedurally generated vs hand-authored dungeons (§13.3).
- Whether Minish Cap's shrink becomes an ability (§13.4).

## 13. Open questions

Each must be answered before it hardens into code or art.

1. ~~**Which Diablo II loot mechanics?**~~ **RESOLVED 2026-12-23:** D2-style
   inventory + tiered loot (owner prefers it over Sephiria's grid). Confirmed:
   rarity tiers, equipment drops (armor, rings), **sockets + gems**,
   **currency/economy**. Not adopted for now: Horadric Cube crafting and
   Normal/Nightmare/Hell difficulty tiers. *(Drop rates and economy tuning are
   a later design task, not an open question.)*
2. ~~**How open is "open world"?**~~ **RESOLVED 2026-12-23:** structured
   progression — hub town + connected overworld + discrete dungeons, cleared in
   order (paper brief §4 confirms). Not free-roam.
3. **Procedural or hand-authored dungeons?** The paper brief *leans
   hand-authored* ("great dungeon design" as a USP, fixed zone order, "the map
   expands as you explore"), but does not say so explicitly. Procedural is not
   ruled out. **Confirm.** (Note: D2 randomizes wilderness *between* key areas
   while keeping act paths predetermined — a middle path.)
4. **Does Minish Cap's shrinking inspire an ability here?** (Size-based access
   gating?) The paper brief is silent. Yes / no / later.
5. ~~**Protagonist & tone?**~~ **RESOLVED 2026-12-23:** the hero is a **little
   goblin**; tone is **dark medieval fantasy** (not cute) — paper brief.
6. ~~**ART DIRECTION (BLOCKING): hi-res vs low-res?**~~ **RESOLVED 2026-12-23
   — hi-res "fake pixel art"** (owner's choice). Implementation now in
   `conventions.md` (revised): the 480×270 logical pixel grid (32px tiles,
   64px hero — world numbers unchanged) is rendered natively at 1920×1080 via
   `canvas_items` stretch (4× window scale), so 2D lights, shadows, and shaders
   run at native 1080p. `project.godot` updated; the old low-res viewport
   rendering is retired.

## 14. Sources

- **Owner's handwritten design brief** (2026-12-23) — concept/story, zones,
  combat, progression, target/platform, USP, art intent. Integrated in §1–§9.
- Sephiria — Steam store page (fetched 2026-12-23): <https://store.steampowered.com/app/2436940/Sephiria>
- The Legend of Zelda (series) — Wikipedia: <https://en.wikipedia.org/wiki/The_Legend_of_Zelda>
- The Legend of Zelda (first game) — Wikipedia: <https://en.wikipedia.org/wiki/The_Legend_of_Zelda_(video_game)>
- The Legend of Zelda: The Minish Cap — Wikipedia: <https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_The_Minish_Cap>
- The Legend of Zelda: Link's Awakening (1993) — Wikipedia: <https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Link%27s_Awakening>
- Diablo II — Wikipedia: <https://en.wikipedia.org/wiki/Diablo_II>
- Godot docs — Multiple resolutions (backs the hi-res render switch: `canvas_items` renders at target resolution, `viewport` renders low-res then stretches; `integer` scale mode): <https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html>
- Godot docs — ProjectSettings (stretch/scale_mode, 2D snap settings): <https://docs.godotengine.org/en/stable/classes/class_projectsettings.html>