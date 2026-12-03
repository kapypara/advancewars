# Native Zig Refactoring Plan (`v3` Pure Native Zig)

## Goal
Convert all remaining GBA-recompiled legacy functions (`src/game/legacy/`) into clean, modular, idiomatic Zig (`*Native` domain logic + temporary `func_08XXXXXX` ABI shims), prove gameplay rules bit-exact against `game/aw.gba`, extract ROM assets, and ship the standalone pure-Zig `v3` binary with zero `legacy/` or `gba/` dependencies.

For completed Phases 1–8 and `9A`–`9I.4`, see [archive/HISTORY.md](archive/HISTORY.md), [archive/ZIG_PORT_PLAN.md](archive/ZIG_PORT_PLAN.md), and [archive/DECOMP_PROGRESS.md](archive/DECOMP_PROGRESS.md).

---

## Current Status (`1145cb6`)
- **Phases 1–8:** Complete (HAL, runtime split, `-Dnative-hal=true`, legacy quarantine).
- **Phase 9 (`9A`–`9H`, `9I.1`–`9I.14b`):** Legacy lifting complete (`2,962 / 2,962` legacy functions removed; `src/game/legacy/` deleted; `100%` of Tactical AI lifted).
- **Remaining in Phase 9:** **`0` legacy entries** + **`3,353` `func_08*` wrappers, `20` `enter_*`, `18` `run*` (`3,391` total)** and asm-in-Zig helpers (`legacy_clusters.zig`, `pushRegs`/`popRegsSeq`/`stmRegs`/`ldmRegs`/`popReturnTo`/`bxRegLegacy`/`tailCall0`) (`9J.1`–`9J.4`) to convert into named `*Native` Zig.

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

## Phase 9J — Named `*Native` Refactor of `func_08*`, `enter_*`, `run*` & Asm-in-Zig Helpers (`3,391` entries)

Convert all remaining `func_08XXXXXX`, `enter_08XXXXXX`, `run08XXXXXX`, and asm-emulation helpers (`legacy_clusters.zig`, `pushRegs`, `popRegsSeq`, `stmRegs`, `ldmRegs`, `popReturnTo`, `bxRegLegacy`, `tailCall0`, `clampChannel`, `callViaR4Call`) into named `*Native` domain functions (keeping temporary `dispatch.zig` shims only until `13A`):

- [ ] **9J.1 — UI `legacy_wrap` & `ui/text.zig` Submodules:** Convert `src/game/ui/legacy_wrap_1.zig`, `src/game/ui/legacy_wrap_2.zig`, and `func_08*`/`enter_*`/`run*` in `src/game/ui/text.zig` into named `*Native` helpers under `src/game/ui/` and delete both `legacy_wrap` files.
- [ ] **9J.2 — Gameplay `legacy_wrap` & `battle/scene.zig` Submodules:** Convert `src/game/battle/legacy_wrap.zig`, `src/game/battle/scene.zig`, `src/game/unit/legacy_wrap.zig`, `src/game/turn/legacy_wrap.zig`, and `src/game/map/` (`legacy_wrap.zig`, `render.zig`) into named `*Native` helpers and delete all four `legacy_wrap` files.
- [ ] **9J.3 — Campaign, State, Menu, Link & CO:** Convert remaining `func_08*`, `enter_*`, and `run*` wrappers in `src/game/campaign/` (`legacy_wrap.zig`), `src/game/state/legacy_wrap.zig`, `src/game/menu.zig`, `src/game/link.zig`, and `src/game/co.zig` into named `*Native` functions.
- [ ] **9J.4 — Engine, Audio, Flash, Math, CRT & Cluster Cleanup:** Convert remaining `func_08*`, `enter_*`, and `run*` wrappers in `src/game/proc.zig`, `src/game/sprite_anim.zig`, `src/game/hw.zig`, `src/game/sound.zig`, `src/game/save_flash.zig`, `src/game/math.zig`, `src/game/crt.zig`, `src/game/bios.zig`, and `src/game/legacy_clusters.zig` into named `*Native` functions; delete `src/game/legacy_clusters.zig` and verify `0` `func_08*`, `enter_*`, `run*`, or `pushRegs`/`popRegsSeq` helpers remain anywhere in `src/game/`.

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
- [ ] **13A — Tag `v2` Baseline & Delete Legacy/GBA Layers:** Tag `v2` as the permanent oracle baseline, then delete `src/game/legacy/`, `src/gba/`, `src/game/dispatch.zig`, `src/game/abi.zig`, and `rt.r[]` shims.

---

## Verification Workflow
- **Lean Inner Loop (~3s):**
  - `zig build test` — GBA hardware/BIOS/PPU/DMA/HAL unit tests.
  - `zig build state-hash -Doptimize=ReleaseFast` — `GBA_INTERP=1` vs native full-memory (`EWRAM + VRAM + OAM + PAL`) hash check across intro (`1..1032`).
  - Targeted `zig build oracle-test -- --test-filter <name>` when lifting or editing specific functions.
- **Milestone Gate (`ReleaseFast`):**
  - `zig build verify -Doptimize=ReleaseFast --summary all` — `test` + `oracle-test` + `state-hash` + `vs-conformance` + `FT_EXACT` `smoke` + `wasm`.
