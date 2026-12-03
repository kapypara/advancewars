# Advance Wars Zig Port — Project History Archive

This document summarizes completed historical milestones from the initial static recompilation through Phase 9I.4. For earlier raw logs, see [ZIG_PORT_PLAN.md](ZIG_PORT_PLAN.md) and [DECOMP_PROGRESS.md](DECOMP_PROGRESS.md).

## 1. Initial Static Recompilation & Zig Port (`v1`)
- Replaced `gen/` C output + CMake with a pure-Zig build (`build.zig`) targeting both native SDL2 (`awre`) and WebAssembly (`awre.wasm`).
- Promoted `7,577` ROM functions into `src/game/`, later pruning `27` hi-ROM asset/multiboot shards (`407,522` lines) and `229` dead stubs down to `4,439` real low-ROM functions (`< 0x08080000`).

## 2. Phases 1–8: Architecture, HAL, Runtime Split & Typed Core
- **Phase 1 (Profiling):** Profiled `Field Training` execution (`436` unique functions, `12.99M` calls) to prioritize hot loops.
- **Phase 2 (`types.zig`, `mem.zig`):** Defined `extern struct` layouts (`MapWorkspace`, `ProcSlot`, `UnitEntity`, `UnitRecord`, `BattleSideCtx`, etc.) with `@sizeOf`/`@offsetOf` assertions.
- **Phase 3–4 (Bottom-Up Lifts & Direct Calls):** Consolidated all `39` low-ROM modules under `core.zig`, migrated `4,105` raw `abi.call` / `rt.r[]` sites to typed Zig call bridges, and removed `decls.zig` + `4,439` C `@export`s.
- **Phase 5–7 (HAL & Runtime Decoupling):** Extracted `src/game/hal/` (`bios`, `input`, `save`, `dma`, `audio`, `video`) and `src/runtime/` (`state`, `bus`, `scheduler`, `timing`, `save_io`, `diagnostics`, `adapters`, `lifecycle`), quarantined unlifted code into `src/game/legacy/`, and added `-Dnative-hal=true` comptime fast paths.
- **Phase 8 (Semantic Naming & Hot Gameplay):** Renamed `69` hot entry points (`main_loop.zig`, `dma.zig`, `hw.zig`, etc.), added `*Native` typed signatures, and built `scripts/lift_analyzer.py`.

## 3. Phase 9 (Completed Milestones: `9A`–`9I.4`)
- **9A (`oracle-test`):** Built `zig build oracle-test` to differentially compare `*Native` Zig functions directly against `game/aw.gba` in the GBA interpreter.
- **9B–9G (Core Gameplay Rulebook):** Lifted and oracle-verified BFS pathfinding (`pathfinding.zig`), combat damage/counterattack (`battle.zig`), economy/capture/repair (`unit.zig`, `map.zig`), Fog of War & stealth, CO Powers & unit actions (`co.zig`), and turn cycles/scoring/weather/mission predicates (`turn.zig`, `math.zig`).
- **9H (`9H.1`–`9H.17`, Tactical AI Complete):** Lifted 100% of GBA Tactical AI (`0x0805EE9C..0x08069748`, `0` remaining legacy AI functions) across `ai.zig`, `ai_actions.zig`, `ai_turn.zig`, and `pathfinding.zig`, introducing `tools/lift_brief.py` and `tools/rewire_lifted.py` to replace raw disassembly lifting.
- **9I.1–9I.4 (Priority-1 Gameplay):** Lifted and oracle-verified `561` Priority-1 entries across map/fog/CO (`0x0801C000..0x08023FFF`, `131`), unit/transport/HUD (`0x08024000..0x0802BFFF`, `123`), combat preview/resolution (`0x0802C000..0x0802FFFF`, `144`), and turn/victory/scoring (`0x08030000..0x08035FFF`, `163`, deleting `low_peel_7.zig`), reducing legacy code from `435,026` lines / `2,962` functions down to `297,127` lines / `2,048` functions (`914` removed).
