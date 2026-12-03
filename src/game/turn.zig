//! Turn transitions, day/CO phase controllers, and tactical menu flow.

const std = @import("std");
const rt = @import("runtime");
const abi = @import("abi.zig");
const ai = @import("ai.zig");
const ai_actions = @import("ai_actions.zig");
const battle = @import("battle.zig");
const bios = @import("bios.zig");
const campaign = @import("campaign.zig");
const clusters_low = @import("legacy/clusters_low.zig");
const clusters_low_2 = @import("legacy/clusters_low_2.zig");
const co = @import("co.zig");
const dispatch = @import("dispatch.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const low_peel_1 = @import("legacy/low_peel_1.zig");
const low_peel_10 = @import("legacy/low_peel_10.zig");
const low_peel_12 = @import("legacy/low_peel_12.zig");
const low_peel_13 = @import("legacy/low_peel_13.zig");
const low_peel_14 = @import("legacy/low_peel_14.zig");
const low_peel_18 = @import("legacy/low_peel_18.zig");
const low_peel_19 = @import("legacy/low_peel_19.zig");
const low_peel_2 = @import("legacy/low_peel_2.zig");
const low_peel_3 = @import("legacy/low_peel_3.zig");
const low_peel_4 = @import("legacy/low_peel_4.zig");
const low_peel_5 = @import("legacy/low_peel_5.zig");
const low_peel_6 = @import("legacy/low_peel_6.zig");
const low_peel_8 = @import("legacy/low_peel_8.zig");
const low_peel_9 = @import("legacy/low_peel_9.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const pathfinding = @import("pathfinding.zig");
const proc = @import("proc.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const state = @import("state.zig");
const tail_low = @import("legacy/tail_low.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");
const unit = @import("unit.zig");

fn popReturnValue() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}

fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}

fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}

fn updateTurnPhaseVia32B34(
    comptime phase: u32,
    comptime ptr_ref: u32,
    comptime ret_addr: u32,
    comptime fetches_after: u32,
    comptime copy_src_ref: ?u32,
    comptime copy_dst_ref: ?u32,
) void {
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(ptr_ref);
    rt.r[0] = abi.read16(abi.read32(rt.r[4]));
    abi.setRegNz(&rt.r[1], phase);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(switchTurnOverlayStage, ret_addr)) return;

    abi.fetches(fetches_after);
    abi.write16(abi.read32(rt.r[4]), @truncate(rt.r[0]));
    if (copy_src_ref) |src_ref| {
        const dst_ptr = abi.read32(copy_dst_ref.?);
        const src_val = abi.read16(abi.read32(src_ref));
        abi.write16(dst_ptr, src_val);
    }

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Center an 8px-per-tile label horizontally across the 240px GBA screen.
pub fn centerTileSpanX(tile_count: u32) u32 {
    return (0xF0 -% (tile_count << 3)) >> 1;
}

/// Reset hardware audio/display state and enable battle transition blending (`0x08032200`).
pub fn initTurnTransitionBlend() callconv(.c) void {
    if (!abi.enter(0x08032200)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.clearWindowShadows, 0x08032207)) return;
    abi.fetches(25);
    const reg_addr = abi.read32(0x08032234);
    abi.write8(reg_addr, @truncate((abi.read8(reg_addr) & 0x3F) | 0x44));
    abi.write8(reg_addr +% 1, @truncate(abi.read8(reg_addr +% 1) | 0x18));
    abi.write16(abi.read32(0x08032238), 0xF);
    abi.write16(abi.read32(0x0803223C), 6);
    abi.popReturn();
}

/// Advance turn controller state to step `5` (`0x080334F0`).
pub fn advanceTurnPhase5() callconv(.c) void {
    if (!abi.enter(0x080334F0)) return;
    updateTurnPhaseVia32B34(5, 0x0803350C, 0x08033501, 7, null, null);
}

/// Advance turn controller state to step `11` (`0x080335D4`).
pub fn advanceTurnPhase11() callconv(.c) void {
    if (!abi.enter(0x080335D4)) return;
    updateTurnPhaseVia32B34(0xB, 0x080335F0, 0x080335E5, 7, null, null);
}

/// Advance turn controller state to step `15` and mirror backup state (`0x0803362C`).
pub fn advanceTurnPhase15() callconv(.c) void {
    if (!abi.enter(0x0803362C)) return;
    updateTurnPhaseVia32B34(0xF, 0x08033650, 0x0803363D, 11, 0x08033658, 0x08033654);
}

/// End day-banner proc `0x0828_C54C` and reset substate offset `+2` to `3` (`0x080338FC`).
pub fn endDayBannerProc() callconv(.c) void {
    if (!abi.enter(0x080338FC)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08033910);
    if (!proc.killProcByCallbackCall(0x08033905)) return;
    abi.fetches(8);
    const ctrl_ptr = abi.read32(abi.read32(0x08033914));
    abi.write16(ctrl_ptr +% 2, 3);
    abi.popReturn();
}

fn advanceTurnPhaseIfMode3(comptime phase: u32, comptime arg2: u32, comptime ret_addr: u32) bool {
    const mode = mem.readU8(mem.readU32(types.addr.turn_mode_ptr));
    rt.r[0] = mode;
    rt.cpuSub(null, mode, 3, true);
    if (mode == 3) {
        abi.fetches(9);
        rt.r[4] = types.addr.map_overlay_ptr;
        rt.r[0] = mem.readU16(mem.readU32(types.addr.map_overlay_ptr));
        abi.setRegNz(&rt.r[1], phase);
        abi.setRegNz(&rt.r[2], arg2);
        if (!abi.call(switchTurnOverlayStage, ret_addr)) return false;
        abi.fetches(4);
        const dst = mem.readU32(rt.r[4]);
        rt.r[1] = dst;
        mem.writeU16(dst, @truncate(rt.r[0]));
    }
    return true;
}

/// Play SFX `0x6C` and advance turn controller to phase `0xC` when mode is `3` (`0x08033464`).
pub fn playSfxAndAdvanceTurnPhase12() callconv(.c) void {
    if (!abi.enter(0x08033464)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.pushReg(4);
    if (!sound.playSfxCall(0x6C, 0x0803346D)) return;
    abi.fetches(7);
    if (!advanceTurnPhaseIfMode3(0xC, 2, 0x08033485)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Advance turn controller to phase `0xD` when mode is `3` (`0x08033498`).
pub fn advanceTurnPhase13IfMode3() callconv(.c) void {
    if (!abi.enter(0x08033498)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(4);
    if (!advanceTurnPhaseIfMode3(0xD, 0, 0x080334B3)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Dispatch banner/phase event `r0.0x1C + 5` via `0x0801A7A4` when mode is `3` (`0x080334C4`).
pub fn dispatchTurnBannerEvent() callconv(.c) void {
    if (!abi.enter(0x080334C4)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.cpuAdd(&rt.r[1], rt.r[0], 0, true);
    const mode = mem.readU8(mem.readU32(types.addr.turn_mode_ptr));
    rt.r[0] = mode;
    rt.cpuSub(null, mode, 3, true);
    if (mode == 3) {
        abi.fetches(11);
        const idx: u8 = mem.readU8(rt.r[1] +% 0x1C) +% 5;
        abi.setRegNz(&rt.r[0], idx);
        rt.r[1] = 0x0202_D000;
        abi.setRegNz(&rt.r[2], @as(u32, 0xE5) << 3);
        if (!abi.call(low_peel_19.func_0801A7A4, 0x080334E5)) return;
    }
    abi.fetches(4);
    abi.popReturn();
}

/// Clear active tile selection in `0x0300_4358` via `0x08030C28(..., -1)` (`0x080343F4`).
pub fn func_080343F4() callconv(.c) void {
    if (!abi.enter(0x080343F4)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08034404);
    rt.r[1] = @bitCast(@as(i32, -1));
    if (!abi.call(state.sendLinkSyncWord, 0x08034401)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset display slot scratch fields (`+0x20..+0x2A`), flag `0x0300_48C4`, and refresh via `0x080303E0` (`0x08034514`).
pub fn func_08034514() callconv(.c) void {
    if (!abi.enter(0x08034514)) return;
    abi.fetches(27);
    abi.pushLr();
    const state_ptr = abi.read32(abi.read32(0x0803454C));
    abi.write8(abi.read32(0x08034550), 0);
    inline for ([_]u32{ 0x20, 0x22, 0x2A, 0x28, 0x26, 0x24 }) |off| {
        abi.write16(state_ptr +% off, 0);
    }
    if (!abi.call(state.resetLinkSessionState, 0x08034547)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x0828_C9FC` proc storing `(r1, r0)` at `+0x20` / `+0x24` and zeroing fields (`0x080346E4`).
pub fn func_080346E4() callconv(.c) void {
    if (!abi.enter(0x080346E4)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[5] = rt.r[0];
    rt.r[4] = rt.r[1];
    rt.r[0] = abi.read32(0x08034708);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x080346F3)) return;

    abi.fetches(12);
    abi.write32(rt.r[0] +% 0x20, rt.r[4]);
    abi.write32(rt.r[0] +% 0x24, rt.r[5]);
    abi.write8(rt.r[0] +% 0x2F, 0);
    abi.write16(rt.r[0] +% 0x2C, 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Return centered horizontal X coordinate `(240 - width_tiles * 8) / 2` (`0x08034E44`).
pub fn computeCenteredBannerX() callconv(.c) void {
    if (!abi.enter(0x08034E44)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_2.func_0807A868, 0x08034E4B)) return;
    abi.fetches(9);
    abi.setRegNz(&rt.r[0], centerTileSpanX(rt.r[0]));
    popReturnValue();
}

/// Refresh map fog/HUD via `0x0802ACF8` and transition phase to `8` (`0x08035004`).
pub fn refreshFogAndAdvancePhase8() callconv(.c) void {
    if (!abi.enter(0x08035004)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.func_0802ACF8, 0x0803500B)) return;
    abi.fetches(7);
    abi.write16(abi.read32(0x08035014), 8);
    abi.popReturn();
}

/// Clear active action overlay via `0x0802A9D8` and set phase to `10` (`0x08035018`).
pub fn func_08035018() callconv(.c) void {
    if (!abi.enter(0x08035018)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.func_0802A9D8, 0x0803501F)) return;
    abi.fetches(7);
    rt.r[1] = abi.read32(0x08035028);
    abi.write16(rt.r[1], 0xA);
    abi.popReturn();
}

/// Promote pending sub-phase into `0x0300_357C`, clear `0x0300_48C8`, and update map (`0x0803519C`).
pub fn func_0803519C() callconv(.c) void {
    if (!abi.enter(0x0803519C)) return;
    abi.fetches(11);
    abi.pushLr();
    const dst = abi.read32(0x080351B4);
    const src = abi.read32(0x080351B8);
    abi.write16(dst, abi.read16(src));
    abi.write16(src, 0);
    if (!abi.call(battle.resolveBattleVictoryAndDefeatChecks, 0x080351AF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Store proc halfword `+0x20` as byte `[0x0300_4310 + 0x2C]` and apply via `0x08035274` (`0x080352B8`).
pub fn func_080352B8() callconv(.c) void {
    if (!abi.enter(0x080352B8)) return;
    abi.fetches(10);
    abi.pushLr();
    const dst = abi.read32(0x080352CC) +% 0x2C;
    const val: u8 = @truncate(abi.read16(rt.r[0] +% 0x20));
    abi.write8(dst, val);
    rt.r[0] = abi.read8(dst);
    if (!abi.call(loadWeatherTilesAndPalette, 0x080352C9)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play sound effect indexed by `proc->+0x20` from 8-byte entry table (`0x080352D0`).
pub fn func_080352D0() callconv(.c) void {
    if (!abi.enter(0x080352D0)) return;
    abi.fetches(12);
    abi.pushLr();
    const tbl = abi.read32(0x080352E8);
    const idx: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[0] +% 0x20)));
    const se_id: u32 = @bitCast(abi.signExtend16(abi.read16(tbl +% (idx << 3) +% 4)));
    rt.r[0] = se_id;
    if (!abi.call(sound.func_0803D880, 0x080352E5)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Call `0x08035E38` for slot struct selected by `proc->+0x1E` (`0x08035884`).
pub fn func_08035884() callconv(.c) void {
    if (!abi.enter(0x08035884)) return;
    abi.fetches(10);
    abi.pushLr();
    const slot: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[0] +% 0x1E)));
    rt.r[0] = (slot << 5) +% abi.read32(0x08035898);
    if (!abi.call(stopUnitAnimSlotSfx, 0x08035895)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear active byte `+8` on slot struct `proc->+0x1E` and call `0x08035E74` (`0x0803589C`).
pub fn func_0803589C() callconv(.c) void {
    if (!abi.enter(0x0803589C)) return;
    abi.fetches(16);
    abi.pushLr();
    const base = abi.read32(0x080358BC);
    const slot: u32 = @bitCast(abi.signExtend16(abi.read16(rt.r[0] +% 0x1E)));
    const entry = (slot << 5) +% base;
    abi.write8(entry +% 8, 0);
    rt.r[0] = entry;
    if (!abi.call(startUnitAnimSlotLoopSfx, 0x080358B9)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Look up portrait/frame entry in `0x0808_1B5C` by CO faction and slot (`0x08035A90`).
pub fn func_08035A90() callconv(.c) void {
    if (!abi.enter(0x08035A90)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[5] = abi.read32(0x08035AB8);
    rt.r[0] = abi.read8(rt.r[4] +% 0xA) +% 1;
    if (!abi.call(low_peel_1.func_0801BD04, 0x08035A9F)) return;

    abi.fetches(14);
    const col_off = (rt.r[0] & 0xFF) << 2;
    const row_idx = abi.read8(rt.r[4] +% 9);
    const row_off = (row_idx * 9) << 2;
    rt.r[0] = abi.read32(rt.r[5] +% col_off +% row_off);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnValue();
}

/// Invoke `0x08078488(r0, 1)` (`0x08035D34`).
pub fn func_08035D34() callconv(.c) void {
    if (!abi.enter(0x08035D34)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(sound.func_08078488, 0x08035D3D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Allocate `0xA20`-byte buffer via `0x08012D8C` and store pointer at `arg->+0x1C` (`0x08036428`).
pub fn func_08036428() callconv(.c) void {
    if (!abi.enter(0x08036428)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    abi.setRegNz(&rt.r[0], 0xA20);
    if (!abi.call(low_peel_3.func_08012D8C, 0x08036435)) return;

    abi.fetches(6);
    abi.write32(rt.r[4] +% 0x1C, rt.r[0]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Free active proc-slot `0x18->+0x1C` allocation via `0x08012E14` (`0x0803643C`).
pub fn func_0803643C() callconv(.c) void {
    if (!abi.enter(0x0803643C)) return;
    abi.fetches(16);
    abi.pushLr();
    const proc_base = abi.read32(0x0803645C);
    const slot: u32 = @bitCast(abi.signExtend16(abi.read16(abi.read32(0x08036460))));
    const slot_data = abi.read32(proc_base +% 0x18 +% (slot * 96));
    rt.r[0] = abi.read32(slot_data +% 0x1C);
    if (!abi.call(low_peel_3.func_08012E14, 0x08036459)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Deactivate turn panel slot `+0x18->+8 = 0` and release via `0x08013248` (`0x08036880`).
pub fn func_08036880() callconv(.c) void {
    if (!abi.enter(0x08036880)) return;
    abi.fetches(16);
    abi.pushLr();
    const proc_base = abi.read32(0x080368A0);
    const slot: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const slot_data = abi.read32(proc_base +% 0x18 +% (slot * 96));
    abi.write8(slot_data +% 8, 0);
    if (!abi.call(low_peel_6.func_08013248, 0x0803689D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Initialize turn panel slot `r0` via `0x08035EE4`, mark active, and clear `0x0300_4470` (`0x080368A4`).
pub fn func_080368A4() callconv(.c) void {
    if (!abi.enter(0x080368A4)) return;
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const proc_base = abi.read32(0x080368D0);
    const slot: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    rt.r[4] = abi.read32(proc_base +% 0x18 +% (slot * 96));
    rt.r[0] = rt.r[4];
    if (!abi.call(startUnitAnimSlotSfxOrStep, 0x080368BF)) return;

    abi.fetches(10);
    abi.write8(rt.r[4] +% 8, 1);
    abi.write16(abi.read32(0x080368D4), 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Request unit/map redraw mode `1` via `0x080255C4` (`0x080370D0`).
pub fn func_080370D0() callconv(.c) void {
    if (!abi.enter(0x080370D0)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(unit.clearArmyProductionFlags, 0x080370D9)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Read ROM message/label string `0x082C_AF8C` via `0x08018400` (`0x080378B8`).
pub fn func_080378B8() callconv(.c) void {
    if (!abi.enter(0x080378B8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080378C4);
    if (!abi.call(low_peel_6.func_08018400, 0x080378C1)) return;
    abi.fetches(4);
    popReturnValue();
}

fn enterTurnDayPhase(
    comptime base_ref: u32,
    comptime mode_ref: u32,
    comptime tail_ref: u32,
    comptime arg0_val_ref: ?u32,
    comptime mode_byte: ?u8,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_08034C74, ret1)) return;

    abi.fetches(if (mode_byte != null) 33 else 32);
    const base = abi.read32(base_ref);
    const p32 = base +% 0x32;
    abi.write8(p32, 1);
    abi.write8(p32 +% 7, 0);
    abi.write8(p32 +% 8, 0);
    abi.write8(p32 +% 9, 0);
    abi.write8(p32 +% 10, 0);
    abi.write8(base +% 0xD, 1);
    abi.write8(base +% 0x7, 1);
    abi.write8(base +% 0x2C, 0);
    abi.write8(base +% 0x2D, 1);

    const mode_ptr = abi.read32(abi.read32(mode_ref));
    _ = abi.read8(mode_ptr);
    abi.write8(mode_ptr, mode_byte orelse 1);
    abi.write16(abi.read32(abi.read32(tail_ref)) +% 2, 0);

    rt.r[3] = if (mode_byte) |b| b else abi.read8(mode_ptr);
    rt.r[2] = 0;
    rt.r[1] = 1;
    abi.setRegNz(&rt.r[0], if (arg0_val_ref) |r| abi.read32(r) else 0);
    if (!abi.call(sprite_anim.func_08012A30, ret2)) return;

    abi.fetches(4);
    if (!abi.call(ui.initLinkLobbyUiScreen, ret3)) return;

    abi.fetches(4);
    abi.popReturn();
}

fn updateTurnHudValue(
    comptime update_fn: fn () callconv(.c) void,
    comptime load_3_args: bool,
    comptime ref0: u32,
    comptime ref1: u32,
    comptime ref2: u32,
    comptime ref3: u32,
    comptime val1: u32,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(if (load_3_args) 9 else 7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] = abi.read32(ref0);
    rt.r[1] = abi.read32(ref1);
    if (load_3_args) {
        rt.r[2] = abi.read32(ref2);
        abi.setRegNz(&rt.r[3], 0);
    }
    if (!abi.call(update_fn, r0)) return;

    abi.fetches(9);
    const dst_ptr_slot = abi.read32(if (load_3_args) ref3 else ref2);
    rt.r[4] = dst_ptr_slot;
    rt.r[0] = abi.read16(abi.read32(dst_ptr_slot));
    abi.setRegNz(&rt.r[1], val1);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(switchTurnOverlayStage, r1)) return;

    abi.fetches(7);
    abi.write16(abi.read32(dst_ptr_slot), @truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], 0x6B);
    if (!abi.call(sound.func_0803D880, r2)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn setTurnDelayAndClearOverlay(comptime neg_one: bool, comptime target_fn: fn () callconv(.c) void, comptime r0: u32, comptime r1: u32) void {
    abi.fetches(if (neg_one) 9 else 8);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x1E, 0x20);
    abi.setRegNz(&rt.r[0], if (neg_one) @as(u32, @bitCast(@as(i32, -1))) else 1);
    if (!abi.call(target_fn, r0)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushShadowPalette, r1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Initialize victory/turn summary UI (`0x08031EE0`, `0x08031EE4`, `0x0802FE08`, `0x0802FEA8`) (`0x08031EB4`).
pub fn func_08031EB4() callconv(.c) void {
    if (!abi.enter(0x08031EB4)) return;
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const obj = abi.read32(0x08031EE0);
    abi.write16(obj +% 6, 0x66);
    abi.write16(obj +% 0xA, 0x66);
    const mgr_slot = abi.read32(0x08031EE4);
    rt.r[4] = mgr_slot;
    abi.write8(abi.read32(mgr_slot) +% 1, 1);
    if (!abi.call(battle.initLinkSioTransfer, 0x08031ECD)) return;

    abi.fetches(4);
    if (!abi.call(battle.disableLinkSioTransfer, 0x08031ED1)) return;

    abi.fetches(9);
    const mgr = abi.read32(mgr_slot);
    _ = abi.read16(mgr +% 4);
    abi.write16(mgr +% 4, 3);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Set turn-end banner flags and notify `0x08030C28`, `0x08013BD0` (`0x08031F68`).
pub fn func_08031F68() callconv(.c) void {
    if (!abi.enter(0x08031F68)) return;
    abi.fetches(15);
    abi.pushLr();
    const mgr = abi.read32(abi.read32(0x08031F90));
    _ = abi.read16(mgr +% 4);
    abi.write16(mgr +% 4, 5);
    abi.write8(abi.read32(0x08031F94) +% 0x32, 1);
    rt.r[0] = abi.read32(0x08031F98);
    if (!abi.call(state.sendLinkSyncWord, 0x08031F83)) return;

    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08031F9C));
    if (!proc.clearProcSlotCall(0x08031F8B)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Enter turn-start banner mode `1` (`0x08032590`).
pub fn func_08032590() callconv(.c) void {
    if (!abi.enter(0x08032590)) return;
    enterTurnDayPhase(0x080325DC, 0x080325E0, 0x080325E4, null, null, 0x08032597, 0x080325D3, 0x080325D7);
}

/// Enter turn-start banner mode `3` (`0x080325E8`).
pub fn func_080325E8() callconv(.c) void {
    if (!abi.enter(0x080325E8)) return;
    enterTurnDayPhase(0x08032634, 0x08032638, 0x0803263C, 0x08032640, 3, 0x080325EF, 0x0803262D, 0x08032631);
}

/// Enter turn-start banner mode `2` (`0x08032644`).
pub fn func_08032644() callconv(.c) void {
    if (!abi.enter(0x08032644)) return;
    enterTurnDayPhase(0x08032690, 0x08032694, 0x08032698, null, 2, 0x0803264B, 0x08032689, 0x0803268D);
}

/// Spawn turn card sprite via `0x080498C4` and notify `0x08013BD0([0x08032908])` (`0x080328E8`).
pub fn func_080328E8() callconv(.c) void {
    if (!abi.enter(0x080328E8)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const obj = rt.r[0];
    rt.r[4] = abi.read16(obj +% 0x22);
    rt.r[0] = rt.r[4];
    rt.r[1] = abi.read16(obj +% 0x1E);
    rt.r[2] = abi.read16(obj +% 0x20);
    abi.setRegNz(&rt.r[3], 0x80 << 2);
    if (!abi.call(low_peel_12.func_080498C4, 0x080328FB)) return;

    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08032908));
    if (!proc.clearProcSlotCall(0x08032903)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Center prompt window `(10, 5, 12, 10)` via `0x080197D8` and start day timer via `0x08032240(0)` (`0x08032B1C`).
pub fn func_08032B1C() callconv(.c) void {
    if (!abi.enter(0x08032B1C)) return;
    abi.fetches(9);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0xA);
    abi.setRegNz(&rt.r[1], 5);
    abi.setRegNz(&rt.r[2], 0xC);
    abi.setRegNz(&rt.r[3], 0xA);
    if (!abi.call(low_peel_10.func_080197D8, 0x08032B2B)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(func_08032240, 0x08032B31)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Update turn HUD pair `(10, 2)` via `0x080346E4` + `0x08032B34` and play SFX `0x6B` (`0x08033118`).
pub fn func_08033118() callconv(.c) void {
    if (!abi.enter(0x08033118)) return;
    updateTurnHudValue(func_080346E4, false, 0x08033140, 0x08033144, 0x08033148, 0, 10, 0x08033123, 0x08033131, 0x0803313B);
}

/// Update turn HUD pair `(9, 2)` via `0x08034678` + `0x08032B34` and play SFX `0x6B` (`0x0803314C`).
pub fn func_0803314C() callconv(.c) void {
    if (!abi.enter(0x0803314C)) return;
    updateTurnHudValue(spawnLinkTransferProc, true, 0x08033178, 0x0803317C, 0x08033180, 0x08033184, 9, 0x0803315B, 0x08033169, 0x08033173);
}

/// Set delay `0x20`, step `0x0801163C(1)`, and clear BG overlay `0x080112C0` (`0x0803340C`).
pub fn func_0803340C() callconv(.c) void {
    if (!abi.enter(0x0803340C)) return;
    setTurnDelayAndClearOverlay(false, low_peel_3.func_0801163C, 0x08033419, 0x0803341D);
}

/// Set delay `0x20`, step `0x080116D8(-1)`, and clear BG overlay `0x080112C0` (`0x0803344C`).
pub fn func_0803344C() callconv(.c) void {
    if (!abi.enter(0x0803344C)) return;
    setTurnDelayAndClearOverlay(true, low_peel_3.func_080116D8, 0x0803345B, 0x0803345F);
}

/// Sync turn unit selection flags (`[0x080335AC..0x080335B8]`) and look up unit status (`0x0807B564`, `0x0807B488`) (`0x08033574`).
pub fn func_08033574() callconv(.c) void {
    if (!abi.enter(0x08033574)) return;
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const dst_flag = abi.read32(0x080335AC);
    const src_flag = abi.read32(0x080335B0);
    abi.write8(src_flag, 0);
    abi.write8(dst_flag, abi.read8(src_flag));

    const mgr_slot = abi.read32(0x080335B4);
    const mgr0 = abi.read32(mgr_slot);
    abi.write16(mgr0 +% 2, 3);
    const info_ptr = abi.read32(0x080335B8);
    rt.r[6] = mgr_slot;
    rt.r[5] = mgr0;
    rt.r[4] = info_ptr;
    rt.r[0] = abi.read8(info_ptr +% 2) -% 0xA4;
    abi.setRegNz(&rt.r[1], 3);
    if (!math.modSigned32Call(0x08033597)) return;

    abi.fetches(9);
    abi.write8(mgr0 +% 8, @truncate(rt.r[0]));
    const mgr1 = abi.read32(mgr_slot);
    rt.r[5] = mgr1;
    rt.r[0] = abi.read8(info_ptr +% 2) -% 0xA4;
    abi.setRegNz(&rt.r[1], 3);
    if (!math.divSigned32Call(0x080335A5)) return;

    abi.fetches(6);
    abi.write8(mgr1 +% 9, @truncate(rt.r[0]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Refresh CO banner `0x080337A8` and compute prompt Y coordinate (`0x0803385C`) (`0x080338B8`).
pub fn func_080338B8() callconv(.c) void {
    if (!abi.enter(0x080338B8)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(stepLinkLobbySlotCursor, 0x080338BF)) return;

    abi.fetches(18);
    const s = abi.read32(abi.read32(0x080338E4));
    const v4: i32 = abi.signExtend16(abi.read16(s +% 4));
    const v6: i32 = abi.signExtend16(abi.read16(s +% 6));
    const va: u32 = abi.read16(s +% 0xA);
    const term: u32 = ((@as(u32, @bitCast(v6 -% v4)) << 3) *% va) +% (@as(u32, @bitCast(v4)) << 4);
    const res: u32 = @bitCast(abi.signExtend16(@truncate(term)));
    abi.setRegNz(&rt.r[0], res);
    rt.r[4] = 6;
    if (!abi.call(ui.func_0803385C, 0x080338DF)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down turn menu via `0x08033D38` and reset state via `0x08033C90` (`0x08033FF8`).
pub fn func_08033FF8() callconv(.c) void {
    if (!abi.enter(0x08033FF8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(ui.renderLinkSlotPanel, 0x08033FFF)) return;
    abi.fetches(4);
    if (!abi.call(ui.stepLinkSlotPageSwitch, 0x08034003)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Initialize turn stats/phase workspace `[0x08034168..0x08034180]` (`0x0803411C`).
pub fn func_0803411C() callconv(.c) void {
    if (!abi.enter(0x0803411C)) return;
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const obj = rt.r[0];
    rt.r[6] = obj;
    const init_val = abi.read32(0x0803416C);
    abi.write32(abi.read32(0x08034168), init_val);
    abi.write32(abi.read32(0x08034170), abi.read32(0x08034174) -% init_val);
    const work = abi.read32(0x08034178);
    abi.write32(work +% 0x28, init_val);
    abi.write8(work +% 0x4B, 0);
    rt.r[5] = 0;
    if (!abi.call(hw.func_08069B1C, 0x0803413F)) return;

    abi.fetches(17);
    const s2 = abi.read32(abi.read32(0x0803417C));
    _ = abi.read8(s2 +% 0xA);
    abi.write8(s2 +% 0xA, 4);
    _ = abi.read8(s2 +% 6);
    abi.write8(s2 +% 6, 0);
    const slot4 = abi.read32(0x08034180);
    rt.r[4] = slot4;
    rt.r[0] = abi.read16(abi.read32(slot4));
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(switchTurnOverlayStage, 0x0803415D)) return;

    abi.fetches(8);
    abi.write16(abi.read32(slot4), @truncate(rt.r[0]));
    abi.write16(obj +% 0x1E, 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Enter phase `[0x08034C94]` (`0xC=1, +1=3, +2=1`), sync via `0x08034BA8`/`0x08034C64`, and set `+9=1` (`0x08034C74`).
pub fn func_08034C74() callconv(.c) void {
    if (!abi.enter(0x08034C74)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const p = abi.read32(0x08034C94);
    rt.r[4] = p;
    rt.r[5] = 1;
    abi.write8(p +% 0xC, 1);
    abi.write8(p +% 1, 3);
    abi.write8(p +% 2, 1);
    if (!abi.call(resetBattleUiStateDefaults, 0x08034C87)) return;

    abi.fetches(4);
    if (!abi.call(state.func_08034C64, 0x08034C8B)) return;

    abi.fetches(6);
    abi.write8(p +% 9, 1);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset timer words `[0x08034CB4]`/`[0x08034CBC]` from `*[0x08034CB8]` and invoke `0x08018AAC(0)` + `0x0801F114` (`0x08034C98`).
pub fn func_08034C98() callconv(.c) void {
    if (!abi.enter(0x08034C98)) return;
    abi.fetches(12);
    abi.pushLr();
    const v = abi.read32(abi.read32(0x08034CB8));
    abi.write32(abi.read32(0x08034CB4), v);
    abi.write32(abi.read32(0x08034CBC), v);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(state.func_08018AAC, 0x08034CAD)) return;
    abi.fetches(4);
    if (!abi.call(map.initDefaultTerrainLookupTable, 0x08034CB1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Resolve faction turn slot `0x08034E44(r1)` and dispatch `0x0800FADC` with `u16(r0), r1` (`0x08034E58`).
pub fn func_08034E58() callconv(.c) void {
    if (!abi.enter(0x08034E58)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const a0 = rt.r[0];
    const a1 = rt.r[1];
    rt.r[4] = a0;
    rt.r[5] = a1;
    rt.r[0] = a1;
    if (!abi.call(computeCenteredBannerX, 0x08034E65)) return;

    abi.fetches(10);
    rt.r[0] &= 0xFFFF;
    rt.r[4] = a0 & 0xFFFF;
    rt.r[1] = rt.r[4];
    rt.r[2] = a1;
    rt.updateNz(rt.r[4]);
    if (!dma.copyOamOrTilesCall(0x08034E75)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Decrement turn reference halfword `[0x0803523C]` (`0x08035230`).
pub fn func_08035230() callconv(.c) void {
    if (!abi.enter(0x08035230)) return;
    abi.fetches(7);
    const ptr = abi.read32(0x0803523C);
    const old_v = abi.read16(ptr);
    rt.cpuSub(&rt.r[0], old_v, 1, true);
    abi.write16(ptr, @truncate(rt.r[0]));
    rt.r[1] = ptr;
    abi.retLr();
}

/// Spawn turn prompt proc `[0x080353D0]` after `0x08035348(u8(r0))`, set `[0x080353CC] = 0x32`, store `r0` at `+0x20` (`0x080353A8`).
pub fn func_080353A8() callconv(.c) void {
    if (!abi.enter(0x080353A8)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const val = rt.r[0] & 0xFF;
    rt.r[4] = val;
    rt.r[0] = val;
    rt.updateNz(val);
    if (!abi.call(resetWeatherTurnState, 0x080353B5)) return;

    abi.fetches(9);
    abi.write8(abi.read32(0x080353CC), 0x32);
    rt.r[0] = abi.read32(0x080353D0);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x080353C3)) return;

    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x20, @truncate(val));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear/commit both turn menu subwindows `0x08035488` and `0x080355B4` (`0x080357C8`).
pub fn func_080357C8() callconv(.c) void {
    if (!abi.enter(0x080357C8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(ui.initRainWeatherParticles, 0x080357CF)) return;
    abi.fetches(4);
    if (!abi.call(ui.initSnowWeatherParticles, 0x080357D3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Update cursor indicator position via `0x08013550` relative to viewport `*[0x08035B14]` (`0x08035AD4`).
pub fn func_08035AD4() callconv(.c) void {
    if (!abi.enter(0x08035AD4)) return;
    abi.fetches(26);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot_idx: i32 = abi.signExtend16(abi.read16(abi.read32(0x08035B0C)));
    const slot_off: u32 = @bitCast((slot_idx *% 3) << 5);
    const slot_ptr = slot_off +% abi.read32(0x08035B10);
    const cam = abi.read32(abi.read32(0x08035B14));
    const sx = abi.read16(slot_ptr +% 0x1E);
    const cx = abi.read16(cam +% 4);
    const sy = abi.read16(slot_ptr +% 0x20);
    const cy = abi.read16(cam +% 6);
    const dx: u32 = @bitCast(abi.signExtend16(@truncate(sx -% cx)));
    const dy: u32 = @bitCast(abi.signExtend16(@truncate(sy -% cy -% 2)));
    rt.r[0] = @bitCast(slot_idx);
    rt.r[1] = dx;
    rt.r[2] = dy;
    rt.r[3] = cy;
    rt.r[4] = sx;
    rt.r[5] = cx;
    rt.updateNz(dy);
    if (!sprite_anim.updateSpriteAnimCall(0x08035B05)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down both prompt windows `[0x08035D5C]`/`[0x08035D60]` and clear `u16[r0 + 0x1E]` (`0x08035D40`).
pub fn func_08035D40() callconv(.c) void {
    if (!abi.enter(0x08035D40)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const saved = rt.r[0];
    rt.r[4] = saved;
    rt.r[0] = abi.read32(0x08035D5C);
    if (!abi.call(func_08035D34, 0x08035D4B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08035D60);
    if (!abi.call(func_08035D34, 0x08035D51)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 0);
    abi.write16(saved +% 0x1E, 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Trigger turn transition audio tracks `[0x08035DC8]` and `[0x08035DCC]` via `0x08079244(..., 1, 0)` (`0x08035DAC`).
pub fn func_08035DAC() callconv(.c) void {
    if (!abi.enter(0x08035DAC)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08035DC8);
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(low_peel_9.func_08079244, 0x08035DB9)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x08035DCC);
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(low_peel_9.func_08079244, 0x08035DC3)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Clear IRQ/DMA flags (`0x0807AE50`, `0x0807AE60`) after `0x08030708` and update `[0x08032128]`/`[0x0803212C]` (`0x080320E4`).
pub fn func_080320E4() callconv(.c) void {
    if (!abi.enter(0x080320E4)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(func_08030708, 0x080320EB)) return;

    abi.fetches(11);
    const base = abi.read32(0x08032124);
    abi.write16(base, 0);
    abi.write16(base -% 0xC, 0);
    abi.setRegNz(&rt.r[0], 7);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(hw.registerIrqHandler, 0x080320FD)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 6);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(hw.registerIrqHandler, 0x08032105)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 1);
    rt.r[1] = 0 -% @as(u32, 0xC1);
    if (!abi.call(low_peel_9.func_0807AE60, 0x0803210F)) return;

    abi.fetches(13);
    const target_obj = abi.read32(abi.read32(0x08032128));
    abi.write8(target_obj +% 6, 0xFF);
    const flag_ptr = abi.read32(0x0803212C) +% 0x32;
    abi.write8(flag_ptr, 0);
    abi.setRegNz(&rt.r[0], flag_ptr);
    rt.r[1] = target_obj;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Configure PPU BG/blend/window registers for faction `r0` from table `[0x080322D4]` and call `0x08032200` (`0x08032240`).
pub fn func_08032240() callconv(.c) void {
    if (!abi.enter(0x08032240)) return;
    abi.fetches(69);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const faction = rt.r[0];
    const disp = abi.read32(0x080322CC);
    abi.write8(disp +% 1, abi.read8(disp +% 1) | 0x40);
    const tbl = abi.read32(0x080322D4);
    const f_x2 = faction << 3;
    const f_x4 = faction << 2;
    const w0_h = abi.read8(tbl +% f_x2);
    const w1_h = abi.read8(tbl +% ((f_x4 +% 2) << 1));
    abi.write8(abi.read32(0x080322D0), w0_h);
    abi.write8(abi.read32(0x080322D8), w0_h +% w1_h);

    const w0_v_ptr = tbl +% ((f_x4 +% 1) << 1);
    const w0_v = abi.read8(w0_v_ptr);
    const w1_v = abi.read8(tbl +% ((f_x4 +% 3) << 1));
    abi.write8(abi.read32(0x080322DC), w0_v);
    abi.write8(abi.read32(0x080322E0), w0_v +% w1_v);

    const win_in = abi.read32(0x080322E4);
    const mask_in: u8 = @truncate(0 -% @as(u32, 0x21));
    abi.write8(win_in +% 1, (abi.read8(win_in +% 1) | 0x1F) & mask_in);

    const bld = abi.read32(0x080322E8);
    abi.write16(bld, 0);
    const bld_lo = ((abi.read8(bld) | 1) & @as(u8, @truncate(0 -% @as(u32, 3)))) | 0x3C;
    abi.write8(bld, bld_lo);
    if (!abi.call(initTurnTransitionBlend, 0x080322C7)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear `2x8` BG box `[0x0803328C]`, flush BG, and draw day-step badge at `(r0+0x1E, r0+0x20)` (`0x0803323C`).
pub fn func_0803323C() callconv(.c) void {
    if (!abi.enter(0x0803323C)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const obj = rt.r[0];
    abi.write32(rt.r[13], 2);
    abi.write32(rt.r[13] +% 4, 0x174);
    rt.r[0] = abi.read32(0x0803328C);
    abi.setRegNz(&rt.r[1], 0xC);
    abi.setRegNz(&rt.r[2], 8);
    abi.setRegNz(&rt.r[3], 2);
    if (!hw.fillTileRectCall(0x08033259)) return;

    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0803325D)) return;

    abi.fetches(13);
    const sx: u32 = @bitCast(abi.signExtend16(abi.read16(obj +% 0x1E)));
    const sy: u32 = @bitCast(abi.signExtend16(abi.read16(obj +% 0x20)));
    const icon_tbl = abi.read32(0x08033290);
    abi.setRegNz(&rt.r[0], abi.read32(abi.read32(0x08033294)) >> 3);
    abi.setRegNz(&rt.r[1], 3);
    if (!math.modUnsigned32Call(0x08033273)) return;

    abi.fetches(10);
    const idx = (rt.r[0] << 2);
    rt.r[0] = sx;
    rt.r[1] = sy;
    rt.r[2] = abi.read32(icon_tbl +% idx);
    rt.r[3] = abi.read32(0x08033298);
    if (!hw.drawDispatchCall(0x08033283)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Initialize turn banner workspace `[0x08033374]/[0x08033378]`, clear `2x8` BG box, and commit banner tiles (`0x08033300`).
pub fn func_08033300() callconv(.c) void {
    if (!abi.enter(0x08033300)) return;
    abi.fetches(27);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 8;

    const work = abi.read32(abi.read32(0x08033374));
    const slot_ref = abi.read32(0x08033378);
    abi.write32(slot_ref, work +% 0xC);
    const bg_buf = abi.read32(0x0803337C);
    abi.write32(rt.r[13], 2);
    abi.write32(rt.r[13] +% 4, 0x174);
    rt.r[0] = bg_buf;
    abi.setRegNz(&rt.r[1], 0xC);
    abi.setRegNz(&rt.r[2], 8);
    abi.setRegNz(&rt.r[3], 2);
    if (!hw.fillTileRectCall(0x08033333)) return;

    abi.fetches(26);
    abi.write8(work +% 0x18, 1);
    const flags = (abi.read8(work +% 0x1C) & @as(u8, @truncate(@as(u32, 1) -% 0x81))) | 0x64;
    abi.write8(work +% 0x1C, flags);
    const slot = abi.read32(slot_ref);
    abi.write8(slot, 0x17);
    abi.write8(slot +% 7, 2);
    abi.write32(rt.r[13], 0x4000);
    abi.write32(rt.r[13] +% 4, 0);
    abi.setRegNz(&rt.r[0], 0x18);
    abi.setRegNz(&rt.r[1], 8);
    rt.r[2] = bg_buf;
    rt.r[3] = abi.read32(0x08033380);
    if (!sprite_anim.spawnSpriteAnimCall(0x08033363)) return;

    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x08033367)) return;

    abi.fetches(8);
    rt.r[13] +%= 8;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset timer `[r0+0x1C] = 0x20`, wait VBlank `0x080113D0`, set fade `0x08011660(0x11, -1)`, and flush (`0x080333B0`).
pub fn func_080333B0() callconv(.c) void {
    if (!abi.enter(0x080333B0)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x1C, 0x20);
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x080333BB)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 0x11);
    rt.cpuSub(&rt.r[1], 0, 1, true);
    if (!abi.call(low_peel_6.func_08011660, 0x080333C5)) return;

    abi.fetches(4);
    if (!abi.call(tail_low.func_080796A4, 0x080333C9)) return;

    abi.fetches(4);
    if (!abi.call(hw.flushShadowPalette, 0x080333CD)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Clear BG layers (`0x08011910..0x08011824`) and zero `[0x080340F0]` / `[0x080340F4]` (`0x080340C8`).
pub fn func_080340C8() callconv(.c) void {
    if (!abi.enter(0x080340C8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_3.func_08011910, 0x080340CF)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_3.func_0801193C, 0x080340D3)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_3.func_08011968, 0x080340D7)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x080340DB)) return;
    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x080340DF)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08011824, 0x080340E3)) return;

    abi.fetches(9);
    const tail_ptr = abi.read32(0x080340F4);
    abi.write16(abi.read32(0x080340F0), 0);
    abi.write16(tail_ptr, 0);
    abi.setRegNz(&rt.r[0], tail_ptr);
    abi.setRegNz(&rt.r[1], 0);
    abi.popReturn();
}

/// Clear turn preview fields (`0x20..0x2A`), copy unit summary bytes from `[0x08034488]` into `[0x0803448C]`, and refresh (`0x08034408`).
pub fn func_08034408() callconv(.c) void {
    if (!abi.enter(0x08034408)) return;
    abi.fetches(27);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const work = abi.read32(abi.read32(0x0803447C));
    const ready_flag = abi.read32(0x08034480);
    abi.write8(ready_flag, 0);
    abi.write16(work +% 0x20, 0);
    abi.write16(work +% 0x22, 0);
    abi.write16(work +% 0x2A, 0);
    abi.write16(work +% 0x28, 0);
    abi.write16(work +% 0x26, 0);
    abi.write16(work +% 0x24, 0);
    if (!abi.call(state.resetLinkSessionState, 0x0803443B)) return;

    abi.fetches(29);
    const unit_idx = abi.signExtend16(abi.read16(abi.read32(0x08034484)));
    const src = (@as(u32, @bitCast(unit_idx *% 3)) << 5) +% abi.read32(0x08034488);
    const dst = abi.read32(0x0803448C);
    abi.write8(dst, abi.read8(src +% 0x28));
    abi.write8(dst +% 1, @truncate(abi.read16(src +% 0x2A) >> 8));
    abi.write8(dst +% 2, @truncate(abi.read16(src +% 0x2A)));
    abi.write8(dst +% 3, abi.read8(src +% 0x2E));
    if (!abi.call(enqueueLocalActionCommandPacket, 0x08034471)) return;

    abi.fetches(7);
    abi.write8(ready_flag, 1);
    abi.setRegNz(&rt.r[0], 1);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Populate turn summary struct `[0x080349DC]`, format label `[0x080349E8]` via `0x08034850`, and commit `0x08031BA0` (`0x08034988`).
pub fn func_08034988() callconv(.c) void {
    if (!abi.enter(0x08034988)) return;
    abi.fetches(35);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const idx = rt.r[1] & 0xFF;
    const rec = abi.read32(abi.read32(0x080349D8)) +% ((idx *% 3) << 2);
    const dst = abi.read32(0x080349DC);
    abi.write8(dst, @truncate(rt.r[0]));
    const p_a = abi.read32(0x080349E0);
    abi.write8(dst +% 2, @truncate(abi.read16(p_a)));
    abi.write8(dst +% 3, @truncate(abi.read16(p_a +% 2)));
    const p_b = abi.read32(0x080349E4);
    abi.write8(dst +% 4, @truncate(abi.read16(p_b)));
    abi.write8(dst +% 5, @truncate(abi.read16(p_b +% 2)));
    abi.write8(dst +% 1, @truncate(idx));
    abi.write8(dst +% 6, @truncate(rt.r[2]));
    abi.write8(dst +% 7, @truncate(rt.r[3]));
    abi.write8(dst +% 0x12, abi.read8(rec +% 6) & 0x7F);

    rt.r[0] = abi.read32(0x080349E8);
    rt.r[1] = dst +% 0xC;
    if (!abi.call(pathfinding.packPathDirectionsToNibbles, 0x080349CB)) return;

    abi.fetches(5);
    rt.r[0] = dst;
    if (!abi.call(enqueueLocalActionCommandPacket, 0x080349D1)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down tactical sub-panels (`0x0801F058`, `0x0801F17C`, `0x0801F0E4`, `0x0801F0FC`, `0x08024D9C`) (`0x08034CC0`).
pub fn func_08034CC0() callconv(.c) void {
    if (!abi.enter(0x08034CC0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(map.func_0801F058, 0x08034CC7)) return;
    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x08034CE0) +% 2);
    if (!abi.call(map.loadMapLayout, 0x08034CCF)) return;
    abi.fetches(4);
    if (!abi.call(map.func_0801F0E4, 0x08034CD3)) return;
    abi.fetches(4);
    if (!abi.call(map.func_0801F0FC, 0x08034CD7)) return;
    abi.fetches(4);
    if (!abi.call(unit.beginActiveArmyTurnState, 0x08034CDB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Center prompt via `0x08034E44`/`0x08034E58` and draw flanking brackets via `0x0801B888` (`0x08034E7C`).
pub fn func_08034E7C() callconv(.c) void {
    if (!abi.enter(0x08034E7C)) return;
    abi.fetches(11);
    abi.pushLr();
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const base_x = rt.r[0];
    const y = rt.r[1];
    rt.r[0] = y;
    if (!abi.call(computeCenteredBannerX, 0x08034E8F)) return;

    abi.fetches(7);
    const center_x = rt.r[0];
    rt.r[0] = base_x;
    rt.r[1] = y;
    if (!abi.call(func_08034E58, 0x08034E99)) return;

    abi.fetches(18);
    const left_x: u32 = @bitCast(abi.signExtend16(@truncate(center_x -% 0x10)));
    const draw_y: u32 = @bitCast(abi.signExtend16(@truncate(base_x -% 4)));
    const gfx = abi.read32(0x08034EE0);
    const attr = abi.read32(0x08034EE4);
    rt.r[0] = left_x;
    rt.r[1] = draw_y;
    rt.r[2] = gfx;
    rt.r[3] = attr;
    if (!hw.drawDispatchCall(0x08034EB9)) return;

    abi.fetches(5);
    rt.r[0] = y;
    if (!abi.call(low_peel_2.func_0807A868, 0x08034EBF)) return;

    abi.fetches(12);
    const right_x: u32 = @bitCast(abi.signExtend16(@truncate(center_x +% (rt.r[0] << 3))));
    rt.r[0] = right_x;
    rt.r[1] = draw_y;
    rt.r[2] = gfx;
    rt.r[3] = attr;
    if (!hw.drawDispatchCall(0x08034ED3)) return;

    abi.fetches(8);
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[9] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset turn/minimap sub-controllers and cursor visuals (`0x080340F8`).
pub fn func_080340F8() callconv(.c) void {
    if (!abi.enter(0x080340F8)) return;
    abi.fetches(5);
    abi.pushLr();
    const steps = .{
        .{ ui.func_0803293C, @as(u32, 0x080340FF) },
        .{ ui.func_080328B8, @as(u32, 0x08034103) },
        .{ clusters_low_2.func_0800FC58, @as(u32, 0x08034107) },
        .{ ui.func_0803322C, @as(u32, 0x0803410B) },
        .{ ui.func_080333A0, @as(u32, 0x0803410F) },
        .{ ui.func_0803401C, @as(u32, 0x08034113) },
        .{ endDayBannerProc, @as(u32, 0x08034117) },
    };
    inline for (steps) |s| {
        if (!abi.call(s[0], s[1])) return;
        abi.fetches(4);
    }
    abi.popReturn();
}

/// Tear down turn/combat UI subsystems and clear active turn phase pointer (`0x0802FCBC`).
pub fn func_0802FCBC() callconv(.c) void {
    if (!abi.enter(0x0802FCBC)) return;
    abi.fetches(5);
    abi.pushLr();
    const pre_calls = .{
        .{ clusters_low.func_0801B820, @as(u32, 0x0802FCC3) },
        .{ func_08034C98, @as(u32, 0x0802FCC7) },
        .{ func_08034C74, @as(u32, 0x0802FCCB) },
        .{ clusters_low_2.func_080149E0, @as(u32, 0x0802FCCF) },
        .{ clusters_low_2.func_080134D4, @as(u32, 0x0802FCD3) },
        .{ clusters_low_2.func_0800FC58, @as(u32, 0x0802FCD7) },
        .{ clusters_low_2.func_0800FBC4, @as(u32, 0x0802FCDB) },
        .{ clusters_low_2.func_08018290, @as(u32, 0x0802FCDF) },
        .{ clusters_low_2.func_08036464, @as(u32, 0x0802FCE3) },
        .{ clusters_low_2.func_0800F164, @as(u32, 0x0802FCE7) },
        .{ state.func_0801CCF0, @as(u32, 0x0802FCEB) },
        .{ clusters_low_2.func_08010A00, @as(u32, 0x0802FCEF) },
        .{ hw.func_08010AD8, @as(u32, 0x0802FCF3) },
    };
    inline for (pre_calls) |c| {
        if (!abi.call(c[0], c[1])) return;
        abi.fetches(4);
    }
    abi.fetches(2); // blk 13 had 3 fetches, blk 14 had 3 fetches -> net +2 over fetches(4)
    if (!abi.call(low_peel_3.func_080104D4, 0x0802FCF7)) return;
    abi.fetches(6);
    if (!abi.call(hw.clearWindowShadows, 0x0802FCFB)) return;
    abi.fetches(7);
    if (!abi.call(low_peel_6.func_08010974, 0x0802FCFF)) return;
    abi.fetches(4);
    if (!abi.call(clusters_low_2.func_08042E24, 0x0802FD03)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0802FD24);
    if (!abi.call(low_peel_14.func_08010D00, 0x0802FD09)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0802FD28);
    if (!abi.call(low_peel_5.func_0806CBE8, 0x0802FD0F)) return;
    const post_calls = .{
        .{ clusters_low_2.func_0800FD54, @as(u32, 0x0802FD13) },
        .{ clusters_low_2.func_0800FBC4, @as(u32, 0x0802FD17) },
        .{ low_peel_1.func_080117E0, @as(u32, 0x0802FD1B) },
    };
    inline for (post_calls) |c| {
        abi.fetches(4);
        if (!abi.call(c[0], c[1])) return;
    }
    abi.fetches(7);
    rt.r[1] = abi.read32(0x0802FD2C);
    rt.r[0] = 0;
    rt.updateNz(0);
    abi.write32(rt.r[1], 0);
    abi.popReturn();
}

/// Reset battle/turn phase scratchpad struct and copy default bounds `[0x080307C0]->[0x080307BC]` (`0x08030708`).
pub fn func_08030708() callconv(.c) void {
    if (!abi.enter(0x08030708)) return;
    abi.fetches(4);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const g0 = abi.read32(0x080307A0);
    abi.fetches(42);
    abi.write8(g0 +% 0x32, 0);
    const mgr_ptr = abi.read32(0x080307A4);
    const mgr = abi.read32(mgr_ptr);
    abi.write8(mgr +% 0x0, 0);
    abi.write8(abi.read32(mgr_ptr) +% 0x1, 0);
    const cur = abi.read32(mgr_ptr);
    abi.write16(cur +% 0x4, 0);
    abi.write16(cur +% 0x2, 0);
    abi.write8(abi.read32(0x080307A8), 0);
    abi.write8(cur +% 0x6, 0xFF);
    for ([_]u32{ 0x7, 0x8, 0x9, 0x1C, 0x1D, 0x1E }) |off| {
        abi.write8(abi.read32(mgr_ptr) +% off, 0);
    }
    rt.r[4] = mgr_ptr;
    rt.r[5] = 0;
    rt.r[6] = 0;
    rt.r[0] = 0xFF;
    rt.updateNz(0xFF);
    if (!abi.call(battle.func_080305E4, 0x0803075D)) return;
    abi.fetches(4);
    if (!abi.call(state.resetLinkSessionState, 0x08030761)) return;
    abi.fetches(4);
    if (!abi.call(state.initLinkSessionAfterHandshake, 0x08030765)) return;

    abi.fetches(32);
    const base_a = abi.read32(mgr_ptr);
    abi.write16(base_a +% abi.read32(0x080307AC), 0);
    abi.write8(base_a +% abi.read32(0x080307B0), 0);
    const base_b = abi.read32(mgr_ptr);
    abi.write8(base_b +% abi.read32(0x080307B4), 0);
    const base_c = abi.read32(mgr_ptr);
    abi.write8(base_c +% abi.read32(0x080307B8), 0xFF);

    const dst = abi.read32(0x080307BC);
    const src = abi.read32(0x080307C0);
    const w0 = abi.read32(src +% 0);
    const w1 = abi.read32(src +% 4);
    const w2 = abi.read32(src +% 8);
    abi.write32(dst +% 0, w0);
    abi.write32(dst +% 4, w1);
    abi.write32(dst +% 8, w2);
    rt.r[1] = dst +% 12;
    rt.r[2] = w0;
    rt.r[3] = w1;
    abi.write32(abi.read32(0x080307C4), 0);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Native Zig helper transitioning to battle turn phase `0xD` and stashing the prior phase.
pub fn enterBattlePhase0xDNative() void {
    const cur = mem.readU16(types.addr.turn_phase);
    if (cur != 0xD) {
        mem.writeU16(types.addr.pending_turn_phase, cur);
        mem.writeU16(types.addr.turn_phase, 0xD);
    }
}

/// Enter battle turn sub-phase `0xD`, preserving the prior phase in `addr.pending_turn_phase` (`0x08028B80`).
pub fn enterBattlePhase0xD() callconv(.c) void {
    if (!abi.enter(0x08028B80)) return;
    if (comptime hal.config.is_native) {
        enterBattlePhase0xDNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    const cur = mem.readU16(types.addr.turn_phase);
    rt.r[2] = types.addr.turn_phase;
    rt.r[1] = cur;
    rt.cpuSub(null, cur, 0xD, true);
    if (cur != 0xD) {
        abi.fetches(6);
        mem.writeU16(types.addr.pending_turn_phase, cur);
        mem.writeU16(types.addr.turn_phase, 0xD);
        rt.r[0] = 0xD;
    }
    abi.fetches(3);
    abi.retLr();
}

/// Center map cursor on the `UnitRecord` referenced by proc halfword `+0x28` (`0x08046DB8`).
pub fn focusAiUnitCursor() callconv(.c) void {
    if (!abi.enter(0x08046DB8)) return;
    abi.fetches(7);
    abi.pushLr();
    const proc_ptr = rt.r[0];
    const rel_slot = mem.readU16(proc_ptr +% 0x28);
    rt.r[1] = proc_ptr;
    rt.r[0] = rel_slot;
    rt.cpuSub(null, rel_slot, 0, true);
    if (rel_slot != 0) {
        abi.fetches(16);
        const abs_slot = @as(u32, rel_slot) +% mem.readU16(types.addr.active_army_unit_base);
        const list_base = mem.readU32(types.addr.unit_list_ptr);
        const unit_ptr: u32 = list_base +% abs_slot *% @as(u32, types.unit_record_stride);
        rt.r[2] = types.addr.unit_list_ptr;
        rt.r[0] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
        rt.r[1] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
        if (!abi.call(ui.focusCursorAndPanCamera, 0x08046DDF)) return;
    }
    abi.fetches(4);
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


/// Increment global day counter up to `max_day_counter` (`999`) (`0x08016938`).
pub fn incrementDayCounterNative() void {
    const day = mem.readU16(types.addr.day_counter);
    if (day <= 0x3E6) mem.writeU16(types.addr.day_counter, day +% 1);
}

/// Increment `addr.day_counter` if `<= 998` (`0x08016938`).
pub fn incrementDayCounter() callconv(.c) void {
    if (!abi.enter(0x08016938)) return;
    if (comptime hal.config.is_native) {
        incrementDayCounterNative();
        abi.retLr();
        return;
    }
    abi.fetches(7);
    const old_day = mem.readU16(types.addr.day_counter);
    rt.r[2] = types.addr.day_counter;
    rt.r[1] = old_day;
    rt.r[0] = 0x3E6;
    rt.cpuSub(null, old_day, 0x3E6, true);
    if (old_day <= 0x3E6) {
        abi.fetches(4);
        rt.cpuAdd(&rt.r[0], old_day, 1, true);
        abi.write16(types.addr.day_counter, @truncate(rt.r[0]));
    }
    abi.fetches(3);
    abi.retLr();
}

/// Return the next alive army slot after `start_army` (`1..4`, wrapping `4 -> 1`) (`0x08024CF8`).
pub fn findNextAliveArmyNative(start_army: u16) u16 {
    var cur = start_army;
    var steps: u8 = 0;
    while (steps < 4) : (steps += 1) {
        cur +%= 1;
        if (cur == 5) cur = 1;
        if (unit.isArmyAliveNative(@truncate(cur)) != 0) return cur;
    }
    return cur;
}

/// Return the next alive army slot in `r0` after `u16(r0)` (`0x08024CF8`).
pub fn findNextAliveArmy() callconv(.c) void {
    if (!abi.enter(0x08024CF8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = findNextAliveArmyNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(4);
    var cur: u16 = @truncate(rt.r[0]);
    while (true) {
        abi.fetches(7);
        cur +%= 1;
        if (cur == 5) {
            abi.fetches(3);
            cur = 1;
        }
        abi.fetches(6);
        rt.r[0] = @as(u8, @truncate(cur));
        if (!abi.call(unit.isArmyAlive, 0x08024D13)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) break;
    }
    abi.setRegNz(&rt.r[0], cur);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` if advancing from the active army wraps back past it to start a new day (`0x08024D20`).
pub fn willNextTurnAdvanceDayNative() u8 {
    const cur = mem.readU16(types.addr.active_cursor_state);
    const next = findNextAliveArmyNative(cur);
    return if (next < cur) 1 else 0;
}

/// Return `1` in `r0` if the next turn wraps to a lower army index (`0x08024D20`).
pub fn willNextTurnAdvanceDay() callconv(.c) void {
    if (!abi.enter(0x08024D20)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = willNextTurnAdvanceDayNative();
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(4);
    var cur: u16 = mem.readU16(types.addr.active_cursor_state);
    while (true) {
        abi.fetches(7);
        cur +%= 1;
        if (cur == 5) {
            abi.fetches(3);
            cur = 1;
        }
        abi.fetches(6);
        rt.r[0] = @as(u8, @truncate(cur));
        if (!abi.call(unit.isArmyAlive, 0x08024D3B)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) break;
    }
    abi.fetches(6);
    const active_army = mem.readU16(types.addr.active_cursor_state);
    rt.cpuSub(null, cur, active_army, true);
    const wraps: u32 = if (cur < active_army) 1 else 0;
    abi.fetches(if (wraps == 1) @as(u32, 3) else 4);
    abi.setRegNz(&rt.r[0], wraps);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

/// Advance active army slot to the next alive army, incrementing `day_counter` on wrap `5 -> 1` (`0x08024D58`).
pub fn advanceActiveArmyAndDayNative() void {
    var cur = mem.readU16(types.addr.active_cursor_state);
    var steps: u8 = 0;
    while (steps < 4) : (steps += 1) {
        cur +%= 1;
        mem.writeU16(types.addr.active_cursor_state, cur);
        if (cur == 5) {
            incrementDayCounterNative();
            cur = 1;
            mem.writeU16(types.addr.active_cursor_state, 1);
        }
        if (unit.isArmyAliveNative(@truncate(cur)) != 0) break;
    }
}

/// Advance `addr.active_cursor_state` to next alive army and increment day on wrap (`0x08024D58`).
pub fn advanceActiveArmyAndDay() callconv(.c) void {
    if (!abi.enter(0x08024D58)) return;
    if (comptime hal.config.is_native) {
        advanceActiveArmyAndDayNative();
        abi.retLr();
        return;
    }
    abi.fetches(4);
    abi.pushLr();
    abi.pushReg(4);
    while (true) {
        abi.fetches(9);
        var cur = mem.readU16(types.addr.active_cursor_state) +% 1;
        abi.write16(types.addr.active_cursor_state, cur);
        if (cur == 5) {
            abi.fetches(4);
            if (!abi.call(incrementDayCounter, 0x08024D6F)) return;
            abi.fetches(4);
            cur = 1;
            abi.write16(types.addr.active_cursor_state, 1);
        }
        abi.fetches(5);
        rt.r[0] = @as(u8, @truncate(cur));
        if (!abi.call(unit.isArmyAlive, 0x08024D79)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) break;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Return `1` in VS mode with Fog of War enabled when at least two distinct human teams are alive (`0x08034CE4`).
pub fn hasMultipleHumanTeamsAliveNative() u8 {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0) return 0;
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) == 0) return 0;
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off) != 3) return 0;
    const base = mem.entityTableBase();
    var first_team: u8 = 0;
    var has_first = false;
    for (1..5) |slot| {
        if (unit.isArmyAliveNative(@intCast(slot)) == 0) continue;
        const ea = mem.entitySlotAddr(base, slot);
        if (mem.readU8(ea +% @offsetOf(types.UnitEntity, "controller_type")) != 1) continue;
        const team = mem.readU8(ea +% @offsetOf(types.UnitEntity, "team_id"));
        if (!has_first) {
            first_team = team;
            has_first = true;
        } else if (first_team != team) {
            return 1;
        }
    }
    return 0;
}

/// Return `1` in `r0` if VS Fog match has >= 2 distinct alive human teams (`0x08034CE4`).
pub fn hasMultipleHumanTeamsAlive() callconv(.c) void {
    if (!abi.enter(0x08034CE4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = hasMultipleHumanTeamsAliveNative();
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 4;
    var res: u32 = 0;
    const ui_base = types.addr.battle_ui_state;
    const skip_f = mem.readU8(ui_base +% types.BattleUiState.skip_fuel_off);
    if (skip_f == 0) {
        abi.fetches(5);
        const fog_on = mem.readU8(ui_base +% types.BattleUiState.fog_enabled_off);
        if (fog_on != 0) {
            abi.fetches(5);
            const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
            if (mode == 3) {
                abi.fetches(6);
                var has_first = false;
                var first_team: u8 = 0;
                var slot: u32 = 1;
                while (slot <= 4) : (slot += 1) {
                    abi.fetches(6);
                    rt.r[0] = slot;
                    abi.write32(rt.r[13], types.addr.entity_table_ptr);
                    if (!abi.call(unit.isArmyAlive, 0x08034D11)) return;
                    abi.fetches(6);
                    const alive = @as(u8, @truncate(rt.r[0]));
                    if (alive != 0) {
                        abi.fetches(13);
                        const ea = mem.entitySlotAddr(mem.entityTableBase(), slot);
                        const ctrl = mem.readU8(ea +% @offsetOf(types.UnitEntity, "controller_type"));
                        if (ctrl == 1) {
                            abi.fetches(5);
                            const team = mem.readU8(ea +% @offsetOf(types.UnitEntity, "team_id"));
                            if (!has_first) {
                                first_team = team;
                                has_first = true;
                            } else if (first_team != team) {
                                abi.fetches(4);
                                res = 1;
                                break;
                            }
                        }
                    }
                    abi.fetches(7);
                }
                if (res == 0) abi.fetches(3);
            } else {
                abi.fetches(3);
            }
        } else {
            abi.fetches(3);
        }
    } else {
        abi.fetches(3);
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(6);
    rt.r[13] +%= 4;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Compute weighted score `min(999, 5*speed + 2*power + 3*technique)` for `army_slot` (`0x080248AC`).
pub fn calcWeightedRankScoreNative(army_slot: u8) u32 {
    const ea = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const speed: u32 = mem.readU8(ea +% types.UnitEntity.speed_score_off);
    const power: u32 = mem.readU8(ea +% types.UnitEntity.power_score_off);
    const tech: u32 = mem.readU8(ea +% types.UnitEntity.technique_score_off);
    const total = speed *% 5 +% power *% 2 +% tech *% 3;
    return if (total <= types.max_rank_score) total else types.max_rank_score;
}

/// Return weighted score `min(999, 5*speed + 2*power + 3*tech)` in `r0` for `u8(r0)` (`0x080248AC`).
pub fn calcWeightedRankScore() callconv(.c) void {
    if (!abi.enter(0x080248AC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = calcWeightedRankScoreNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(26);
    const ea = mem.entitySlotAddr(mem.entityTableBase(), @as(u8, @truncate(rt.r[0])));
    const speed: u32 = mem.readU8(ea +% types.UnitEntity.speed_score_off);
    const power: u32 = mem.readU8(ea +% types.UnitEntity.power_score_off);
    const tech: u32 = mem.readU8(ea +% types.UnitEntity.technique_score_off);
    const total = speed *% 5 +% power *% 2 +% tech *% 3;
    const clamped: u32 = if (total <= types.max_rank_score) total else types.max_rank_score;
    abi.fetches(if (total <= types.max_rank_score) @as(u32, 3) else 6);
    rt.r[1] = types.max_rank_score;
    rt.r[2] = ea +% types.UnitEntity.technique_score_off;
    rt.r[3] = tech;
    abi.setRegNz(&rt.r[0], clamped);
    abi.retLr();
}

inline fn resolveSpeedParDays(map_id: u32, mode: u8) struct { par: u32, adv_loaded: bool } {
    const info_par = mem.readU16(types.addr.tile_info_table +% map_id *% types.tile_info_stride +% types.tile_info_par_days_off);
    if (mode == 1) {
        const adv = mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off);
        if (adv != 0) {
            return .{ .par = mem.readU8(types.addr.adv_campaign_par_days_table +% (map_id -% 0x82)), .adv_loaded = true };
        }
    }
    return .{ .par = info_par, .adv_loaded = false };
}

/// Compute `0..100` Speed score for `army_slot` from map par days vs `day_counter` (`0x080248E8`).
pub fn calcSpeedScoreNative(army_slot: u8) u8 {
    const ui_base = types.addr.battle_ui_state;
    const map_id: u32 = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
    const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
    const par = resolveSpeedParDays(map_id, mode).par;
    if (unit.isArmyAliveNative(army_slot) == 0) return 0;
    const day: i32 = @intCast(mem.readU16(types.addr.day_counter));
    const par_i: i32 = @intCast(par);
    if (day <= par_i) return 100;
    if (day >= par_i *% 4) return 0;
    const ratio = @divTrunc(100 *% (day -% par_i), par_i *% 3);
    return @truncate(@as(u32, @bitCast(100 -% ratio)));
}

/// Return `0..100` Speed score in `r0` for `u8(r0)` (`0x080248E8`).
pub fn calcSpeedScore() callconv(.c) void {
    if (!abi.enter(0x080248E8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = calcSpeedScoreNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const army: u8 = @truncate(rt.r[0]);
    const ui_base = types.addr.battle_ui_state;
    const map_id: u32 = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
    const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
    if (mode == 1) abi.fetches(7);
    const par_res = resolveSpeedParDays(map_id, mode);
    if (par_res.adv_loaded) abi.fetches(7);
    const par_i: i32 = @intCast(par_res.par);
    abi.fetches(5);
    rt.r[0] = army;
    if (!abi.call(unit.isArmyAlive, 0x0802491F)) return;
    abi.fetches(5);
    var res: u32 = 0;
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        abi.fetches(3);
    } else {
        abi.fetches(6);
        const day: i32 = @intCast(mem.readU16(types.addr.day_counter));
        if (day <= par_i) {
            abi.fetches(4);
            res = 100;
        } else {
            abi.fetches(6);
            if (day >= par_i *% 4) {
                abi.fetches(3);
                res = 0;
            } else {
                abi.fetches(9);
                rt.r[0] = @bitCast(100 *% (day -% par_i));
                rt.r[1] = @bitCast(par_i *% 3);
                if (!math.divSigned32Call(0x0802495B)) return;
                abi.fetches(8);
                res = (100 -% rt.r[0]) & 0xFF;
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}

/// Compute `0..100` Power score for `army_slot` from `max_kill_count * 1000 / total_enemy_built` (`0x08024970`).
pub fn calcPowerScoreNative(army_slot: u8) u8 {
    if (unit.isArmyAliveNative(army_slot) == 0) return 0;
    const ui_base = types.addr.battle_ui_state;
    if (mem.readU8(ui_base +% types.BattleUiState.map_id_off) == 0x81) return 100;
    if (mem.readU8(ui_base +% types.BattleUiState.game_mode_off) == 1 and
        mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0)
    {
        return 100;
    }
    const base = mem.entityTableBase();
    const my_ea = mem.entitySlotAddr(base, army_slot);
    const my_team = mem.readU8(my_ea +% @offsetOf(types.UnitEntity, "team_id"));
    var enemy_built: i32 = 0;
    for (1..5) |e| {
        const eb = mem.entitySlotAddr(base, e);
        if (mem.readU8(eb +% @offsetOf(types.UnitEntity, "controller_type")) == 0) continue;
        if (mem.readU8(eb +% @offsetOf(types.UnitEntity, "team_id")) == my_team) continue;
        for (1..25) |u| {
            enemy_built +%= mem.readU8(eb +% types.UnitEntity.units_built_base_off +% @as(u32, @intCast(u)));
        }
    }
    if (enemy_built == 0) return 0;
    const max_kills: i32 = @intCast(mem.readU16(my_ea +% @offsetOf(types.UnitEntity, "max_kill_count")));
    const pct = @divTrunc(max_kills *% 1000, enemy_built);
    return if (pct <= 100) @truncate(@as(u32, @bitCast(pct))) else 100;
}

/// Return `0..100` Power score in `r0` for `u8(r0)` (`0x08024970`).
pub fn calcPowerScore() callconv(.c) void {
    if (!abi.enter(0x08024970)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = calcPowerScoreNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(11);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    const army: u8 = @truncate(rt.r[0]);
    rt.r[0] = army;
    if (!abi.call(unit.isArmyAlive, 0x08024983)) return;
    abi.fetches(5);
    var res: u32 = 0;
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        abi.fetches(4);
    } else {
        abi.fetches(6);
        const ui_base = types.addr.battle_ui_state;
        const map_id = mem.readU8(ui_base +% types.BattleUiState.map_id_off);
        if (map_id == 0x81) {
            abi.fetches(4);
            res = 100;
        } else {
            abi.fetches(5);
            const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
            var adv_auto = false;
            if (mode == 1) {
                abi.fetches(7);
                adv_auto = mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0;
                if (adv_auto) {
                    abi.fetches(4);
                    res = 100;
                }
            }
            if (!adv_auto) {
                abi.fetches(14);
                const base = mem.entityTableBase();
                const my_team = mem.readU8(mem.entitySlotAddr(base, army) +% @offsetOf(types.UnitEntity, "team_id"));
                var enemy_built: i32 = 0;
                var e: u32 = 1;
                while (e <= 4) : (e += 1) {
                    abi.fetches(9);
                    const eb = mem.entitySlotAddr(base, e);
                    if (mem.readU8(eb +% @offsetOf(types.UnitEntity, "controller_type")) != 0) {
                        abi.fetches(9);
                        if (mem.readU8(eb +% @offsetOf(types.UnitEntity, "team_id")) != my_team) {
                            abi.fetches(10);
                            var u: u32 = 1;
                            while (u <= 24) : (u += 1) {
                                abi.fetches(13);
                                enemy_built +%= mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), e) +% types.UnitEntity.units_built_base_off +% u);
                            }
                        }
                    }
                    abi.fetches(6);
                }
                abi.fetches(4);
                if (enemy_built == 0) {
                    abi.fetches(4);
                    res = 0;
                } else {
                    abi.fetches(16);
                    const my_ea = mem.entitySlotAddr(mem.entityTableBase(), army);
                    const max_kills: i32 = @intCast(mem.readU16(my_ea +% @offsetOf(types.UnitEntity, "max_kill_count")));
                    rt.r[0] = @bitCast(max_kills *% 1000);
                    rt.r[1] = @bitCast(enemy_built);
                    if (!bios.divSwiCall(0x08024A31)) return;
                    abi.fetches(5);
                    const q: i32 = @bitCast(rt.r[0]);
                    if (q > 100) {
                        abi.fetches(3);
                        res = 100;
                    } else {
                        res = rt.r[0] & 0xFF;
                    }
                    abi.fetches(4);
                }
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(8);
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Compute `0..100` Technique score for `army_slot` from units built vs lost (`0x08024A48`).
pub fn calcTechniqueScoreNative(army_slot: u8) u8 {
    if (unit.isArmyAliveNative(army_slot) == 0) return 0;
    const ui_base = types.addr.battle_ui_state;
    const mode = mem.readU8(ui_base +% types.BattleUiState.game_mode_off);
    const grace: i32 = if (mode == 1) blk: {
        if (mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0) return 100;
        break :blk 20;
    } else 10;
    const ea = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    var built: i32 = 0;
    var lost: i32 = 0;
    for (1..25) |u| {
        const off = @as(u32, @intCast(u));
        built +%= mem.readU8(ea +% types.UnitEntity.units_built_base_off +% off);
        lost +%= mem.readU8(ea +% types.UnitEntity.units_lost_base_off +% off);
    }
    if (built == 0 or built < lost) return 0;
    const pct_lost = @divTrunc(100 *% lost, built);
    const raw = grace -% (pct_lost -% 100);
    if (raw > 99) return 100;
    if (raw < 0) return 0;
    return @truncate(@as(u32, @bitCast(raw)));
}

/// Return `0..100` Technique score in `r0` for `u8(r0)` (`0x08024A48`).
pub fn calcTechniqueScore() callconv(.c) void {
    if (!abi.enter(0x08024A48)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = calcTechniqueScoreNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const army: u8 = @truncate(rt.r[0]);
    rt.r[0] = army;
    if (!abi.call(unit.isArmyAlive, 0x08024A55)) return;
    abi.fetches(5);
    var res: u32 = 0;
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        abi.fetches(3);
    } else {
        abi.fetches(6);
        const mode = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off);
        var grace: i32 = 10;
        var adv_auto = false;
        if (mode == 1) {
            abi.fetches(7);
            if (mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0) {
                abi.fetches(4);
                res = 100;
                adv_auto = true;
            } else {
                abi.fetches(4);
                grace = 20;
            }
        } else {
            abi.fetches(3);
        }
        if (!adv_auto) {
            abi.fetches(14);
            const ea = mem.entitySlotAddr(mem.entityTableBase(), army);
            var built: i32 = 0;
            var lost: i32 = 0;
            var u: u32 = 1;
            while (u <= 24) : (u += 1) {
                abi.fetches(13);
                built +%= mem.readU8(ea +% types.UnitEntity.units_built_base_off +% u);
                lost +%= mem.readU8(ea +% types.UnitEntity.units_lost_base_off +% u);
            }
            abi.fetches(4);
            if (built == 0) {
                abi.fetches(3);
                res = 0;
            } else {
                abi.fetches(4);
                if (built < lost) {
                    abi.fetches(3);
                    res = 0;
                } else {
                    abi.fetches(7);
                    rt.r[0] = @bitCast(100 *% lost);
                    rt.r[1] = @bitCast(built);
                    if (!math.divSigned32Call(0x08024ABB)) return;
                    abi.fetches(6);
                    const pct_lost: i32 = @bitCast(rt.r[0]);
                    const raw = grace -% (pct_lost -% 100);
                    if (raw > 99) {
                        abi.fetches(4);
                        res = 100;
                    } else {
                        abi.fetches(4);
                        if (raw < 0) {
                            abi.fetches(3);
                            res = 0;
                        } else {
                            abi.fetches(5);
                            res = @as(u32, @bitCast(raw)) & 0xFF;
                        }
                    }
                }
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturnR1();
}

/// Map total match score `i16` to rank index `0..5` (`0..4` = C..S, `5` = S+ when campaign/mode != 0) (`0x080397B8`).
pub fn scoreToRankGradeNative(score: i16) u8 {
    if (score <= 0xF9) return 0;
    if (score <= 0x1C1) return 1;
    if (score <= 0x289) return 2;
    if (score <= 0x351) return 3;
    if (score <= 0x3B5) return 4;
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.game_mode_off) != 0) 5 else 4;
}

/// Convert `i16(r0)` total score into rank tier `0..5` in `r0` (`0x080397B8`).
pub fn scoreToRankGrade() callconv(.c) void {
    if (!abi.enter(0x080397B8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = scoreToRankGradeNative(@bitCast(@as(u16, @truncate(rt.r[0]))));
        abi.retLr();
        return;
    }
    abi.fetches(6);
    const score: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const score_i32: i32 = score;
    const grade = scoreToRankGradeNative(score);
    abi.fetches(if (score <= 0xF9) @as(u32, 7) else if (score <= 0x1C1) @as(u32, 12) else if (score <= 0x289) @as(u32, 17) else if (score <= 0x351) @as(u32, 22) else if (score <= 0x3B5) @as(u32, 27) else 32);
    rt.r[1] = @bitCast(score_i32);
    abi.setRegNz(&rt.r[0], grade);
    abi.retLr();
}

/// Compute Speed, Power, Technique, Total, and Rank Grade across armies `1..4` (`0x08024AE0`).
pub fn computeAllArmyScoresNative() void {
    const base = mem.entityTableBase();
    for (1..5) |slot| {
        const army: u8 = @intCast(slot);
        const ea = mem.entitySlotAddr(base, slot);
        mem.writeU8(ea +% types.UnitEntity.speed_score_off, calcSpeedScoreNative(army));
        mem.writeU8(ea +% types.UnitEntity.power_score_off, calcPowerScoreNative(army));
        mem.writeU8(ea +% types.UnitEntity.technique_score_off, calcTechniqueScoreNative(army));
        const weighted = calcWeightedRankScoreNative(army);
        const new_total: u16 = @truncate(weighted +% mem.readU16(ea +% types.UnitEntity.total_score_off));
        mem.writeU16(ea +% types.UnitEntity.total_score_off, new_total);
        mem.writeU8(ea +% types.UnitEntity.rank_grade_off, scoreToRankGradeNative(@bitCast(new_total)));
    }
}

/// Compute and persist Speed/Power/Technique/Total/Grade across all 4 armies (`0x08024AE0`).
pub fn computeAllArmyScores() callconv(.c) void {
    if (!abi.enter(0x08024AE0)) return;
    if (comptime hal.config.is_native) {
        computeAllArmyScoresNative();
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    var slot: u32 = 1;
    while (slot <= 4) : (slot += 1) {
        abi.fetches(5);
        rt.r[0] = slot;
        if (!abi.call(calcSpeedScore, 0x08024AED)) return;
        abi.fetches(12);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.speed_score_off, @truncate(rt.r[0]));
        rt.r[0] = slot;
        if (!abi.call(calcPowerScore, 0x08024B01)) return;
        abi.fetches(9);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.power_score_off, @truncate(rt.r[0]));
        rt.r[0] = slot;
        if (!abi.call(calcTechniqueScore, 0x08024B0F)) return;
        abi.fetches(9);
        abi.write8(mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.technique_score_off, @truncate(rt.r[0]));
        rt.r[0] = slot;
        if (!abi.call(calcWeightedRankScore, 0x08024B1D)) return;
        abi.fetches(11);
        const ea = mem.entitySlotAddr(mem.entityTableBase(), slot);
        const sum: u16 = @truncate(rt.r[0] +% mem.readU16(ea +% types.UnitEntity.total_score_off));
        abi.write16(ea +% types.UnitEntity.total_score_off, sum);
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(sum))));
        if (!abi.call(scoreToRankGrade, 0x08024B2F)) return;
        abi.fetches(11);
        const grade_addr = mem.entitySlotAddr(mem.entityTableBase(), slot) +% types.UnitEntity.rank_grade_off;
        abi.write8(grade_addr, @truncate(rt.r[0]));
        rt.r[4] = grade_addr;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Add `delta` to `entity[army_slot].bonus_score` (`+0x34`), clamped to `999` (`0x08024B50`).
pub fn addBonusScoreCappedNative(army_slot: u8, delta: u16) void {
    const ea = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const cur = mem.readU16(ea +% types.UnitEntity.bonus_score_off);
    const head = @as(i32, 0x3E7) -% @as(i32, cur);
    const clamped: u16 = if (head >= @as(i32, delta)) cur +% delta else 0x3E7;
    mem.writeU16(ea +% types.UnitEntity.bonus_score_off, clamped);
}

/// Add `u16(r1)` bonus score to army `u8(r0)`, saturating at `999` (`0x08024B50`).
pub fn addBonusScoreCapped() callconv(.c) void {
    if (!abi.enter(0x08024B50)) return;
    if (comptime hal.config.is_native) {
        addBonusScoreCappedNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(17);
    abi.pushLr();
    abi.pushReg(4);
    const army: u8 = @truncate(rt.r[0]);
    const delta: u16 = @truncate(rt.r[1]);
    const ea = mem.entitySlotAddr(mem.entityTableBase(), army);
    const cur = mem.readU16(ea +% types.UnitEntity.bonus_score_off);
    const head = @as(i32, 0x3E7) -% @as(i32, cur);
    const clamped: u16 = if (head >= @as(i32, delta)) cur +% delta else 0x3E7;
    abi.fetches(9);
    abi.write16(ea +% types.UnitEntity.bonus_score_off, clamped);
    rt.r[1] = cur;
    rt.r[2] = ea;
    rt.r[3] = 0x3E7;
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

/// Increment active army's weather-turn counter and return `1` if all other alive armies match (`0x080352EC`).
pub fn advanceWeatherTurnCounterNative() u8 {
    const active = mem.readU16(types.addr.active_cursor_state);
    const active_addr = types.addr.weather_turn_state +% 3 +% active;
    const new_val: u8 = mem.readU8(active_addr) +% 1;
    mem.writeU8(active_addr, new_val);
    for (1..5) |slot| {
        const s: u16 = @intCast(slot);
        if (s == active) continue;
        if (unit.isArmyAliveNative(@truncate(s)) == 0) continue;
        if (mem.readU8(types.addr.weather_turn_state +% 3 +% s) != new_val) return 0;
    }
    return 1;
}

/// Increment per-army weather turn counter and return `1` in `r0` when round completes (`0x080352EC`).
pub fn advanceWeatherTurnCounter() callconv(.c) void {
    if (!abi.enter(0x080352EC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = advanceWeatherTurnCounterNative();
        abi.retLr();
        return;
    }
    abi.fetches(16);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const active = mem.readU16(types.addr.active_cursor_state);
    const active_addr = types.addr.weather_turn_state +% 3 +% active;
    const new_val: u8 = mem.readU8(active_addr) +% 1;
    abi.write8(active_addr, new_val);
    var res: u32 = 1;
    var slot: u32 = 1;
    while (slot <= 4) : (slot += 1) {
        abi.fetches(4);
        if (slot != active) {
            abi.fetches(11);
            rt.r[0] = slot;
            if (!abi.call(unit.isArmyAlive, 0x08035329)) return;
            abi.fetches(5);
            if (@as(u8, @truncate(rt.r[0])) != 0) {
                abi.fetches(6);
                if (mem.readU8(types.addr.weather_turn_state +% 3 +% slot) != new_val) {
                    abi.fetches(4);
                    res = 0;
                    break;
                }
            }
        }
        abi.fetches(5);
    }
    if (res == 1) abi.fetches(3);
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturnR1();
}

/// Clear per-army weather turn counters and set `weather_turn_state[0] = 30` (`0x08035348`).
pub fn resetWeatherTurnStateNative() void {
    for (1..5) |slot| {
        mem.writeU8(types.addr.weather_turn_state +% 3 +% @as(u32, @intCast(slot)), 0);
    }
    mem.writeU8(types.addr.weather_turn_state, 0x1E);
}

/// Clear per-army weather counters and initialize `weather_turn_state[0] = 30` (`0x08035348`).
pub fn resetWeatherTurnState() callconv(.c) void {
    if (!abi.enter(0x08035348)) return;
    if (comptime hal.config.is_native) {
        resetWeatherTurnStateNative();
        abi.retLr();
        return;
    }
    abi.fetches(6);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    var slot: u32 = 1;
    while (slot <= 4) : (slot += 1) {
        abi.fetches(5);
        rt.r[0] = slot;
        if (!abi.call(unit.isArmyAlive, 0x08035357)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) {
            abi.fetches(4);
            _ = mem.readU16(types.addr.active_cursor_state);
        }
        abi.fetches(10);
        abi.write8(types.addr.weather_turn_state +% 3 +% slot, 0);
    }
    abi.fetches(7);
    abi.write8(types.addr.weather_turn_state, 0x1E);
    rt.r[1] = types.addr.weather_turn_state;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Reset random weather turn counters when switching into a new non-clear weather (`0x08035388`).
pub fn syncRandomWeatherStartNative(new_weather: u8) void {
    if (new_weather == 0) return;
    if (new_weather == mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off)) return;
    resetWeatherTurnStateNative();
}

/// Reset weather turn counters if `u8(r0) != 0` and differs from current weather (`0x08035388`).
pub fn syncRandomWeatherStart() callconv(.c) void {
    if (!abi.enter(0x08035388)) return;
    if (comptime hal.config.is_native) {
        syncRandomWeatherStartNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(7);
    abi.pushLr();
    const nw: u8 = @truncate(rt.r[0]);
    rt.r[1] = nw;
    if (nw != 0) {
        abi.fetches(7);
        const cur_w = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
        if (nw != cur_w) {
            abi.fetches(4);
            if (!abi.call(resetWeatherTurnState, 0x080353A1)) return;
        }
    }
    abi.fetches(4);
    abi.popReturn();
}

/// Advance random weather for the turn and return resulting weather code `0..2` (`0x080353D4`).
pub fn stepRandomWeatherNative() u8 {
    const ui_base = types.addr.battle_ui_state;
    var cur: u8 = mem.readU8(ui_base +% types.BattleUiState.weather_off);
    const mode = mem.readU8(ui_base +% types.BattleUiState.weather_mode_off);
    if (cur > 2) cur = 0;
    if (cur == 0) {
        if (mode != 1) return cur;
        if (math.rollPercentChanceNative(mem.readU8(types.addr.weather_turn_state +% 2)) != 0) return 1;
        if (math.rollPercentChanceNative(mem.readU8(types.addr.weather_turn_state +% 1)) != 0) return 2;
        return cur;
    }
    if (mode == 2) return cur;
    if (cur == mem.readU8(ui_base +% types.BattleUiState.base_weather_off) and mode == 3) return cur;
    if (advanceWeatherTurnCounterNative() == 0) return cur;
    return mem.readU8(ui_base +% types.BattleUiState.base_weather_off);
}

/// Step weather state machine for the turn and return weather id in `r0` (`0x080353D4`).
pub fn stepRandomWeather() callconv(.c) void {
    if (!abi.enter(0x080353D4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = stepRandomWeatherNative();
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const ui_base = types.addr.battle_ui_state;
    rt.r[2] = ui_base;
    var cur: u8 = mem.readU8(ui_base +% types.BattleUiState.weather_off);
    const mode = mem.readU8(ui_base +% types.BattleUiState.weather_mode_off);
    var res: u32 = cur;
    if (cur != 0) {
        abi.fetches(4);
        if (cur > 2) {
            abi.fetches(3);
            cur = 0;
            res = 0;
        } else {
            abi.fetches(11);
            if (mode == 2) {
                // keep cur
            } else {
                abi.fetches(7);
                const base_w = mem.readU8(ui_base +% types.BattleUiState.base_weather_off);
                var hold_fixed = false;
                if (cur == base_w) {
                    abi.fetches(4);
                    if (mode == 3) hold_fixed = true;
                }
                if (!hold_fixed) {
                    abi.fetches(4);
                    if (!abi.call(advanceWeatherTurnCounter, 0x0803543D)) return;
                    abi.fetches(5);
                    if (@as(u8, @truncate(rt.r[0])) != 0) {
                        abi.fetches(5);
                        res = mem.readU8(ui_base +% types.BattleUiState.base_weather_off);
                    }
                }
            }
            abi.fetches(6);
            rt.r[0] = res;
            rt.r[4] = abi.popReg();
            rt.r[5] = abi.popReg();
            abi.popReturnR1();
            return;
        }
    }
    abi.fetches(6);
    if (mode == 1) {
        abi.fetches(6);
        rt.r[0] = mem.readU8(types.addr.weather_turn_state +% 2);
        if (!abi.call(math.rollPercentChance, 0x080353FF)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) != 0) {
            abi.fetches(4);
            res = 1;
        } else {
            abi.fetches(5);
            rt.r[0] = mem.readU8(types.addr.weather_turn_state +% 1);
            if (!abi.call(math.rollPercentChance, 0x08035417)) return;
            abi.fetches(5);
            if (@as(u8, @truncate(rt.r[0])) != 0) {
                abi.fetches(4);
                res = 2;
            }
        }
    }
    abi.fetches(6);
    rt.r[0] = res;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}

const MissionDayOp = enum { le, gt, eq };

inline fn checkMissionDayCondNative(comptime op: MissionDayOp, threshold: u16) bool {
    const day = mem.readU16(types.addr.day_counter);
    return switch (op) {
        .le => day <= threshold,
        .gt => day > threshold,
        .eq => day == threshold,
    };
}

fn checkMissionDayReturnNative(comptime op: MissionDayOp, threshold: u16) u8 {
    if (!checkMissionDayCondNative(op, threshold)) return 0;
    mem.writeU32(types.addr.battle_cmd_flag, 1);
    return 1;
}

fn checkMissionDayReturnAbi(comptime op: MissionDayOp, comptime threshold: u16) void {
    abi.fetches(6);
    const day = mem.readU16(types.addr.day_counter);
    const matched = switch (op) {
        .le => day <= threshold,
        .gt => day > threshold,
        .eq => day == threshold,
    };
    const res: u32 = if (matched) 1 else 0;
    if (matched) {
        abi.fetches(5);
        abi.write32(types.addr.battle_cmd_flag, 1);
        rt.r[1] = types.addr.battle_cmd_flag;
    } else {
        abi.fetches(4);
        rt.r[1] = threshold;
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(3);
    abi.retLr();
}

fn triggerMissionDayFlagNative(comptime op: MissionDayOp, threshold: u16) void {
    if (checkMissionDayCondNative(op, threshold)) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
    }
}

fn triggerMissionDayFlagAbi(comptime op: MissionDayOp, comptime threshold: u16) void {
    abi.fetches(6);
    const day = mem.readU16(types.addr.day_counter);
    const matched = switch (op) {
        .le => day <= threshold,
        .gt => day > threshold,
        .eq => day == threshold,
    };
    if (matched) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[0], 1);
        abi.write32(types.addr.battle_cmd_flag, 1);
        rt.r[1] = types.addr.battle_cmd_flag;
    } else {
        abi.setRegNz(&rt.r[0], day);
        rt.r[1] = threshold;
    }
    abi.fetches(3);
    abi.retLr();
}

fn triggerCampaignDayLimitNative(normal_limit: u16, adv_limit: u16) void {
    const is_adv = mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0;
    const limit = if (is_adv) adv_limit else normal_limit;
    if (mem.readU16(types.addr.day_counter) <= limit) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
    }
}

fn triggerCampaignDayLimitAbi(comptime normal_limit: u16, comptime adv_limit: u16) void {
    abi.fetches(7);
    const is_adv = mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0;
    abi.fetches(6);
    const day = mem.readU16(types.addr.day_counter);
    const limit = if (is_adv) adv_limit else normal_limit;
    if (day <= limit) {
        abi.fetches(if (is_adv) @as(u32, 6) else 5);
        abi.setRegNz(&rt.r[0], 1);
        abi.write32(types.addr.battle_cmd_flag, 1);
        rt.r[1] = types.addr.battle_cmd_flag;
    } else {
        abi.setRegNz(&rt.r[0], day);
    }
    abi.fetches(3);
    abi.retLr();
}

/// Set `battle_cmd_flag = 1` and return `1` if `day_counter <= 4`, else `0` (`0x08037254`).
pub fn checkMissionDayLe4Native() u8 {
    return checkMissionDayReturnNative(.le, 4);
}
pub fn checkMissionDayLe4() callconv(.c) void {
    if (!abi.enter(0x08037254)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = checkMissionDayLe4Native();
        abi.retLr();
        return;
    }
    checkMissionDayReturnAbi(.le, 4);
}

/// Set `battle_cmd_flag = 1` and return `1` if `day_counter <= 10`, else `0` (`0x08037270`).
pub fn checkMissionDayLe10Native() u8 {
    return checkMissionDayReturnNative(.le, 10);
}
pub fn checkMissionDayLe10() callconv(.c) void {
    if (!abi.enter(0x08037270)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = checkMissionDayLe10Native();
        abi.retLr();
        return;
    }
    checkMissionDayReturnAbi(.le, 10);
}

/// Set `battle_cmd_flag = 1` and return `1` if `day_counter > 9`, else `0` (`0x0803728C`).
pub fn checkMissionDayGt9Native() u8 {
    return checkMissionDayReturnNative(.gt, 9);
}
pub fn checkMissionDayGt9() callconv(.c) void {
    if (!abi.enter(0x0803728C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = checkMissionDayGt9Native();
        abi.retLr();
        return;
    }
    checkMissionDayReturnAbi(.gt, 9);
}

/// Set `battle_cmd_flag = 1` if `day_counter == 2` (`0x080372A8`).
pub fn triggerMissionDayEq2Native() void {
    triggerMissionDayFlagNative(.eq, 2);
}
pub fn triggerMissionDayEq2() callconv(.c) void {
    if (!abi.enter(0x080372A8)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayEq2Native();
        abi.retLr();
        return;
    }
    triggerMissionDayFlagAbi(.eq, 2);
}

/// Set `battle_cmd_flag = 1` if `day_counter == 3` (`0x080372C0`).
pub fn triggerMissionDayEq3Native() void {
    triggerMissionDayFlagNative(.eq, 3);
}
pub fn triggerMissionDayEq3() callconv(.c) void {
    if (!abi.enter(0x080372C0)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayEq3Native();
        abi.retLr();
        return;
    }
    triggerMissionDayFlagAbi(.eq, 3);
}

/// Set `battle_cmd_flag = 1` if `day_counter <= 10` (`0x080372D8`).
pub fn triggerMissionDayLe10Native() void {
    triggerMissionDayFlagNative(.le, 10);
}
pub fn triggerMissionDayLe10() callconv(.c) void {
    if (!abi.enter(0x080372D8)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayLe10Native();
        abi.retLr();
        return;
    }
    triggerMissionDayFlagAbi(.le, 10);
}

/// Set `battle_cmd_flag = 1` if `day_counter > 9` (`0x080372F0`).
pub fn triggerMissionDayGt9Native() void {
    triggerMissionDayFlagNative(.gt, 9);
}
pub fn triggerMissionDayGt9() callconv(.c) void {
    if (!abi.enter(0x080372F0)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayGt9Native();
        abi.retLr();
        return;
    }
    triggerMissionDayFlagAbi(.gt, 9);
}

/// Set `battle_cmd_flag = 1` if `day_counter <= 8` (`0x08037A2C`).
pub fn triggerMissionDayLe8Native() void {
    triggerMissionDayFlagNative(.le, 8);
}
pub fn triggerMissionDayLe8() callconv(.c) void {
    if (!abi.enter(0x08037A2C)) return;
    if (comptime hal.config.is_native) {
        triggerMissionDayLe8Native();
        abi.retLr();
        return;
    }
    triggerMissionDayFlagAbi(.le, 8);
}

/// Set `battle_cmd_flag = 1` if `day_counter <= 10` (or `<= 14` in Advance Campaign) (`0x08037A8C`).
pub fn triggerCampaignDayLimit10or14Native() void {
    triggerCampaignDayLimitNative(10, 14);
}
pub fn triggerCampaignDayLimit10or14() callconv(.c) void {
    if (!abi.enter(0x08037A8C)) return;
    if (comptime hal.config.is_native) {
        triggerCampaignDayLimit10or14Native();
        abi.retLr();
        return;
    }
    triggerCampaignDayLimitAbi(10, 14);
}

/// Set `battle_cmd_flag = 1` if `day_counter <= 12` (or `<= 16` in Advance Campaign) (`0x08037B0C`).
pub fn triggerCampaignDayLimit12or16Native() void {
    triggerCampaignDayLimitNative(12, 16);
}
pub fn triggerCampaignDayLimit12or16() callconv(.c) void {
    if (!abi.enter(0x08037B0C)) return;
    if (comptime hal.config.is_native) {
        triggerCampaignDayLimit12or16Native();
        abi.retLr();
        return;
    }
    triggerCampaignDayLimitAbi(12, 16);
}

// ---------------------------------------------------------------------------
// 9I.4 (B2) — Action Command Queue & Link Lobby/Turn Flow (0x08031880..0x08032FC8)
// ---------------------------------------------------------------------------

fn syncLinkRingCursorsNative() void {
    mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
    for (0..4) |i| {
        const off: u32 = @as(u32, @intCast(i)) << 1;
        mem.writeU16(types.addr.link_recv_write_idx +% off, mem.readU16(types.addr.link_recv_read_idx +% off));
    }
}

/// Enter link battle input mode (`+4=6, +1=2`), sync ring cursors, and play SFX `0xCE` (`0x08031880`).
pub fn enterLinkBattleInputModeNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm +% 4, 0);
    mem.writeU8(tm +% 1, 0);
    _ = callAbiPreservingLr(battle.func_080305E4, 0x08031897);

    mem.writeU16(types.addr.link_sio_timer_state +% 6, 0xA);
    mem.writeU16(types.addr.link_sio_timer_state +% 0xA, 0);
    syncLinkRingCursorsNative();

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm2 +% 1, 2);
    mem.writeU16(tm2 +% 4, 6);
    _ = callAbiPreservingLr(sound.func_0803D920, 0x080318D3);
    rt.r[0] = 0xCE;
    _ = callAbiPreservingLr(low_peel_8.func_0803D8C8, 0x080318D9);
}

/// Enter link battle input mode (`0x08031880`).
pub fn enterLinkBattleInputMode() callconv(.c) void {
    if (!abi.enter(0x08031880)) return;
    if (comptime hal.config.is_native) {
        enterLinkBattleInputModeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[4]));
            rt.r[2] = abi.read8(rt.r[0] +% 0x1);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            if (!abi.call(battle.func_080305E4, 0x08031897)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = types.addr.link_sio_timer_state;
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[4]));
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        3 => {
            abi.fetches(13);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            if (!abi.call(sound.func_0803D920, 0x080318D3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xCE);
            if (!abi.call(low_peel_8.func_0803D8C8, 0x080318D9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Reset link session state and enter lobby host wait mode (`+1=1, +4=6`, timer `0x88`) (`0x080318F8`).
pub fn enterLinkLobbyHostWaitModeNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm +% 4, 0);
    mem.writeU8(tm +% 1, 0);
    state.resetLinkSessionStateNative();

    mem.writeU16(types.addr.link_sio_timer_state +% 0xA, 0x88);
    mem.writeU16(types.addr.link_sio_timer_state +% 6, 0x88);
    syncLinkRingCursorsNative();

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm2 +% 1, 1);
    mem.writeU16(tm2 +% 4, 6);
}

/// Enter link lobby host wait mode (`0x080318F8`).
pub fn enterLinkLobbyHostWaitMode() callconv(.c) void {
    if (!abi.enter(0x080318F8)) return;
    if (comptime hal.config.is_native) {
        enterLinkLobbyHostWaitModeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[2]));
            if (!abi.call(state.resetLinkSessionState, 0x0803190F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[1] = types.addr.link_sio_timer_state;
            abi.setRegNz(&rt.r[0], 0x88);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.r[2] = types.addr.turn_mode_ptr;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Reset link session state and enter lobby client wait mode (`+1=1, +4=6`, timer `0x26`) (`0x08031964`).
pub fn enterLinkLobbyClientWaitModeNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm +% 4, 0);
    mem.writeU8(tm +% 1, 0);
    state.resetLinkSessionStateNative();
    _ = callAbiPreservingLr(sound.func_0803D968, 0x0803197F);

    mem.writeU16(types.addr.link_sio_timer_state +% 0xA, 0x26);
    mem.writeU16(types.addr.link_sio_timer_state +% 6, 0x26);
    syncLinkRingCursorsNative();

    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm2 +% 1, 1);
    mem.writeU16(tm2 +% 4, 6);
}

/// Enter link lobby client wait mode (`0x08031964`).
pub fn enterLinkLobbyClientWaitMode() callconv(.c) void {
    if (!abi.enter(0x08031964)) return;
    if (comptime hal.config.is_native) {
        enterLinkLobbyClientWaitModeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 14 });
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[2]));
            if (!abi.call(state.resetLinkSessionState, 0x0803197B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(sound.func_0803D968, 0x0803197F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(13);
            rt.r[1] = types.addr.link_sio_timer_state;
            abi.setRegNz(&rt.r[0], 0x26);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Enter link resume sync mode (`+1=3`), send `0x7FFF` sync word, and clear `link_ring_buf+0x212` (`0x080319D4`).
pub fn enterLinkResumeSyncModeNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 1, 3);
    _ = callAbiPreservingLr(battle.func_080305E4, 0x080319EF);

    mem.writeU16(types.addr.link_sio_timer_state +% 6, 0xA);
    mem.writeU16(types.addr.link_sio_timer_state +% 0xA, 0);
    _ = state.sendLinkSyncWordValueNative(0x7FFF, 1);

    syncLinkRingCursorsNative();
    mem.writeU16(mem.readU32(types.addr.link_ring_buf_ptr) +% 0x212, 0);
}

/// Enter link resume sync mode (`0x080319D4`).
pub fn enterLinkResumeSyncMode() callconv(.c) void {
    if (!abi.enter(0x080319D4)) return;
    if (comptime hal.config.is_native) {
        enterLinkResumeSyncModeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            rt.r[1] = 0x7FFF;
            rt.r[0] = rt.r[13];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            if (!abi.call(battle.func_080305E4, 0x080319EF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = types.addr.link_sio_timer_state;
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[4]));
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(state.sendLinkSyncWord, 0x080319FF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(types.addr.link_ring_buf_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x212, true);
            _ = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Exit link mode (`+1=0`), send `0x7FFF`, sync cursors, and clear ack/ready/link flags (`0x08031A58`).
pub fn exitLinkModeAndClearFlagsNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 1, 0);
    _ = state.sendLinkSyncWordValueNative(0x7FFF, 1);
    syncLinkRingCursorsNative();
    mem.writeU8(0x0300_4448, 0);
    mem.writeU8(types.addr.link_player_ready_mask, 0);
    mem.writeU8(types.addr.link_player_ack_mask, 0);
}

/// Exit link mode and clear flags (`0x08031A58`).
pub fn exitLinkModeAndClearFlags() callconv(.c) void {
    if (!abi.enter(0x08031A58)) return;
    if (comptime hal.config.is_native) {
        exitLinkModeAndClearFlagsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            rt.r[1] = 0x7FFF;
            rt.r[0] = rt.r[13];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(state.sendLinkSyncWord, 0x08031A75)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = types.addr.link_recv_read_idx;
            rt.r[2] = types.addr.link_recv_write_idx;
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            rt.r[3] = types.addr.link_player_ack_mask;
            rt.r[2] = types.addr.link_player_ready_mask;
            rt.r[1] = 0x0300_4448;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Pop local TX action command packet if head (`+0x1AAC`) has tag `0x3F`; writes payload len to `out_len_ptr` (`0x08031AD0`).
pub fn popLocalActionCommandPacketNative(out_len_ptr: u32) u32 {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const idx = mem.readU8(tm +% 0x1AAC);
    const entry = tm +% 0x12C +% (@as(u32, idx) *% 136);
    if (mem.readU8(entry) != 0x3F) return 0;
    mem.writeU32(out_len_ptr, mem.readU16(entry +% 4));
    return entry;
}

/// Pop local action command packet (`0x08031AD0`).
pub fn popLocalActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031AD0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = popLocalActionCommandPacketNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(19);
    const out_len_ptr = rt.r[0];
    const res = popLocalActionCommandPacketNative(out_len_ptr);
    if (res == 0) {
        abi.fetches(8);
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(26);
        abi.setRegNz(&rt.r[0], res);
    }
    abi.retLr();
}

/// Enqueue remote RX action command packet into `turn_mode_ptr+0x122C` (`+0x1AAF` mod 16) (`0x08031B28`).
pub fn enqueueRemoteActionCommandPacketNative(pkt_ptr: u32) void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const idx = mem.readU8(tm +% 0x1AAF);
    const entry = tm +% 0x122C +% (@as(u32, idx) *% 136);
    mem.writeU8(entry, mem.readU8(pkt_ptr));
    mem.writeU8(entry +% 1, mem.readU8(pkt_ptr +% 1));
    mem.writeU16(entry +% 2, mem.readU16(pkt_ptr +% 2));
    const len = mem.readU16(pkt_ptr +% 4);
    mem.writeU16(entry +% 4, len);
    var i: u32 = 0;
    while (i < len) : (i += 1) {
        mem.writeU8(entry +% 6 +% i, mem.readU8(pkt_ptr +% 6 +% i));
    }
    mem.writeU8(tm +% 0x1AAF, (idx +% 1) & 0xF);
}

/// Enqueue remote action command packet (`0x08031B28`).
pub fn enqueueRemoteActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031B28)) return;
    if (comptime hal.config.is_native) {
        enqueueRemoteActionCommandPacketNative(rt.r[0]);
        abi.retLr();
        return;
    }
    const pkt_ptr = rt.r[0];
    const len = mem.readU16(pkt_ptr +% 4);
    abi.fetches(28);
    if (len > 0) {
        abi.fetches(4 +% @as(u32, len) *% 10);
    }
    enqueueRemoteActionCommandPacketNative(pkt_ptr);
    abi.fetches(19);
    abi.retLr();
}

fn enqueueLocalActionCommandPacketSizedNative(payload_ptr: u32, comptime payload_len: u16) void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const idx = mem.readU8(tm +% 0x1AAD);
    const entry = tm +% 0x12C +% (@as(u32, idx) *% 136);
    mem.writeU8(entry, 0x3F);
    mem.writeU8(entry +% 1, mem.readU8(tm +% 6));
    const seq = mem.readU16(tm +% 0x20);
    mem.writeU16(entry +% 2, seq);
    mem.writeU16(entry +% 4, payload_len);
    mem.writeU16(tm +% 0x20, seq +% 1);
    for (0..payload_len) |i| {
        mem.writeU8(entry +% 6 +% @as(u32, @intCast(i)), mem.readU8(payload_ptr +% @as(u32, @intCast(i))));
    }
    mem.writeU8(tm +% 0x1AAD, (idx +% 1) & 0x1F);
}

/// Enqueue a 20-byte `0x3F` local action command packet into `turn_mode_ptr+0x12C` (`0x08031BA0`).
pub fn enqueueLocalActionCommandPacketNative(payload_ptr: u32) void {
    enqueueLocalActionCommandPacketSizedNative(payload_ptr, 0x14);
}

/// Enqueue 20-byte local action command packet (`0x08031BA0`).
pub fn enqueueLocalActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031BA0)) return;
    if (comptime hal.config.is_native) {
        enqueueLocalActionCommandPacketNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(33 +% 20 * 11 +% 19);
    enqueueLocalActionCommandPacketNative(rt.r[0]);
    abi.retLr();
}

/// Enqueue a 128-byte `0x3F` extended local action command packet into `turn_mode_ptr+0x12C` (`0x08031C1C`).
pub fn enqueueExtendedActionCommandPacketNative(payload_ptr: u32) void {
    enqueueLocalActionCommandPacketSizedNative(payload_ptr, 0x80);
}

/// Enqueue 128-byte extended local action command packet (`0x08031C1C`).
pub fn enqueueExtendedActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031C1C)) return;
    if (comptime hal.config.is_native) {
        enqueueExtendedActionCommandPacketNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(33 +% 128 * 11 +% 19);
    enqueueExtendedActionCommandPacketNative(rt.r[0]);
    abi.retLr();
}

fn dequeueRemoteActionCommandPacketSizedNative(out_buf: u32, comptime payload_len: usize) i32 {
    while (true) {
        const tm = mem.readU32(types.addr.turn_mode_ptr);
        const rx_idx = mem.readU8(tm +% 0x1AAE);
        const entry = tm +% 0x122C +% (@as(u32, rx_idx) *% 136);
        if (mem.readU8(entry) != 0x3F) return -1;

        const sender = mem.readU8(entry +% 1);
        const local_slot: i8 = @bitCast(mem.readU8(tm +% 6));
        if (@as(i32, sender) == @as(i32, local_slot)) return -1;

        const expected_seq = mem.readU16(tm +% 0x24 +% (@as(u32, sender) << 1));
        const pkt_seq = mem.readU16(entry +% 2);
        if (pkt_seq != expected_seq) {
            mem.writeU8(types.addr.link_pkt_scratch_buf, 0x3E);
            mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm +% 6));
            mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, expected_seq);
            _ = state.enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
            mem.writeU8(entry, 0);
            const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
            mem.writeU8(tm_cur +% 0x1AAE, (mem.readU8(tm_cur +% 0x1AAE) +% 1) & 0xF);
            continue;
        }

        for (0..payload_len) |i| {
            mem.writeU8(out_buf +% @as(u32, @intCast(i)), mem.readU8(entry +% 6 +% @as(u32, @intCast(i))));
        }
        mem.writeU8(entry, 0);
        const tm_done = mem.readU32(types.addr.turn_mode_ptr);
        const seq_addr = tm_done +% 0x24 +% (@as(u32, sender) << 1);
        mem.writeU16(seq_addr, mem.readU16(seq_addr) +% 1);
        mem.writeU8(tm_done +% 0x1AAE, (mem.readU8(tm_done +% 0x1AAE) +% 1) & 0xF);
        return @intCast(sender);
    }
}

/// Dequeue 20-byte remote action command packet matching expected sequence; sends `0x3E` ack on mismatch (`0x08031C98`).
pub fn dequeueRemoteActionCommandPacketNative(out_buf: u32) i32 {
    return dequeueRemoteActionCommandPacketSizedNative(out_buf, 0x14);
}

/// Dequeue 20-byte remote action command packet (`0x08031C98`).
pub fn dequeueRemoteActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031C98)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(dequeueRemoteActionCommandPacketNative(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{7});
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.r[7] = 0x1AAE;
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = 0x122C;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1);
            rt.r[0] = abi.read8(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        6 => {
            abi.fetches(16);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.setRegNz(&rt.r[1], 0x3E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x6);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            rt.r[3] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x4);
            if (!abi.call(state.enqueueLinkSendPacket, 0x08031D09)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x6, true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(17);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        9 => {
            abi.fetches(12);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x13, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 9;
            continue :blk 10;
        },
        10 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            _ = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = 0x1AAE;
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            _ = abi.read8(rt.r[3] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Dequeue 128-byte extended remote action command packet matching expected sequence (`0x08031D84`).
pub fn dequeueExtendedRemoteActionCommandPacketNative(out_buf: u32) i32 {
    return dequeueRemoteActionCommandPacketSizedNative(out_buf, 0x80);
}

/// Dequeue 128-byte extended remote action command packet (`0x08031D84`).
pub fn dequeueExtendedRemoteActionCommandPacket() callconv(.c) void {
    if (!abi.enter(0x08031D84)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(dequeueExtendedRemoteActionCommandPacketNative(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{7});
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(17);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.r[6] = 0x1AAE;
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = 0x122C;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x3F, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x1);
            rt.r[0] = abi.read8(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        6 => {
            abi.fetches(16);
            rt.r[0] = types.addr.link_pkt_scratch_buf;
            abi.setRegNz(&rt.r[1], 0x3E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x6);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            rt.r[3] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x4);
            if (!abi.call(state.enqueueLinkSendPacket, 0x08031DF5)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 9;
        },
        8 => {
            abi.fetches(17);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x6, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(12);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 10;
            continue :blk 11;
        },
        11 => {
            abi.fetches(27);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.r[3] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            _ = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = 0x1AAE;
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            _ = abi.read8(rt.r[3] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Poll link slot validity; if connected, transition to phase `5`, set `battle_ui_state+0x32=1`, send sync, and clear proc (`0x08031EE8`).
pub fn stepLinkAbortCheckProcNative() void {
    if (!pollLinkSlotValidityNative()) return;
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 0x1E, 0);
    mem.writeU16(tm +% 4, 5);
    mem.writeU8(types.addr.battle_ui_state +% 0x32, 1);
    _ = state.sendLinkSyncWordNative(types.addr.frame_gate_mask, 1);
    rt.r[0] = mem.readU8(types.addr.active_proc_idx);
    _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08031F25);
}

/// Step link abort check proc (`0x08031EE8`).
pub fn stepLinkAbortCheckProc() callconv(.c) void {
    if (!abi.enter(0x08031EE8)) return;
    if (comptime hal.config.is_native) {
        stepLinkAbortCheckProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(pollLinkSlotValidity, 0x08031EEF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(21);
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = types.addr.frame_gate_mask;
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(state.sendLinkSyncWord, 0x08031F1D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(types.addr.active_proc_idx);
            if (!proc.clearProcSlotCall(0x08031F25)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Step SIO transfer, store slot into `turn_mode_ptr[+6]`, and return `true` if slot != `-1` (`0x08031F38`).
pub fn pollLinkSlotValidityNative() bool {
    const slot = battle.stepLinkSioTransferNative();
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 6, @truncate(@as(u32, @bitCast(slot))));
    const signed_slot: i8 = @bitCast(mem.readU8(tm +% 6));
    return signed_slot != -1;
}

/// Poll link slot validity (`0x08031F38`).
pub fn pollLinkSlotValidity() callconv(.c) void {
    if (!abi.enter(0x08031F38)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(pollLinkSlotValidityNative());
        abi.retLr();
        return;
    }
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(battle.stepLinkSioTransfer, 0x08031F3F)) return;
    abi.fetches(14);
    const tm = abi.read32(types.addr.turn_mode_ptr);
    _ = abi.read8(tm +% 6);
    abi.write8(tm +% 6, @truncate(rt.r[0]));
    const slot_s: i8 = @bitCast(abi.read8(tm +% 6));
    const ok: u32 = if (slot_s == -1) 0 else 1;
    abi.fetches(if (slot_s == -1) @as(u32, 3) else 4);
    abi.setRegNz(&rt.r[0], ok);
    abi.fetches(4);
    popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

/// Every 16 ticks of `turn_mode_ptr[+0x1E]`, send 26-byte `0x2C` result summary packet (`0x08031FA0`).
pub fn sendLinkResultSummaryPacketNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const cnt = mem.readU8(tm +% 0x1E);
    if (cnt <= 0xF) {
        mem.writeU8(tm +% 0x1E, cnt +% 1);
        return;
    }
    const pkt = types.addr.link_result_pkt_buf;
    for (0..0xC) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(pkt +% 6 +% off, mem.readU8(types.addr.result_summary_buf +% off));
    }
    mem.writeU8(pkt, 0x2C);
    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(pkt +% 1, mem.readU8(tm2 +% 6));
    mem.writeU16(pkt +% 2, mem.readU8(tm2));
    _ = state.enqueueLinkSendPacketNative(pkt, 0x1A);
    mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0x1E, 0);
}

/// Send link result summary packet (`0x08031FA0`).
pub fn sendLinkResultSummaryPacket() callconv(.c) void {
    if (!abi.enter(0x08031FA0)) return;
    if (comptime hal.config.is_native) {
        sendLinkResultSummaryPacketNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    const tm = abi.read32(types.addr.turn_mode_ptr);
    const cnt = abi.read8(tm +% 0x1E);
    if (cnt <= 0xF) {
        abi.fetches(7 +% 5);
        sendLinkResultSummaryPacketNative();
        abi.retLr();
        return;
    }
    abi.fetches(6 +% 12 * 9 +% 14);
    const pkt = types.addr.link_result_pkt_buf;
    for (0..0xC) |i| {
        const off: u32 = @intCast(i);
        abi.write8(pkt +% 6 +% off, abi.read8(types.addr.result_summary_buf +% off));
    }
    abi.write8(pkt, 0x2C);
    abi.write8(pkt +% 1, abi.read8(tm +% 6));
    abi.write16(pkt +% 2, abi.read8(tm));
    rt.r[0] = pkt;
    abi.setRegNz(&rt.r[1], 0x1A);
    if (!abi.call(state.enqueueLinkSendPacket, 0x08031FEB)) return;
    abi.fetches(5 +% 5);
    const tm2 = abi.read32(types.addr.turn_mode_ptr);
    _ = abi.read8(tm2 +% 0x1E);
    abi.write8(tm2 +% 0x1E, 0);
    abi.retLr();
}

/// Populate `army_alive_table[1..4]` from connected link players and mark local slot in `battle_ui_state` (`0x08032000`).
pub fn populateArmyAliveTableFromLinkNative() void {
    for (0..4) |i| {
        const idx: u32 = @intCast(i);
        const val: u8 = if (state.isLinkPlayerConnectedNative(@intCast(i))) @intCast(idx +% 3) else 0;
        mem.writeU8(types.addr.army_alive_table +% 1 +% idx, val);
    }
    const local_slot: i8 = @bitCast(mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
    const dst: u32 = @bitCast(@as(i32, @bitCast(types.addr.battle_ui_state)) +% @as(i32, local_slot) +% 0x39);
    mem.writeU8(dst, 1);
}

/// Populate `army_alive_table` from link players (`0x08032000`).
pub fn populateArmyAliveTableFromLink() callconv(.c) void {
    if (!abi.enter(0x08032000)) return;
    if (comptime hal.config.is_native) {
        populateArmyAliveTableFromLinkNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = types.addr.army_alive_table;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.isLinkPlayerConnected, 0x0803200F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x3, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Snapshot local slot (`+0x1AB4`), connected count (`+0x1AB3`), bitmask (`+0x1AB2`), and frame gate (`+0x1AB0`) (`0x08032054`).
pub fn snapshotConnectedArmiesForBattleNative() void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU8(tm +% 0x1AB4, mem.readU8(tm +% 6));
    mem.writeU8(tm +% 0x1AB3, 0);
    mem.writeU8(tm +% 0x1AB2, 0);
    for (0..4) |i| {
        if (state.isLinkPlayerConnectedNative(@intCast(i))) {
            const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
            mem.writeU8(tm_cur +% 0x1AB3, mem.readU8(tm_cur +% 0x1AB3) +% 1);
            mem.writeU8(tm_cur +% 0x1AB2, mem.readU8(tm_cur +% 0x1AB2) | @as(u8, @truncate(@as(u32, 1) << @intCast(i))));
        }
    }
    const tm_end = mem.readU32(types.addr.turn_mode_ptr);
    mem.writeU16(tm_end +% 0x1AB0, @truncate(mem.readU32(types.addr.frame_gate_mask)));
}

/// Snapshot connected armies for battle (`0x08032054`).
pub fn snapshotConnectedArmiesForBattle() callconv(.c) void {
    if (!abi.enter(0x08032054)) return;
    if (comptime hal.config.is_native) {
        snapshotConnectedArmiesForBattleNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1AB4, true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1AB3, true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1AB2, true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.isLinkPlayerConnected, 0x08032087)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1AB3, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            _ = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1AB2, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.armLsl(rt.r[1], rt.r[4] & 0xFF));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        6 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[1] = abi.read32(types.addr.frame_gate_mask);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1AB0, true);
            _ = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Handle link cancel wait proc (`link_cancel_proc_def`) and B-button cancellation (`0x08032988`).
pub fn stepLinkCancelWaitProcNative() void {
    mem.writeU16(types.addr.co_power_proc_flag_31f4, 0);
    rt.r[0] = types.addr.link_cancel_proc_def;
    _ = callAbiPreservingLr(proc.func_08013B70, 0x08032997);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) == -1) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x080329AB);
    }
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x66;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x080329BF);
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x080329CB);
    }
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    const next = switchTurnOverlayStageNative(mem.readU16(ov), 0, 2);
    mem.writeU16(mem.readU32(types.addr.map_overlay_ptr), next);
}

/// Step link cancel wait proc (`0x08032988`).
pub fn stepLinkCancelWaitProc() callconv(.c) void {
    if (!abi.enter(0x08032988)) return;
    if (comptime hal.config.is_native) {
        stepLinkCancelWaitProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = types.addr.link_cancel_proc_def;
            if (!proc.allocProcSlotCall(0x08032997)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(types.addr.ai_input_state_ptr_31b4);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(types.addr.active_proc_idx);
            if (!proc.clearProcSlotCall(0x080329AB)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x080329BF)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x080329D9)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(types.addr.active_proc_idx);
            if (!proc.clearProcSlotCall(0x080329CB)) return;
            continue :blk 5;
        },
        7 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Transition turn overlay banner sprite from `cur_stage` to `next_stage` with `param` (`0x08032B34`).
pub fn switchTurnOverlayStageNative(cur_stage: u16, next_stage: u16, param: u16) u16 {
    if (cur_stage == next_stage) return next_stage;
    _ = callAbiPreservingLr(sprite_anim.func_080124D4, 0x08032B4B);
    {
        rt.r[13] -%= 8;
        defer rt.r[13] +%= 8;
        abi.write32(rt.r[13], 2);
        abi.write32(rt.r[13] +% 4, 0xBA << 1);
        rt.r[0] = types.addr.bg2_reach_tilemap_buf;
        rt.r[1] = 3;
        rt.r[2] = 0x11;
        rt.r[3] = 0x1A;
        _ = callAbiPreservingLr(hw.func_08010C70, 0x08032B63);

        const oam_ptr = mem.readU32(types.addr.turn_banner_proc_table +% (@as(u32, next_stage) << 2));
        abi.write32(rt.r[13], 0xC0 << 6);
        abi.write32(rt.r[13] +% 4, 0x98 << 1);
        rt.r[0] = 3;
        rt.r[1] = 0x11;
        rt.r[2] = types.addr.bg2_reach_tilemap_buf;
        rt.r[3] = oam_ptr;
        _ = callAbiPreservingLr(sprite_anim.func_080123A8, 0x08032B81);
    }
    mem.writeU8(rt.r[0] +% 0x3A, @truncate(param));
    return next_stage;
}

/// Switch turn overlay stage (`0x08032B34`).
pub fn switchTurnOverlayStage() callconv(.c) void {
    if (!abi.enter(0x08032B34)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = switchTurnOverlayStageNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x08032B4B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.r[4] = types.addr.bg2_reach_tilemap_buf;
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x08032B63)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            rt.r[1] = types.addr.turn_banner_proc_table;
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_080123A8, 0x08032B81)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Main Link Lobby handshake state machine (`0x08032B98`).
pub fn stepLinkLobbyHandshakeProcNative() void {
    var stalled_cnt: u32 = 0;
    const stage_ok = (state.countConnectedLinkPlayersNative() > 1) and
        (state.buildConnectedLinkMaskFrom8Native() > 1) and
        state.areAllConnectedPlayersReadyNative() and
        (mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6) == 0);
    const next_stage: u16 = if (stage_ok) 2 else 1;
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov, switchTurnOverlayStageNative(mem.readU16(ov), next_stage, 2));

    const tm = mem.readU32(types.addr.turn_mode_ptr);
    for (0..4) |i| {
        if (mem.readU8(tm +% 0x16 +% @as(u32, @intCast(i))) > 0x3C) {
            stalled_cnt += 1;
        }
    }

    const watchdog_ok = state.tickLinkConnectionWatchdogNative();
    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    if (watchdog_ok == 0 or mem.readU8(tm2 +% 0x1A) > 0x3C or stalled_cnt != 0) {
        mem.writeU16(tm2 +% 4, 7);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08032D41);
        return;
    }

    const local_slot: i8 = @bitCast(mem.readU8(tm2 +% 6));
    const local_status = mem.readU8(@as(u32, @bitCast(@as(i32, @bitCast(tm2)) +% 0xA +% @as(i32, local_slot))));
    if (local_status == 2) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08032D41);
        return;
    }

    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x68;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08032C65);
    }

    const all_ready = state.areAllConnectedPlayersReadyNative();
    const tm3 = mem.readU32(types.addr.turn_mode_ptr);
    const cur_slot = mem.readU8(tm3 +% 6);
    if (all_ready and cur_slot == 0 and (keys & 9) != 0) {
        mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
        mem.writeU16(tm3 +% 4, 6);
        mem.writeU8(tm3 +% 0x1A, 0);
        for (0..4) |i| {
            mem.writeU8(tm3 +% 0x16 +% @as(u32, @intCast(i)), 0);
        }
        mem.writeU8(types.addr.link_recv_staging_buf, 0xFF);
        enqueueLocalActionCommandPacketNative(types.addr.link_recv_staging_buf);
        rt.r[0] = 0x71;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08032D39);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08032D41);
        return;
    }

    const dq = dequeueRemoteActionCommandPacketNative(types.addr.link_recv_staging_buf);
    if (@as(i16, @truncate(dq)) != -1) {
        const tm4 = mem.readU32(types.addr.turn_mode_ptr);
        const ls: i8 = @bitCast(mem.readU8(tm4 +% 6));
        if (state.isLinkPlayerConnectedNative(ls) and mem.readU8(types.addr.link_recv_staging_buf) == 0xFF) {
            mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
            mem.writeU16(tm4 +% 4, 6);
            mem.writeU8(tm4 +% 0x1A, 0);
            for (0..4) |i| {
                mem.writeU8(tm4 +% 0x16 +% @as(u32, @intCast(i)), 0);
            }
            mem.writeU16(mem.readU32(types.addr.map_overlay_ptr) +% 2, 2);
            rt.r[0] = 0x71;
            _ = callAbiPreservingLr(sound.func_0803D880, 0x08032D39);
            rt.r[0] = mem.readU8(types.addr.active_proc_idx);
            _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08032D41);
            return;
        }
    }
    sendLinkResultSummaryPacketNative();
}

/// Step Link Lobby handshake proc (`0x08032B98`).
pub fn stepLinkLobbyHandshakeProc() callconv(.c) void {
    if (!abi.enter(0x08032B98)) return;
    if (comptime hal.config.is_native) {
        stepLinkLobbyHandshakeProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            if (!abi.call(state.countConnectedLinkPlayers, 0x08032BA1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(state.buildConnectedLinkMaskFrom8, 0x08032BAD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x08032BEB)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 2;
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x16, true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(state.areAllConnectedPlayersReady, 0x08032BB9)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(state.tickLinkConnectionWatchdog, 0x08032C0D)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(7);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 4;
        },
        15 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 17;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[4] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1A);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 17;
            continue :blk 18;
        },
        17 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(types.addr.turn_mode_ptr);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) continue :blk 20;
            continue :blk 17;
        },
        19 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(types.addr.active_proc_idx);
            if (!proc.clearProcSlotCall(0x08032D41)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 23;
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            continue :blk 24;
        },
        22 => {
            abi.fetches(6);
            rt.r[1] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        23 => {
            abi.fetches(9);
            rt.r[5] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 26;
            continue :blk 25;
        },
        24 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        25 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08032C65)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(state.areAllConnectedPlayersReady, 0x08032C69)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 29;
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x6);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 29;
            continue :blk 30;
        },
        29 => {
            abi.fetches(6);
            rt.r[5] = types.addr.link_recv_staging_buf;
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(dequeueRemoteActionCommandPacket, 0x08032CD9)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 29;
            continue :blk 32;
        },
        31 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 34;
            continue :blk 33;
        },
        32 => {
            abi.fetches(16);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            _ = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[2] +% 0x1A);
            abi.write8(rt.r[2] +% 0x1A, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = types.addr.link_recv_staging_buf;
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 35;
        },
        33 => {
            abi.fetches(9);
            rt.r[4] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.isLinkPlayerConnected, 0x08032CF3)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(4);
            if (!abi.call(sendLinkResultSummaryPacket, 0x08032D61)) return;
            continue :blk 24;
        },
        35 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x16, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 35;
            continue :blk 37;
        },
        36 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 34;
            continue :blk 38;
        },
        37 => {
            abi.fetches(8);
            _ = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(enqueueLocalActionCommandPacket, 0x08032CBD)) return;
            continue :blk 39;
        },
        38 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) continue :blk 34;
            continue :blk 40;
        },
        39 => {
            abi.fetches(3);
            continue :blk 41;
        },
        40 => {
            abi.fetches(16);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = abi.read16(types.addr.link_send_head_idx);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[1] +% 0x1A);
            abi.write8(rt.r[1] +% 0x1A, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[5] = types.addr.map_overlay_ptr;
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 42;
        },
        41 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x71, 0x08032D39)) return;
            continue :blk 19;
        },
        42 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x16, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 42;
            continue :blk 43;
        },
        43 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 41;
        },
        else => unreachable,
    }
}

/// Pack local `save_flags` and `save_records[0..2]` into `link_lobby_save_buf` (`0x08032D68`).
pub fn packLocalSaveFlagsAndRecordsNative() void {
    const buf = types.addr.link_lobby_save_buf;
    for (0..3) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(buf +% off, mem.readU8(types.addr.save_flags +% off));
    }
    for (0..3) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(buf +% 3 +% off, mem.readU8(types.addr.save_flags +% 0x1A +% off));
    }
    for (0..0x17) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(buf +% 6 +% off, mem.readU8(types.addr.save_flags +% 3 +% off));
    }

    rt.r[13] -%= 0x34;
    defer rt.r[13] +%= 0x34;
    const tmp_name_buf = rt.r[13];

    for (0..3) |slot| {
        const s_u32: u32 = @intCast(slot);
        const slot_off = s_u32 << 5;
        rt.r[0] = s_u32;
        _ = callAbiPreservingLr(campaign.func_0803F148, 0x08032DCF);
        mem.writeU8(buf +% slot_off +% 0x35, @truncate(rt.r[0]));

        rt.r[0] = s_u32;
        rt.r[1] = tmp_name_buf;
        _ = callAbiPreservingLr(low_peel_4.func_0803F0FC, 0x08032DDF);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            for (0..0x11) |i| {
                const off: u32 = @intCast(i);
                mem.writeU8(buf +% 0x24 +% slot_off +% off, mem.readU8(tmp_name_buf +% off));
            }
        } else {
            for (0..0x11) |i| {
                const off: u32 = @intCast(i);
                mem.writeU8(buf +% 0x24 +% slot_off +% off, 0);
            }
        }
        for (0..5) |i| {
            const off: u32 = @intCast(i);
            mem.writeU8(buf +% 0x36 +% slot_off +% off, mem.readU8(types.addr.save_records +% slot_off +% 0x16 +% off));
        }
        mem.writeU8(buf +% slot_off +% 0x3B, mem.readU8(types.addr.save_records +% slot_off +% 0x1B));
        mem.writeU8(buf +% slot_off +% 0x3C, mem.readU8(types.addr.save_records +% slot_off +% 0x1C));
    }
}

/// Pack local save flags and records (`0x08032D68`).
pub fn packLocalSaveFlagsAndRecords() callconv(.c) void {
    if (!abi.enter(0x08032D68)) return;
    if (comptime hal.config.is_native) {
        packLocalSaveFlagsAndRecordsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x34;
            rt.r[7] = types.addr.link_lobby_save_buf;
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[4] = types.addr.save_flags;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x6, true);
            abi.setRegNz(&rt.r[0], 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x36);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.r[9] = rt.r[1];
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x3, true);
            rt.r[5] = types.addr.save_flags +% 0x1A;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.r[5] = types.addr.save_flags +% 0x3;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            _ = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x16, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], rt.r[6] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaign.func_0803F148, 0x08032DCF)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], rt.r[6] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x35, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[13];
            if (!abi.call(low_peel_4.func_0803F0FC, 0x08032DDF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[12] = types.addr.save_records;
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            continue :blk 12;
        },
        11 => {
            abi.fetches(10);
            rt.r[12] = types.addr.save_records;
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x10);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x10, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 12;
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 13;
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = types.addr.save_records;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x16, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[0], true);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], 0x4);
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 16;
            continue :blk 17;
        },
        17 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1B);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x3B, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[2] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 7;
            continue :blk 18;
        },
        18 => {
            abi.fetches(9);
            rt.r[13] +%= 0x34;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Reset disconnected lobby player slots, pack local save flags/records, and switch overlay stage to `3` (`0x08032E78`).
pub fn resetLinkLobbyPlayersAndStage3Native() void {
    mem.writeU8(types.addr.link_player_ack_mask, 0);
    for (0..4) |i| {
        const idx: u32 = @intCast(i);
        if (!state.isLinkPlayerConnectedNative(@intCast(i))) {
            mem.writeU8(mem.readU32(types.addr.turn_mode_ptr) +% 0xA +% idx, 0);
        }
        mem.writeU8(types.addr.link_player_ready_counts +% idx, 0);
    }
    packLocalSaveFlagsAndRecordsNative();
    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov, switchTurnOverlayStageNative(mem.readU16(ov), 3, 2));
}

/// Reset link lobby players and switch to stage 3 (`0x08032E78`).
pub fn resetLinkLobbyPlayersAndStage3() callconv(.c) void {
    if (!abi.enter(0x08032E78)) return;
    if (comptime hal.config.is_native) {
        resetLinkLobbyPlayersAndStage3Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            rt.r[1] = types.addr.link_player_ack_mask;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.isLinkPlayerConnected, 0x08032E8B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(types.addr.turn_mode_ptr);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], types.addr.link_player_ready_counts, true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(packLocalSaveFlagsAndRecords, 0x08032EB3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x08032EC1)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Set overlay submode `2`, broadcast `0x3B` every 16 frames, return `false` when all players acked (`0x08032EDC`).
pub fn syncLinkLobbyStage2HostAckNative() bool {
    mem.writeU16(mem.readU32(types.addr.map_overlay_ptr) +% 2, 2);
    if ((mem.readU32(types.addr.frame_gate_mask) & 0xF) == 0) {
        const pkt = types.addr.link_pkt_scratch_buf +% 4;
        mem.writeU8(pkt, 0x3B);
        mem.writeU8(pkt +% 1, mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
        mem.writeU16(pkt +% 2, 0);
        _ = state.enqueueLinkSendPacketNative(pkt, 0x84);
    }
    const conn = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 9);
    if (conn == mem.readU8(types.addr.link_player_ack_mask)) {
        mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
        mem.writeU8(types.addr.link_player_ready_mask, 0);
        return false;
    }
    return true;
}

/// Sync link lobby stage 2 host ack (`0x08032EDC`).
pub fn syncLinkLobbyStage2HostAck() callconv(.c) void {
    if (!abi.enter(0x08032EDC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(syncLinkLobbyStage2HostAckNative());
        abi.retLr();
        return;
    }
    abi.fetches(13);
    abi.pushLr();
    abi.write16(abi.read32(types.addr.map_overlay_ptr) +% 2, 2);
    const frame_lo = abi.read32(types.addr.frame_gate_mask) & 0xF;
    if (frame_lo == 0) {
        abi.fetches(13);
        const pkt = types.addr.link_pkt_scratch_buf +% 4;
        abi.write8(pkt, 0x3B);
        abi.write8(pkt +% 1, abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 6));
        abi.write16(pkt +% 2, 0);
        rt.r[0] = pkt;
        abi.setRegNz(&rt.r[1], 0x84);
        if (!abi.call(state.enqueueLinkSendPacket, 0x08032F09)) return;
    }
    abi.fetches(9);
    const conn = abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 9);
    const ack = abi.read8(types.addr.link_player_ack_mask);
    if (conn == ack) {
        abi.fetches(10);
        abi.write16(types.addr.link_send_tail_idx, abi.read16(types.addr.link_send_head_idx));
        abi.write8(types.addr.link_player_ready_mask, 0);
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 1);
    }
    abi.fetches(4);
    popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

/// Broadcast `0x3B` and `0x3A` packets every 16 frames, returning `false` when all players ready (`0x08032F50`).
pub fn syncLinkLobbyClientAckNative() bool {
    if ((mem.readU32(types.addr.frame_gate_mask) & 0xF) == 0) {
        const slot = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6);
        const pkt1 = types.addr.link_pkt_scratch_buf +% 4;
        mem.writeU8(pkt1, 0x3B);
        mem.writeU8(pkt1 +% 1, slot);
        mem.writeU16(pkt1 +% 2, 0);
        _ = state.enqueueLinkSendPacketNative(pkt1, 0x84);

        const pkt2 = types.addr.link_pkt_scratch_buf;
        mem.writeU8(pkt2, 0x3A);
        mem.writeU8(pkt2 +% 1, mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 6));
        mem.writeU16(pkt2 +% 2, 0);
        _ = state.enqueueLinkSendPacketNative(pkt2, 4);
    }
    const conn = mem.readU8(mem.readU32(types.addr.turn_mode_ptr) +% 9);
    if (conn == mem.readU8(types.addr.link_player_ready_mask)) {
        mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
        return false;
    }
    return true;
}

/// Sync link lobby client ack (`0x08032F50`).
pub fn syncLinkLobbyClientAck() callconv(.c) void {
    if (!abi.enter(0x08032F50)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(syncLinkLobbyClientAckNative());
        abi.retLr();
        return;
    }
    abi.fetches(9);
    pushRegs(&.{ 4, 5, 14 });
    const frame_lo = abi.read32(types.addr.frame_gate_mask) & 0xF;
    if (frame_lo == 0) {
        abi.fetches(13);
        const pkt1 = types.addr.link_pkt_scratch_buf +% 4;
        abi.write8(pkt1, 0x3B);
        abi.write8(pkt1 +% 1, abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 6));
        abi.write16(pkt1 +% 2, 0);
        rt.r[0] = pkt1;
        abi.setRegNz(&rt.r[1], 0x84);
        if (!abi.call(state.enqueueLinkSendPacket, 0x08032F75)) return;
        abi.fetches(12);
        const pkt2 = types.addr.link_pkt_scratch_buf;
        abi.write8(pkt2, 0x3A);
        abi.write8(pkt2 +% 1, abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 6));
        abi.write16(pkt2 +% 2, 0);
        rt.r[0] = pkt2;
        abi.setRegNz(&rt.r[1], 0x4);
        if (!abi.call(state.enqueueLinkSendPacket, 0x08032F89)) return;
    }
    abi.fetches(9);
    const conn = abi.read8(abi.read32(types.addr.turn_mode_ptr) +% 9);
    const rdy = abi.read8(types.addr.link_player_ready_mask);
    if (conn == rdy) {
        abi.fetches(7);
        abi.write16(types.addr.link_send_tail_idx, abi.read16(types.addr.link_send_head_idx));
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(4);
        abi.setRegNz(&rt.r[0], 1);
    }
    abi.fetches(5);
    popRegsSeq(&.{ 4, 5 });
    popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

/// Copy `link_merged_save_buf` back into `save_flags`, and copy 12x32-byte records when `turn_mode_ptr[+0] == 1` (`0x08032FC8`).
pub fn commitLinkLobbySaveFlagsAndRecordsNative() void {
    const merged = types.addr.link_merged_save_buf;
    for (0..3) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(types.addr.save_flags +% off, mem.readU8(merged +% off));
    }
    for (0..3) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(types.addr.save_flags +% 0x1A +% off, mem.readU8(merged +% 3 +% off));
    }
    for (0..0x17) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(types.addr.save_flags +% 3 +% off, mem.readU8(merged +% 6 +% off));
    }
    if (mem.readU8(mem.readU32(types.addr.turn_mode_ptr)) == 1) {
        for (0..12) |slot| {
            const slot_off: u32 = @as(u32, @intCast(slot)) << 5;
            for (0..8) |w| {
                const w_off: u32 = @as(u32, @intCast(w)) << 2;
                mem.writeU32(types.addr.save_records +% slot_off +% w_off, mem.readU32(merged +% 0x20 +% slot_off +% w_off));
            }
        }
    }
}

/// Commit merged link lobby save flags and records (`0x08032FC8`).
pub fn commitLinkLobbySaveFlagsAndRecords() callconv(.c) void {
    if (!abi.enter(0x08032FC8)) return;
    if (comptime hal.config.is_native) {
        commitLinkLobbySaveFlagsAndRecordsNative();
        abi.retLr();
        return;
    }
    abi.fetches(7 +% 3 * 9 +% 5 +% 3 * 9 +% 5 +% 23 * 9 +% 6);
    const copy_records = abi.read8(abi.read32(types.addr.turn_mode_ptr)) == 1;
    if (copy_records) {
        abi.fetches(5 +% 12 * 16);
    }
    commitLinkLobbySaveFlagsAndRecordsNative();
    abi.fetches(5);
    abi.retLr();
}

/// Set `[*(0x0828_C000)+6]=0x5678`, play SFX `0x68` on B, return `1` while `+0x212==0`, else copy send tail & return `0` (`0x080330AC`).
pub fn tickLinkLobbyReadyProcNative() u8 {
    const rb = mem.readU32(types.addr.link_ring_buf_ptr);
    _ = mem.readU16(rb +% 6);
    mem.writeU16(rb +% 6, 0x5678);
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x68;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x080330CD);
    }
    const rb2 = mem.readU32(types.addr.link_ring_buf_ptr);
    if (mem.readU16(rb2 +% 0x212) == 0) return 1;
    mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
    mem.writeU16(rb2 +% 0x212, 0);
    return 0;
}

/// Tick link lobby ready proc (`0x080330AC`).
pub fn tickLinkLobbyReadyProc() callconv(.c) void {
    if (!abi.enter(0x080330AC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = tickLinkLobbyReadyProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.link_ring_buf_ptr;
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], 0x5678);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = 0x212;
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x080330CD)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = types.addr.link_send_tail_idx;
            rt.r[0] = types.addr.link_send_head_idx;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            _ = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Count active non-`0xFF` save slots per connected player `0..3` into `link_player_ready_counts`; set `co_power_proc_flag_31f4=1` if `0` (`0x08033510`).
pub fn countReadyLinkPlayersProcNative() void {
    var total_ready: i32 = 0;
    for (0..4) |p| {
        const p_i8: i8 = @intCast(p);
        if (!state.isLinkPlayerConnectedNative(p_i8)) continue;
        const p_u32: u32 = @intCast(p);
        var slot_ptr = types.addr.link_merged_save_buf +% (p_u32 *% 96) +% 0x35;
        const cnt_ptr = types.addr.link_player_ready_counts +% p_u32;
        for (0..3) |_| {
            if (mem.readU8(slot_ptr) != 0xFF) {
                total_ready += 1;
                mem.writeU8(cnt_ptr, mem.readU8(cnt_ptr) +% 1);
            }
            slot_ptr +%= 0x20;
        }
    }
    if (total_ready == 0) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
    }
}

/// Count ready link players proc (`0x08033510`).
pub fn countReadyLinkPlayersProc() callconv(.c) void {
    if (!abi.enter(0x08033510)) return;
    if (comptime hal.config.is_native) {
        countReadyLinkPlayersProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.isLinkPlayerConnected, 0x0803351F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[2] = types.addr.link_merged_save_buf;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = types.addr.link_player_ready_counts;
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x35, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) continue :blk 10;
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            _ = abi.read8(rt.r[3] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x2, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Reset link turn session when `turn_mode_ptr->+4 == 7`, reset `reg_rcnt = 0x8000`, set `co_power_proc_flag_31f4 = 1` (`0x0803365C`).
pub fn resetLinkTurnSessionIfState7ProcNative() void {
    const tm_ptr = types.addr.turn_mode_ptr;
    const tm0 = mem.readU32(tm_ptr);
    if (mem.readU16(tm0 +% 4) != 7) return;
    mem.writeU8(tm0 +% 1, 0);
    const tm1 = mem.readU32(tm_ptr);
    mem.writeU16(tm1 +% 4, 0);
    mem.writeU8(tm1 +% 6, 0xFF);
    mem.writeU8(mem.readU32(tm_ptr) +% 7, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 8, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 9, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 0x1C, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 0x1D, 0);
    mem.writeU8(mem.readU32(tm_ptr) +% 0x1E, 0);
    _ = callAbiPreservingLr(battle.func_080305E4, 0x080336A5);
    state.resetLinkSessionStateNative();
    state.initLinkSessionAfterHandshakeNative();
    mem.writeU16(types.addr.reg_rcnt, 0x8000);
    mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
}

/// Reset link turn session if state 7 (`0x0803365C`).
pub fn resetLinkTurnSessionIfState7Proc() callconv(.c) void {
    if (!abi.enter(0x0803365C)) return;
    if (comptime hal.config.is_native) {
        resetLinkTurnSessionIfState7ProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[3] = types.addr.turn_mode_ptr;
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(32);
            _ = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            _ = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x7);
            abi.write8(rt.r[0] +% 0x7, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x8);
            abi.write8(rt.r[0] +% 0x8, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x9);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x1C);
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x1D);
            abi.write8(rt.r[0] +% 0x1D, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x1E);
            abi.write8(rt.r[0] +% 0x1E, @truncate(rt.r[2]));
            if (!abi.call(battle.func_080305E4, 0x080336A5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(state.resetLinkSessionState, 0x080336A9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(state.initLinkSessionAfterHandshake, 0x080336AD)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[1] = types.addr.reg_rcnt;
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Open link disconnect prompt `(10,5,12,10)`, advance stage, and clear proc if status==2 (`0x080336CC`).
pub fn openLinkDisconnectPromptProcNative() void {
    rt.r[13] -%= 8;
    defer rt.r[13] +%= 8;

    abi.write32(rt.r[13], 0xA);
    abi.write32(rt.r[13] +% 4, 0x33F);
    rt.r[0] = types.addr.bg_overlay_tilemap_buf;
    rt.r[1] = 0xA;
    rt.r[2] = 5;
    rt.r[3] = 0xC;
    _ = callAbiPreservingLr(hw.func_08010C70, 0x080336E5);

    const tm_ptr = types.addr.turn_mode_ptr;
    const msg_idx: i32 = ((@as(i32, mem.readI8(mem.readU32(tm_ptr) +% 7)) << 17) +% (0x80 << 10)) >> 16;
    rt.r[0] = 0xA;
    rt.r[1] = 5;
    rt.r[2] = 0xC;
    rt.r[3] = @bitCast(msg_idx);
    _ = callAbiPreservingLr(low_peel_10.func_080197D8, 0x08033701);

    rt.r[0] = 0;
    _ = callAbiPreservingLr(func_08032240, 0x08033707);

    const ov = mem.readU32(types.addr.map_overlay_ptr);
    mem.writeU16(ov, switchTurnOverlayStageNative(mem.readU16(ov), 4, 2));
    mem.writeU16(ov +% 2, 1);

    const tm = mem.readU32(tm_ptr);
    const slot: i32 = mem.readI8(tm +% 6);
    if (mem.readU8(tm +% 0xA +% @as(u32, @bitCast(slot))) == 2) {
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x0803373B);
    }
}

/// Open link disconnect prompt proc (`0x080336CC`).
pub fn openLinkDisconnectPromptProc() callconv(.c) void {
    if (!abi.enter(0x080336CC)) return;
    if (comptime hal.config.is_native) {
        openLinkDisconnectPromptProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = types.addr.bg_overlay_tilemap_buf;
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = 0x33F;
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.setRegNz(&rt.r[2], 0x5);
            abi.setRegNz(&rt.r[3], 0xC);
            if (!hw.fillTileRectCall(0x080336E5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[5] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[3] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 7));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 10);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[0], 0xA);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.setRegNz(&rt.r[2], 0xC);
            if (!abi.call(low_peel_10.func_080197D8, 0x08033701)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_08032240, 0x08033707)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x08033715)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x1);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xA, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 5;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = types.addr.co_power_proc_flag_31f4;
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803373B)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Handle link select input (B plays `0x68`; A/Start writes `+9 = u8(+4)`, plays `0x71`, clears proc) (`0x0803375C`).
pub fn handleLinkSelectInputProcNative() void {
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        rt.r[0] = 0x68;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08033773);
    }
    if ((keys & 9) != 0) {
        const ov = mem.readU32(types.addr.map_overlay_ptr);
        mem.writeU8(ov +% 9, @truncate(mem.readU16(ov +% 4)));
        rt.r[0] = 0x71;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x0803378D);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08033795);
    }
}

/// Handle link select input proc (`0x0803375C`).
pub fn handleLinkSelectInputProc() callconv(.c) void {
    if (!abi.enter(0x0803375C)) return;
    if (comptime hal.config.is_native) {
        handleLinkSelectInputProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08033773)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            if (!sound.playSfxCall(0x71, 0x0803378D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08033795)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Step Up/Down over active slots in `link_player_ready_counts`, play `0x67`, and toggle `+0xA` parity (`0x080337A8`).
pub fn stepLinkLobbySlotCursorNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    const orig_slot: u16 = mem.readU16(mem.readU32(ov_ptr) +% 4);
    var slot: i16 = @bitCast(orig_slot);
    const max_cnt: i16 = state.countConnectedLinkPlayersNative();
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 0x40) != 0) {
        while (true) {
            slot -%= 1;
            if (slot < 0) slot = max_cnt;
            if (mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @bitCast(@as(i32, slot)))) != 0) break;
        }
    }
    if ((keys & 0x80) != 0) {
        while (true) {
            slot +%= 1;
            if (slot >= max_cnt) slot = 0;
            if (mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @bitCast(@as(i32, slot)))) != 0) break;
        }
    }
    const ov = mem.readU32(ov_ptr);
    const prev_slot = mem.readU16(ov +% 4);
    mem.writeU16(ov +% 6, prev_slot);
    const new_slot: u16 = @bitCast(slot);
    mem.writeU16(ov +% 4, new_slot);
    if (new_slot != prev_slot) {
        rt.r[0] = 0x67;
        _ = callAbiPreservingLr(sound.func_0803D880, 0x08033833);
    }
    const ov2 = mem.readU32(ov_ptr);
    if (mem.readU16(ov2 +% 4) != mem.readU16(ov2 +% 6)) {
        mem.writeU16(ov2 +% 0xA, (mem.readU16(ov2 +% 0xA) +% 1) & 1);
    }
}

/// Step link lobby slot cursor (`0x080337A8`).
pub fn stepLinkLobbySlotCursor() callconv(.c) void {
    if (!abi.enter(0x080337A8)) return;
    if (comptime hal.config.is_native) {
        stepLinkLobbySlotCursorNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read16(rt.r[0] +% 0x4);
            if (!abi.call(state.countConnectedLinkPlayers, 0x080337B5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[6] = types.addr.map_overlay_ptr;
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 8));
            rt.r[2] = types.addr.link_player_ready_counts;
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 24));
            rt.r[5] = types.addr.link_player_ready_counts;
            continue :blk 7;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[1]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            rt.r[4] = 0xFFFF0000;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 11;
            continue :blk 10;
        },
        7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 13;
            continue :blk 12;
        },
        8 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08033833)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = abi.read16(rt.r[2] +% 0x4);
            rt.r[0] = abi.read16(rt.r[2] +% 0x6);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 2;
        },
        12 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 5;
        },
        14 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[2] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Zero `map_overlay_ptr->+0xA` and select lowest active connected slot `3..0` into `+4`/`+6` (`0x08033878`).
pub fn initLinkLobbySlotSelectionProcNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    mem.writeU16(mem.readU32(ov_ptr) +% 0xA, 0);
    var s: i32 = 3;
    while (s >= 0) : (s -= 1) {
        if (!state.isLinkPlayerConnectedNative(@intCast(s))) continue;
        if (mem.readU8(types.addr.link_player_ready_counts +% @as(u32, @intCast(s))) == 0) continue;
        const ov = mem.readU32(ov_ptr);
        mem.writeU16(ov +% 6, @intCast(s));
        mem.writeU16(ov +% 4, @intCast(s));
    }
}

/// Init link lobby slot selection proc (`0x08033878`).
pub fn initLinkLobbySlotSelectionProc() callconv(.c) void {
    if (!abi.enter(0x08033878)) return;
    if (comptime hal.config.is_native) {
        initLinkLobbySlotSelectionProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(state.isLinkPlayerConnected, 0x0803388D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = types.addr.link_player_ready_counts;
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write16(rt.r[0] +% 0x6, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[4]));
            continue :blk 4;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Update `map_overlay_ptr->+0` to stage `6` (if `+9 == turn_mode+6`) or `7` (`0x08033A28`).
pub fn updateLinkConfirmStateProcNative() void {
    const ov_ptr = types.addr.map_overlay_ptr;
    const ov = mem.readU32(ov_ptr);
    const ov_slot: u32 = mem.readU8(ov +% 9);
    const tm_slot: u32 = @bitCast(@as(i32, mem.readI8(mem.readU32(types.addr.turn_mode_ptr) +% 6)));
    const next_stage: u16 = if (ov_slot == tm_slot) 6 else 7;
    const ret = switchTurnOverlayStageNative(mem.readU16(ov), next_stage, 2);
    mem.writeU16(mem.readU32(ov_ptr), ret);
}

/// Update link confirm state proc (`0x08033A28`).
pub fn updateLinkConfirmStateProc() callconv(.c) void {
    if (!abi.enter(0x08033A28)) return;
    if (comptime hal.config.is_native) {
        updateLinkConfirmStateProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[2] +% 0x9);
            rt.r[0] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x6);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(switchTurnOverlayStage, 0x08033A57)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// 3-stage link-transfer / multiboot handoff proc (`+0x1E == 0/1/2`) (`0x08034184`).
pub fn stepLinkTransferResultProcNative(proc_ptr: u32) void {
    const sio = types.addr.multiboot_sio_state;
    const tm_ptr = types.addr.turn_mode_ptr;
    const ov_ptr = types.addr.map_overlay_ptr;

    if (mem.readI16(proc_ptr +% 0x1E) == 0) {
        for (1..4) |slot| {
            const tm = mem.readU32(tm_ptr);
            const s_u32: u32 = @intCast(slot);
            const s_sh: u5 = @intCast(slot);
            const bit1d = (@as(i32, mem.readI8(sio +% 0x1D)) >> s_sh) & 1;
            if (bit1d == 0) {
                mem.writeU8(tm +% 0xA +% s_u32, 0);
            } else if (((@as(i32, mem.readI8(sio +% 0x1E)) >> s_sh) & 1) == 0) {
                mem.writeU8(tm +% 0xA +% s_u32, 1);
            } else {
                mem.writeU8(tm +% 0xA +% s_u32, 3);
            }
        }
        const tm = mem.readU32(tm_ptr);
        const mask1e = mem.readU8(sio +% 0x1E);
        mem.writeU8(tm +% 9, mask1e);
        if ((mask1e & 0xE) == 0) {
            const ov = mem.readU32(ov_ptr);
            const next_st = switchTurnOverlayStageNative(mem.readU16(ov), 0, 0);
            mem.writeU16(mem.readU32(ov_ptr), next_st);
        } else {
            const s18 = mem.readU8(sio +% 0x18);
            const target: u16 = if (s18 == 0) 2 else if (s18 == 0xD1) 0xE else 0;
            const ov = mem.readU32(ov_ptr);
            const next_st = switchTurnOverlayStageNative(mem.readU16(ov), target, 0);
            mem.writeU16(mem.readU32(ov_ptr), next_st);
            if (mem.readU8(sio +% 0x18) > 0xDF) {
                const ov2 = mem.readU32(ov_ptr);
                const next_st2 = switchTurnOverlayStageNative(mem.readU16(ov2), 0xE, 0);
                mem.writeU16(mem.readU32(ov_ptr), next_st2);
            }
        }
        if (mem.readI16(proc_ptr +% 0x1E) == 0) {
            const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
            if ((keys & 2) != 0) {
                _ = callAbiPreservingLr(sound.func_0803D784, 0x08034285);
                mem.writeU16(types.addr.co_power_proc_flag_31f4, 1);
                rt.r[0] = mem.readU8(types.addr.active_proc_idx);
                _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x08034293);
            }
        }
    }

    if (mem.readI16(proc_ptr +% 0x1E) == 1) {
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        abi.write32(rt.r[13], 1);
        rt.r[0] = sio;
        rt.r[1] = mem.readU32(types.addr.multiboot_send_start_ptr) +% 0xC0;
        rt.r[2] = mem.readU32(types.addr.multiboot_send_end_ptr) -% 0xC0;
        rt.r[3] = 4;
        _ = callAbiPreservingLr(low_peel_13.func_08069FB4, 0x080342B3);
        mem.writeU16(proc_ptr +% 0x1E, 2);
    }

    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 9) != 0 and mem.readI16(proc_ptr +% 0x1E) == 0 and mem.readU8(sio +% 0x18) == 0 and mem.readU8(sio +% 0x1E) != 0) {
        rt.r[13] -%= 8;
        defer rt.r[13] +%= 8;
        const bg2 = types.addr.bg2_reach_tilemap_buf;
        abi.write32(rt.r[13], 2);
        abi.write32(rt.r[13] +% 4, 0xBA << 1);
        rt.r[0] = bg2;
        rt.r[1] = 3;
        rt.r[2] = 0x11;
        rt.r[3] = 0x1A;
        _ = callAbiPreservingLr(hw.func_08010C70, 0x080342F7);
        _ = callAbiPreservingLr(sprite_anim.func_080124D4, 0x080342FB);

        abi.write32(rt.r[13], 0xC0 << 6);
        abi.write32(rt.r[13] +% 4, 0x98 << 1);
        rt.r[0] = 3;
        rt.r[1] = 0x11;
        rt.r[2] = bg2;
        rt.r[3] = mem.readU32(types.addr.turn_banner_proc_table +% 0x38);
        _ = callAbiPreservingLr(sprite_anim.func_080122D8, 0x08034315);
        mem.writeU16(proc_ptr +% 0x1E, 1);
    }

    if (mem.readU16(proc_ptr +% 0x1E) != 1) {
        rt.r[0] = sio;
        _ = callAbiPreservingLr(low_peel_18.func_08069B58, 0x08034329);
    }
    rt.r[0] = sio;
    _ = callAbiPreservingLr(low_peel_2.func_0806A078, 0x0803432F);
    if (rt.r[0] != 0) {
        mem.writeU16(types.addr.reg_ime, 0);
        mem.writeU16(types.addr.reg_if, 0xFFFF);
        mem.writeU16(types.addr.reg_dispcnt, 0x80);
        rt.r[13] -%= 4;
        defer rt.r[13] +%= 4;
        const zero_tmp = rt.r[13];
        mem.writeU32(zero_tmp, 0);
        const dma3 = types.addr.reg_dma3_sad;
        mem.writeU32(dma3, zero_tmp);
        mem.writeU32(dma3 +% 4, 0x0200_0000);
        mem.writeU32(dma3 +% 8, 0x8501_0000);
        _ = mem.readU32(dma3 +% 8);
        mem.writeU32(zero_tmp, 0);
        mem.writeU32(dma3, zero_tmp);
        mem.writeU32(dma3 +% 4, 0x0600_0000);
        mem.writeU32(dma3 +% 8, 0x8500_6000);
        _ = mem.readU32(dma3 +% 8);
        const payload_start = types.addr.multiboot_payload_start;
        mem.writeU32(dma3, payload_start);
        mem.writeU32(dma3 +% 4, 0x0200_0000);
        var diff: i32 = @bitCast(types.addr.multiboot_payload_end -% payload_start);
        if (diff < 0) diff +%= 3;
        const words: u32 = @bitCast(diff >> 2);
        mem.writeU32(dma3 +% 8, words | 0x8400_0000);
        _ = mem.readU32(dma3 +% 8);
        rt.r[0] = types.addr.multiboot_loader_stub_rom;
        rt.r[1] = types.addr.multiboot_loader_ewram_dst;
        _ = callAbiPreservingLr(low_peel_3.func_0800FE24, 0x08034397);
        rt.r[4] = types.addr.multiboot_loader_ewram_dst;
        _ = callAbiPreservingLr(tail_low.func_0807B45C, 0x0803439B);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x080343A3);
    }
}

/// Step link transfer result proc (`0x08034184`).
pub fn stepLinkTransferResultProc() callconv(.c) void {
    if (!abi.enter(0x08034184)) return;
    if (comptime hal.config.is_native) {
        stepLinkTransferResultProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{7});
            rt.r[13] -%= 0xC;
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[7] = types.addr.multiboot_sio_state;
            rt.r[2] = types.addr.turn_mode_ptr;
            rt.r[12] = rt.r[2];
            rt.r[6] = types.addr.map_overlay_ptr;
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[4] = rt.r[12];
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[7] +% 0x1D);
            abi.setRegNz(&rt.r[2], rt.armAsr(rt.r[2], rt.r[3] & 0xFF));
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[5]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (!rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 9;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[7] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.armAsr(rt.r[0], rt.r[3] & 0xFF));
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = types.addr.multiboot_sio_state;
            rt.r[1] = abi.read32(types.addr.multiboot_send_start_ptr);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC0, true);
            rt.r[2] = abi.read32(types.addr.multiboot_send_end_ptr);
            rt.cpuSub(&rt.r[2], rt.r[2], 0xC0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!abi.call(low_peel_13.func_08069FB4, 0x080342B3)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 14;
            continue :blk 13;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 3;
            continue :blk 15;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 9;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            _ = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 9;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 8;
        },
        13 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 14;
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 17;
        },
        15 => {
            abi.fetches(13);
            rt.r[0] = rt.r[12];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = types.addr.multiboot_sio_state;
            rt.r[0] = abi.read8(rt.r[3] +% 0x1E);
            _ = abi.read8(rt.r[1] +% 0x9);
            abi.write8(rt.r[1] +% 0x9, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xE);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 20;
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            rt.r[1] = types.addr.multiboot_sio_state;
            rt.r[0] = abi.read8(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 14;
            continue :blk 21;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = types.addr.multiboot_sio_state;
            if (!abi.call(low_peel_18.func_08069B58, 0x08034329)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = types.addr.multiboot_sio_state;
            if (!abi.call(low_peel_2.func_0806A078, 0x0803432F)) return;
            continue :blk 22;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[3] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 24;
            continue :blk 23;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(switchTurnOverlayStage, 0x08034265)) return;
            continue :blk 25;
        },
        21 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 14;
            continue :blk 26;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 28;
            continue :blk 27;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xD1, true);
            if (rt.CPU_Z) continue :blk 30;
            continue :blk 29;
        },
        24 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            continue :blk 31;
        },
        25 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            continue :blk 32;
        },
        26 => {
            abi.fetches(14);
            rt.r[4] = types.addr.bg2_reach_tilemap_buf;
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x3);
            abi.setRegNz(&rt.r[2], 0x11);
            abi.setRegNz(&rt.r[3], 0x1A);
            if (!hw.fillTileRectCall(0x080342F7)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(40);
            rt.r[1] = types.addr.reg_ime;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[2] = 0xFFFF;
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[3] = types.addr.reg_dma3_sad;
            rt.r[0] = rt.r[13] +% 0x8;
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 18);
            abi.write32(rt.r[3] +% 0x4, rt.r[2]);
            rt.r[0] = 0x85010000;
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            _ = abi.read32(rt.r[3] +% 0x8);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[1] = rt.r[13] +% 0x8;
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 19);
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            rt.r[0] = 0x85006000;
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            _ = abi.read32(rt.r[3] +% 0x8);
            rt.r[1] = types.addr.multiboot_payload_start;
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            abi.write32(rt.r[3] +% 0x4, rt.r[2]);
            rt.r[0] = types.addr.multiboot_payload_end;
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 35;
            continue :blk 34;
        },
        28 => {
            abi.fetches(8);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        29 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 31;
        },
        30 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xE);
            continue :blk 31;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(switchTurnOverlayStage, 0x08034231)) return;
            continue :blk 36;
        },
        32 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 37;
        },
        33 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.func_080124D4, 0x080342FB)) return;
            continue :blk 38;
        },
        34 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 35;
        },
        35 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[1], 0x84);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            _ = abi.read32(rt.r[3] +% 0x8);
            rt.r[0] = types.addr.multiboot_loader_stub_rom;
            rt.r[4] = types.addr.multiboot_loader_ewram_dst;
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!dma.copyVramCheckedCall(0x08034397)) return;
            continue :blk 39;
        },
        36 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = types.addr.multiboot_sio_state;
            rt.r[0] = abi.read8(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0xDF, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 37;
            continue :blk 40;
        },
        37 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 41;
        },
        38 => {
            abi.fetches(15);
            rt.r[0] = types.addr.turn_banner_proc_table;
            rt.r[3] = abi.read32(rt.r[0] +% 0x38);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x98);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x11);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.func_080122D8, 0x08034315)) return;
            continue :blk 42;
        },
        39 => {
            abi.fetches(4);
            if (!tail_low.callViaR4Call(0x0803439B)) return;
            continue :blk 43;
        },
        40 => {
            abi.fetches(9);
            rt.r[4] = types.addr.map_overlay_ptr;
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(switchTurnOverlayStage, 0x0803424B)) return;
            continue :blk 44;
        },
        41 => {
            abi.fetches(9);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 45;
        },
        42 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[2] = rt.r[8];
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 14;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080343A3)) return;
            continue :blk 28;
        },
        44 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 32;
        },
        45 => {
            abi.fetches(4);
            if (!abi.call(sound.func_0803D784, 0x08034285)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(9);
            rt.r[1] = types.addr.co_power_proc_flag_31f4;
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08034293)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Send 128-byte link transfer chunks, track progress %, and clear proc when complete (`0x08034490`).
pub fn tickLinkDataSendProcNative() void {
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    if (mem.readU32(proc_ptr +% 0x20) != 0) {
        rt.r[0] = proc_ptr;
        _ = callAbiPreservingLr(tail_low.func_0807B450, 0x080344AF);
    }
    const flag48c4 = mem.readU8(types.addr.ai_turn_flag_48c4);
    if (flag48c4 != 0) return;

    var sent = mem.readU16(proc_ptr +% 0x2C);
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    if (sent != mem.readU16(tm +% 0x22) -% 1) {
        mem.writeU32(proc_ptr +% 0x24, mem.readU32(proc_ptr +% 0x24) +% 0x80);
        const total: i32 = mem.readU16(proc_ptr +% 0x2A);
        const pct: i32 = @divTrunc(@as(i32, sent) *% 100, total);
        mem.writeU8(proc_ptr +% 0x2F, @truncate(@as(u32, @bitCast(pct))));
        sent +%= 1;
        mem.writeU16(proc_ptr +% 0x2C, sent);
    }
    enqueueExtendedActionCommandPacketNative(mem.readU32(proc_ptr +% 0x24));
    const tm2 = mem.readU32(types.addr.turn_mode_ptr);
    _ = mem.readU8(tm2 +% 0x1D);
    mem.writeU8(tm2 +% 0x1D, flag48c4);
    if (mem.readU16(proc_ptr +% 0x2C) >= mem.readU16(proc_ptr +% 0x2A)) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x080344FD);
    }
}

/// Tick link data send proc (`0x08034490`).
pub fn tickLinkDataSendProc() callconv(.c) void {
    if (!abi.enter(0x08034490)) return;
    if (comptime hal.config.is_native) {
        tickLinkDataSendProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = types.addr.active_proc_idx;
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[0] = types.addr.proc_table;
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = types.addr.ai_turn_flag_48c4;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(tail_low.func_0807B450, 0x080344AF)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2C);
            rt.r[6] = types.addr.turn_mode_ptr;
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x22);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            if (!math.divSigned32Call(0x080344D7)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            if (!abi.call(enqueueExtendedActionCommandPacket, 0x080344E9)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x2C, @truncate(rt.r[0]));
            continue :blk 6;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            _ = abi.read8(rt.r[0] +% 0x1D);
            abi.write8(rt.r[0] +% 0x1D, @truncate(rt.r[5]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x2C);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) continue :blk 4;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            if (!proc.clearProcSlotCall(0x080344FD)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Poll `dequeueRemoteActionCommandPacketNative(link_recv_staging_buf)` and unpack transfer header (`0x08034554`).
pub fn initLinkDataRecvProcNative() u32 {
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    const staging = types.addr.link_recv_staging_buf;
    if (@as(i16, @truncate(dequeueRemoteActionCommandPacketNative(staging))) == -1) return 1;
    mem.writeU8(proc_ptr +% 0x28, mem.readU8(staging));
    mem.writeU16(proc_ptr +% 0x2A, (@as(u16, mem.readU8(staging +% 1)) << 8) | mem.readU8(staging +% 2));
    mem.writeU8(proc_ptr +% 0x2E, mem.readU8(staging +% 3));
    return 0;
}

/// Init link data recv proc (`0x08034554`).
pub fn initLinkDataRecvProc() callconv(.c) void {
    if (!abi.enter(0x08034554)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = initLinkDataRecvProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = types.addr.active_proc_idx;
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = types.addr.proc_table;
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[5] = types.addr.link_recv_staging_buf;
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(dequeueRemoteActionCommandPacket, 0x0803456F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read8(rt.r[5] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[4] +% 0x2A, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[5] +% 0x3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Receive 128-byte link transfer chunks plus partial tail, update progress %, and clear proc at end (`0x080345B0`).
pub fn stepLinkDataRecvProcNative() void {
    const proc_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const proc_ptr = types.addr.proc_table +% @as(u32, @bitCast(proc_idx *% @as(i32, types.proc_slot_stride)));
    const total: i32 = mem.readU16(proc_ptr +% 0x2A);
    const recvd: i32 = mem.readU16(proc_ptr +% 0x2C);
    if (recvd >= total - 1) {
        const staging = types.addr.link_recv_staging_buf;
        if (@as(i16, @truncate(dequeueExtendedRemoteActionCommandPacketNative(staging))) != -1) {
            const tail_len: i32 = mem.readU8(proc_ptr +% 0x2E);
            var i: i32 = 0;
            while (i < tail_len) : (i += 1) {
                const dst = mem.readU32(proc_ptr +% 0x24);
                mem.writeU8(dst, mem.readU8(staging +% @as(u32, @intCast(i))));
                mem.writeU32(proc_ptr +% 0x24, dst +% 1);
            }
            const pct: i32 = @divTrunc(@as(i32, mem.readU16(proc_ptr +% 0x2C)) *% 100, @as(i32, mem.readU16(proc_ptr +% 0x2A)));
            mem.writeU8(proc_ptr +% 0x2F, @truncate(@as(u32, @bitCast(pct))));
            mem.writeU16(proc_ptr +% 0x2C, mem.readU16(proc_ptr +% 0x2C) +% 1);
        }
    } else {
        if (@as(i16, @truncate(dequeueExtendedRemoteActionCommandPacketNative(mem.readU32(proc_ptr +% 0x24)))) != -1) {
            mem.writeU32(proc_ptr +% 0x24, mem.readU32(proc_ptr +% 0x24) +% 0x80);
            const pct: i32 = @divTrunc(@as(i32, mem.readU16(proc_ptr +% 0x2C)) *% 100, @as(i32, mem.readU16(proc_ptr +% 0x2A)));
            mem.writeU8(proc_ptr +% 0x2F, @truncate(@as(u32, @bitCast(pct))));
            mem.writeU16(proc_ptr +% 0x2C, mem.readU16(proc_ptr +% 0x2C) +% 1);
        }
    }
    if (mem.readU32(proc_ptr +% 0x20) != 0) {
        rt.r[0] = proc_ptr;
        _ = callAbiPreservingLr(tail_low.func_0807B450, 0x0803465B);
    }
    if (mem.readU16(proc_ptr +% 0x2C) >= mem.readU16(proc_ptr +% 0x2A)) {
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        _ = callAbiPreservingLr(low_peel_1.func_08013BD0, 0x0803466B);
    }
}

/// Step link data recv proc (`0x080345B0`).
pub fn stepLinkDataRecvProc() callconv(.c) void {
    if (!abi.enter(0x080345B0)) return;
    if (comptime hal.config.is_native) {
        stepLinkDataRecvProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = types.addr.active_proc_idx;
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = types.addr.proc_table;
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2C);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[5] = types.addr.link_recv_staging_buf;
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(dequeueExtendedRemoteActionCommandPacket, 0x08034609)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            if (!abi.call(dequeueExtendedRemoteActionCommandPacket, 0x080345D3)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 7;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2E, true);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 9;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) continue :blk 11;
            continue :blk 10;
        },
        7 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[2] = abi.read16(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            if (!math.divSigned32Call(0x080345F1)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x24, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 8;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.r[2] = abi.read16(rt.r[4] +% 0x2C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            if (!math.divSigned32Call(0x08034647)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(tail_low.func_0807B450, 0x0803465B)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2C);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2A);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) continue :blk 15;
            continue :blk 14;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        13 => {
            abi.fetches(3);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 16;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0803466B)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x2C, @truncate(rt.r[0]));
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Spawn `link_transfer_proc_def` (`0x0828_C9DC`) for `(buf, len, hdr, mode)`, returning `-1` if `len > 0x7FFF80` (`0x08034678`).
pub fn spawnLinkTransferProcNative(buf: u32, len: u32, hdr: u32, mode: u8) i32 {
    if (len > 0x7FFF80) return -1;
    var chunks: u16 = @truncate((len >> 7) +% 1);
    const rem: u32 = len & 0x7F;
    if (rem != 0) chunks +%= 1;

    rt.r[0] = types.addr.link_transfer_proc_def;
    rt.r[1] = 0;
    _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x080346B7);
    const proc_ptr = rt.r[0];
    mem.writeU32(proc_ptr +% 0x24, buf);
    mem.writeU8(proc_ptr +% 0x28, mode);
    mem.writeU32(proc_ptr +% 0x20, hdr);
    mem.writeU16(proc_ptr +% 0x2A, chunks);
    mem.writeU8(proc_ptr +% 0x2E, @truncate(rem));
    mem.writeU8(proc_ptr +% 0x2F, 0);
    mem.writeU16(proc_ptr +% 0x2C, 0);
    return 0;
}

/// Spawn link transfer proc (`0x08034678`).
pub fn spawnLinkTransferProc() callconv(.c) void {
    if (!abi.enter(0x08034678)) return;
    if (comptime hal.config.is_native) {
        const res = spawnLinkTransferProcNative(rt.r[0], rt.r[1], rt.r[2], @truncate(rt.r[3]));
        rt.r[0] = @bitCast(res);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{7});
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[6], rt.r[3] >> 24);
            rt.r[0] = 0x7FFF80;
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], 0x7F);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = types.addr.link_transfer_proc_def;
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x080346B7)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        6 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.write32(rt.r[2] +% 0x24, rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[2] +% 0x20, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2E, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x2C, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Clear `ai_turn_active_flag` and dispatch AI turn UI (`battle_ui_mode_4220 == 0` -> poll, `== 4` -> step) (`0x080347BC`).
pub fn stepAiTurnUiDispatchNative() void {
    mem.writeU8(types.addr.ai_turn_active_flag, 0);
    const mode = mem.readU16(types.addr.battle_ui_mode_4220);
    if (mode == 0) {
        pollAiActionCommandAndStartNative();
    } else if (mode == 4) {
        stepAiActionExecutionNative();
    }
}

/// Step AI turn UI dispatch (`0x080347BC`).
pub fn stepAiTurnUiDispatch() callconv(.c) void {
    if (!abi.enter(0x080347BC)) return;
    if (comptime hal.config.is_native) {
        stepAiTurnUiDispatchNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[0] = types.addr.ai_turn_active_flag;
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = types.addr.battle_ui_mode_4220;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(pollAiActionCommandAndStart, 0x080347E1)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(stepAiActionExecution, 0x080347E7)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Update AI camera/fast-forward and poll `ai_scratch_50f0`; when ready, enter `ai_state_51b0=3, substate=0, mode=4` (`0x080347EC`).
pub fn pollAiActionCommandAndStartNative() void {
    updateAiTurnCameraAndFastForwardNative();
    if (@as(i16, @truncate(dequeueRemoteActionCommandPacketNative(types.addr.ai_scratch_50f0))) != -1) {
        mem.writeU16(types.addr.ai_state_51b0, 3);
        mem.writeU16(types.addr.ai_action_substate_5010, 0);
        mem.writeU16(types.addr.battle_ui_mode_4220, 4);
    }
}

/// Poll AI action command and start (`0x080347EC`).
pub fn pollAiActionCommandAndStart() callconv(.c) void {
    if (!abi.enter(0x080347EC)) return;
    if (comptime hal.config.is_native) {
        pollAiActionCommandAndStartNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(updateAiTurnCameraAndFastForward, 0x080347F3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = types.addr.ai_scratch_50f0;
            if (!abi.call(dequeueRemoteActionCommandPacket, 0x080347F9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) continue :blk 3;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(11);
            rt.r[1] = types.addr.ai_state_51b0;
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.ai_action_substate_5010;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.battle_ui_mode_4220;
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Update AI camera/fast-forward, step `dispatchAiUnitActionSubstateNative`, reset `battle_ui_mode_4220=0` when `ai_state_51b0==2` (`0x0803482C`).
pub fn stepAiActionExecutionNative() void {
    updateAiTurnCameraAndFastForwardNative();
    ai_actions.dispatchAiUnitActionSubstateNative();
    if (mem.readU16(types.addr.ai_state_51b0) == 2) {
        mem.writeU16(types.addr.battle_ui_mode_4220, 0);
    }
}

/// Step AI action execution (`0x0803482C`).
pub fn stepAiActionExecution() callconv(.c) void {
    if (!abi.enter(0x0803482C)) return;
    if (comptime hal.config.is_native) {
        stepAiActionExecutionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(updateAiTurnCameraAndFastForward, 0x08034833)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(ai_actions.dispatchAiUnitActionSubstate, 0x08034837)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = types.addr.ai_state_51b0;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) continue :blk 3;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = types.addr.battle_ui_mode_4220;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Write unit move origin/target + packed path nibbles into `action_cmd_packet_buf` when `ai_turn_active_flag != 1` (`0x080348BC`).
pub fn commitUnitMoveActionPacketNative() void {
    if (mem.readU8(types.addr.ai_turn_active_flag) == 1) return;
    const pkt = types.addr.action_cmd_packet_buf;
    mem.writeU8(pkt +% 2, @truncate(mem.readU16(types.addr.unit_move_target)));
    mem.writeU8(pkt +% 3, @truncate(mem.readU16(types.addr.unit_move_target +% 2)));
    mem.writeU8(pkt +% 4, @truncate(mem.readU16(types.addr.unit_move_origin)));
    mem.writeU8(pkt +% 5, @truncate(mem.readU16(types.addr.unit_move_origin +% 2)));
    pathfinding.packPathDirectionsToNibblesNative(types.addr.path_step_buf, pkt +% 0xC);
    mem.writeU8(types.addr.ai_turn_active_flag, 1);
}

/// Commit unit move action packet (`0x080348BC`).
pub fn commitUnitMoveActionPacket() callconv(.c) void {
    if (!abi.enter(0x080348BC)) return;
    if (comptime hal.config.is_native) {
        commitUnitMoveActionPacketNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.ai_turn_active_flag;
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(17);
            rt.r[1] = types.addr.action_cmd_packet_buf;
            rt.r[2] = types.addr.unit_move_target;
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
            rt.r[2] = types.addr.unit_move_origin;
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            rt.r[0] = types.addr.path_step_buf;
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            if (!abi.call(pathfinding.packPathDirectionsToNibbles, 0x080348E5)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Build type-`0xC` weather action packet in `action_cmd_packet_buf` and enqueue locally (`0x08034940`).
pub fn sendWeatherActionPacketNative(cmd_arg: u8) void {
    const pkt = types.addr.action_cmd_packet_buf;
    const wts = types.addr.weather_turn_state;
    mem.writeU8(pkt, 0xC);
    mem.writeU8(pkt +% 6, cmd_arg);
    mem.writeU8(pkt +% 7, mem.readU8(wts));
    mem.writeU8(pkt +% 0xC, mem.readU8(wts +% 1));
    mem.writeU8(pkt +% 0xD, mem.readU8(wts +% 2));
    for (0..4) |i| {
        const off: u32 = @intCast(i);
        mem.writeU8(pkt +% 0xE +% off, mem.readU8(wts +% 4 +% off));
    }
    enqueueLocalActionCommandPacketNative(pkt);
}

/// Send weather action packet (`0x08034940`).
pub fn sendWeatherActionPacket() callconv(.c) void {
    if (!abi.enter(0x08034940)) return;
    if (comptime hal.config.is_native) {
        sendWeatherActionPacketNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = types.addr.action_cmd_packet_buf;
            abi.setRegNz(&rt.r[1], 0xC);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            rt.r[1] = types.addr.weather_turn_state;
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x7, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            abi.write8(rt.r[2] +% 0xC, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            abi.write8(rt.r[2] +% 0xD, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            abi.setRegNz(&rt.r[0], 0xE);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[12] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[12];
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[12] +%= rt.r[0];
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x3, true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(enqueueLocalActionCommandPacket, 0x0803497B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step AI camera/cursor, handle B fast-forward (`ui.func_08030D90`), and attach battle preview mode `3` (`0x080349EC`).
pub fn updateAiTurnCameraAndFastForwardNative() void {
    map.stepCameraTargetTowardsGoalNative();
    map.stepAiDpadCursorRepeatNative();
    map.updateCameraFollowCursorNative();
    const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
    if ((keys & 2) != 0) {
        _ = callAbiPreservingLr(ui.func_08030D90, 0x08034A0D);
    }
    battle.attachBattlePreviewModeProcNative(3);
}

/// Update AI turn camera and fast-forward (`0x080349EC`).
pub fn updateAiTurnCameraAndFastForward() callconv(.c) void {
    if (!abi.enter(0x080349EC)) return;
    if (comptime hal.config.is_native) {
        updateAiTurnCameraAndFastForwardNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(map.stepCameraTargetTowardsGoal, 0x080349F3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.stepAiDpadCursorRepeat, 0x080349F7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(map.updateCameraFollowCursor, 0x080349FB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(battle.attachBattlePreviewModeProc, 0x08034A13)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(ui.func_08030D90, 0x08034A0D)) return;
            continue :blk 4;
        },
        6 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Main 18-entry turn phase state machine (`turn_phase 0..17`) gated by `battle_lock_a`/`battle_lock_b`/`co_power_wait_proc_def` (`0x08034A1C`).
pub fn stepTurnPhaseStateMachineNative() void {
    if (mem.readI16(types.addr.battle_lock_a) == 0 and mem.readI16(types.addr.battle_lock_b) == 0) {
        const phase = mem.readU16(types.addr.turn_phase);
        if (phase <= 17) {
            switch (phase) {
                0, 9 => {},
                1 => checkDayLimitAndResolveVictoryNative(),
                2 => beginTurnStartUiTransitionNative(),
                3 => advanceTurnBannerAndActiveArmyNative(),
                4 => waitTurnPhaseAudioAndAdvance11Native(),
                5 => battle.dispatchBattleSubstateNative(),
                6 => {
                    if (mem.readI16(types.addr.battle_turn_counter) == 0) {
                        ai_actions.stepAiTurnStateMachineNative();
                    }
                },
                7 => {
                    _ = callAbiPreservingLr(refreshFogAndAdvancePhase8, 0x08034AC5);
                },
                8 => {
                    _ = callAbiPreservingLr(func_08035018, 0x08034ACB);
                },
                10 => dispatchTurnControllerPhaseNative(),
                11 => beginActiveArmyTurnPhaseNative(),
                12 => applyDailyTurnUpkeepAndAdvancePhaseNative(),
                13 => {
                    _ = callAbiPreservingLr(func_0803519C, 0x08034AF7);
                },
                14 => {
                    _ = callAbiPreservingLr(state.func_080351BC, 0x08034AFD);
                },
                15 => stepTurnPhase14EventCheckNative(),
                16 => stepAiTurnUiDispatchNative(),
                17 => {
                    finishCoPowerProcAndAdvancePhase5Native();
                    return;
                },
                else => unreachable,
            }
        }
    }

    if (mem.readU16(types.addr.turn_phase) != 6 and mem.readU16(types.addr.pending_turn_phase) != 6) {
        return;
    }
    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = callAbiPreservingLr(proc.func_08013B70, 0x08034B21);
    const wait_slot: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (wait_slot == -1 and mem.readI16(types.addr.battle_lock_a) != 0) {
        return;
    }
    battle.attachBattlePreviewModeProcNative(3);
}

/// Step turn phase state machine (`0x08034A1C`).
pub fn stepTurnPhaseStateMachine() callconv(.c) void {
    if (!abi.enter(0x08034A1C)) return;
    if (comptime hal.config.is_native) {
        stepTurnPhaseStateMachineNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = types.addr.battle_lock_a;
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = types.addr.turn_phase;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = types.addr.battle_lock_b;
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = types.addr.pending_turn_phase;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = types.addr.co_power_wait_proc_def;
            if (!proc.allocProcSlotCall(0x08034B21)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = types.addr.turn_phase;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 1;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 10;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = 0x08034A54;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08034B0A => continue :blk 1,
                0x08034A9C => continue :blk 11,
                0x08034AA2 => continue :blk 12,
                0x08034AA8 => continue :blk 13,
                0x08034AAE => continue :blk 14,
                0x08034AD2 => continue :blk 20,
                0x08034AD8 => continue :blk 21,
                0x08034AC0 => continue :blk 17,
                0x08034AC6 => continue :blk 18,
                0x08034ACC => continue :blk 19,
                0x08034AB4 => continue :blk 15,
                0x08034ABA => continue :blk 16,
                0x08034AF2 => continue :blk 23,
                0x08034AF8 => continue :blk 24,
                0x08034AFE => continue :blk 25,
                0x08034AEC => continue :blk 22,
                0x08034B04 => continue :blk 26,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = types.addr.battle_lock_a;
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(battle.attachBattlePreviewModeProc, 0x08034B3D)) return;
            continue :blk 6;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(checkDayLimitAndResolveVictory, 0x08034AA1)) return;
            continue :blk 27;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(beginTurnStartUiTransition, 0x08034AA7)) return;
            continue :blk 28;
        },
        13 => {
            abi.fetches(4);
            if (!abi.call(advanceTurnBannerAndActiveArmy, 0x08034AAD)) return;
            continue :blk 29;
        },
        14 => {
            abi.fetches(4);
            if (!abi.call(waitTurnPhaseAudioAndAdvance11, 0x08034AB3)) return;
            continue :blk 30;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(beginActiveArmyTurnPhase, 0x08034AB9)) return;
            continue :blk 31;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(applyDailyTurnUpkeepAndAdvancePhase, 0x08034ABF)) return;
            continue :blk 32;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(refreshFogAndAdvancePhase8, 0x08034AC5)) return;
            continue :blk 33;
        },
        18 => {
            abi.fetches(4);
            if (!abi.call(func_08035018, 0x08034ACB)) return;
            continue :blk 34;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(dispatchTurnControllerPhase, 0x08034AD1)) return;
            continue :blk 35;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(battle.dispatchBattleSubstate, 0x08034AD7)) return;
            continue :blk 36;
        },
        21 => {
            abi.fetches(7);
            rt.r[0] = types.addr.battle_turn_counter;
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 37;
        },
        22 => {
            abi.fetches(4);
            if (!abi.call(stepAiTurnUiDispatch, 0x08034AF1)) return;
            continue :blk 38;
        },
        23 => {
            abi.fetches(4);
            if (!abi.call(func_0803519C, 0x08034AF7)) return;
            continue :blk 39;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(state.func_080351BC, 0x08034AFD)) return;
            continue :blk 40;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(stepTurnPhase14EventCheck, 0x08034B03)) return;
            continue :blk 41;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(finishCoPowerProcAndAdvancePhase5, 0x08034B09)) return;
            continue :blk 42;
        },
        27, 28, 29, 30, 31, 32, 33, 34, 35, 36 => {
            abi.fetches(3);
            continue :blk 1;
        },
        37 => {
            abi.fetches(4);
            if (!abi.call(ai_actions.stepAiTurnStateMachine, 0x08034AE7)) return;
            continue :blk 43;
        },
        38, 39, 40, 41 => {
            abi.fetches(3);
            continue :blk 1;
        },
        42 => {
            abi.fetches(3);
            continue :blk 6;
        },
        43 => {
            abi.fetches(3);
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Reset battle UI defaults, then set `mode_flag_09` and controller defaults from `game_mode` (`0x08034B50`).
pub fn initBattleUiModeAndSettingsNative() void {
    resetBattleUiStateDefaultsNative();
    const bui = types.addr.battle_ui_state;
    const gm = mem.readU8(bui +% types.BattleUiState.game_mode_off);
    if (gm == 0) {
        mem.writeU8(bui +% types.BattleUiState.mode_flag_09_off, 1);
    } else if (gm > 2) {
        mem.writeU8(bui +% types.BattleUiState.mode_flag_09_off, @truncate(mem.readU16(types.addr.result_summary_buf +% 0x1A)));
    } else {
        mem.writeU8(bui +% types.BattleUiState.mode_flag_09_off, @truncate(mem.readU16(types.addr.result_summary_buf +% 0x1A)));
        mem.writeU8(bui +% 0x39, 1);
        mem.writeU8(bui +% 0x3A, 2);
        mem.writeU8(bui +% 0x3B, 2);
        mem.writeU8(bui +% 0x3C, 2);
    }
}

/// Init battle UI mode and settings (`0x08034B50`).
pub fn initBattleUiModeAndSettings() callconv(.c) void {
    if (!abi.enter(0x08034B50)) return;
    if (comptime hal.config.is_native) {
        initBattleUiModeAndSettingsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(resetBattleUiStateDefaults, 0x08034B57)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[2] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N != rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[0]));
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 5;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = types.addr.battle_ui_state;
            rt.r[1] = types.addr.result_summary_buf;
            rt.r[1] = abi.read16(rt.r[1] +% 0x1A);
            abi.write8(rt.r[0] +% 0x9, @truncate(rt.r[1]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(18);
            rt.r[0] = types.addr.result_summary_buf;
            rt.r[0] = abi.read16(rt.r[0] +% 0x1A);
            abi.write8(rt.r[2] +% 0x9, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x39, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Reset battle UI state defaults (`0x08034BA8`).
pub fn resetBattleUiStateDefaultsNative() void {
    mem.writeU32(types.addr.co_command_menu_cursor, 0);
    mem.writeU32(types.addr.field_options_menu_cursor, 0);
    const bui = types.addr.battle_ui_state;
    mem.writeU8(bui +% 0x39, 1);
    mem.writeU8(bui +% 0x3A, 1);
    mem.writeU8(bui +% 0x3B, 1);
    mem.writeU8(bui +% 0x3C, 1);
    mem.writeU8(bui +% 0x34, 1);
    mem.writeU8(bui +% 0x35, 2);
    mem.writeU8(bui +% 0x36, 3);
    mem.writeU8(bui +% 0x37, 4);
    mem.writeU8(bui +% 0x3E, 1);
    mem.writeU8(bui +% 0x3F, 2);
    mem.writeU8(bui +% 0x40, 4);
    mem.writeU8(bui +% 0x41, 3);
    _ = callAbiPreservingLr(state.func_08024EC4, 0x08034BFB);
    mem.writeU8(bui +% 0x30, 0);
    mem.writeU8(bui +% 0x31, 0);
    mem.writeU32(bui +% 0x28, 1000);
    mem.writeU32(bui +% 0x24, 0);
    mem.writeU32(bui +% 0x14, 0);
    mem.writeU32(bui +% 0x18, 0);
    mem.writeU32(bui +% 0x1C, 0);
    mem.writeU32(bui +% 0x20, 0);
    mem.writeU8(bui +% 0x0D, 0);
    mem.writeU8(bui +% 0x2F, 0);
    mem.writeU8(bui +% 0x2C, 0);
    mem.writeU8(bui +% 0x2D, 0);
    mem.writeU8(bui +% 0x2E, 0);
    mem.writeU8(bui +% 0x04, 3);
    mem.writeU8(bui +% 0x05, 1);
    mem.writeU8(bui +% 0x06, 0);
    mem.writeU8(bui +% 0x08, 1);
    mem.writeU8(bui +% 0x09, @truncate(mem.readU16(types.addr.result_summary_buf +% 0x1A)));
    const gm = mem.readU8(bui +% 1);
    mem.writeU8(bui +% 0x07, if (gm >= 2 and gm <= 3) 1 else 0);
}

/// Reset battle UI state defaults (`0x08034BA8`).
pub fn resetBattleUiStateDefaults() callconv(.c) void {
    if (!abi.enter(0x08034BA8)) return;
    if (comptime hal.config.is_native) {
        resetBattleUiStateDefaultsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(43);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = types.addr.co_command_menu_cursor;
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.r[0] = types.addr.field_options_menu_cursor;
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.r[6] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            abi.setRegNz(&rt.r[7], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x35, true);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[5], 0x3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x37, true);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x7, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            if (!abi.call(state.func_08024EC4, 0x08034BFB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(35);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0xFA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.write32(rt.r[6] +% 0x28, rt.r[0]);
            abi.write32(rt.r[6] +% 0x24, rt.r[4]);
            abi.write32(rt.r[6] +% 0x14, rt.r[4]);
            abi.write32(rt.r[6] +% 0x18, rt.r[4]);
            abi.write32(rt.r[6] +% 0x1C, rt.r[4]);
            abi.write32(rt.r[6] +% 0x20, rt.r[4]);
            abi.write8(rt.r[6] +% 0xD, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x3, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.write8(rt.r[6] +% 0x4, @truncate(rt.r[5]));
            abi.write8(rt.r[6] +% 0x5, @truncate(rt.r[7]));
            abi.write8(rt.r[6] +% 0x6, @truncate(rt.r[4]));
            abi.write8(rt.r[6] +% 0x8, @truncate(rt.r[7]));
            rt.r[0] = types.addr.result_summary_buf;
            rt.r[0] = abi.read16(rt.r[0] +% 0x1A);
            abi.write8(rt.r[6] +% 0x9, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) {
                abi.fetches(5);
                abi.setRegNz(&rt.r[0], 0);
                abi.write8(rt.r[6] +% 0x7, 0);
            } else {
                abi.fetches(4);
                rt.cpuSub(null, rt.r[0], 0x2, true);
                if (rt.CPU_N != rt.CPU_V) {
                    abi.fetches(5);
                    abi.setRegNz(&rt.r[0], 0);
                    abi.write8(rt.r[6] +% 0x7, 0);
                } else {
                    abi.fetches(4);
                    abi.write8(rt.r[6] +% 0x7, @truncate(rt.r[7]));
                }
            }
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Check day limit at turn start and resolve property-count tiebreak victory (`0x08034D68`).
pub fn checkDayLimitAndResolveVictoryNative() void {
    _ = callAbiPreservingLr(low_peel_1.func_08016F0C, 0x08034D6F);
    const day_limit = mem.readU8(types.addr.battle_ui_state +% 0x30);
    if (day_limit == 0 or willNextTurnAdvanceDayNative() == 0 or day_limit != mem.readU8(types.addr.day_counter)) {
        mem.writeU16(types.addr.turn_phase, 2);
        return;
    }

    _ = callAbiPreservingLr(proc.func_08016F18, 0x08034DA5);
    const entity_base = mem.readU32(types.addr.entity_table_ptr);
    var max_props: u8 = 0;
    var army: u8 = 1;
    while (army <= 4) : (army += 1) {
        if (unit.isArmyAliveNative(army) == 0) continue;
        const prop_cnt = mem.readU8(entity_base +% (@as(u32, army) *% @as(u32, types.entity_stride)) +% types.UnitEntity.zone_prop_count_10_off);
        if (prop_cnt > max_props) max_props = prop_cnt;
    }

    army = 1;
    while (army <= 4) : (army += 1) {
        if (unit.isArmyAliveNative(army) == 0) continue;
        const prop_cnt = mem.readU8(entity_base +% (@as(u32, army) *% @as(u32, types.entity_stride)) +% types.UnitEntity.zone_prop_count_10_off);
        if (prop_cnt < max_props) {
            battle.markArmyDefeatedNative(army, 0x40);
        }
    }

    unit.reviveAlliedDefeatedArmiesNative();
    battle.finishBattleAndAdvancePhaseNative();
    mem.writeU16(types.addr.turn_phase, 0xE);
}

/// Check day limit and resolve victory (`0x08034D68`).
pub fn checkDayLimitAndResolveVictory() callconv(.c) void {
    if (!abi.enter(0x08034D68)) return;
    if (comptime hal.config.is_native) {
        checkDayLimitAndResolveVictoryNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 14 });
            if (!abi.call(low_peel_1.func_08016F0C, 0x08034D6F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x30, true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(willNextTurnAdvanceDay, 0x08034D7F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = types.addr.day_counter;
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 2;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(proc.func_08016F18, 0x08034DA5)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.isArmyAlive, 0x08034DAF)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 12;
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_C) continue :blk 12;
            continue :blk 13;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 9;
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 12;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.isArmyAlive, 0x08034DD9)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 18;
            continue :blk 17;
        },
        17 => {
            abi.fetches(9);
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 18;
            continue :blk 19;
        },
        18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 15;
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x40);
            if (!abi.call(battle.markArmyDefeated, 0x08034DF7)) return;
            continue :blk 18;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(unit.reviveAlliedDefeatedArmies, 0x08034E05)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            if (!abi.call(battle.finishBattleAndAdvancePhase, 0x08034E09)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0xE);
            continue :blk 4;
        },
        else => unreachable,
    }
}

/// Begin turn-start UI transition and set `turn_phase = 3` (`0x08034E1C`).
pub fn beginTurnStartUiTransitionNative() void {
    if (hasMultipleHumanTeamsAliveNative() != 0) {
        _ = callAbiPreservingLr(unit.func_0802C340, 0x08034E2D);
    }
    _ = callAbiPreservingLr(ui.func_080220F8, 0x08034E31);
    _ = callAbiPreservingLr(low_peel_1.func_08016F0C, 0x08034E35);
    mem.writeU16(types.addr.turn_phase, 3);
}

/// Begin turn-start UI transition (`0x08034E1C`).
pub fn beginTurnStartUiTransition() callconv(.c) void {
    if (!abi.enter(0x08034E1C)) return;
    if (comptime hal.config.is_native) {
        beginTurnStartUiTransitionNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(hasMultipleHumanTeamsAlive, 0x08034E23)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ui.func_080220F8, 0x08034E31)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(unit.func_0802C340, 0x08034E2D)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08016F0C, 0x08034E35)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Show pass-and-play turn banner if multi-human, else advance active army/day and set `turn_phase = 4` (`0x08034EE8`).
pub fn advanceTurnBannerAndActiveArmyNative() void {
    if (hasMultipleHumanTeamsAliveNative() != 0) {
        const entity_base = mem.readU32(types.addr.entity_table_ptr);
        const cur_army = mem.readU16(types.addr.active_cursor_state);
        const next_army = findNextAliveArmyNative(cur_army);
        const ent = entity_base +% (@as(u32, next_army) *% @as(u32, types.entity_stride));
        const co_m1: u32 = @as(u32, mem.readU8(ent +% 0x1A)) -% 1;
        rt.r[0] = 0x14D;
        rt.r[1] = @as(u16, @truncate(co_m1));
        _ = callAbiPreservingLr(battle.func_0802FC70, 0x08034F21);

        const pal_idx = mem.readU8(types.addr.battle_menu_icon_gfx_table +% (co_m1 << 3) +% 4);
        rt.r[0] = types.addr.turn_banner_pal_rom +% (@as(u32, pal_idx) << 5);
        rt.r[1] = 0x98 << 2;
        rt.r[2] = 0x20;
        _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x08034F39);

        rt.r[0] = 0x38;
        rt.r[1] = types.addr.turn_next_phase_str;
        _ = callAbiPreservingLr(func_08034E58, 0x08034F41);

        const next_army2 = findNextAliveArmyNative(mem.readU16(types.addr.active_cursor_state));
        const co_id2 = mem.readU8(mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, next_army2) *% @as(u32, types.entity_stride)) +% 0x1A);
        rt.r[0] = 0x4E;
        rt.r[1] = mem.readU32(types.addr.co_name_ptr_table +% (@as(u32, co_id2) << 2));
        _ = callAbiPreservingLr(func_08034E7C, 0x08034F63);

        const bob_idx = (mem.readU32(types.addr.frame_gate_mask) / 3) % 10;
        const bob_y = mem.readU16(types.addr.turn_prompt_bob_table +% (bob_idx << 1)) +% 0x68;
        rt.r[0] = bob_y;
        rt.r[1] = types.addr.turn_press_a_str;
        _ = callAbiPreservingLr(func_08034E58, 0x08034F83);

        const keys = mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 4);
        if ((keys & 1) == 0) return;
    }

    advanceActiveArmyAndDayNative();
    _ = callAbiPreservingLr(battle.func_08024EB8, 0x08034F99);
    rt.r[0] = mem.readU8(types.addr.active_cursor_state);
    _ = callAbiPreservingLr(co.func_0801BFE8, 0x08034FA1);
    _ = callAbiPreservingLr(unit.func_08021DF8, 0x08034FA5);
    ai.rebuildAllArmiesAiStrategicRoutesNative();
    if (hasMultipleHumanTeamsAliveNative() != 0) {
        _ = callAbiPreservingLr(unit.func_0802C354, 0x08034FB7);
    }
    noopTurnHookNative();
    _ = callAbiPreservingLr(sound.func_0803D968, 0x08034FBF);
    mem.writeU16(types.addr.turn_phase, 4);
}

/// Advance turn banner and active army (`0x08034EE8`).
pub fn advanceTurnBannerAndActiveArmy() callconv(.c) void {
    if (!abi.enter(0x08034EE8)) return;
    if (comptime hal.config.is_native) {
        advanceTurnBannerAndActiveArmyNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = rt.r[8];
            pushRegs(&.{6});
            if (!abi.call(hasMultipleHumanTeamsAlive, 0x08034EF3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(advanceActiveArmyAndDay, 0x08034F95)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = types.addr.active_cursor_state;
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            if (!abi.call(findNextAliveArmy, 0x08034F03)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(battle.func_08024EB8, 0x08034F99)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], @as(u16, @truncate(rt.r[0])));
            rt.r[6] = types.addr.entity_table_ptr;
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x68);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = 0x14D;
            rt.r[4] = abi.read8(rt.r[1] +% 0x1A);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[1], @as(u16, @truncate(rt.r[4])));
            if (!battle.resolveCombatStateCall(0x08034F21)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_cursor_state;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(co.func_0801BFE8, 0x08034FA1)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = types.addr.battle_menu_icon_gfx_table;
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.r[1] = types.addr.turn_banner_pal_rom;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x98);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08034F39)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(unit.func_08021DF8, 0x08034FA5)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.r[1] = types.addr.turn_next_phase_str;
            abi.setRegNz(&rt.r[0], 0x38);
            if (!abi.call(func_08034E58, 0x08034F41)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(ai.rebuildAllArmiesAiStrategicRoutes, 0x08034FA9)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.r[4] = types.addr.co_name_ptr_table;
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            if (!abi.call(findNextAliveArmy, 0x08034F4B)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(hasMultipleHumanTeamsAlive, 0x08034FAD)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], @as(u16, @truncate(rt.r[0])));
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4E);
            if (!abi.call(func_08034E7C, 0x08034F63)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 17;
            continue :blk 16;
        },
        15 => {
            abi.fetches(8);
            rt.r[4] = types.addr.turn_prompt_bob_table;
            rt.r[0] = types.addr.frame_gate_mask;
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!math.divUnsigned32Call(0x08034F6F)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(unit.func_0802C354, 0x08034FB7)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(noopTurnHook, 0x08034FBB)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x08034F75)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            if (!abi.call(sound.func_0803D968, 0x08034FBF)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[1] = types.addr.turn_press_a_str;
            if (!abi.call(func_08034E58, 0x08034F83)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 23;
        },
        22 => {
            abi.fetches(9);
            rt.r[0] = types.addr.ai_input_state_ptr_31b4;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 23;
            continue :blk 2;
        },
        23 => {
            abi.fetches(6);
            popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Empty turn hook stub (`0x08035000`).
pub fn noopTurnHookNative() void {}

/// No-op turn hook (`0x08035000`).
pub fn noopTurnHook() callconv(.c) void {
    if (!abi.enter(0x08035000)) return;
    if (comptime hal.config.is_native) {
        noopTurnHookNative();
        abi.retLr();
        return;
    }
    abi.fetches(3);
    rt.recompReturn(rt.r[14]);
}

/// Dispatch turn phase according to active army controller type (`0x0803502C`).
pub fn dispatchTurnControllerPhaseNative() void {
    battle.attachBattlePreviewModeProcNative(0);
    const army = mem.readU16(types.addr.active_cursor_state);
    const ent = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, army) *% @as(u32, types.entity_stride));
    const ctrl = mem.readU8(ent +% 0x1B);
    const idx = @as(u32, ctrl) -% 1;
    if (idx > 5) return;
    switch (idx) {
        0 => mem.writeU16(types.addr.turn_phase, 5),
        1 => {
            if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0 and
                state.getLocalLinkPlayerSlotNative() != 0)
            {
                mem.writeU16(types.addr.turn_phase, 0x10);
            } else {
                mem.writeU16(types.addr.ai_state_51b0, 0);
                mem.writeU16(types.addr.turn_phase, 6);
            }
        },
        2, 3, 4, 5 => mem.writeU16(types.addr.turn_phase, 0x10),
        else => unreachable,
    }
}

/// Dispatch turn controller phase (`0x0803502C`).
pub fn dispatchTurnControllerPhase() callconv(.c) void {
    if (!abi.enter(0x0803502C)) return;
    if (comptime hal.config.is_native) {
        dispatchTurnControllerPhaseNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(battle.attachBattlePreviewModeProc, 0x08035035)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            rt.r[2] = types.addr.active_cursor_state;
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = 0x08035060;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08035078 => continue :blk 4,
                0x08035084 => continue :blk 5,
                0x080350B0 => continue :blk 6,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 7;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0x10);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(state.getLocalLinkPlayerSlot, 0x08035093)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = types.addr.ai_state_51b0;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0x6);
            continue :blk 7;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 9;
        },
        else => unreachable,
    }
}

/// Wait until turn banner audio proc clears, then advance to `turn_phase = 11` (`0x080350C0`).
pub fn waitTurnPhaseAudioAndAdvance11Native() void {
    _ = callAbiPreservingLr(low_peel_4.func_0803D9B4, 0x080350C7);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        mem.writeU16(types.addr.turn_phase, 0xB);
    }
}

/// Wait for turn phase audio and advance to 11 (`0x080350C0`).
pub fn waitTurnPhaseAudioAndAdvance11() callconv(.c) void {
    if (!abi.enter(0x080350C0)) return;
    if (comptime hal.config.is_native) {
        waitTurnPhaseAudioAndAdvance11Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(low_peel_4.func_0803D9B4, 0x080350C7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0xB);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Wait for CO wait proc, focus camera, apply CO turn passive, init HUD & weather, set `turn_phase = 12` (`0x080350DC`).
pub fn beginActiveArmyTurnPhaseNative() void {
    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = callAbiPreservingLr(proc.func_08013B70, 0x080350E5);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    rt.r[0] = 0;
    _ = callAbiPreservingLr(unit.func_0801B8D4, 0x080350F7);

    const cur_army = mem.readU16(types.addr.active_cursor_state);
    const ent = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, cur_army) *% @as(u32, types.entity_stride));
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) == 0 or
        mem.readU8(ent +% 0x1B) == 1)
    {
        const sx = mem.readU8(ent +% types.UnitEntity.saved_cursor_x_off);
        const sy = mem.readU8(ent +% types.UnitEntity.saved_cursor_y_off);
        ui.focusCursorAndPanCameraNative(sx, sy);
    }

    rt.r[0] = types.addr.co_power_wait_proc_def;
    _ = callAbiPreservingLr(proc.func_08013B70, 0x08035137);
    if (@as(i8, @truncate(@as(i32, @bitCast(rt.r[0])))) != -1) return;

    rt.r[0] = mem.readU8(types.addr.active_cursor_state);
    _ = callAbiPreservingLr(co.func_0801BE88, 0x0803514B);
    ui.initHudPanelStateNative();
    syncAndSpawnWeatherTransitionProcNative();
    mem.writeU16(types.addr.turn_phase, 0xC);
}

/// Begin active army turn phase (`0x080350DC`).
pub fn beginActiveArmyTurnPhase() callconv(.c) void {
    if (!abi.enter(0x080350DC)) return;
    if (comptime hal.config.is_native) {
        beginActiveArmyTurnPhaseNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = types.addr.co_power_wait_proc_def;
            if (!proc.allocProcSlotCall(0x080350E5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.sext8(@truncate(rt.r[0])));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.lookupUnitRecordCall(0x080350F7)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            rt.r[2] = types.addr.active_cursor_state;
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            rt.r[1] = types.addr.active_cursor_state;
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2B, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2C, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            if (!abi.call(ui.focusCursorAndPanCamera, 0x08035131)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = types.addr.co_power_wait_proc_def;
            if (!proc.allocProcSlotCall(0x08035137)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.sext8(@truncate(rt.r[0])));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_cursor_state;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(co.func_0801BE88, 0x0803514B)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(ui.initHudPanelState, 0x0803514F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(syncAndSpawnWeatherTransitionProc, 0x08035153)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0xC);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Apply daily upkeep and transition `turn_phase` to `8` on day 1 else `7` (`0x08035170`).
pub fn applyDailyTurnUpkeepAndAdvancePhaseNative() void {
    _ = callAbiPreservingLr(unit.func_08027F58, 0x08035177);
    const day = mem.readU16(types.addr.day_counter);
    mem.writeU16(types.addr.turn_phase, if (day == 1) 8 else 7);
}

/// Apply daily turn upkeep and advance phase (`0x08035170`).
pub fn applyDailyTurnUpkeepAndAdvancePhase() callconv(.c) void {
    if (!abi.enter(0x08035170)) return;
    if (comptime hal.config.is_native) {
        applyDailyTurnUpkeepAndAdvancePhaseNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(unit.func_08027F58, 0x08035177)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = types.addr.day_counter;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0x7);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0x8);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Poll active script slots; when idle, finalize turn end UI and reset `turn_phase = 0` (`0x080351C8`).
pub fn stepTurnPhase14EventCheckNative() void {
    _ = callAbiPreservingLr(low_peel_3.func_0801833C, 0x080351CF);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        _ = callAbiPreservingLr(ui.func_08039EEC, 0x080351DB);
        mem.writeU16(types.addr.turn_phase, 0);
    }
}

/// Step turn phase 14/15 event check (`0x080351C8`).
pub fn stepTurnPhase14EventCheck() callconv(.c) void {
    if (!abi.enter(0x080351C8)) return;
    if (comptime hal.config.is_native) {
        stepTurnPhase14EventCheckNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 14 });
            if (!abi.call(low_peel_3.func_0801833C, 0x080351CF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(ui.func_08039EEC, 0x080351DB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[0] = types.addr.turn_phase;
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Transition `turn_phase = 17` (`0x11`) (`0x080351E8`).
pub fn enterTurnPhase17Native() void {
    mem.writeU16(types.addr.turn_phase, 0x11);
}

/// Enter turn phase 17 (`0x080351E8`).
pub fn enterTurnPhase17() callconv(.c) void {
    if (!abi.enter(0x080351E8)) return;
    if (comptime hal.config.is_native) {
        enterTurnPhase17Native();
        abi.retLr();
        return;
    }
    abi.fetches(5);
    rt.r[1] = types.addr.turn_phase;
    abi.setRegNz(&rt.r[0], 0x11);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
}

/// Flush pending CO Power proc callback if `co_power_proc_flag_31f4 != 0` and return to `turn_phase = 5` (`0x080351F4`).
pub fn finishCoPowerProcAndAdvancePhase5Native() void {
    if (mem.readU16(types.addr.co_power_proc_flag_31f4) != 0) {
        _ = callAbiPreservingLr(low_peel_6.func_08019A6C, 0x08035203);
        _ = callAbiPreservingLr(state.func_08035220, 0x08035207);
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 0);
    }
    mem.writeU16(types.addr.turn_phase, 5);
}

/// Finish CO Power proc and advance to phase 5 (`0x080351F4`).
pub fn finishCoPowerProcAndAdvancePhase5() callconv(.c) void {
    if (!abi.enter(0x080351F4)) return;
    if (comptime hal.config.is_native) {
        finishCoPowerProcAndAdvancePhase5Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.r[4] = types.addr.co_power_proc_flag_31f4;
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = types.addr.turn_phase;
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(low_peel_6.func_08019A6C, 0x08035203)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(state.func_08035220, 0x08035207)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Decrement `battle_turn_counter` by 1 if nonzero (`0x0803525C`).
pub fn decrementBattleTurnCounterNative() void {
    const cnt = mem.readI16(types.addr.battle_turn_counter);
    if (cnt != 0) {
        mem.writeU16(types.addr.battle_turn_counter, @as(u16, @bitCast(cnt)) -% 1);
    }
}

/// Decrement battle turn counter (`0x0803525C`).
pub fn decrementBattleTurnCounter() callconv(.c) void {
    if (!abi.enter(0x0803525C)) return;
    if (comptime hal.config.is_native) {
        decrementBattleTurnCounterNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.r[1] = types.addr.battle_turn_counter;
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Load weather OBJ tiles to VRAM and copy weather palette to palette slot 0 (`0x08035274`).
pub fn loadWeatherTilesAndPaletteNative(weather_id: u16) void {
    const tiles_src = types.addr.weather_tiles_rom +% (if (weather_id == 1) @as(u32, 0xE00) else 0);
    rt.r[0] = tiles_src;
    rt.r[1] = types.addr.vram_weather_tiles_dst;
    rt.r[2] = 0xE00;
    _ = callAbiPreservingLr(dma.copyAutoAbi, 0x08035293);

    rt.r[0] = mem.readU32(types.addr.weather_pal_table +% (@as(u32, weather_id) << 3));
    rt.r[1] = 0;
    rt.r[2] = 0x100;
    _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitA, 0x080352A5);
}

/// Load weather tiles and palette (`0x08035274`).
pub fn loadWeatherTilesAndPalette() callconv(.c) void {
    if (!abi.enter(0x08035274)) return;
    if (comptime hal.config.is_native) {
        loadWeatherTilesAndPaletteNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], @as(u16, @truncate(rt.r[0])));
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = types.addr.weather_tiles_rom;
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = types.addr.vram_weather_tiles_dst;
            abi.setRegNz(&rt.r[2], 0xE0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08035293)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0xE0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(10);
            rt.r[1] = types.addr.weather_pal_table;
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!dma.copyPaletteCall(0x080352A5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Sync random weather and spawn weather transition proc if pending weather differs from active (`0x08035454`).
pub fn syncAndSpawnWeatherTransitionProcNative() void {
    const pending_addr = types.addr.battle_ui_state +% types.BattleUiState.pending_weather_off;
    syncRandomWeatherStartNative(mem.readU8(pending_addr));
    const cur_w = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
    const new_pending = mem.readU8(pending_addr);
    if (cur_w == new_pending) return;

    rt.r[0] = types.addr.weather_transition_proc_def;
    rt.r[1] = 0;
    _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x08035475);
    mem.writeU16(rt.r[0] +% 0x20, mem.readU8(pending_addr));
}

/// Sync and spawn weather transition proc (`0x08035454`).
pub fn syncAndSpawnWeatherTransitionProc() callconv(.c) void {
    if (!abi.enter(0x08035454)) return;
    if (comptime hal.config.is_native) {
        syncAndSpawnWeatherTransitionProcNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2E, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!abi.call(syncRandomWeatherStart, 0x08035463)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2C, true);
            rt.r[4] = abi.read8(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = types.addr.weather_transition_proc_def;
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08035475)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Initialize battle weather turn state and CO modifiers across active armies 1..4 (`0x080356EC`).
pub fn initWeatherOverlayForBattleNative() void {
    const wts = types.addr.weather_turn_state;
    mem.writeU8(wts +% 1, 6);
    mem.writeU8(wts +% 2, 6);

    const entity_base = mem.readU32(types.addr.entity_table_ptr);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    var army: u32 = 1;
    while (army <= 4) : (army += 1) {
        const ent = entity_base +% (army *% @as(u32, types.entity_stride));
        if (mem.readU8(ent +% 0x1B) != 0) {
            mem.writeU8(wts +% 1, mem.readU8(wts +% 1) -% 1);
            mem.writeU8(wts +% 2, mem.readU8(wts +% 2) -% 1);

            const co_off = types.CoData.coOffset(mem.readU8(ent +% types.UnitEntity.co_id_off), co_enabled);
            const co_entry = types.addr.co_data_table +% co_off;
            mem.writeU8(wts +% 1, mem.readU8(wts +% 1) +% mem.readU8(co_entry +% 5));
            mem.writeU8(wts +% 2, mem.readU8(wts +% 2) +% mem.readU8(co_entry +% 4));
        }
        mem.writeU8(0x0300_4883 +% army, 0);
    }

    _ = callAbiPreservingLr(func_080357C8, 0x080357B5);
}

/// Initialize weather overlay for battle (`0x080356EC`).
pub fn initWeatherOverlayForBattle() callconv(.c) void {
    if (!abi.enter(0x080356EC)) return;
    if (comptime hal.config.is_native) {
        initWeatherOverlayForBattleNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[0] = types.addr.weather_turn_state;
            abi.setRegNz(&rt.r[1], 0x6);
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[10] = rt.r[0];
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[8] = rt.r[1];
            rt.r[5] = rt.r[10];
            rt.r[7] = types.addr.battle_ui_state;
            rt.r[12] = rt.r[7];
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[4]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 3;
            continue :blk 2;
        },
        2 => {
            abi.fetches(16);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[5] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.r[2] = types.addr.co_data_table;
            rt.r[7] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[7] +% 0x8);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = 0x0300_4883;
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if (!rt.CPU_C or rt.CPU_Z) continue :blk 1;
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(func_080357C8, 0x080357B5)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[6] = abi.read8(rt.r[6] +% 0x1);
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write8(rt.r[3] +% 0x1, @truncate(rt.r[0]));
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 10;
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        9 => {
            abi.fetches(13);
            rt.r[7] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 11;
        },
        11 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[6] = abi.read8(rt.r[6] +% 0x2);
            rt.r[0] = abi.read8(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return unit anim slot flag (`4` or `15`) by `(idx & 1)` (`0x08035A3C`).
pub fn getUnitAnimSlotFlagNative(idx: i16) i16 {
    const off: u32 = @as(u32, @intCast(@as(i32, idx) & 1)) << 1;
    return mem.readI16(types.addr.unit_anim_flag_table +% off);
}

/// Get unit anim slot flag (`0x08035A3C`).
pub fn getUnitAnimSlotFlag() callconv(.c) void {
    if (!abi.enter(0x08035A3C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, getUnitAnimSlotFlagNative(@bitCast(@as(u16, @truncate(rt.r[0]))))));
        abi.retLr();
        return;
    }
    abi.fetches(11);
    rt.r[2] = types.addr.unit_anim_flag_table;
    abi.setRegNz(&rt.r[0], rt.sext16(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[1], 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[0], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
    abi.setRegNz(&rt.r[1], 0x0);
    rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
    rt.recompReturn(rt.r[14]);
}

/// Read anim descriptor `+0x18` halfword, doubling with signed 15-bit sign extension unless `mode_flag_09 == 1` (`0x08035A54`).
pub fn getAnimDescriptorHalfwordNative(anim_id: u16) i16 {
    const entry = types.addr.unit_anim_desc_table +% (@as(u32, anim_id) *% types.unit_anim_desc_stride);
    const raw_u16 = mem.readU16(entry +% 0x18);
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.mode_flag_09_off) == 1) {
        return @bitCast(raw_u16);
    }
    const doubled: u32 = @as(u32, raw_u16) << 17;
    return @truncate(@as(i32, @bitCast(doubled)) >> 16);
}

/// Get anim descriptor halfword (`0x08035A54`).
pub fn getAnimDescriptorHalfword() callconv(.c) void {
    if (!abi.enter(0x08035A54)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @bitCast(@as(i32, getAnimDescriptorHalfwordNative(@truncate(rt.r[0]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[0] = types.addr.battle_ui_state;
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = types.addr.unit_anim_desc_table;
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x18);
            abi.setRegNz(&rt.r[0], rt.r[1] << 17);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = types.addr.unit_anim_desc_table;
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x18);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

/// Return `u32` script pointer at `unit_anim_desc_table[anim_id].+0x14` (`0x08035ABC`).
pub fn getAnimDescriptorScriptPtrNative(anim_id: u16) u32 {
    const entry = types.addr.unit_anim_desc_table +% (@as(u32, anim_id) *% types.unit_anim_desc_stride);
    return mem.readU32(entry +% 0x14);
}

/// Get anim descriptor script pointer (`0x08035ABC`).
pub fn getAnimDescriptorScriptPtr() callconv(.c) void {
    if (!abi.enter(0x08035ABC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getAnimDescriptorScriptPtrNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(11);
    abi.setRegNz(&rt.r[0], @as(u16, @truncate(rt.r[0])));
    rt.r[2] = types.addr.unit_anim_desc_table;
    abi.setRegNz(&rt.r[1], rt.r[0] << 3);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[1], rt.r[1] << 2);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    rt.r[0] = abi.read32(rt.r[1] +% 0x0);
    rt.recompReturn(rt.r[14]);
}

/// Return `1` if `slot_ptr` sits on sea terrain (`terrain_id == 2`), else `0` (`0x08035BE0`).
pub fn isUnitAnimSlotOnSeaTileNative(slot_ptr: u32) u8 {
    const cam = mem.readU32(types.addr.camera_state_ptr);
    const tx: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x14)) +% 8, 16);
    const ty: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x16)) +% 8, 16);
    const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @bitCast(ty)) << 1));
    const terrain = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% @as(u32, @bitCast(tx))) & 0x1F;
    return if (terrain == 2) 1 else 0;
}

/// Check if unit anim slot is on sea tile (`0x08035BE0`).
pub fn isUnitAnimSlotOnSeaTile() callconv(.c) void {
    if (!abi.enter(0x08035BE0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isUnitAnimSlotOnSeaTileNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x16);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 4));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[4] = types.MapWorkspace.row_table_off;
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = types.MapWorkspace.fog_overlay_layer_off;
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Return `1` if current battle weather is Rain (`1`), else `0` (`0x08035C3C`).
pub fn isRainWeatherActiveNative() u8 {
    return if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off) == 1) 1 else 0;
}

/// Check if rain weather is active (`0x08035C3C`).
pub fn isRainWeatherActive() callconv(.c) void {
    if (!abi.enter(0x08035C3C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isRainWeatherActiveNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[0] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

/// Select unit movement SFX ID for `slot_ptr` based on sea tile, rain weather, or 19-arm terrain table (`0x08035C54`).
pub fn selectUnitMoveSfxIdNative(slot_ptr: u32) u16 {
    if (isUnitAnimSlotOnSeaTileNative(slot_ptr) != 0) return 0x2D;
    if (isRainWeatherActiveNative() != 0) return 0x43;

    const cam = mem.readU32(types.addr.camera_state_ptr);
    const tx: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x14)) +% 8, 16);
    const ty: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x16)) +% 8, 16);
    const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @bitCast(ty)) << 1));
    const terrain = mem.readU8(cam +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% @as(u32, @bitCast(tx))) & 0x1F;

    return switch (terrain) {
        1, 5, 6, 8, 10, 11, 12, 14 => 0x29,
        2, 7, 9, 19 => 0x2D,
        3 => 0x4B,
        4, 13 => 0x47,
        else => 0,
    };
}

/// Select unit move SFX ID (`0x08035C54`).
pub fn selectUnitMoveSfxId() callconv(.c) void {
    if (!abi.enter(0x08035C54)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = selectUnitMoveSfxIdNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(isUnitAnimSlotOnSeaTile, 0x08035C5D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 2;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isRainWeatherActive, 0x08035C6D)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2D);
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 7;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x43);
            continue :blk 5;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x16);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 9;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xF, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 4));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[2] = types.MapWorkspace.row_table_off;
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 11;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = types.MapWorkspace.fog_overlay_layer_off;
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 13;
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = 0x08035CD4;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08035D28 => continue :blk 16,
                0x08035C62 => continue :blk 3,
                0x08035D20 => continue :blk 14,
                0x08035D24 => continue :blk 15,
                0x08035D2C => continue :blk 13,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4B);
            continue :blk 5;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x47);
            continue :blk 5;
        },
        16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x29);
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Fade out unit loop SFX proc volume and clear `on_idle` once timer exceeds `0x27F` (`0x08035D64`).
pub fn fadeUnitLoopSfxProcNative(proc_ptr: u32) void {
    if (mem.readI16(proc_ptr +% 0x1E) > 0x27F) {
        mem.writeU32(proc_ptr +% 8, 0);
    }
    const next_t: u16 = mem.readU16(proc_ptr +% 0x1E) +% 0x14;
    mem.writeU16(proc_ptr +% 0x1E, next_t);
    const vol1: i16 = @bitCast(0 -% next_t);
    rt.r[0] = types.addr.m4a_player_sfx_a;
    rt.r[1] = 1;
    rt.r[2] = @bitCast(@as(i32, vol1));
    _ = callAbiPreservingLr(low_peel_9.func_08079244, 0x08035D8B);

    const vol2: i16 = @bitCast(0 -% mem.readU16(proc_ptr +% 0x1E));
    rt.r[0] = types.addr.m4a_player_sfx_b;
    rt.r[1] = 1;
    rt.r[2] = @bitCast(@as(i32, vol2));
    _ = callAbiPreservingLr(low_peel_9.func_08079244, 0x08035D9B);
}

/// Fade unit loop SFX proc (`0x08035D64`).
pub fn fadeUnitLoopSfxProc() callconv(.c) void {
    if (!abi.enter(0x08035D64)) return;
    if (comptime hal.config.is_native) {
        fadeUnitLoopSfxProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.r[0] = 0x27F;
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z or rt.CPU_N != rt.CPU_V) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(12);
            rt.r[2] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[2]));
            rt.r[0] = types.addr.m4a_player_sfx_a;
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(low_peel_9.func_08079244, 0x08035D8B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = types.addr.m4a_player_sfx_b;
            rt.r[4] = abi.read16(rt.r[4] +% 0x1E);
            rt.cpuSub(&rt.r[2], 0, rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(low_peel_9.func_08079244, 0x08035D9B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Play terrain-aware move SFX or descriptor fixed SFX for `slot_ptr` (`0x08035DD0`).
pub fn playUnitAnimSlotSfxNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    const toggle_off: u32 = if (mem.readU16(desc +% 0x1E) == 0x8000) mem.readU8(slot_ptr +% 0xC) & 1 else 0;
    if (slot_type == 1 or slot_type == 2) {
        if (mem.readU16(desc +% 0x1A) == 0) return;
        const type_off: u32 = if (slot_type == 2) 2 else 0;
        const sfx = selectUnitMoveSfxIdNative(slot_ptr);
        if (sfx == 0) return;
        const final_sfx: i16 = @truncate(@as(i32, @bitCast(@as(u32, sfx) +% toggle_off +% type_off)));
        rt.r[0] = @bitCast(@as(i32, final_sfx));
        _ = callAbiPreservingLr(low_peel_8.func_0803D830, 0x08035E1F);
    } else if (mem.readU16(desc +% 0x1A) != 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(desc +% 0x1A)));
        _ = callAbiPreservingLr(low_peel_8.func_0803D830, 0x08035E33);
    }
}

/// Play unit anim slot SFX (`0x08035DD0`).
pub fn playUnitAnimSlotSfx() callconv(.c) void {
    if (!abi.enter(0x08035DD0)) return;
    if (comptime hal.config.is_native) {
        playUnitAnimSlotSfxNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = types.addr.unit_anim_desc_table;
            rt.r[2] = abi.read8(rt.r[3] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[6] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (rt.CPU_Z) continue :blk 4;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[0] = abi.read8(rt.r[3] +% 0xC);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) continue :blk 6;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1A);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x2);
            continue :blk 4;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1A);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(selectUnitMoveSfxId, 0x08035E0B)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x1A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!abi.call(low_peel_8.func_0803D830, 0x08035E33)) return;
            continue :blk 8;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], @as(u16, @truncate(rt.r[0])));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 8;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.sext16(@truncate(rt.r[0])));
            if (!abi.call(low_peel_8.func_0803D830, 0x08035E1F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Kill `unit_loop_sfx_proc_def` if descriptor `+0x1E != 0x8000`, then play anim slot SFX (`0x08035E38`).
pub fn stopUnitAnimSlotSfxNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    if (mem.readU16(desc +% 0x1E) != 0x8000) {
        rt.r[0] = types.addr.unit_loop_sfx_proc_def;
        _ = callAbiPreservingLr(low_peel_6.func_0801329C, 0x08035E59);
    }
    playUnitAnimSlotSfxNative(slot_ptr);
}

/// Stop unit anim slot SFX (`0x08035E38`).
pub fn stopUnitAnimSlotSfx() callconv(.c) void {
    if (!abi.enter(0x08035E38)) return;
    if (comptime hal.config.is_native) {
        stopUnitAnimSlotSfxNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = types.addr.unit_anim_desc_table;
            rt.r[2] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(playUnitAnimSlotSfx, 0x08035E6F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = types.addr.unit_loop_sfx_proc_def;
            if (!proc.killProcByCallbackCall(0x08035E59)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{4});
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(playUnitAnimSlotSfx, 0x08035E5F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Start loop SFX proc if `+0x1E == 0x4000`, else play `+0x1E` SFX if nonzero and `!= 0x8000` (`0x08035E74`).
pub fn startUnitAnimSlotLoopSfxNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    const sfx_mode = mem.readU16(desc +% 0x1E);
    if (sfx_mode == 0x4000) {
        rt.r[0] = types.addr.unit_loop_sfx_proc_def;
        rt.r[1] = 0;
        _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x08035EB3);
        mem.writeU32(rt.r[0] +% 0x18, mem.readU32(desc +% 0x20));
    } else if (sfx_mode != 0 and sfx_mode != 0x8000) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(desc +% 0x1E)));
        _ = callAbiPreservingLr(low_peel_8.func_0803D830, 0x08035EDF);
    }
}

/// Start unit anim slot loop SFX (`0x08035E74`).
pub fn startUnitAnimSlotLoopSfx() callconv(.c) void {
    if (!abi.enter(0x08035E74)) return;
    if (comptime hal.config.is_native) {
        startUnitAnimSlotLoopSfxNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = types.addr.unit_anim_desc_table;
            rt.r[2] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = types.addr.unit_loop_sfx_proc_def;
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08035EB3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[0] +% 0x18, rt.r[1]);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 6;
        },
        9 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!abi.call(low_peel_8.func_0803D830, 0x08035EDF)) return;
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Start loop SFX (`0x4000`), step SFX (`0x8000`), or fixed SFX (`!= 0`) (`0x08035EE4`).
pub fn startUnitAnimSlotSfxOrStepNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    const sfx_mode = mem.readU16(desc +% 0x1E);
    if (sfx_mode == 0x4000) {
        rt.r[0] = types.addr.unit_loop_sfx_proc_def;
        rt.r[1] = 0;
        _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x08035F29);
        mem.writeU32(rt.r[0] +% 0x18, mem.readU32(desc +% 0x20));
    } else if (sfx_mode == 0x8000) {
        playUnitAnimSlotSfxNative(slot_ptr);
    } else if (sfx_mode != 0) {
        rt.r[0] = @bitCast(@as(i32, mem.readI16(desc +% 0x1E)));
        _ = callAbiPreservingLr(low_peel_8.func_0803D830, 0x08035F53);
    }
}

/// Start unit anim slot SFX or step (`0x08035EE4`).
pub fn startUnitAnimSlotSfxOrStep() callconv(.c) void {
    if (!abi.enter(0x08035EE4)) return;
    if (comptime hal.config.is_native) {
        startUnitAnimSlotSfxOrStepNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[1] = types.addr.unit_anim_desc_table;
            rt.r[2] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x1E);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = types.addr.unit_loop_sfx_proc_def;
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x08035F29)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) continue :blk 5;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            rt.r[2] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[0] +% 0x18, rt.r[1]);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) continue :blk 6;
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 9;
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(playUnitAnimSlotSfx, 0x08035F1F)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[4] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            if (!abi.call(low_peel_8.func_0803D830, 0x08035F53)) return;
            continue :blk 6;
        },
        10 => {
            abi.fetches(3);
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Play unit anim slot step SFX when descriptor `+0x1E == 0x8000` (`0x08035F58`).
pub fn stepUnitAnimSlotStepSfxNative(slot_ptr: u32) void {
    const slot_type = mem.readU8(slot_ptr +% 9);
    const desc = types.addr.unit_anim_desc_table +% (@as(u32, slot_type) *% types.unit_anim_desc_stride);
    if (mem.readU16(desc +% 0x1E) == 0x8000) {
        playUnitAnimSlotSfxNative(slot_ptr);
    }
}

/// Step unit anim slot step SFX (`0x08035F58`).
pub fn stepUnitAnimSlotStepSfx() callconv(.c) void {
    if (!abi.enter(0x08035F58)) return;
    if (comptime hal.config.is_native) {
        stepUnitAnimSlotStepSfxNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = types.addr.unit_anim_desc_table;
            rt.r[3] = abi.read8(rt.r[2] +% 0x9);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[1] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(playUnitAnimSlotSfx, 0x08035F79)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Step unit movement animation script VM (`opcodes -1..10`) (`0x08035F80`).
pub fn stepUnitMoveAnimScriptNative() void {
    const active_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const slot_ptr = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(active_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);

    while (true) {
        const cursor = mem.readU32(slot_ptr +% 4);
        const op: i32 = mem.readI8(cursor);
        mem.writeU32(slot_ptr +% 4, cursor +% 1);
        const op_idx: u32 = @bitCast(op +% 1);
        if (op_idx > 11) continue;

        switch (op_idx) {
            0 => {
                // -1 (0xFF): start anim SFX/step and finalize proc state
                const cur_idx: i32 = mem.readI16(types.addr.active_proc_idx);
                const cur_slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(cur_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);
                startUnitAnimSlotSfxOrStepNative(cur_slot);
                rt.r[0] = @bitCast(cur_idx);
                _ = callAbiPreservingLr(low_peel_4.func_08036844, 0x080360DD);
                return;
            },
            1, 2, 3, 4 => {
                // 0..3 (Right/Left/Down/Up): step SFX, ripple/dust marker, and update anim direction
                stepUnitAnimSlotStepSfxNative(slot_ptr);
                mem.writeU8(slot_ptr +% 0xC, mem.readU8(slot_ptr +% 0xC) +% 1);

                const cur_army = mem.readU16(types.addr.active_cursor_state);
                const ent = mem.readU32(types.addr.entity_table_ptr) +% (@as(u32, cur_army) *% @as(u32, types.entity_stride));
                var show_marker = (mem.readU8(ent +% types.UnitEntity.flags_1c_off) & 2) != 0;
                if (!show_marker) {
                    const cam = mem.readU32(types.addr.camera_state_ptr);
                    const ty: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x16)) +% 8, 16);
                    const tx: i32 = @divTrunc(@as(i32, mem.readI16(slot_ptr +% 0x14)) +% 8, 16);
                    const row_off = mem.readU16(cam +% types.MapWorkspace.row_table_off +% (@as(u32, @bitCast(ty)) << 1));
                    const fog_val = mem.readU8(cam +% 0x234A +% row_off +% @as(u32, @bitCast(tx)));
                    show_marker = fog_val != 0;
                }
                if (show_marker) {
                    ui.spawnMapEffectMarkerNative(mem.readI16(slot_ptr +% 0x14), mem.readI16(slot_ptr +% 0x16), @truncate(@as(u32, @bitCast(op))));
                }
                if (op != mem.readI8(slot_ptr +% 0xB)) {
                    _ = getAnimDescriptorScriptPtrNative(mem.readU8(slot_ptr +% 9));
                    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
                    rt.r[1] = @as(u16, @truncate(@as(u32, @bitCast(op))));
                    _ = callAbiPreservingLr(low_peel_3.func_080136A4, 0x08036177);
                    mem.writeU8(slot_ptr +% 0xB, @truncate(@as(u32, @bitCast(op))));
                    mem.writeU8(slot_ptr +% 8, 2);
                }
                return;
            },
            5 => {
                // 4 (End): conclude move script
                rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
                _ = callAbiPreservingLr(func_080368A4, 0x080360B7);
                return;
            },
            6, 7, 8, 9 => {
                // 5..8: face direction (op - 5) without stepping
                const dir: i32 = op -% 5;
                if (dir != mem.readI8(slot_ptr +% 0xB)) {
                    _ = getAnimDescriptorScriptPtrNative(mem.readU8(slot_ptr +% 9));
                    rt.r[0] = @bitCast(@as(i32, mem.readI16(types.addr.active_proc_idx)));
                    rt.r[1] = @as(u16, @truncate(@as(u32, @bitCast(dir))));
                    _ = callAbiPreservingLr(low_peel_3.func_080136A4, 0x080361C1);
                    mem.writeU8(slot_ptr +% 0xB, @truncate(@as(u32, @bitCast(dir))));
                }
            },
            10 => {
                // 9: read imm sleep count into +0xE and enter state 3
                const c2 = mem.readU32(slot_ptr +% 4);
                const imm: i16 = mem.readI8(c2);
                mem.writeU32(slot_ptr +% 4, c2 +% 1);
                mem.writeU16(slot_ptr +% 0xE, @bitCast(imm));
                mem.writeU8(slot_ptr +% 8, 3);
                return;
            },
            11 => {
                // 10: capture/supply popup, SFX 0x7D, and link ambush packet
                rt.r[0] = 0xB;
                _ = callAbiPreservingLr(low_peel_10.func_08018BA8, 0x08036011);
                const cur_idx: i32 = mem.readI16(types.addr.active_proc_idx);
                const cur_slot = mem.readU32(types.addr.proc_table +% @as(u32, @bitCast(cur_idx *% @as(i32, types.proc_slot_stride))) +% 0x18);
                startUnitAnimSlotSfxOrStepNative(cur_slot);
                mem.writeU8(slot_ptr +% 8, 5);
                const tx: u8 = @truncate(@as(u32, @bitCast(@as(i32, mem.readI16(slot_ptr +% 0x14)) >> 4)));
                const ty: u8 = @truncate(@as(u32, @bitCast(@as(i32, mem.readI16(slot_ptr +% 0x16)) >> 4)));
                battle.spawnCaptureOrSupplyPopupNative(tx, ty);
                rt.r[0] = 0x7D;
                _ = callAbiPreservingLr(sound.func_0803D880, 0x0803604B);

                if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.skip_fuel_off) != 0 and
                    mem.readU16(types.addr.turn_phase) != 0x10 and
                    ai.isAiTurnModeActiveNative() == 0)
                {
                    const byte_off = mem.readU32(slot_ptr +% 0x0) -% mem.unitListBase();
                    const unit_idx = types.UnitRecord.unitIndexFromOffset(byte_off);
                    rt.r[0] = 2;
                    rt.r[1] = @as(u8, @truncate(unit_idx));
                    rt.r[2] = 0;
                    rt.r[3] = 0;
                    _ = callAbiPreservingLr(func_08034988, 0x08036097);
                }
                return;
            },
            else => unreachable,
        }
    }
}

/// Step unit move anim script (`0x08035F80`).
pub fn stepUnitMoveAnimScript() callconv(.c) void {
    if (!abi.enter(0x08035F80)) return;
    if (comptime hal.config.is_native) {
        stepUnitMoveAnimScriptNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[2] = types.addr.proc_table;
            rt.r[0] = types.addr.active_proc_idx;
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x18, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if (rt.CPU_C and !rt.CPU_Z) continue :blk 1;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = 0x08035FC8;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080360BC => continue :blk 6,
                0x080360E8 => continue :blk 7,
                0x080360AC => continue :blk 5,
                0x08036198 => continue :blk 8,
                0x08035FF8 => continue :blk 3,
                0x0803600A => continue :blk 4,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.write16(rt.r[5] +% 0xE, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 9;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xB);
            if (!abi.call(low_peel_10.func_08018BA8, 0x08036011)) return;
            continue :blk 10;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = types.addr.active_proc_idx;
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            if (!abi.call(func_080368A4, 0x080360B7)) return;
            continue :blk 11;
        },
        6 => {
            abi.fetches(14);
            rt.r[2] = types.addr.proc_table;
            rt.r[4] = types.addr.active_proc_idx;
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x18, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(startUnitAnimSlotSfxOrStep, 0x080360D5)) return;
            continue :blk 12;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(stepUnitAnimSlotStepSfx, 0x080360EF)) return;
            continue :blk 13;
        },
        8 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            rt.r[1] = 0xFFFB0000;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) continue :blk 15;
            continue :blk 14;
        },
        9 => {
            abi.fetches(4);
            abi.write8(rt.r[5] +% 0x8, @truncate(rt.r[0]));
            continue :blk 16;
        },
        10 => {
            abi.fetches(14);
            rt.r[2] = types.addr.proc_table;
            rt.r[0] = types.addr.active_proc_idx;
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x18, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(startUnitAnimSlotSfxOrStep, 0x08036029)) return;
            continue :blk 17;
        },
        11 => {
            abi.fetches(3);
            continue :blk 16;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(low_peel_4.func_08036844, 0x080360DD)) return;
            continue :blk 18;
        },
        13 => {
            abi.fetches(17);
            rt.r[0] = abi.read8(rt.r[5] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[5] +% 0xC, @truncate(rt.r[0]));
            rt.r[1] = types.addr.active_cursor_state;
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 20;
            continue :blk 19;
        },
        14 => {
            abi.fetches(3);
            continue :blk 1;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x9);
            if (!abi.call(getAnimDescriptorScriptPtr, 0x080361B5)) return;
            continue :blk 21;
        },
        16 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        17 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], 0x5);
            abi.write8(rt.r[5] +% 0x8, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[2] = abi.read16(rt.r[5] +% 0x16);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 20));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            if (!abi.call(battle.spawnCaptureOrSupplyPopup, 0x08036045)) return;
            continue :blk 22;
        },
        18 => {
            abi.fetches(3);
            continue :blk 16;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x16);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 24;
            continue :blk 23;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x14);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            abi.setRegNz(&rt.r[2], 0x16);
            rt.r[1] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 16));
            if (!abi.call(ui.spawnMapEffectMarker, 0x0803615B)) return;
            continue :blk 25;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = types.addr.active_proc_idx;
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[4] >> 16);
            if (!abi.call(low_peel_3.func_080136A4, 0x080361C1)) return;
            continue :blk 26;
        },
        22 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x7D, 0x0803604B)) return;
            continue :blk 27;
        },
        23 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xF, true);
            continue :blk 24;
        },
        24 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 4));
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[2] = types.MapWorkspace.row_table_off;
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x14);
            rt.r[2] = rt.sext16(abi.read16(rt.r[5] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_N == rt.CPU_V) continue :blk 29;
            continue :blk 28;
        },
        25 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0xB);
            rt.r[0] = rt.sext8(abi.read8(rt.r[5] +% rt.r[0]));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) continue :blk 16;
            continue :blk 30;
        },
        26 => {
            abi.fetches(4);
            abi.write8(rt.r[5] +% 0xB, @truncate(rt.r[6]));
            continue :blk 1;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = types.addr.battle_ui_state;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) continue :blk 32;
            continue :blk 31;
        },
        28 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 29;
        },
        29 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = 0x234A;
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 25;
            continue :blk 20;
        },
        30 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x9);
            if (!abi.call(getAnimDescriptorScriptPtr, 0x0803616B)) return;
            continue :blk 33;
        },
        31 => {
            abi.fetches(3);
            continue :blk 16;
        },
        32 => {
            abi.fetches(6);
            rt.r[0] = types.addr.turn_phase;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if (!rt.CPU_Z) continue :blk 35;
            continue :blk 34;
        },
        33 => {
            abi.fetches(8);
            rt.r[0] = types.addr.active_proc_idx;
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[1], rt.r[4] >> 16);
            if (!abi.call(low_peel_3.func_080136A4, 0x08036177)) return;
            continue :blk 36;
        },
        34 => {
            abi.fetches(3);
            continue :blk 16;
        },
        35 => {
            abi.fetches(4);
            if (!abi.call(ai.isAiTurnModeActive, 0x08036065)) return;
            continue :blk 37;
        },
        36 => {
            abi.fetches(6);
            abi.write8(rt.r[5] +% 0xB, @truncate(rt.r[6]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[5] +% 0x8, @truncate(rt.r[0]));
            continue :blk 16;
        },
        37 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) continue :blk 39;
            continue :blk 38;
        },
        38 => {
            abi.fetches(3);
            continue :blk 16;
        },
        39 => {
            abi.fetches(23);
            rt.r[0] = types.addr.unit_list_ptr;
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(func_08034988, 0x08036097)) return;
            continue :blk 40;
        },
        40 => {
            abi.fetches(3);
            continue :blk 16;
        },
        else => unreachable,
    }
}

test "centerTileSpanX centers 8px tiles across 240px viewport" {
    try std.testing.expectEqual(@as(u32, 120), centerTileSpanX(0));
    try std.testing.expectEqual(@as(u32, 80), centerTileSpanX(10));
    try std.testing.expectEqual(@as(u32, 0), centerTileSpanX(30));
    try std.testing.expectEqual(@as(u32, 0x0828_BFFC), types.addr.turn_mode_ptr);
    try std.testing.expectEqual(@as(u32, 0x0828_C05C), types.addr.map_overlay_ptr);
    try std.testing.expect(@TypeOf(incrementDayCounterNative) == fn () void);
    try std.testing.expect(@TypeOf(findNextAliveArmyNative) == fn (u16) u16);
    try std.testing.expect(@TypeOf(willNextTurnAdvanceDayNative) == fn () u8);
    try std.testing.expect(@TypeOf(advanceActiveArmyAndDayNative) == fn () void);
    try std.testing.expect(@TypeOf(hasMultipleHumanTeamsAliveNative) == fn () u8);
    try std.testing.expect(@TypeOf(calcWeightedRankScoreNative) == fn (u8) u32);
    try std.testing.expect(@TypeOf(calcSpeedScoreNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(calcPowerScoreNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(calcTechniqueScoreNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(scoreToRankGradeNative) == fn (i16) u8);
    try std.testing.expect(@TypeOf(computeAllArmyScoresNative) == fn () void);
    try std.testing.expect(@TypeOf(addBonusScoreCappedNative) == fn (u8, u16) void);
    try std.testing.expect(@TypeOf(advanceWeatherTurnCounterNative) == fn () u8);
    try std.testing.expect(@TypeOf(resetWeatherTurnStateNative) == fn () void);
    try std.testing.expect(@TypeOf(syncRandomWeatherStartNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(stepRandomWeatherNative) == fn () u8);
    try std.testing.expect(@TypeOf(checkMissionDayLe4Native) == fn () u8);
    try std.testing.expect(@TypeOf(checkMissionDayLe10Native) == fn () u8);
    try std.testing.expect(@TypeOf(checkMissionDayGt9Native) == fn () u8);
    try std.testing.expect(@TypeOf(triggerMissionDayEq2Native) == fn () void);
    try std.testing.expect(@TypeOf(triggerMissionDayEq3Native) == fn () void);
    try std.testing.expect(@TypeOf(triggerMissionDayLe10Native) == fn () void);
    try std.testing.expect(@TypeOf(triggerMissionDayGt9Native) == fn () void);
    try std.testing.expect(@TypeOf(triggerMissionDayLe8Native) == fn () void);
    try std.testing.expect(@TypeOf(triggerCampaignDayLimit10or14Native) == fn () void);
    try std.testing.expect(@TypeOf(triggerCampaignDayLimit12or16Native) == fn () void);
    try std.testing.expect(@TypeOf(enterLinkBattleInputModeNative) == fn () void);
    try std.testing.expect(@TypeOf(enterLinkLobbyHostWaitModeNative) == fn () void);
    try std.testing.expect(@TypeOf(enterLinkLobbyClientWaitModeNative) == fn () void);
    try std.testing.expect(@TypeOf(enterLinkResumeSyncModeNative) == fn () void);
    try std.testing.expect(@TypeOf(exitLinkModeAndClearFlagsNative) == fn () void);
    try std.testing.expect(@TypeOf(popLocalActionCommandPacketNative) == fn (u32) u32);
    try std.testing.expect(@TypeOf(enqueueRemoteActionCommandPacketNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(enqueueLocalActionCommandPacketNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(enqueueExtendedActionCommandPacketNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(dequeueRemoteActionCommandPacketNative) == fn (u32) i32);
    try std.testing.expect(@TypeOf(dequeueExtendedRemoteActionCommandPacketNative) == fn (u32) i32);
    try std.testing.expect(@TypeOf(stepLinkAbortCheckProcNative) == fn () void);
    try std.testing.expect(@TypeOf(pollLinkSlotValidityNative) == fn () bool);
    try std.testing.expect(@TypeOf(sendLinkResultSummaryPacketNative) == fn () void);
    try std.testing.expect(@TypeOf(populateArmyAliveTableFromLinkNative) == fn () void);
    try std.testing.expect(@TypeOf(snapshotConnectedArmiesForBattleNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkCancelWaitProcNative) == fn () void);
    try std.testing.expect(@TypeOf(switchTurnOverlayStageNative) == fn (u16, u16, u16) u16);
    try std.testing.expect(@TypeOf(stepLinkLobbyHandshakeProcNative) == fn () void);
    try std.testing.expect(@TypeOf(packLocalSaveFlagsAndRecordsNative) == fn () void);
    try std.testing.expect(@TypeOf(resetLinkLobbyPlayersAndStage3Native) == fn () void);
    try std.testing.expect(@TypeOf(syncLinkLobbyStage2HostAckNative) == fn () bool);
    try std.testing.expect(@TypeOf(syncLinkLobbyClientAckNative) == fn () bool);
    try std.testing.expect(@TypeOf(commitLinkLobbySaveFlagsAndRecordsNative) == fn () void);
    try std.testing.expect(@TypeOf(tickLinkLobbyReadyProcNative) == fn () u8);
    try std.testing.expect(@TypeOf(countReadyLinkPlayersProcNative) == fn () void);
    try std.testing.expect(@TypeOf(resetLinkTurnSessionIfState7ProcNative) == fn () void);
    try std.testing.expect(@TypeOf(openLinkDisconnectPromptProcNative) == fn () void);
    try std.testing.expect(@TypeOf(handleLinkSelectInputProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkLobbySlotCursorNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkLobbySlotSelectionProcNative) == fn () void);
    try std.testing.expect(@TypeOf(updateLinkConfirmStateProcNative) == fn () void);
    try std.testing.expect(@TypeOf(stepLinkTransferResultProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(tickLinkDataSendProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initLinkDataRecvProcNative) == fn () u32);
    try std.testing.expect(@TypeOf(stepLinkDataRecvProcNative) == fn () void);
    try std.testing.expect(@TypeOf(spawnLinkTransferProcNative) == fn (u32, u32, u32, u8) i32);
    try std.testing.expect(@TypeOf(stepAiTurnUiDispatchNative) == fn () void);
    try std.testing.expect(@TypeOf(pollAiActionCommandAndStartNative) == fn () void);
    try std.testing.expect(@TypeOf(stepAiActionExecutionNative) == fn () void);
    try std.testing.expect(@TypeOf(commitUnitMoveActionPacketNative) == fn () void);
    try std.testing.expect(@TypeOf(sendWeatherActionPacketNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(updateAiTurnCameraAndFastForwardNative) == fn () void);
    try std.testing.expect(@TypeOf(stepTurnPhaseStateMachineNative) == fn () void);
    try std.testing.expect(@TypeOf(initBattleUiModeAndSettingsNative) == fn () void);
    try std.testing.expect(@TypeOf(resetBattleUiStateDefaultsNative) == fn () void);
    try std.testing.expect(@TypeOf(checkDayLimitAndResolveVictoryNative) == fn () void);
    try std.testing.expect(@TypeOf(beginTurnStartUiTransitionNative) == fn () void);
    try std.testing.expect(@TypeOf(advanceTurnBannerAndActiveArmyNative) == fn () void);
    try std.testing.expect(@TypeOf(noopTurnHookNative) == fn () void);
    try std.testing.expect(@TypeOf(dispatchTurnControllerPhaseNative) == fn () void);
    try std.testing.expect(@TypeOf(waitTurnPhaseAudioAndAdvance11Native) == fn () void);
    try std.testing.expect(@TypeOf(beginActiveArmyTurnPhaseNative) == fn () void);
    try std.testing.expect(@TypeOf(applyDailyTurnUpkeepAndAdvancePhaseNative) == fn () void);
    try std.testing.expect(@TypeOf(stepTurnPhase14EventCheckNative) == fn () void);
    try std.testing.expect(@TypeOf(enterTurnPhase17Native) == fn () void);
    try std.testing.expect(@TypeOf(finishCoPowerProcAndAdvancePhase5Native) == fn () void);
    try std.testing.expect(@TypeOf(decrementBattleTurnCounterNative) == fn () void);
    try std.testing.expect(@TypeOf(loadWeatherTilesAndPaletteNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(syncAndSpawnWeatherTransitionProcNative) == fn () void);
    try std.testing.expect(@TypeOf(initWeatherOverlayForBattleNative) == fn () void);
    try std.testing.expect(@TypeOf(getUnitAnimSlotFlagNative) == fn (i16) i16);
    try std.testing.expect(@TypeOf(getAnimDescriptorHalfwordNative) == fn (u16) i16);
    try std.testing.expect(@TypeOf(getAnimDescriptorScriptPtrNative) == fn (u16) u32);
    try std.testing.expect(@TypeOf(isUnitAnimSlotOnSeaTileNative) == fn (u32) u8);
    try std.testing.expect(@TypeOf(isRainWeatherActiveNative) == fn () u8);
    try std.testing.expect(@TypeOf(selectUnitMoveSfxIdNative) == fn (u32) u16);
    try std.testing.expect(@TypeOf(fadeUnitLoopSfxProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(playUnitAnimSlotSfxNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stopUnitAnimSlotSfxNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(startUnitAnimSlotLoopSfxNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(startUnitAnimSlotSfxOrStepNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepUnitAnimSlotStepSfxNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepUnitMoveAnimScriptNative) == fn () void);
    try std.testing.expect(@TypeOf(playUnitAnimSlotSfx) == fn () callconv(.c) void);
}
