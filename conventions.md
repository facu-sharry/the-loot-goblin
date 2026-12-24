# The Loot Goblin — Art & Asset Conventions

> Status: agreed standard, LG-15 (2026-12-23; revised same day for the
> **hi-res art decision** from `brief.md` §9). Source of truth for resolution,
> pixel density, lighting, and scaling rules. **Design vision, inspirations,
> and scope live in `brief.md`** — this file never restates design intent.
> Agent workflow rules live in `AGENTS.md`; this file covers art and assets only.

## The one rule

**The world is drawn on a logical pixel grid; the game renders natively at
1920×1080 so light is full-resolution.**

- **Art grid:** 1 logical world pixel = 1 art pixel. Sprites, tiles, and
  terrain are authored on the logical 480×270 grid (32px tiles, 64px hero —
  §2–3) and shown **4×** — each logical pixel is a crisp 4×4 block of screen
  pixels under Nearest filtering.
- **Render resolution:** the canvas is rendered directly at **1920×1080**
  (`canvas_items` stretch mode), not at 480×270 upscaled. Lighting, shadows,
  light occluders, shaders, particles, and fonts therefore render at native
  1080p — the "hi-res dynamic lighting" the owner asked for (`brief.md` §9).
- **Nothing is ever stretched "until it looks right":** no fractional or
  non-uniform sprite scales; the only scaling is the single 480×270 → 1920×1080
  (4×) window scale.

Why the split: Godot's `viewport` stretch mode renders the whole scene
(including 2D lights and shadows) at the low base resolution and then stretches
the result to the window. That was the old 480×270 / 960×540 setup and it makes
lighting chunky. `canvas_items` mode renders at the target resolution instead;
the logical grid keeps the pixel-art rhythm. Sources in §10.

## 1. Canvas & window

| Item | Value | Why |
|---|---|---|
| Base / design size | 480×270 (16:9) | The logical grid: world units, layout, camera framing. |
| Render resolution | 1920×1080 (16:9) | 4× the logical grid, rendered natively (`canvas_items`) → smooth hi-res light, shadows, UI. |
| Stretch | `canvas_items`, aspect `keep`, `scale_mode = integer` | Renders at target resolution; 16:9 letterboxing; integer scaling on other window sizes (no uneven pixels). |
| World framing | 480×270 logical px = 15×8.4 tiles; 64px hero ≈ 24% of height | Same framing as the original 2× standard; camera zoom stays `1` — the window scale does the 4×. |
| Banned | 1200×720; fractional or non-uniform window scaling; fractional camera zoom | Uneven pixels / letterboxing / shimmer. Camera zoom must stay an integer if ever used. |

Engine settings live in `project.godot`; see §5.

## 2. Tile grid

- Tiles are **32×32 logical px**; tile art is authored natively at 32×32 with
  1px-level detail (shown at 4× = 128×128 screen px at 1080p).
- Tile sheets: dimensions that are multiples of 32 (e.g. 576×384 = 18×12 cells).
- Collision polygons are authored on the 32×32 grid, centered on each tile.
- *(Unchanged from the original standard — only the render resolution moved.)*

## 3. Sprites & characters

- Authored natively at logical final size; `Sprite2D.scale = (1, 1)`. No
  exceptions for in-game sprites — the window's 4× scale does the enlargement.
- **Hero height: 64px logical (2 tiles)** — chosen 2026-12-23 (LG-15). Top of
  the human-sized band (**32–64px**); a character-forward choice. At 480×270
  logical a 64px hero is ~24% of screen height over a 2×2 tile area (at 1080p:
  256 screen px) — chunkier than Celeste's ≈18% (see §10), which is fine as long
  as every human-sized character matches it. *(Current hero is still a
  placeholder; the intake checklist below will force final art to a 64px-tall
  character.)*
- Sprite sheets use one uniform cell size; the cell size is recorded in the
  intake log (§6).
- If scaling is ever truly unavoidable: **uniform integer factor only** —
  `(2, 2)`, never `(1.736, 2)`. Fractional or non-uniform scales are bugs,
  not style.

## 4. Pixel density — the clash killer

- **One density for the whole game:** 1 art px = 1 logical world px = a 4×4
  screen-pixel block at 1920×1080.
- Coarse-based packs (16px art used at 2×) are **not compatible** with this
  game. Upscaling is lossless, but it changes the pixel *rhythm*: a 16px@2×
  sprite next to native-32px tiles shows two rhythms side by side. That is the
  "styles clash" bug — it is a density problem, not a resolution problem.
- **Downscaling is always forbidden:** it destroys the pixel grid (0.25× on
  Tiny Swords units = mush). **Hi-res art is not compatible either:** a 128px
  "detailed" tile next to a 32px tile breaks the rhythm the same way. The
  hi-res part of this standard is *lighting and rendering*, not higher-density
  sprites.
- Escape hatch: the logical grid can be raised only by declaring the **whole
  game** a finer logical world (e.g. 960×540 base at 2× window) — a one-time
  standards migration, never a per-asset exception. A half-migration is worse
  than either world.

## 5. Locked engine settings

Already set in `project.godot` — do not change, and never override per texture:

- `display/window/size/viewport_width = 480`, `viewport_height = 270` (logical base)
- `display/window/size/window_width_override = 1920`, `window_height_override = 1080` (4× window)
- `display/window/stretch/mode = "canvas_items"`, `aspect = "keep"`, `scale_mode = "integer"`
- `rendering/textures/canvas_textures/default_texture_filter = 0` (Nearest)
- `rendering/2d/snap/snap_2d_transforms_to_pixel = true` — snaps sprites to the
  logical pixel grid, preventing sub-pixel shimmer while moving. Leave
  `snap_2d_vertices_to_pixel = false` (Godot docs: not recommended to combine
  them).
- No mipmaps, lossless import compression (project defaults — verified: no
  `.import` file overrides the filter).

Lighting rules for the hi-res layer:

- Use Godot's 2D lighting (`PointLight2D` / `DirectionalLight2D`,
  `CanvasModulate`, `LightOccluder2D`, `Light2D` normal maps if used) in the
  world canvas — under `canvas_items` they render at 1920×1080.
- Light positions and radii live in logical world units (same grid as tiles and
  collisions).
- Light textures can be smooth/hi-res — that is the point: **light is not
  constrained to the pixel grid**. Occluder polygons follow tile geometry.
- Keep one global light direction and a modest ambient `CanvasModulate`; do not
  bake lighting into sprites (§7).

## 6. Asset intake checklist

Run before any pack joins the game. Verdict: **ACCEPT / REJECT / QUARANTINE**.

1. **Native size** — `identify file.png`; divide by the expected cell/tile
   size. Cells must be final logical size (32px tiles; 32–64px hero band).
2. **Density test** — is the art native on the logical grid, or upscaled from a
   coarser grid? Round-trip one cell through nearest 50% → 200%; if (almost)
   zero pixels differ, the art is coarser than its cell size:

   ```sh
   magick cell.png -scale 50% -scale 200% round.png
   magick compare -metric AE cell.png round.png null:
   ```

   AE ≈ 0 → coarse art (reject under this standard). AE in the hundreds →
   native detail (pass).
3. **Cohesion** — palette/value/saturation range close to the tilemap's;
   outline style and light direction compatible (see §7).
4. **License** — commercial use OK; record attribution requirements.
5. **Hygiene** — no `__MACOSX/` or `._*` files; no duplicate copies of a sheet;
   every referenced file has exactly one home in the repo (moving files breaks
   `uid://` references until Godot rescans).

Record every decision in the intake log.

### Intake log

| Pack | Verdict | Native size | Notes |
|---|---|---|---|
| `TileMaps/` (color1–5) | PARTIAL | 32×32 tiles | Mostly native-32px. Measured as 16px@2×: columns 8–9 (all rows) and rows 8–11, cols 2–5. Re-author those cells natively. |
| Tiny RPG Soldier&Orc | REJECT (placeholder) | 100×100 cells, character only 22×15 | `Orc.png` stays in the repo only so the game runs. Not a reference for new assets. |
| 2D Pixel Dungeon | REJECT | 16×16 | Coarse base — incompatible with a native-32 logical grid. |
| Tiny Swords | REJECT | units ~192px tall | Would need a lossy 0.25× downscale. |
| Freebuttons | REJECT (for now) | 64×48 | UI may be re-sourced later under §8 rules. |

## 7. Cohesion rules ("looks good")

Density and resolution make art *consistent*; these make it *cohesive*:

- **Palette discipline:** one limited palette (or at least one shared
  saturation/value range) across all packs.
- **Outline policy:** decide once — dark outlines on everything, or nowhere —
  and apply it to characters, tiles, and items alike.
- **One light direction:** top-down game → light from above; consistent shaded
  side on every asset. With dynamic lights, still pick one dominant light
  direction for baked shading and do **not** bake drop shadows that would fight
  real-time shadows.
- **Detail density:** comparable amounts of 1 logical-px detail per subject size
  everywhere (a 64px hero and a 32px tile carry similar detail).
- **Pixel grid vs light:** the art stays on the logical pixel grid; light,
  shadows, and glows are the hi-res layer and may be smooth.

## 8. UI

UI is laid out in the 480×270 base space and follows the same window scale
(4× at 1920×1080 via `canvas_items`); it is exempt from the 32px tile grid.
Pixel UI/fonts scale cleanly at 4×; vector/text UI can render crisp at 1080p
(font oversampling is on by default). No per-element fractional scaling.

## 9. Known violations at time of writing (LG-15 fix list)

1. `entities/player/player.tscn` — Sprite2D scale `(1.736, 2)` → replace hero
   with intaked art at scale 1 (placeholder until then).
2. ~~`project.godot` — window 1200×720 → 960×540.~~ Fixed; revised 2026-12-23
   to the hi-res standard: 480×270 logical base → 1920×1080 window,
   `canvas_items` stretch, integer scale.
3. `Tilemap_color1–5` — mixed-density cells (see intake log) → re-author
   natively at 32px.
4. `assets/Sprites/**/__MACOSX/` — delete.
5. Non-conforming assets still referenced by scenes: `Orc.png`
   (`entities/player/player.tscn`) and pack-internal `Orc-Idle.png`
   (`demos/movement_system/playerDemo.tscn`).
6. No 2D lighting exists in any scene yet — the hi-res lighting layer is now
   part of the standard but not yet built.
7. `entities/player/player.tscn` — the `CircleShape2D` has no radius set
   (defaults to 0), so walls do not collide with the player yet.

## 10. Sources

Verified 2026-12-23 by automated fetch unless noted; links checked at fetch time.

- **Godot docs — Multiple resolutions** (official): the desktop pixel-art recipe
  (base size = intended viewport, `viewport` stretch mode, `integer` scale mode)
  and the crucial trade-off: "The `viewport` stretch mode provides
  low-resolution rendering that is then stretched to the final window size…";
  `canvas_items` instead renders "everything… directly at the target
  resolution", while `scale_mode = "integer"` "provides a crisp pixel art
  appearance". Backs §1/§5 (why we render hi-res with `canvas_items` over a
  logical 480×270 grid).
  <https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html>
- **Godot docs — ProjectSettings class** (official): `snap_2d_transforms_to_pixel`
  / `snap_2d_vertices_to_pixel`; "not recommended to use [them] together … Prefer
  only enabling this setting" (transforms); `display/window/stretch/scale_mode`
  ("integer" floors the scale factor). Backs §5.
  <https://docs.godotengine.org/en/stable/classes/class_projectsettings.html>
- **Celeste source** (official repo, MIT — "Bugs & Issue Tracker + some Source
  Code"): `Player.cs` → `normalHitbox = new Hitbox(8, 11, -4, -11)` — hero
  hitbox 8×11 px. <https://github.com/NoelFB/Celeste>
- **Celeste decompiled build 1.4.0.0** (third-party decompilation, NOT official):
  `Settings.cs` → `MaxScale = min(displayW / 320, displayH / 180)` — internal
  320×180 with integer scaling; `Level.cs` → 8×8 tile grid (`Bounds / 8`,
  `new Tileset(..., 8, 8)`). <https://github.com/TheCyndaquilDecompilers/Celeste_Decompiled>
  Note: art assets are not in the source release, so the *visual* hero height
  (~32px, commonly cited) is unverified from source; the 8×11 hitbox is.
- **SuperTux source** (open source): hero sprite frames measured at **64×64 px**
  (`data/images/creatures/tux/small/*.png`, e.g. `climb-0.png`). A real shipped
  game using 64×64 hero frames — but in a high-res, chunky-sprite context, not a
  low-res pixel-art canvas. <https://github.com/SuperTux/supertux>
- **Wikipedia — Nintendo Entertainment System**: 256×240 standard resolution;
  tile-based PPU; 64 sprites; 2KB VRAM; 25 of 54 colors.
  <https://en.wikipedia.org/wiki/Nintendo_Entertainment_System>
- **Blocked for automated fetch** (read in a browser): PCGamingWiki (Cloudflare
  "Just a moment…") for per-game native resolution; the Ars Technica NES
  retrospective ("Human Verification") for PPU 8×8/8×16 sprite specs — note the
  fetchable Wikipedia NES article does *not* state those sprite dimensions;
  stardewvalleywiki.com.
