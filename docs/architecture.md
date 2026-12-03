# Architecture

## Codebase Layout (`v2` Hybrid -> `v3` Native)

```
src/
├── runtime.zig          # C-ABI export facade for desktop (SDL2) and WASM
├── runtime/             # state, bus, scheduler, timing, save_io, diagnostics, adapters, lifecycle
├── gba/                 # GBA ARM/Thumb CPU interpreter, PPU/APU validation harness (for oracle/verify)
├── game/
│   ├── core.zig         # Single compilation-unit cross-import graph (avoids duplicate @exports)
│   ├── dispatch.zig     # Sorted 4,259-entry ROM-address bx_table -> Zig targets
│   ├── hal/             # Comptime dual-backend HAL: bios, input, save, dma, audio, video
│   ├── *.zig            # Lifted native domain modules + temporary func_08XXXXXX ABI bridges
│   └── legacy/          # Quarantined remaining low-ROM shards (deleted at end of Phase 9I)
└── oracle*_test.zig     # Direct Native-vs-GBA-Interpreter differential tests
```

- **Build modes:** Default (`-Dnative-hal=false`) preserves cycle-exact `GBA_VALIDATE=1` parity; `-Dnative-hal=true` (and `wasm32-freestanding`) runs native Zig fast paths (`hal.config.is_native`).
- **Docs:** [NATIVE_ZIG_PLAN.md](NATIVE_ZIG_PLAN.md) (active tasks), [DEBUG_DUMPING.md](DEBUG_DUMPING.md) (frame/state dump usage), [archive/HISTORY.md](archive/HISTORY.md) (Phases 1–9I.4 summary).

---

# GBA Hardware & Game Notes

Discovered while recompiling (partially cross-checked against `ketsuban/advancewars`):

## Startup Sequence
- `crt0` (`0x080000C0`, ARM): sets IRQ SP = `0x03007F80`, System SP = `0x03007C00`, branches to `AgbMain` (`0x0807AD10`, Thumb) -> `0x0807AD00` -> `0x080386E4`.
- `0x080001D0` / `0x080001E4`: ARM `setjmp` / `longjmp` (used by Tactical AI via `0x080643CE`).

## Priority Queue Task System
- **16 slots** at IWRAM `0x03006560` (`0x03006570` storage, 12 bytes/slot: callback + priority + next).
- Task dispatcher (`0x0807AD28`) runs callbacks while `VCOUNT <= 0x1D`, waits for VBlank (`DISPSTAT` bit 0), then runs remaining VBlank callbacks.

## IWRAM Code & Interrupts
- Interrupt handler (`intr_main` from `0x0801BBCC`) copied to `0x03000718`, registered at `[0x03007FFC]`.
- Interrupt dispatch table (`0x0827D308`, 30 halfwords) copied to `0x03006630`.
- `IE = 0x2001` (VBlank + Game Pak), `IME = 1`.

## BIOS Calls Used
`0x06` (`Div`), `0x08` (`Sqrt`), `0x0B` (`CpuSet`), `0x0C` (`CpuFastSet`), `0x0E` (`BgAffineSet`), `0x11` (`LZ77UnCompWram`), `0x15` (`RLUnCompVram`).

## Display & Save
- **Display:** Forced blank (`0x0080`) at boot; Mode 4 (`0x1C44`/`0x1F44`) for intro/title; Mode 0 (`0x3F40`/`0x7F60`) with `BLDCNT`/`BLDY` shadows (`0x03001D10`) and ARM palette fade (`0x08000100` via `0x080796A4`).
- **Save:** Flash 64 KB (`FLASH_V121`); 16 sectors cached at `0x0202F000`, status at `0x02012AA8`, header in Sector 15 (`0xF000`). Read routines copied to IWRAM (`0x03007A75`, `0x03007B01`).
