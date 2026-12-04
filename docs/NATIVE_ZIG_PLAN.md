# Native Zig Refactoring Plan (`v3` Pure Native Zig)

## Goal
Convert all remaining GBA-recompiled legacy functions (`src/game/legacy/`) into clean, modular, idiomatic Zig (`*Native` domain logic + temporary `func_08XXXXXX` ABI shims), prove gameplay rules bit-exact against `game/aw.gba`, extract ROM assets, and ship the standalone pure-Zig `v3` binary with zero `legacy/` or `gba/` dependencies.

For completed Phases 1–8 and `9A`–`9I.4`, see [archive/HISTORY.md](archive/HISTORY.md), [archive/ZIG_PORT_PLAN.md](archive/ZIG_PORT_PLAN.md), and [archive/DECOMP_PROGRESS.md](archive/DECOMP_PROGRESS.md).

---

## Current Status (`be2b3c8`)
- **Phases 1–8:** Complete (HAL, runtime split, `-Dnative-hal=true`, legacy quarantine).
- **Phase 9 (`9A`–`9H`, `9I.1`–`9I.14b`):** Legacy lifting complete (`2,962 / 2,962` legacy functions removed; `src/game/legacy/` deleted; `100%` of Tactical AI lifted; duplicate asm helpers centralized in `src/game/legacy_clusters.zig`).
- **Remaining in Phase 9 (`9J`):** **`3,353` `func_08*` + `20` `enter_*` + `18` `run*` (`3,391` total)** and asm-in-Zig helpers (`legacy_clusters.zig`, `pushRegs`/`popRegsSeq`/`stmRegs`/`ldmRegs`/`popReturnTo`/`bxRegLegacy`/`tailCall0`/`callViaR4Call`) to convert into idiomatic named `*Native` Zig, relocating any misfiled ROM-range functions to their true domain modules.

---

## Pre-9I.5 Reorganization & Tooling Cleanup
- [x] **Docs Archive & Plan Cleanup:** Archived historical docs to `docs/archive/`, updated `docs/architecture.md`, and streamlined `docs/NATIVE_ZIG_PLAN.md`.
- [x] **Split Monoliths & Oracle Harness:** Split `battle.zig`, `ui.zig`, `map.zig`, `unit.zig`, `turn.zig`, `state.zig`, `campaign.zig`, `ai*.zig`, and `oracle_test.zig` into focused domain submodules (`src/game/{battle,ui,map,unit,turn,state,campaign,ai}/` and `src/oracle/`), keeping thin barrel facades and adding dual-path (`*Native` + ABI) boundary helpers.

---

## Phase 9I (Remaining) — Full Legacy Conversion (`2,048` entries, `0` skipped)

- **Priority 1 — Remaining Core Gameplay (`344` entries):**
  - [x] **9I.5 — Mission Setup, Weather & Battle State (`0x08036000..0x08039FFF`, `170` entries):** Lift into `src/game/state.zig`, `src/game/turn/`, and `src/game/campaign.zig`.
  - [x] **9I.6 — Campaign Flow, Briefings & Mode Hooks (`0x0803A000..0x0803FFFF`, `174` entries):** Lift into `src/game/campaign.zig`, `src/game/state.zig`, and `src/game/sound.zig`.

- **Leaf Runtime (`170` entries):**
  - [x] **9I.7 — m4a Audio Engine, BIOS & Flash Save (`0x08077BEC..0x0807A82F`, `82` entries):** Lift into `src/game/sound.zig`, `src/game/bios.zig`, and `src/game/save_flash.zig` (preserve `.sav` SHA-256).
  - [x] **9I.8 — `libgcc` Soft-Float, Math, IRQ/CRT & Rodata Prune (`0x0807A830..0x0807FFFF` + `0x080000C0..0x080001FF`, `88` entries):** Lift `84` functions into `src/game/math.zig`, `src/game/hw.zig`, `src/game/crt.zig`, and prune `4` rodata LUT entries.

- **Engine Core & Rendering (`674` entries):**
  - [x] **9I.9 — Display, DMA, BG/OAM, Proc & SpriteAnim (`0x0800E000..0x08015FFF`, `267` entries):** Lift into `src/game/hw.zig`, `src/game/dma.zig`, `src/game/proc.zig`, and `src/game/sprite_anim.zig`.
  - [x] **9I.10a — Cutscene Script Engine & CO/Core Init (`0x08016000..0x0801BFFF`, `156` entries):** Lift into `src/game/proc.zig`, `src/game/state.zig`, and `src/game/co.zig`.
  - [x] **9I.10b — System Menus & Core UI Setup (`0x08000200..0x08007FFF`, `154` entries):** Lift into `src/game/menu.zig`, `src/game/hw.zig`, and `src/game/map/`.
  - [x] **9I.11 — Map Auto-Tiling, Terrain & Minimap Rendering (`0x08008000..0x0800DFFF`, `97` entries):** Lift into `src/game/map/render.zig`.

- **UI, Battle Scenes, Link & Text (`860` entries):**
  - [x] **9I.12a — Screens, Tactical Menus, Intel & Shop (`0x08040000..0x08047FFF`, `131` entries):** Lift into `src/game/ui/` and `src/game/menu.zig`.
  - [x] **9I.12b — Dialogs, Windows, World Map, Design Maps & Credits (`0x08048000..0x08051FFF`, `198` entries):** Lift into `src/game/ui/` and `src/game/menu.zig`.
  - [x] **9I.13 — Animated Battle Scene & Pre-AI Combat UI (`0x08052000..0x0805EE9B`, `155` entries):** Lift into `src/game/battle/scene.zig` and `src/game/battle/`.
  - [x] **9I.14a — Link Cable, CO Cutscenes & Post-AI UI (`0x08069749..0x0806DFFF`, `104` entries):** Lift into `src/game/link.zig`, `src/game/battle/scene.zig`, and `src/game/ui/`.
  - [x] **9I.14b — Text/Font Renderer, UI Panels, LZ77/VRAM & Legacy Deletion (`0x0806E000..0x08077BEB`, `272` entries):** Lift into `src/game/ui/text.zig`, `src/game/ui/`, `src/game/menu.zig`, and `src/game/hw.zig`; verify `0` legacy functions remain and delete `src/game/legacy/`.

---

## Phase 9J — Named `*Native` Refactor, Domain Relocation & Asm-in-Zig Removal (`3,391` entries)

Convert all remaining `func_08XXXXXX` (`3,353`), `enter_08XXXXXX` (`20`), `run08XXXXXX` (`18`), and centralized asm-emulation helpers (`src/game/legacy_clusters.zig`: `pushRegs`, `popRegsSeq`, `stmRegs`, `ldmRegs`, `popReturnTo`, `bxRegLegacy`, `tailCall0`, `zeroExt16`, `signExt16`, `negNzcv`, `asrConst`, `callViaR4Call`, `clampChannel`) into clean, named `*Native` domain functions (keeping thin `dispatch.zig` ABI shims only until `13A`).

**Relocation Rule:** Because `9I.6`–`9I.14b` moved functions by ROM address range, every `9J` chunk must audit each function's real responsibility and **relocate misfiled functions** to their true domain module (and split oversized files >15k lines into focused submodules). Each chunk is verified with `zig build test`, `zig build state-hash -Doptimize=ReleaseFast`, and `zig build vs-conformance -Doptimize=ReleaseFast`.

- **Group 1 — Leaf Runtime, BIOS, CRT, Flash, Math & Audio (`280` entries):**
  - [x] **9J.1a — CRT, BIOS & Flash Save (`46` entries):** Convert `src/game/crt.zig` (`3`), `src/game/bios.zig` (`11`), and `src/game/save_flash.zig` (`32` + `clampChannel`) into named `*Native` Zig (preserve `.sav` SHA-256).
  - [x] **9J.1b — Math & `libgcc` Soft-Float (`108` entries):** Convert `src/game/math.zig` (`108`) into idiomatic Zig math/fixed-point/soft-float helpers; relocate any non-math display/utility hooks.
  - [x] **9J.1c — m4a Audio Engine (`106` entries):** Convert `src/game/sound.zig` (`104` `func_08*` + `2` `run*`) into named `*Native` m4a mixer/BGM/SFX functions.
  - [x] **9J.1d — Shared Cluster Helpers (`20` entries in `legacy_clusters.zig`):** Inline/convert `18` `enter_*` + `2` `run*` in `src/game/legacy_clusters.zig` as their callers are lifted; track remaining multi-caller helpers until `9J.5c` deletes the file.

- **Group 2 — Engine Core: Display, Proc, Cutscenes & SpriteAnim (`575` entries):**
  - [x] **9J.2a — Display, DMA, BG/OAM & LZ77/VRAM (`208` entries):** Convert `src/game/hw.zig` (`206` `func_08*` + `2` `run*`); split LZ77/VRAM decompression into `src/game/lz77.zig` if cleaner and relocate any UI helpers.
  - [x] **9J.2b — Proc Scheduler & Cutscene Engine (`248` entries):** Convert `src/game/proc.zig` (`248` -> `174` named `proc*`/`fade*`/`win*` functions) and split the cutscene script engine (`0x08016000..0x08017FFF`, `74` named `cutscene*` functions) into `src/game/cutscene.zig`.
  - [x] **9J.2c — SpriteAnim Pool & OAM Queue (`119` entries):** Convert `src/game/sprite_anim.zig` (`118` `func_08*` + `1` `enter_*`) into named `anim*`/`oam*`/`win*`/`spritePool*` functions.

- **Group 3 — Core Gameplay: Unit, Turn, Map, Battle & CO (`715` entries):**
  - [x] **9J.3a — Unit, Turn & Map `legacy_wrap` Removal (`173` entries):** Converted `src/game/unit/legacy_wrap.zig` (`75` -> `unit/overlay.zig`), `src/game/turn/legacy_wrap.zig` (`54` -> `turn/phase_ui.zig`), and `src/game/map/legacy_wrap.zig` (`44` -> `map/overlay.zig`) into named functions and deleted all three `legacy_wrap.zig` files.
  - [x] **9J.3b — Map Auto-Tiling & Minimap Rendering (`97` entries):** Converted `src/game/map/render.zig` (`97` -> `mapRender*`/`mapGrid*`/`mapTile*`/`mapMinimap*`/`mapAutotile*` functions).
  - [x] **9J.3c — Battle `legacy_wrap` & Animated Battle Scene (`280` entries):** Converted `src/game/battle/legacy_wrap.zig` (`124` -> `battle/scene_ui.zig`, deleted `legacy_wrap.zig`) and `src/game/battle/scene.zig` (`155` `func_08*` + `1` `run*` -> named `scene*`/`battleSceneFadePaletteStep` functions).
  - [x] **9J.3d — CO & Link/Cutscene Relocation (`165` entries):** Converted `src/game/co.zig` (`61` -> `co*`) and `src/game/link.zig` (`104` -> `link*`/`linkFx*`/`linkRot3d*`/`linkHud*`) into clean, hex-free named functions.

- **Group 4 — Campaign, State & System Menus (`813` entries):**
  - [x] **9J.4a — Campaign Save Flags, Tutorials & Flow (`369` entries):** Converted `src/game/campaign/save_flags.zig` (`41`), `src/game/campaign/tutorials.zig` (`115`), and `src/game/campaign/legacy_wrap.zig` (`213` -> `campaign/scoring.zig`, deleted `legacy_wrap.zig`) into clean, hex-free named functions.
  - [x] **9J.4b — State `legacy_wrap` (`193` entries):** Converted `src/game/state/legacy_wrap.zig` (`191` `func_08*` + `2` `run*`) into `state/init.zig` (`state*`, `runSaveRecord*Body`) and deleted `state/legacy_wrap.zig`.
  - [x] **9J.4c — System Menus & Core UI Setup (`251` entries):** Converted `src/game/menu.zig` (`251` -> `src/game/menu/system.zig` (`114`) + `src/game/menu/setup.zig` (`137`), with `src/game/menu.zig` as barrel facade).

- **Group 5 — UI Panels, Text Renderer & Final Asm-Helper Deletion (`1,008` entries):**
  - [x] **9J.5a — Text & Font Renderer (`146` entries):** Converted `src/game/ui/text.zig` (`140` `func_08*` + `1` `enter_*` + `5` `run*`) into clean, hex-free `text*`/`run*Body`/`enterCreditsRollSetupBody` functions.
  - [x] **9J.5b — UI `legacy_wrap_1` (`350` entries):** Converted `src/game/ui/legacy_wrap_1.zig` (`348` `func_08*` + `2` `run*`) into `src/game/ui/screens.zig` (`ui*`/`uiIntel*`/`uiShop*`/`uiScreen*`, `runScreen*Body`) and deleted `ui/legacy_wrap_1.zig`.
  - [x] **9J.5c — UI `legacy_wrap_2` & `legacy_clusters.zig` Deletion (`512` entries):** Converted `src/game/ui/legacy_wrap_2.zig` (`510` `func_08*` + `2` `run*`) into `src/game/ui/dialogs.zig` (`uiDlg*`, `runDlg*Body`), deleted `ui/legacy_wrap_2.zig` and `src/game/legacy_clusters.zig` (moving register helpers to `abi.zig` and `cluster*` helpers to `clusters.zig`), and verified `0` `func_08*`, `enter_*`, or `run08*` definitions remain anywhere in `src/game/`.

---

## Phase 10 — Snapshot Suite Verification (Tutorials, AI Turns & VS Mode)
- [ ] **10A — Capture Feature Save/State Snapshots:** Record `.sav` + `--dump-at` snapshots covering each Field Training tutorial, a live VS game (menus, movement, combat, captures, CO powers), and full AI turns.
- [ ] **10B — Unified `GBA_INTERP=1` Replay Verification:** Run `tools/state_hash_diff.py` (`--load-state` + `GBA_STATE_HASH`) across the intro (`1..1032`) and every captured tutorial/VS/AI snapshot to verify all features bit-for-bit against the ROM interpreter.

## Phase 11 — ROM Asset Extraction, Campaign Scripts & Pure Zig Simulation
- [ ] **11A — ROM Asset & Data Extractor (`tools/extract_assets.zig`):** Extract maps, unit/terrain/CO tables, tilesets, sprites, portraits, palettes, UI/dialogue text, and `m4a` audio banks from `game/aw.gba`.
- [ ] **11B — Campaign Scripts & Meta-Progression Extractor:** Extract briefings, scripted mission events/tutorials, unlock graph, Hachi's Shop, Records, and Sound Room metadata.
- [ ] **11C — Standalone Pure Zig Headless `GameEngine`:** Decouple `GameState`, tactical rules, and AI from GBA WRAM addresses and `rt.r[]`, verified against `v2` replays.

## Phase 12 — Native 2D Renderer, Native Audio, Full UI & All Modes
- [ ] **12A — Native 2D Tactical & Battle-Scene Renderer (SDL2 + WASM)**
- [ ] **12B — Native Audio Mixer (SDL2 + WebAudio)**
- [ ] **12C — Native UI, Campaign/Field Training/War Room/VS Flow, Shop, Records & Saves**
- [ ] **12D — Native Design Maps Editor**

## Phase 13 — Final Cutover (`v3` Pure Native Zig)
- [ ] **13A — Tag `v2` Baseline & Delete GBA/ABI Layers:** Tag `v2` as the permanent oracle baseline, then delete `src/gba/`, `src/game/dispatch.zig`, `src/game/abi.zig`, and `rt.r[]` shims.

---

## Verification Workflow
- **Lean Inner Loop (~3s):**
  - `zig build test` — GBA hardware/BIOS/PPU/DMA/HAL unit tests.
  - `zig build state-hash -Doptimize=ReleaseFast` — `GBA_INTERP=1` vs native full-memory (`EWRAM + VRAM + OAM + PAL`) hash check across intro (`1..1032`).
  - Targeted `zig build oracle-test -- --test-filter <name>` when lifting or editing specific functions.
- **Milestone Gate (`ReleaseFast`):**
  - `zig build verify -Doptimize=ReleaseFast --summary all` — `test` + `oracle-test` + `state-hash` + `vs-conformance` + `FT_EXACT` `smoke` + `wasm`.
