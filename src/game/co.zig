//! Lifted Advance Wars Commanding Officer (CO) portraits, palette & data table getters (`0x0801BDDC..0x0801BEE4`).

const std = @import("std");
const rt = @import("runtime");
const math = @import("math.zig");
const save_flash = @import("save_flash.zig");
const campaign = @import("campaign.zig");
const battle = @import("battle.zig");
const clusters = @import("clusters.zig");
const crt = @import("crt.zig");
const abi = @import("abi.zig");
const ai = @import("ai.zig");
const bios = @import("bios.zig");
const dispatch = @import("dispatch.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const map = @import("map.zig");
const mem = @import("mem.zig");
const proc = @import("proc.zig");
const sound = @import("sound.zig");
const state = @import("state.zig");
const turn = @import("turn.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");
const unit = @import("unit.zig");

/// Normalize campaign/alias CO ID (`0x0B` -> `0x0A`, `0x0801BE04`).
pub inline fn normalizeCoId(co_id: u8) u8 {
    return if (co_id == 0x0B) 0x0A else co_id;
}

/// Remap CO alias `0x0B` to `0x0A` on `u8(r0)` (`0x0801BE04`).
pub fn coAliasRemapAbi() callconv(.c) void {
    if (!abi.enter(0x0801BE04)) return;
    abi.fetches(6);
    const co_id: u8 = @truncate(rt.r[0]);
    const norm = normalizeCoId(co_id);
    abi.setRegNz(&rt.r[0], co_id);
    rt.cpuSub(null, rt.r[0], 0xB, true);
    if (rt.CPU_Z) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], norm);
    }
    abi.fetches(3);
    abi.retLr();
}

/// Native Zig helper setting CO Power meter `funds` on entity slot `slot_idx`.
pub fn setCoMeterNative(slot_idx: u8, val: u32) void {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), slot_idx);
    mem.writeU32(slot_addr +% @offsetOf(types.UnitEntity, "funds"), val);
}

/// Native Zig helper clearing entity `active_flag` on slot `slot_idx`.
pub fn clearCoActiveFlagNative(slot_idx: u8) void {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), slot_idx);
    mem.writeU8(slot_addr +% @offsetOf(types.UnitEntity, "active_flag"), 0);
}

/// Native Zig helper reading CO Power meter `funds` from entity slot `slot_idx`.
pub fn getCoMeterNative(slot_idx: u8) u32 {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), slot_idx);
    return mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "funds"));
}

/// Native Zig helper saturating-incrementing `counter25` on entity slot `slot_idx`.
pub fn incrementCoUseCountNative(slot_idx: u8) void {
    const counter_addr = mem.entitySlotAddr(mem.entityTableBase(), slot_idx) +% @offsetOf(types.UnitEntity, "counter25");
    const prev = mem.readU8(counter_addr);
    if (prev != 0xFF) mem.writeU8(counter_addr, prev +% 1);
}

/// Set `funds` (`+0x20`) on entity slot `u8(r0)` to `r1` (`0x0801BF50`).
pub fn coEntityFundsSetAbi() callconv(.c) void {
    if (!abi.enter(0x0801BF50)) return;
    if (comptime hal.config.is_native) {
        setCoMeterNative(@truncate(rt.r[0]), rt.r[1]);
        abi.retLr();
        return;
    }
    abi.fetches(11);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const slot_addr = mem.entitySlotAddr(entity_base, slot_idx);
    const stride: u32 = @intCast(types.entity_stride);
    rt.r[2] = stride;
    rt.r[3] = entity_base;
    abi.setRegNz(&rt.r[0], @as(u32, slot_idx) *% stride);
    rt.cpuAdd(&rt.r[0], rt.r[0], entity_base, true);
    abi.write32(slot_addr +% @offsetOf(types.UnitEntity, "funds"), rt.r[1]);
    abi.retLr();
}

/// Clear `active_flag` (`+0x1E`) on entity slot `u8(r0)` (`0x0801BFE8`).
pub fn coEntityActiveFlagClearAbi() callconv(.c) void {
    if (!abi.enter(0x0801BFE8)) return;
    if (comptime hal.config.is_native) {
        clearCoActiveFlagNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(12);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const slot_addr = mem.entitySlotAddr(entity_base, slot_idx);
    const stride: u32 = @intCast(types.entity_stride);
    rt.r[2] = entity_base;
    abi.setRegNz(&rt.r[0], @as(u32, slot_idx) *% stride);
    rt.cpuAdd(&rt.r[0], rt.r[0], entity_base, true);
    abi.setRegNz(&rt.r[1], 0);
    abi.write8(slot_addr +% @offsetOf(types.UnitEntity, "active_flag"), 0);
    abi.retLr();
}

/// Read `funds` (`+0x20`) from entity slot `u8(r0)` (`0x0801C000`).
pub fn coEntityFundsReadAbi() callconv(.c) void {
    if (!abi.enter(0x0801C000)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getCoMeterNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(11);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const slot_addr = mem.entitySlotAddr(entity_base, slot_idx);
    const stride: u32 = @intCast(types.entity_stride);
    rt.r[1] = stride;
    rt.r[2] = entity_base;
    abi.setRegNz(&rt.r[0], @as(u32, slot_idx) *% stride);
    rt.cpuAdd(&rt.r[0], rt.r[0], entity_base, true);
    rt.r[0] = abi.read32(slot_addr +% @offsetOf(types.UnitEntity, "funds"));
    abi.retLr();
}

/// Increment saturated `u8` `counter25` (`+0x25`) on entity slot `u8(r0)` (`0x0801C0E4`).
pub fn coEntityCounter25IncrAbi() callconv(.c) void {
    if (!abi.enter(0x0801C0E4)) return;
    if (comptime hal.config.is_native) {
        incrementCoUseCountNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(15);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const entity_base = mem.entityTableBase();
    const slot_addr = mem.entitySlotAddr(entity_base, slot_idx);
    const stride: u32 = @intCast(types.entity_stride);
    const counter_addr = slot_addr +% @offsetOf(types.UnitEntity, "counter25");
    rt.r[1] = stride;
    abi.setRegNz(&rt.r[0], @as(u32, slot_idx) *% stride);
    rt.cpuAdd(&rt.r[0], rt.r[0], entity_base, true);
    rt.r[2] = counter_addr;
    const prev = abi.read8(counter_addr);
    rt.r[1] = prev;
    rt.cpuAdd(&rt.r[0], prev, 0, true);
    rt.cpuSub(null, rt.r[0], 0xFF, true);
    if (!rt.CPU_Z) {
        abi.fetches(4);
        rt.cpuAdd(&rt.r[0], prev, 1, true);
        abi.write8(counter_addr, @truncate(rt.r[0]));
    }
    abi.fetches(3);
    abi.retLr();
}

/// Compute ROM address of large CO portrait tiles (`0x080C_931C + co_id * 0x100 + 0x540`).
pub inline fn coPortraitTilesAddr(co_id: u8) u32 {
    return 0x080C_931C +% (@as(u32, co_id) << 8) +% 0x540;
}

/// Compute ROM address of small CO portrait tiles (`0x080C_931C + co_id * 0x80 + 0x3720`).
pub inline fn coPortraitSmallTilesAddr(co_id: u8) u32 {
    return 0x080C_931C +% (@as(u32, co_id) << 7) +% 0x3720;
}

/// Reset active CO selection cursor `[0x0201_FD1D] = 0` after `0x0801BD84` (`0x0801BDDC`).
pub fn coResetSelectionCursorAbi() callconv(.c) void {
    if (!abi.enter(0x0801BDDC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(coApplyRosterSelectionAbi, 0x0801BDE3)) return;
    abi.fetches(7);
    const dst = abi.read32(0x0801BDEC);
    abi.write8(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.popReturn();
}

/// Return ROM pointer to active player's CO large portrait tiles (`0x0801BE10`).
pub fn coPortraitLargePtrAbi() callconv(.c) void {
    if (!abi.enter(0x0801BE10)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(coAliasRemapAbi, 0x0801BE1B)) return;
    abi.fetches(10);
    const res = coPortraitTilesAddr(@truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], res);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return ROM pointer to active player's CO small portrait tiles (`0x0801BE30`).
pub fn coPortraitSmallPtrAbi() callconv(.c) void {
    if (!abi.enter(0x0801BE30)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(coAliasRemapAbi, 0x0801BE3B)) return;
    abi.fetches(9);
    const res = coPortraitSmallTilesAddr(@truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], res);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return ROM pointer to CO tag/overlay data (`0x080B_EDC8 + u8(co) * 0x200`) (`0x0801BEA0`).
pub fn coTagOverlayPtrAbi() callconv(.c) void {
    if (!abi.enter(0x0801BEA0)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(coAliasRemapAbi, 0x0801BEAB)) return;
    abi.fetches(8);
    const co_idx: u8 = @truncate(rt.r[0]);
    const tbl = abi.read32(0x0801BEB8);
    const res = (@as(u32, co_idx) << 9) +% tbl;
    abi.setRegNz(&rt.r[0], res);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Read `u32` entry from CO subtable `0x0828_57D4[(co * 5 + u8(r1)) * 4]` (`0x0801BEBC`).
pub fn coSubtableEntryReadAbi() callconv(.c) void {
    if (!abi.enter(0x0801BEBC)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const sub: u32 = @as(u8, @truncate(rt.r[1]));
    rt.r[0] &= 0xFF;
    rt.r[4] = sub;
    rt.updateNz(sub);
    if (!abi.call(coAliasRemapAbi, 0x0801BECD)) return;
    abi.fetches(12);
    const tbl = abi.read32(0x0801BEE0);
    const entry = ((rt.r[0] *% 5) +% sub) << 2;
    rt.r[2] = tbl;
    rt.r[1] = entry +% tbl;
    rt.updateNz(entry);
    rt.r[0] = abi.read32(rt.r[1]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return ROM pointer to CO unit palette (`0x080C_05C8 + u8(co) * 32`) (`0x0801BEE4`).
pub fn coUnitPalettePtrAbi() callconv(.c) void {
    if (!abi.enter(0x0801BEE4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(coAliasRemapAbi, 0x0801BEEF)) return;
    abi.fetches(8);
    const co_idx: u8 = @truncate(rt.r[0]);
    const tbl = abi.read32(0x0801BEFC);
    const res = (@as(u32, co_idx) << 5) +% tbl;
    abi.setRegNz(&rt.r[0], res);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn callCoPortrait1BF50(comptime pool_r1_ref: ?u32, comptime const_r1: u32, comptime ret_addr: u32) void {
    abi.fetches(if (const_r1 == @as(u32, @bitCast(@as(i32, -1)))) 9 else 8);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    if (pool_r1_ref) |ref| {
        rt.r[1] = abi.read32(ref);
    } else {
        rt.r[1] = const_r1;
    }
    if (!abi.call(coEntityFundsSetAbi, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Look up CO table field `+0x0C` (`u16`, stride `292`) for entity `u8(r0)` (`0x0801BE50`).
pub fn coTableField0CLookupAbi() callconv(.c) void {
    if (!abi.enter(0x0801BE50)) return;
    abi.fetches(14);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(0x0801BE80);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), @truncate(rt.r[0]));
    rt.r[0] = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "co_id"));
    if (!abi.call(coAliasRemapAbi, 0x0801BE69)) return;

    abi.fetches(14);
    const co_idx = rt.r[0] & 0xFF;
    rt.r[0] = abi.read16(rt.r[4] +% (co_idx * 292) +% 0xC);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Apply CO visual sheet preset `0x08038074` for CO `u8(r0)` (`0x08038064`).
pub fn coVisualSheetPresetAbi() callconv(.c) void {
    if (!abi.enter(0x08038064)) return;
    callCoPortrait1BF50(0x08038074, 0, 0x08038071);
}

/// Reset CO visual sheet (`-1`) for CO `u8(r0)` (`0x08038078`).
pub fn coVisualSheetResetAbi() callconv(.c) void {
    if (!abi.enter(0x08038078)) return;
    callCoPortrait1BF50(null, @bitCast(@as(i32, -1)), 0x08038087);
}

/// Clear CO visual sheet (`0`) for CO `u8(r0)` (`0x0803808C`).
pub fn coVisualSheetClearAbi() callconv(.c) void {
    if (!abi.enter(0x0803808C)) return;
    callCoPortrait1BF50(null, 0, 0x08038099);
}

fn popReturnR1Co() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn callAudioC4ThenVoid(comptime next_fn: fn () callconv(.c) void, comptime ret1: u32, comptime ret2: u32) void {
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0xC4);
    if (!abi.call(sound.playSignedSfxAbi, ret1)) return;
    abi.fetches(4);
    if (!abi.call(next_fn, ret2)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Trigger CO portrait setup `0x0801B8D4` and clear via `0x0801B9E0([0x0801B8D0], 0)` (`0x0801B8BC`).
pub fn coPortraitSetupAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x0801B8BC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!unit.records.lookupUnitRecordCall(0x0801B8C3)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x0801B8D0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(coNameLengthQueryAbi, 0x0801B8CB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Look up CO table field via `0x0801BE50(u8(r0))` and forward `i16` to `0x0803D890` (`0x0801BE88`).
pub fn coThemeBgmTriggerAbi() callconv(.c) void {
    if (!abi.enter(0x0801BE88)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(coTableField0CLookupAbi, 0x0801BE93)) return;
    abi.fetches(6);
    const s: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[0], s);
    if (!abi.call(sound.triggerOrDeferBgmAbi, 0x0801BE9B)) return;
    abi.fetches(4);
    popReturnR1Co();
}

/// Upload `0x200`-byte CO tag tiles `0x0801BEA0(u16(r0))` to `[0x0801BF28] + u16(r1) * 0x20` (`0x0801BF00`).
pub fn coTagTilesUploadAbi() callconv(.c) void {
    if (!abi.enter(0x0801BF00)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] &= 0xFFFF;
    const dst_idx = rt.r[1] & 0xFFFF;
    rt.updateNz(dst_idx);
    rt.r[4] = dst_idx;
    if (!abi.call(coTagOverlayPtrAbi, 0x0801BF11)) return;
    abi.fetches(10);
    rt.r[4] = (dst_idx << 5) +% abi.read32(0x0801BF28);
    rt.r[1] = rt.r[4];
    abi.setRegNz(&rt.r[2], 0x200);
    if (!dma.enqueueOrCopyAbiCall(0x0801BF21)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload CO unit palette `0x0801BEE4(u16(r0))` to OBJ palette slot `(u16(r1) + 0x10) << 5` via `0x08011330` (`0x0801BF2C`).
pub fn coUnitPaletteUploadSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0801BF2C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] &= 0xFFFF;
    const pal_idx = rt.r[1] & 0xFFFF;
    rt.updateNz(pal_idx);
    rt.r[4] = pal_idx;
    if (!abi.call(coUnitPalettePtrAbi, 0x0801BF3D)) return;
    abi.fetches(9);
    rt.r[4] = (((pal_idx +% 0x10) << 21) >> 16);
    rt.r[1] = rt.r[4];
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0801BF4B)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Play SFX `0x23`, set flag via `0x080353A8(1)`, and update CO state `0x0801C150` (`0x0801C19C`).
pub fn coPlaySfxAndSpawnPromptAbi() callconv(.c) void {
    if (!abi.enter(0x0801C19C)) return;
    abi.fetches(6);
    abi.pushLr();
    if (!sound.playSfxCall(0x23, 0x0801C1A5)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(turn.phase_ui.turnSpawnPromptProcWithWeatherAbi, 0x0801C1AB)) return;
    abi.fetches(4);
    if (!abi.call(unit.overlay.unitOverlayScrollResetAndRefreshAbi, 0x0801C1AF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play SFX `0xC4` and enter CO substate `0x0801C188` (`0x0801C1B4`).
pub fn coPlaySfxAndEnterSubstateAAbi() callconv(.c) void {
    if (!abi.enter(0x0801C1B4)) return;
    callAudioC4ThenVoid(unit.overlay.unitOverlayProcSpawnBaseAbi, 0x0801C1BD, 0x0801C1C1);
}

/// Tear down BG layers (`0x08011910`, `0x08011804`) and spawn CO panel proc `[0x0801C924]` (`0x0801C910`).
pub fn coTeardownBgAndSpawnPanelAbi() callconv(.c) void {
    if (!abi.enter(0x0801C910)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.winBoxStyleInitAAbi, 0x0801C917)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0801C91B)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0801C924);
    if (!proc.killProcByCallbackCall(0x0801C921)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Play SFX `0xC4` and enter CO substate `0x0801C150` (`0x0801C93C`).
pub fn coPlaySfxAndEnterSubstateBAbi() callconv(.c) void {
    if (!abi.enter(0x0801C93C)) return;
    callAudioC4ThenVoid(unit.overlay.unitOverlayScrollResetAndRefreshAbi, 0x0801C945, 0x0801C949);
}

/// Unpack both CO screen buffers `[0x0801CA2C]` and `[0x0801CA30]` via `0x0800FC9C` (`0x0801CA18`).
pub fn coUnpackScreenBuffersAbi() callconv(.c) void {
    if (!abi.enter(0x0801CA18)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0801CA2C);
    if (!abi.call(hw.setHBlankHookAbi, 0x0801CA21)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0801CA30);
    if (!abi.call(hw.setHBlankHookAbi, 0x0801CA27)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload CO unit palette `0x0801BEE4(u16(r0))` to OBJ palette `(r1 & 0xF) + 0x10` via `0x08011330` (`0x0806C9A0`).
pub fn coObjPaletteBankUploadAbi() callconv(.c) void {
    if (!abi.enter(0x0806C9A0)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const pal_slot = rt.r[1] & 0xF;
    rt.r[4] = pal_slot;
    rt.updateNz(pal_slot);
    rt.r[0] &= 0xFFFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(coUnitPalettePtrAbi, 0x0806C9AF)) return;

    abi.fetches(8);
    const dst = (pal_slot +% 0x10) << 5;
    rt.r[4] = dst;
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0806C9BB)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Upload `0x200`-byte CO tag tiles `0x0801BEA0(u16(r0))` to masked OBJ VRAM slot (`0x0806CA08`).
pub fn coTagTilesMaskedUploadAbi() callconv(.c) void {
    if (!abi.enter(0x0806CA08)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot = abi.read32(0x0806CA34) & rt.r[1];
    rt.r[4] = slot;
    rt.updateNz(slot);
    rt.r[0] &= 0xFFFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(coTagOverlayPtrAbi, 0x0806CA17)) return;

    abi.fetches(14);
    const dst = ((slot << 5) | (@as(u32, 0x80) << 9)) +% (@as(u32, 0xC0) << 19);
    rt.r[4] = dst;
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[2], @as(u32, 0x80) << 2);
    if (!dma.enqueueOrCopyAbiCall(0x0806CA2F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Decompress CO graphic `0x0801BEBC(u8(r0), u8(r1))` to `[0x0806CA60] + masked(r2) * 32` (`0x0806CA38`).
pub fn coGraphicDecompressMaskedAbi() callconv(.c) void {
    if (!abi.enter(0x0806CA38)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot = abi.read32(0x0806CA5C) & rt.r[2];
    rt.r[4] = slot;
    rt.r[0] &= 0xFF;
    rt.r[1] &= 0xFF;
    rt.updateNz(rt.r[1]);
    if (!abi.call(coSubtableEntryReadAbi, 0x0806CA4B)) return;

    abi.fetches(8);
    const dst = (slot << 5) +% abi.read32(0x0806CA60);
    rt.r[4] = dst;
    rt.r[1] = dst;
    if (!dma.copyVramCheckedCall(0x0806CA57)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// LZ77-decompress CO asset `[0x0806CD4C][r0 * 36]` to tile `r1` and upload palette `0x0801BEE4` to `r2` (`0x0806CD10`).
pub fn coAssetLz77AndPaletteUploadAbi() callconv(.c) void {
    if (!abi.enter(0x0806CD10)) return;
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const co_id = rt.r[0];
    const pal_slot = rt.r[2];
    rt.r[4] = co_id;
    rt.r[5] = pal_slot;
    const tbl = abi.read32(0x0806CD4C);
    rt.r[0] = abi.read32((co_id *% 36) +% tbl);
    rt.r[1] = (rt.r[1] << 5) +% (@as(u32, 0xC0) << 19);
    abi.setRegNz(&rt.r[2], @as(u32, 0xC0) << 19);
    if (!hw.syncDisplayRegCall(0x0806CD2F)) return;

    abi.fetches(7);
    const co_u16 = co_id & 0xFFFF;
    rt.r[4] = co_u16;
    abi.copyRegFlags(&rt.r[0], co_u16);
    if (!abi.call(coUnitPalettePtrAbi, 0x0806CD39)) return;

    abi.fetches(8);
    const pal_off = (pal_slot << 21) >> 16;
    rt.r[5] = pal_off;
    rt.updateNz(pal_off);
    abi.copyRegFlags(&rt.r[1], pal_off);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0806CD45)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Load CO icon `0x08051E58(u16(r0))` and LZ77-decompress to VRAM tile `r1` via `0x0800FE18` (`0x0806CE84`).
pub fn coIconLoadAndDecompressAbi() callconv(.c) void {
    if (!abi.enter(0x0806CE84)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tile_idx = rt.r[1];
    rt.r[4] = tile_idx;
    rt.r[0] &= 0xFFFF;
    rt.updateNz(rt.r[0]);
    if (!abi.call(ui.design_maps.uiDlgDesignCardStep59Abi, 0x0806CE91)) return;

    abi.fetches(9);
    const dst = (tile_idx << 5) +% (@as(u32, 0xC0) << 19);
    rt.r[4] = dst;
    rt.r[1] = dst;
    if (!hw.syncDisplayRegCall(0x0806CE9F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA UI graphic `[0x0801C5A0]` into BG char bank `[0x0801C5A4]`, fill frame `0x08010C18`, upload palette `0x100`, flush BG (`0x0801C55C`).
pub fn coUploadPanelFrameAndBgAbi() callconv(.c) void {
    if (!abi.enter(0x0801C55C)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;

    const char_bank = ((abi.read32(abi.read32(0x0801C5A4)) << 28) >> 30) << 14;
    rt.r[0] = abi.read32(0x0801C5A0);
    rt.r[1] = char_bank +% abi.read32(0x0801C5A8);
    abi.setRegNz(&rt.r[2], @as(u32, 0x80) << 4);
    if (!dma.enqueueOrCopyAbiCall(0x0801C579)) return;

    abi.fetches(10);
    abi.write32(rt.r[13], abi.read32(0x0801C5B4));
    rt.r[0] = abi.read32(0x0801C5AC);
    rt.r[1] = abi.read32(0x0801C5B0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x0801C589)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0801C5B8);
    abi.setRegNz(&rt.r[1], @as(u32, 0x80) << 1);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0801C595)) return;

    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0801C599)) return;

    abi.fetches(5);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Decompress CO panel graphics (`0x0800FE24`) and upload CO palette (`0x08011330`) (`0x0803BC48`).
pub fn coPanelGfxAndPaletteUploadAbi() callconv(.c) void {
    if (!abi.enter(0x0803BC48)) return;
    abi.fetches(28);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const co_idx = rt.r[0] & 0xFF;
    const pal_idx = rt.r[1] & 0xFF;
    const tile_idx = rt.r[2] & 0xFFFF;
    const pal_slot = rt.r[3] & 0xFFFF;
    abi.write32(abi.read32(0x0803BCAC), 0);
    const vram_base = abi.read32(0x0803BCB4);
    rt.r[0] = abi.read32(abi.read32(0x0803BCB0) +% (co_idx << 2));
    rt.r[1] = (tile_idx << 5) +% vram_base;
    if (!dma.copyVramCheckedCall(0x0803BC7D)) return;

    abi.fetches(13);
    rt.r[0] = (pal_idx << 5) +% abi.read32(0x0803BCB8);
    abi.setRegNz(&rt.r[1], ((pal_slot +% 0x10) << 21) >> 16);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x0803BC93)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(0x0803BCBC);
    rt.r[1] = ((tile_idx +% 0x80) << 5) +% vram_base;
    if (!dma.copyVramCheckedCall(0x0803BCA1)) return;

    abi.fetches(7);
    rt.r[3] = abi.read32(rt.r[13]);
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

/// Compute CO Power charge threshold (`i32`) for `army_slot` scaled by repeat uses.
pub fn getCoPowerCostNative(army_slot: u8) i32 {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const uses_raw = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "counter25"));
    const uses_i8: i8 = @bitCast(uses_raw);
    const scale: u32 = if (uses_i8 <= 9) types.CoPower.costScalePct(uses_raw) else 0xC8;
    const co_id = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "co_id"));
    const base_cost = mem.readU32(types.CoPower.entryAddr(co_id) +% types.CoPower.base_cost_off);
    return @divTrunc(@as(i32, @bitCast(base_cost *% scale)), 100);
}

/// Return `1` if `army_slot` has charged enough CO Power funds (`0x0801C07C`).
pub fn isCoPowerReadyNative(army_slot: u8) u8 {
    const cur: i32 = @bitCast(getCoMeterNative(army_slot));
    return if (cur >= getCoPowerCostNative(army_slot)) 1 else 0;
}

/// Add `amount` to `army_slot` CO Power meter (`+0x20`), clamped to current CO Power cost (`0x0801BF68`).
pub fn addCoPowerMeterNative(army_slot: u8, amount: i32) void {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off) == 0) return;
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    if (mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "active_flag")) != 0) return;
    const cur: i32 = @bitCast(mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "funds")));
    if (cur < 0) return;
    const cost = getCoPowerCostNative(army_slot);
    const sum = cur +% amount;
    const clamped: i32 = if (sum <= cost) sum else cost;
    mem.writeU32(slot_addr +% @offsetOf(types.UnitEntity, "funds"), @bitCast(clamped));
}

/// Add `r1` to army `u8(r0)` CO Power meter, clamped to CO Power cost (`0x0801BF68`).
pub fn addCoPowerMeter() callconv(.c) void {
    if (!abi.enter(0x0801BF68)) return;
    if (comptime hal.config.is_native) {
        addCoPowerMeterNative(@truncate(rt.r[0]), @bitCast(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(12);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const amount: i32 = @bitCast(rt.r[1]);
    const army: u8 = @truncate(rt.r[0]);
    rt.r[8] = rt.r[1];
    rt.r[6] = army;
    const powers_on = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_powers_enabled_off);
    rt.r[0] = powers_on;
    rt.cpuSub(null, powers_on, 0, true);
    if (powers_on != 0) {
        abi.fetches(5);
        rt.r[0] = army;
        if (!abi.call(state.init.stateEntityReadByte1EAbi, 0x0801BF83)) return;
        abi.fetches(5);
        const active_masked = (rt.r[0] << 16) >> 16;
        rt.r[0] = rt.r[0] << 16;
        rt.cpuSub(null, active_masked, 0, true);
        if (active_masked == 0) {
            abi.fetches(11);
            const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army);
            const cur: i32 = @bitCast(mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "funds")));
            rt.r[4] = @bitCast(cur);
            rt.r[5] = @as(u32, army) *% @as(u32, types.entity_stride);
            rt.r[7] = types.addr.entity_table_ptr;
            rt.cpuSub(null, @bitCast(cur), 0, true);
            if (cur >= 0) {
                abi.fetches(6);
                rt.r[4] = @bitCast(cur +% amount);
                rt.r[0] = army;
                if (!abi.call(getCoPowerCost, 0x0801BFA3)) return;
                abi.fetches(4);
                const cost: i32 = @bitCast(rt.r[0]);
                const sum: i32 = cur +% amount;
                rt.cpuSub(null, @bitCast(sum), @bitCast(cost), true);
                if (sum > cost) {
                    abi.fetches(5);
                    rt.r[0] = army;
                    if (!abi.call(getCoPowerCost, 0x0801BFAD)) return;
                } else {
                    abi.fetches(6);
                    abi.setRegNz(&rt.r[0], @bitCast(sum));
                }
                abi.fetches(8);
                rt.r[1] = slot_addr;
                abi.write32(slot_addr +% @offsetOf(types.UnitEntity, "funds"), rt.r[0]);
            }
        }
    }
    abi.fetches(7);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Mark CO Power as used for `army_slot` if not yet used and gauge is full (`0x0801C0A4`).
pub fn tryActivateCoPowerNative(army_slot: u8) u8 {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    if (mem.readU8(slot_addr +% types.UnitEntity.co_power_used_off) != 0) return 0;
    if (isCoPowerReadyNative(army_slot) == 0) return 0;
    mem.writeU8(slot_addr +% types.UnitEntity.co_power_used_off, 1);
    return 1;
}

/// Mark CO Power as used (`+0x24 = 1`) for army `u8(r0)` if eligible and ready (`0x0801C0A4`).
pub fn tryActivateCoPower() callconv(.c) void {
    if (!abi.enter(0x0801C0A4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = tryActivateCoPowerNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(15);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const army: u8 = @truncate(rt.r[0]);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army);
    const used = mem.readU8(slot_addr +% types.UnitEntity.co_power_used_off);
    rt.r[2] = army;
    rt.r[4] = @as(u32, army) *% @as(u32, types.entity_stride);
    rt.r[5] = types.addr.entity_table_ptr;
    rt.r[0] = used;
    rt.cpuSub(null, used, 0, true);
    var res: u32 = 0;
    if (used == 0) {
        abi.fetches(5);
        rt.r[0] = army;
        if (!abi.call(isCoPowerReady, 0x0801C0C5)) return;
        abi.fetches(5);
        const ready = @as(u8, @truncate(rt.r[0]));
        rt.cpuSub(null, ready, 0, true);
        if (ready != 0) {
            abi.fetches(9);
            abi.write8(slot_addr +% types.UnitEntity.co_power_used_off, 1);
            rt.r[1] = 1;
            res = 1;
        } else {
            abi.fetches(3);
        }
    } else {
        abi.fetches(3);
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}

/// Temporarily grant max army funds, heal `unit_ptr` by CO Power heal formula, then restore funds (`0x0801C264`).
pub fn applyCoPowerHealUnitNative(unit_ptr: u32) void {
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const saved_gold = mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "gold"));
    mem.writeU32(slot_addr +% @offsetOf(types.UnitEntity, "gold"), types.max_army_funds);

    const unit_type = mem.readU8(unit_ptr);
    const unit_mod = @as(i8, @bitCast(mem.readU8(unitModifierPtrNative(active_army, unit_type) +% 0x04)));
    const off = armyCoTableOffsetNative(active_army);
    const co_heal: i32 = mem.readU8(types.addr.co_data_table +% off.co_off +% off.active_off +% types.CoPower.heal_bonus_off);
    const heal_steps: u16 = @truncate(@as(u32, @bitCast(@as(i32, unit_mod) +% co_heal +% 2)));
    _ = unit.records.repairUnitHpNative(unit_ptr, heal_steps, 0);

    const end_army = mem.readU16(types.addr.active_cursor_state);
    const end_slot = mem.entitySlotAddr(mem.entityTableBase(), end_army);
    mem.writeU32(end_slot +% @offsetOf(types.UnitEntity, "gold"), saved_gold);
}

/// Apply CO Power heal step formula to unit `r0` while temporarily shielding army gold (`0x0801C264`).
pub fn applyCoPowerHealUnit() callconv(.c) void {
    if (!abi.enter(0x0801C264)) return;
    if (comptime hal.config.is_native) {
        applyCoPowerHealUnitNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(37);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    const unit_ptr = rt.r[0];
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), active_army);
    const saved_gold = mem.readU32(slot_addr +% @offsetOf(types.UnitEntity, "gold"));
    abi.write32(slot_addr +% @offsetOf(types.UnitEntity, "gold"), types.max_army_funds);

    const unit_type = mem.readU8(unit_ptr);
    const unit_mod: i32 = @as(i8, @bitCast(mem.readU8(unitModifierPtrNative(active_army, unit_type) +% 0x04)));
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    abi.fetches(if (co_enabled) @as(u32, 32) else 22);
    const off = armyCoTableOffsetNative(active_army);
    const co_heal: i32 = mem.readU8(types.addr.co_data_table +% off.co_off +% off.active_off +% types.CoPower.heal_bonus_off);
    const heal_steps: u32 = @bitCast(@as(i32, (@as(i16, @truncate(unit_mod +% co_heal +% 2)))));
    rt.r[0] = unit_ptr;
    rt.r[1] = heal_steps;
    rt.r[2] = 0;
    rt.r[8] = types.addr.battle_ui_state;
    rt.r[9] = saved_gold;
    rt.r[12] = unit_ptr;
    if (!abi.call(unit.records.repairUnitHp, 0x0801C327)) return;

    abi.fetches(17);
    const end_army = mem.readU16(types.addr.active_cursor_state);
    const end_slot = mem.entitySlotAddr(mem.entityTableBase(), end_army);
    abi.write32(end_slot +% @offsetOf(types.UnitEntity, "gold"), saved_gold);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Return current CO Power charge threshold in `r0` for army `i8(r0)`, scaled by repeat-use factor (`0x0801C018`).
pub fn getCoPowerCost() callconv(.c) void {
    if (!abi.enter(0x0801C018)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(4);
    const army: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    const army_u: u32 = @bitCast(army);
    rt.r[0] = army_u;
    if (!abi.call(state.init.stateEntityReadByte25Abi, 0x0801C025)) return;
    abi.fetches(6);
    const uses_first: i32 = @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))));
    var scale: u32 = types.CoPower.costScalePct(0);
    if (uses_first <= 9) {
        abi.fetches(5);
        rt.r[0] = army_u;
        if (!abi.call(state.init.stateEntityReadByte25Abi, 0x0801C037)) return;
        abi.fetches(11);
        const uses: u8 = @truncate(rt.r[0]);
        scale = types.CoPower.costScalePct(uses);
    } else {
        abi.fetches(4);
        scale = 0xC8;
    }
    abi.fetches(21);
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_u);
    const co_id = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "co_id"));
    const base_cost = mem.readU32(types.CoPower.entryAddr(co_id) +% types.CoPower.base_cost_off);
    rt.r[2] = types.addr.co_data_table +% 8;
    rt.r[3] = scale;
    abi.setRegNz(&rt.r[0], base_cost *% scale);
    abi.setRegNz(&rt.r[1], 0x64);
    if (!bios.divSwiCall(0x0801C06F)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` in `r0` if army `u8(r0)` has charged enough funds/stars for CO Power (`0x0801C07C`).
pub fn isCoPowerReady() callconv(.c) void {
    if (!abi.enter(0x0801C07C)) return;
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const army = rt.r[0] & 0xFF;
    rt.r[0] = army;
    if (!abi.call(coEntityFundsReadAbi, 0x0801C08B)) return;
    abi.fetches(6);
    const current_meter = rt.r[0];
    rt.r[0] = army;
    if (!abi.call(getCoPowerCost, 0x0801C093)) return;
    abi.fetches(4);
    const cost = rt.r[0];
    rt.cpuSub(null, current_meter, cost, true);
    const ready: u32 = if (rt.CPU_N == rt.CPU_V) 1 else 0;
    abi.fetches(if (ready == 1) @as(u32, 3) else 4);
    abi.setRegNz(&rt.r[0], ready);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}


/// Compute CO descriptor byte offset and CO-Power active offset for `army_slot`.
pub fn armyCoTableOffsetNative(army_slot: u16) struct { co_off: u32, active_off: u32 } {
    const slot_addr = mem.entitySlotAddr(mem.entityTableBase(), army_slot);
    const active: u32 = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "active_flag"));
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_id = mem.readU8(slot_addr +% @offsetOf(types.UnitEntity, "co_id"));
    return .{
        .co_off = types.CoPower.coOffset(co_id, co_enabled),
        .active_off = active *% types.CoPower.power_active_stride,
    };
}

/// Return ROM address of the CO per-unit modifier struct for `(army_slot, unit_type)`.
pub fn unitModifierPtrNative(army_slot: u16, unit_type: u8) u32 {
    const off = armyCoTableOffsetNative(army_slot);
    const entry_ptr = types.addr.co_data_table +% types.CoPower.unit_mod_table_off +%
        (@as(u32, unit_type) << 2) +% off.active_off +% off.co_off;
    return mem.readU32(entry_ptr);
}

/// Compute CO-modified terrain defense stars (`0` for air units, capped at `50`) for `(army_slot, terrain_id, unit_type)`.
pub fn getTerrainDefenseStarsNative(army_slot: u16, terrain_id: i8, unit_type: u8) i8 {
    if (mem.readU8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.move_domain_off) == 0x10) {
        return 0;
    }
    const terrain_entry = types.addr.terrain_stats_table +%
        @as(u32, @bitCast(@as(i32, terrain_id) *% @as(i32, types.terrain_stats_stride)));
    const base: i32 = @as(i8, @bitCast(mem.readU8(terrain_entry +% types.terrain_defense_stars_off)));
    const co_bonus: i32 = mem.readU8(unitModifierPtrNative(army_slot, unit_type) +% types.CoPower.mod_defense_stars_off);
    const total = base + co_bonus;
    if (total > 49) return 50;
    return @as(i8, @bitCast(@as(u8, @truncate(@as(u32, @bitCast(total))))));
}

fn coEffectiveMaxRangeNative(unit_ptr: u32, unit_type: u8, base_max_range: u8) i32 {
    if (base_max_range <= 1) return base_max_range;
    const unit_list_base = mem.readU32(types.addr.unit_list_ptr);
    const army_slot: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(unit_ptr -% unit_list_base));
    const mod_ptr = unitModifierPtrNative(army_slot, unit_type);
    const range_mod: i8 = @bitCast(mem.readU8(mod_ptr +% types.CoPower.mod_range_bonus_off));
    return @as(i32, base_max_range) + @as(i32, range_mod);
}

/// Return CO-adjusted maximum attack range for `unit_ptr`.
pub fn effectiveMaxRangeNative(unit_ptr: u32) i32 {
    const unit_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(unit_type);
    return coEffectiveMaxRangeNative(unit_ptr, unit_type, mem.readU8(stats +% types.UnitStats.max_range_off));
}

/// Return true if `unit_ptr` can perform a direct-fire attack considering CO range modifiers and ammo.
pub fn canDirectUnitFireNative(unit_ptr: u32) bool {
    const unit_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(unit_type);
    if (mem.readU8(stats +% types.UnitStats.has_secondary_weapon_off) == 1) return true;
    const eff_range = coEffectiveMaxRangeNative(unit_ptr, unit_type, mem.readU8(stats +% types.UnitStats.max_range_off));
    if (eff_range > 1) return false;
    return types.UnitRecord.hasPrimaryAmmo(mem.readU16(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags")));
}

/// Return true if `unit_ptr` can perform an indirect-fire attack considering CO range modifiers and ammo.
pub fn canIndirectUnitFireNative(unit_ptr: u32) bool {
    const unit_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(unit_type);
    const eff_range = coEffectiveMaxRangeNative(unit_ptr, unit_type, mem.readU8(stats +% types.UnitStats.max_range_off));
    if (eff_range == 1) return false;
    return types.UnitRecord.hasPrimaryAmmo(mem.readU16(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags")));
}

/// Return CO-modified terrain defense stars (`r0=army_slot, r1=terrain_id, r2=unit_type`, `0x08022A58`).
pub fn getTerrainDefenseStars() callconv(.c) void {
    if (!abi.enter(0x08022A58)) return;
    if (comptime hal.config.is_native) {
        const res = getTerrainDefenseStarsNative(
            @truncate(rt.r[0]),
            @as(i8, @bitCast(@as(u8, @truncate(rt.r[1])))),
            @truncate(rt.r[2]),
        );
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    abi.fetches(22);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    const army_slot: u16 = @truncate(rt.r[0]);
    const terrain_raw: u8 = @truncate(rt.r[1]);
    const unit_type: u8 = @truncate(rt.r[2]);
    const domain = mem.readU8(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.move_domain_off);
    rt.cpuSub(null, domain, 0x10, true);
    if (domain == 0x10) {
        abi.fetches(4);
        rt.r[1] = types.addr.unit_stats_table;
        rt.r[2] = unit_type;
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(42);
        const terrain_i8: i8 = @bitCast(terrain_raw);
        const terrain_entry = types.addr.terrain_stats_table +%
            @as(u32, @bitCast(@as(i32, terrain_i8) *% @as(i32, types.terrain_stats_stride)));
        const base_stars: i32 = @as(i8, @bitCast(mem.readU8(terrain_entry +% types.terrain_defense_stars_off)));
        const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        abi.fetches(if (co_enabled) @as(u32, 10) else 5);
        const mod_ptr = unitModifierPtrNative(army_slot, unit_type);
        const co_bonus: i32 = mem.readU8(mod_ptr +% types.CoPower.mod_defense_stars_off);
        const raw_sum: u32 = @as(u32, @intCast(co_bonus)) +% @as(u32, @bitCast(base_stars));
        rt.cpuSub(null, raw_sum, 0x31, true);
        if (!rt.CPU_Z and rt.CPU_N == rt.CPU_V) {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x32);
        } else {
            abi.fetches(35);
            abi.fetches(if (co_enabled) @as(u32, 10) else 5);
            const sum_i8: i8 = @bitCast(@as(u8, @truncate(raw_sum)));
            const off = armyCoTableOffsetNative(army_slot);
            rt.r[2] = (@as(u32, unit_type) << 2) +% off.active_off;
            rt.r[3] = mem.readU8(terrain_entry +% types.terrain_defense_stars_off);
            rt.r[12] = @bitCast(base_stars);
            abi.setRegNz(&rt.r[0], @bitCast(@as(i32, sum_i8)));
        }
    }
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.fetches(9);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

fn coFireCheckAbi(comptime is_direct: bool) void {
    abi.fetches(13);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const unit_ptr = rt.r[0];
    const unit_type = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(unit_type);
    if (is_direct and mem.readU8(stats +% types.UnitStats.has_secondary_weapon_off) == 1) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], 1);
        abi.fetches(5);
        rt.r[4] = abi.popReg();
        rt.r[5] = abi.popReg();
        rt.r[6] = abi.popReg();
        abi.popReturnR1();
        return;
    }
    abi.fetches(5);
    const base_max = mem.readU8(stats +% types.UnitStats.max_range_off);
    var eff_range: i32 = base_max;
    if (base_max > 1) {
        abi.fetches(32);
        const unit_list_base = mem.readU32(types.addr.unit_list_ptr);
        const army_slot: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(unit_ptr -% unit_list_base));
        const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
        abi.fetches(if (co_enabled) @as(u32, 9) else 4);
        abi.fetches(12);
        const mod_ptr = unitModifierPtrNative(army_slot, unit_type);
        const range_mod: i8 = @bitCast(mem.readU8(mod_ptr +% types.CoPower.mod_range_bonus_off));
        eff_range = @as(i32, base_max) + @as(i32, range_mod);
    } else {
        abi.fetches(3);
    }
    abi.fetches(4);
    const eff_u: u32 = @bitCast(eff_range);
    rt.cpuSub(null, eff_u, 1, true);
    const need_ammo = if (is_direct) !(!rt.CPU_Z and rt.CPU_N == rt.CPU_V) else rt.CPU_Z == false;
    var res: u32 = 0;
    if (need_ammo) {
        abi.fetches(8);
        const hp_state = mem.readU16(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags"));
        const masked = hp_state & 0x0780;
        rt.r[2] = base_max;
        rt.r[3] = 0x0780;
        rt.cpuSub(null, masked, 0, true);
        if (masked != 0) {
            abi.fetches(3);
            res = 1;
        } else {
            abi.fetches(4);
        }
    } else {
        abi.fetches(4);
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` in `r0` if unit `r0` can direct-fire (`0x08025714`).
pub fn canDirectUnitFire() callconv(.c) void {
    if (!abi.enter(0x08025714)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canDirectUnitFireNative(rt.r[0]));
        abi.retLr();
        return;
    }
    coFireCheckAbi(true);
}

/// Return `1` in `r0` if unit `r0` can indirect-fire (`0x080257C8`).
pub fn canIndirectUnitFire() callconv(.c) void {
    if (!abi.enter(0x080257C8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(canIndirectUnitFireNative(rt.r[0]));
        abi.retLr();
        return;
    }
    coFireCheckAbi(false);
}



fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}

fn callIndirectAbi(fn_addr: u32, arg0: u32, ret_addr: u32) bool {
    const target = dispatch.recompLookupFn(fn_addr & ~@as(u32, 1)) orelse
        @panic("co: indirect CO power target missing from dispatch.bx_table");
    rt.r[0] = arg0;
    return callAbiPreservingLr(target, ret_addr);
}

fn findProcSlotByScript(script_start: u32) i8 {
    var idx: u8 = 0;
    while (idx < types.proc_slot_count) : (idx += 1) {
        const slot_addr = mem.procSlotAddr(idx);
        if (mem.readU32(slot_addr +% @offsetOf(types.ProcSlot, "script_start")) == script_start) {
            return @bitCast(idx);
        }
    }
    return -1;
}

fn clearActiveProcOnIdle() void {
    const idx = mem.readU8(types.addr.active_proc_idx);
    mem.writeU32(mem.procSlotAddr(idx) +% @offsetOf(types.ProcSlot, "on_idle"), 0);
}

fn reduceUnitHpByDamage(unit_ptr: u32, dmg: i32) void {
    const hp_byte = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags"));
    const cur_hp: i32 = @intCast(hp_byte & 0x7F);
    const next_hp: u8 = if (cur_hp >= dmg +% 1)
        @as(u8, @truncate(@as(u32, @bitCast(cur_hp -% dmg)))) & 0x7F
    else
        1;
    mem.writeU8(unit_ptr +% @offsetOf(types.UnitRecord, "hp_flags"), (hp_byte & 0x80) | next_hp);
}

/// Return true if non-carried `unit_ptr` is a direct-combat unit eligible for Max's CO Power (`0x0801C1CC`).
pub fn isCoPowerDirectCombatUnitNative(unit_ptr: u32) bool {
    const status = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & types.UnitRecord.status_carried_mask) != 0) return false;
    return switch (mem.readU8(unit_ptr)) {
        1, 2, 10, 11, 15, 21 => false,
        else => true,
    };
}

/// Return `1` in `r0` if non-carried unit `r0` is direct-combat eligible (`0x0801C1CC`).
pub fn isCoPowerDirectCombatUnit() callconv(.c) void {
    if (!abi.enter(0x0801C1CC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isCoPowerDirectCombatUnitNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
    abi.setRegNz(&rt.r[0], 0x8);
    rt.r[2] = abi.read8(rt.r[1] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (!rt.CPU_Z) {
        abi.fetches(6);
        abi.setRegNz(&rt.r[0], 0x0);
        rt.recompReturn(rt.r[14]);
        return;
    }
    abi.fetches(5);
    rt.r[0] = abi.read8(rt.r[1] +% 0x0);
    const checks = [_]u32{ 1, 2, 10, 11, 15, 21 };
    for (checks) |ut| {
        rt.cpuSub(null, rt.r[0], ut, true);
        if (rt.CPU_Z) {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.recompReturn(rt.r[14]);
            return;
        }
        abi.fetches(4);
    }
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], 0x1);
    rt.recompReturn(rt.r[14]);
}

/// Return true if non-carried `unit_ptr` is an indirect-fire unit eligible for Grit's CO Power (`0x0801C1FC`).
pub fn isCoPowerIndirectUnitNative(unit_ptr: u32) bool {
    const status = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & types.UnitRecord.status_carried_mask) != 0) return false;
    return switch (mem.readU8(unit_ptr)) {
        10, 11, 15, 21 => true,
        else => false,
    };
}

/// Return `1` in `r0` if non-carried unit `r0` is an indirect-fire unit (`0x0801C1FC`).
pub fn isCoPowerIndirectUnit() callconv(.c) void {
    if (!abi.enter(0x0801C1FC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isCoPowerIndirectUnitNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
    abi.setRegNz(&rt.r[0], 0x8);
    rt.r[2] = abi.read8(rt.r[1] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (!rt.CPU_Z) {
        abi.fetches(7);
        abi.setRegNz(&rt.r[0], 0x0);
        rt.recompReturn(rt.r[14]);
        return;
    }
    abi.fetches(5);
    rt.r[0] = abi.read8(rt.r[1] +% 0x0);
    const checks = [_]u32{ 10, 11, 15, 21 };
    for (checks) |ut| {
        rt.cpuSub(null, rt.r[0], ut, true);
        if (rt.CPU_Z) {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.recompReturn(rt.r[14]);
            return;
        }
        abi.fetches(4);
    }
    abi.fetches(3);
    abi.setRegNz(&rt.r[0], 0x0);
    rt.recompReturn(rt.r[14]);
}

/// Return true if non-carried `unit_ptr` is a foot unit (`unit_type <= 2`) (`0x0801C224`).
pub fn isCoPowerFootUnitNative(unit_ptr: u32) bool {
    const status = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & types.UnitRecord.status_carried_mask) != 0) return false;
    return mem.readU8(unit_ptr) <= 2;
}

/// Return `1` in `r0` if non-carried unit `r0` is a foot unit (`0x0801C224`).
pub fn isCoPowerFootUnit() callconv(.c) void {
    if (!abi.enter(0x0801C224)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isCoPowerFootUnitNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
    abi.setRegNz(&rt.r[0], 0x8);
    rt.r[2] = abi.read8(rt.r[1] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (!rt.CPU_Z) {
        abi.fetches(7);
        abi.setRegNz(&rt.r[0], 0x0);
        rt.recompReturn(rt.r[14]);
        return;
    }
    abi.fetches(5);
    rt.r[1] = abi.read8(rt.r[1] +% 0x0);
    rt.cpuSub(null, rt.r[1], 0x2, true);
    if (!rt.CPU_C or rt.CPU_Z) {
        abi.fetches(6);
        abi.setRegNz(&rt.r[0], 0x1);
        rt.recompReturn(rt.r[14]);
        return;
    }
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 0x0);
    rt.recompReturn(rt.r[14]);
}

/// Return true if non-carried `unit_ptr` is a non-foot unit (`unit_type > 2`) that has acted (`0x0801C240`).
pub fn isCoPowerActedNonFootUnitNative(unit_ptr: u32) bool {
    const status = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & types.UnitRecord.status_carried_mask) != 0) return false;
    if (mem.readU8(unit_ptr) <= 2) return false;
    return (status & types.UnitRecord.status_acted_mask) != 0;
}

/// Return `1` in `r0` if non-carried unit `r0` is an acted non-foot unit (`0x0801C240`).
pub fn isCoPowerActedNonFootUnit() callconv(.c) void {
    if (!abi.enter(0x0801C240)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isCoPowerActedNonFootUnitNative(rt.r[0]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
    rt.r[2] = abi.read8(rt.r[1] +% 0x1);
    abi.setRegNz(&rt.r[0], 0x8);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (!rt.CPU_Z) {
        abi.fetches(6);
        abi.setRegNz(&rt.r[0], 0x0);
        rt.recompReturn(rt.r[14]);
        return;
    }
    abi.fetches(5);
    rt.r[1] = abi.read8(rt.r[1] +% 0x0);
    rt.cpuSub(null, rt.r[1], 0x2, true);
    if (!rt.CPU_C or rt.CPU_Z) {
        abi.fetches(6);
        abi.setRegNz(&rt.r[0], 0x0);
        rt.recompReturn(rt.r[14]);
        return;
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    if (rt.CPU_Z) {
        abi.fetches(6);
        abi.setRegNz(&rt.r[0], 0x0);
        rt.recompReturn(rt.r[14]);
        return;
    }
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 0x1);
    rt.recompReturn(rt.r[14]);
}

/// Initialize CO Power per-unit effect proc `proc_ptr` or cancel if CO has no unit effect (`0x0801C35C`).
pub fn initCoPowerUnitEffectProcNative(proc_ptr: u32) void {
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const co_id = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active_army) +% @offsetOf(types.UnitEntity, "co_id"));
    const entry = types.addr.co_power_proc_table +% @as(u32, co_id) *% types.CoPower.power_proc_stride;
    const fn1 = mem.readU32(entry +% 4);
    if (fn1 != 0) {
        rt.r[0] = mem.readU8(entry);
        rt.r[1] = mem.readU8(entry +% 1);
        _ = callAbiPreservingLr(unit.overlay.unitMarkerIconSpawnAAbi, 0x0801C3AF);
        mem.writeU16(proc_ptr +% types.ProcSlot.param_22_off, 1);
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, 0);
    } else {
        _ = callAbiPreservingLr(turn.phase_ui.turnDecrementRefLockAbi, 0x0801C387);
        mem.writeU16(types.addr.co_power_proc_flag_31f4, 0);
        rt.r[0] = proc_ptr;
        _ = callAbiPreservingLr(proc.procWakeByScriptDefAbi, 0x0801C391);
    }
}

/// Initialize CO Power unit-effect proc `r0` (`0x0801C35C`).
pub fn initCoPowerUnitEffectProc() callconv(.c) void {
    if (!abi.enter(0x0801C35C)) return;
        initCoPowerUnitEffectProcNative(rt.r[0]);
        abi.retLr();
}

/// Step CO Power per-unit effect proc `proc_ptr` across active army unit slots (`0x0801C3BC`).
pub fn stepCoPowerUnitEffectProcNative(proc_ptr: u32) void {
    const prev_timer = mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off);
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, prev_timer +% 1);
    if (findProcSlotByScript(types.addr.co_power_wait_proc_def) != -1) return;

    const timer: i16 = @bitCast(mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off));
    if (timer <= 4) return;
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, 0);

    var slot_idx: i16 = @bitCast(mem.readU16(proc_ptr +% types.ProcSlot.param_22_off));
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const active_base = mem.readU16(types.addr.active_army_unit_base);

    while (slot_idx <= @as(i16, types.army_unit_slot_count)) {
        const unit_idx: i32 = @as(i32, active_base) + @as(i32, slot_idx);
        const unit_ptr = unit_list +% @as(u32, @bitCast(unit_idx *% @as(i32, types.unit_record_stride)));
        if (mem.readU8(unit_ptr) != 0) {
            const active_army = mem.readU16(types.addr.active_cursor_state);
            const co_id = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active_army) +% @offsetOf(types.UnitEntity, "co_id"));
            const entry = types.addr.co_power_proc_table +% @as(u32, co_id) *% types.CoPower.power_proc_stride;
            const fn1 = mem.readU32(entry +% 4);
            if (!callIndirectAbi(fn1, unit_ptr, 0x0801C447)) return;
            if (@as(u8, @truncate(rt.r[0])) != 0) {
                const ux = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
                const uy = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
                const ws = mem.cameraStateAddr();
                const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, uy));
                const fog_vis = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% row_off +% ux);
                const status = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status"));
                const fn2 = mem.readU32(entry +% 8);

                if (fog_vis != 0 and (status & types.UnitRecord.status_carried_mask) == 0) {
                    rt.r[0] = ux;
                    rt.r[1] = uy;
                    if (!callAbiPreservingLr(ui.hud.focusCursorAndPanCamera, 0x0801C4C9)) return;
                    if (findProcSlotByScript(types.addr.co_power_wait_proc_def) != -1) return;
                    if (!callIndirectAbi(fn2, unit_ptr, 0x0801C4FD)) return;
                    rt.r[0] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
                    rt.r[1] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
                    if (!callAbiPreservingLr(unit.overlay.unitMarkerIconSpawnBAbi, 0x0801C505)) return;
                } else {
                    if (!callIndirectAbi(fn2, unit_ptr, 0x0801C49B)) return;
                }
                slot_idx +%= 1;
                mem.writeU16(proc_ptr +% types.ProcSlot.param_22_off, @bitCast(slot_idx));
                break;
            }
        }
        slot_idx +%= 1;
        mem.writeU16(proc_ptr +% types.ProcSlot.param_22_off, @bitCast(slot_idx));
    }

    if (mem.readU16(proc_ptr +% types.ProcSlot.param_22_off) == 0x33) {
        clearActiveProcOnIdle();
    }
    _ = callAbiPreservingLr(unit.overlay.unitMapOverlayRefreshAbi, 0x0801C533);
}

/// Step CO Power unit-effect proc `r0` (`0x0801C3BC`).
pub fn stepCoPowerUnitEffectProc() callconv(.c) void {
    if (!abi.enter(0x0801C3BC)) return;
        stepCoPowerUnitEffectProcNative(rt.r[0]);
        abi.retLr();
}

fn spawnCoPowerHitProc(x: u8, y: u8) bool {
    rt.r[0] = types.addr.co_power_hit_proc_def;
    rt.r[1] = 0;
    const saved_lr = rt.r[14];
    const ok = proc.spawnProcCall(0x0801C741);
    if (!ok) return false;
    rt.r[14] = saved_lr;
    const child = rt.r[0];
    mem.writeU16(child +% types.ProcSlot.timer_1e_off, x);
    mem.writeU16(child +% types.ProcSlot.param_20_off, y);
    return true;
}

/// Step CO Power mass-damage proc `proc_ptr` across enemy armies (`0x0801C640`).
pub fn stepCoPowerMassDamageProcNative(proc_ptr: u32) void {
    const prev_timer = mem.readU16(proc_ptr +% types.ProcSlot.param_22_off);
    mem.writeU16(proc_ptr +% types.ProcSlot.param_22_off, prev_timer +% 1);
    if (findProcSlotByScript(types.addr.co_power_wait_proc_def) != -1) return;

    const timer: i16 = @bitCast(mem.readU16(proc_ptr +% types.ProcSlot.param_22_off));
    if (timer <= 4) return;
    mem.writeU16(proc_ptr +% types.ProcSlot.param_22_off, 0);

    var army_id: u8 = @truncate(mem.readU16(proc_ptr +% types.ProcSlot.param_20_off));
    const entity_base = mem.entityTableBase();
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const active_team = mem.readU8(mem.entitySlotAddr(entity_base, active_army) +% @offsetOf(types.UnitEntity, "team_id"));

    while (army_id <= 4) : (army_id +%= 1) {
        if (unit.records.isArmyAliveNative(army_id) != 0) {
            const team = mem.readU8(mem.entitySlotAddr(entity_base, army_id) +% @offsetOf(types.UnitEntity, "team_id"));
            if (team != active_team) break;
        }
    }
    if (army_id > 4) {
        clearActiveProcOnIdle();
        return;
    }

    mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, army_id);
    var slot_idx = mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off);
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const base_idx: i32 = @as(i16, @bitCast(mem.readU16(types.addr.army_unit_base_idx_table +% (@as(u32, army_id) << 1))));

    while (slot_idx <= types.army_unit_slot_count) : (slot_idx +%= 1) {
        const unit_ptr = unit_list +% @as(u32, @bitCast((base_idx + @as(i32, slot_idx)) *% @as(i32, types.unit_record_stride)));
        if (mem.readU8(unit_ptr) != 0 and
            (mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_carried_mask) == 0)
        {
            reduceUnitHpByDamage(unit_ptr, 10);
            if (!callAbiPreservingLr(map.terrain.refreshViewportTerrainTiles, 0x0801C731)) return;
            const ux = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
            const uy = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
            rt.r[0] = ux;
            rt.r[1] = uy;
            if (!callAbiPreservingLr(ui.hud.focusCursorAndPanCamera, 0x0801C739)) return;
            if (!spawnCoPowerHitProc(ux, uy)) return;
            break;
        }
    }

    const next_slot = slot_idx +% 1;
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, next_slot);
    if (@as(i16, @bitCast(next_slot)) > @as(i16, types.army_unit_slot_count)) {
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, 1);
        mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, mem.readU16(proc_ptr +% types.ProcSlot.param_20_off) +% 1);
    }
}

/// Step CO Power mass-damage proc `r0` (`0x0801C640`).
pub fn stepCoPowerMassDamageProc() callconv(.c) void {
    if (!abi.enter(0x0801C640)) return;
        stepCoPowerMassDamageProcNative(rt.r[0]);
        abi.retLr();
}

/// Apply 10 HP CO Power damage (min 1 HP, preserving 0x80) to all non-carried enemy units (`0x0801C778`).
pub fn applyCoPowerMassDamageAllEnemiesNative() void {
    const entity_base = mem.entityTableBase();
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const active_team = mem.readU8(mem.entitySlotAddr(entity_base, active_army) +% @offsetOf(types.UnitEntity, "team_id"));
    const unit_list = mem.readU32(types.addr.unit_list_ptr);

    var army_id: u8 = 1;
    while (army_id <= 4) : (army_id +%= 1) {
        if (army_id == active_army) continue;
        const team = mem.readU8(mem.entitySlotAddr(entity_base, army_id) +% @offsetOf(types.UnitEntity, "team_id"));
        if (team == active_team) continue;

        const base_idx: i32 = @as(i16, @bitCast(mem.readU16(types.addr.army_unit_base_idx_table +% (@as(u32, army_id) << 1))));
        var slot: u16 = 1;
        while (slot <= types.army_unit_slot_count) : (slot +%= 1) {
            const unit_ptr = unit_list +% @as(u32, @bitCast((base_idx + @as(i32, slot)) *% @as(i32, types.unit_record_stride)));
            if (mem.readU8(unit_ptr) == 0) continue;
            if ((mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_carried_mask) != 0) continue;
            reduceUnitHpByDamage(unit_ptr, 10);
        }
    }
    _ = callAbiPreservingLr(unit.overlay.unitOverlayScrollResetAndRefreshAbi, 0x0801C833);
}

/// Apply 10 HP mass damage to all non-carried enemy units (`0x0801C778`).
pub fn applyCoPowerMassDamageAllEnemies() callconv(.c) void {
    if (!abi.enter(0x0801C778)) return;
        applyCoPowerMassDamageAllEnemiesNative();
        abi.retLr();
}

/// Step CO Power fade-out proc `proc_ptr`, ramping `co_fade_level_1e60` up to 10 (`0x0801C888`).
pub fn stepCoPowerFadeOutProcNative(proc_ptr: u32) void {
    const timer: i16 = @bitCast(mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off));
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, @bitCast(timer +% 1));
    if (timer > 1) {
        mem.writeU16(types.addr.co_fade_level_1e60, mem.readU16(types.addr.co_fade_level_1e60) +% 1);
        mem.writeU16(types.addr.co_fade_inv_2f30, mem.readU16(types.addr.co_fade_inv_2f30) -% 1);
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, 0);
    }
    if (mem.readU16(types.addr.co_fade_level_1e60) == 10) {
        clearActiveProcOnIdle();
    }
}

/// Step CO Power fade-out proc `r0` (`0x0801C888`).
pub fn stepCoPowerFadeOutProc() callconv(.c) void {
    if (!abi.enter(0x0801C888)) return;
        stepCoPowerFadeOutProcNative(rt.r[0]);
        abi.retLr();
}

/// Step CO Power fade-in proc `proc_ptr`, ramping `co_fade_level_1e60` down to 0 (`0x0801C8CC`).
pub fn stepCoPowerFadeInProcNative(proc_ptr: u32) void {
    const timer: i16 = @bitCast(mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off));
    mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, @bitCast(timer +% 1));
    if (timer > 1) {
        mem.writeU16(types.addr.co_fade_level_1e60, mem.readU16(types.addr.co_fade_level_1e60) -% 1);
        mem.writeU16(types.addr.co_fade_inv_2f30, mem.readU16(types.addr.co_fade_inv_2f30) +% 1);
        mem.writeU16(proc_ptr +% types.ProcSlot.timer_1e_off, 0);
    }
    if (mem.readU16(types.addr.co_fade_level_1e60) == 0) {
        clearActiveProcOnIdle();
    }
}

/// Step CO Power fade-in proc `r0` (`0x0801C8CC`).
pub fn stepCoPowerFadeInProc() callconv(.c) void {
    if (!abi.enter(0x0801C8CC)) return;
        stepCoPowerFadeInProcNative(rt.r[0]);
        abi.retLr();
}

/// Apply `dmg` HP area damage (clamped to 1 HP, preserving 0x80) to non-carried unit at `(x, y)` (`0x0801C94C`).
pub fn applyAreaDamageAtTileNative(x: i32, y: i32, dmg: i32) void {
    if (x < 0 or y < 0) return;
    const ws = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws));
    if (x >= width) return;
    const height: i32 = @intCast(mem.readU16(ws +% 2));
    if (y >= height) return;

    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
    const occ = mem.readU8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% @as(u32, row_off) +% @as(u32, @intCast(x)));
    const unit_ptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, occ) *% @as(u32, types.unit_record_stride);
    if (mem.readU8(unit_ptr) == 0) return;
    if ((mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_carried_mask) != 0) return;
    reduceUnitHpByDamage(unit_ptr, dmg);
}

/// Apply `i32(r2)` area damage to unit at `(i32(r0), i32(r1))` (`0x0801C94C`).
pub fn applyAreaDamageAtTile() callconv(.c) void {
    if (!abi.enter(0x0801C94C)) return;
        applyAreaDamageAtTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), @bitCast(rt.r[2]));
        abi.retLr();
}

/// Select random Meteor Strike target unit into `proc_ptr + 0x20` and pan camera if found (`0x0801C9DC`).
pub fn selectAndFocusMeteorTargetNative(proc_ptr: u32) void {
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const target_idx = ai.scoring.selectRandomMeteorTargetUnitNative(active_army);
    mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, target_idx);
    if (target_idx == 0) return;
    const unit_ptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, target_idx) *% @as(u32, types.unit_record_stride);
    rt.r[0] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
    rt.r[1] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
    _ = callAbiPreservingLr(ui.hud.focusCursorAndPanCamera, 0x0801CA0B);
}

/// Select Meteor Strike target for proc `r0` and pan camera (`0x0801C9DC`).
pub fn selectAndFocusMeteorTarget() callconv(.c) void {
    if (!abi.enter(0x0801C9DC)) return;
        selectAndFocusMeteorTargetNative(rt.r[0]);
        abi.retLr();
}

/// Trigger Meteor Strike impact effect at unit stored in `proc_ptr + 0x20` (`0x0801CB7C`).
pub fn playMeteorImpactAtProcTargetNative(proc_ptr: u32) void {
    const target_idx: i16 = @bitCast(mem.readU16(proc_ptr +% types.ProcSlot.param_20_off));
    if (target_idx == 0) return;
    const unit_ptr = mem.readU32(types.addr.unit_list_ptr) +%
        @as(u32, @bitCast(@as(i32, target_idx) *% @as(i32, types.unit_record_stride)));
    rt.r[0] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
    rt.r[1] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
    _ = callAbiPreservingLr(ui.world_map.uiDlgProcSpawn21Abi, 0x0801CB9F);
}

/// Trigger Meteor Strike impact effect for proc `r0` (`0x0801CB7C`).
pub fn playMeteorImpactAtProcTarget() callconv(.c) void {
    if (!abi.enter(0x0801CB7C)) return;
        playMeteorImpactAtProcTargetNative(rt.r[0]);
        abi.retLr();
}

/// Apply Meteor Strike Manhattan radius-2 diamond damage centered on unit `proc_ptr + 0x20` (`0x0801CBA8`).
pub fn applyMeteorStrikeDiamondDamageNative(proc_ptr: u32) void {
    const target_idx: i16 = @bitCast(mem.readU16(proc_ptr +% types.ProcSlot.param_20_off));
    if (target_idx > 0) {
        const unit_ptr = mem.readU32(types.addr.unit_list_ptr) +%
            @as(u32, @bitCast(@as(i32, target_idx) *% @as(i32, types.unit_record_stride)));
        const cx: i32 = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
        const cy: i32 = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
        const dmg: i32 = @as(i16, @bitCast(mem.readU16(proc_ptr +% types.ProcSlot.timer_1e_off)));
        const offsets = [_][2]i32{
            .{ 0, -2 },
            .{ -1, -1 }, .{ 0, -1 }, .{ 1, -1 },
            .{ -2, 0 }, .{ -1, 0 }, .{ 0, 0 }, .{ 1, 0 }, .{ 2, 0 },
            .{ -1, 1 }, .{ 0, 1 }, .{ 1, 1 },
            .{ 0, 2 },
        };
        for (offsets) |d| {
            applyAreaDamageAtTileNative(cx + d[0], cy + d[1], dmg);
        }
    }
    _ = callAbiPreservingLr(unit.overlay.unitOverlayScrollResetAndRefreshAbi, 0x0801CC77);
}

/// Apply Meteor Strike diamond area damage for proc `r0` (`0x0801CBA8`).
pub fn applyMeteorStrikeDiamondDamage() callconv(.c) void {
    if (!abi.enter(0x0801CBA8)) return;
        applyMeteorStrikeDiamondDamageNative(rt.r[0]);
        abi.retLr();
}

test "CO portrait ROM stride helpers align with GBA tables" {
    try std.testing.expectEqual(@as(u8, 0x0A), normalizeCoId(0x0B));
    try std.testing.expectEqual(@as(u8, 0x00), normalizeCoId(0x00));
    try std.testing.expectEqual(@as(u8, 0x0C), normalizeCoId(0x0C));
    try std.testing.expectEqual(@as(u32, 0x080C_985C), coPortraitTilesAddr(0));
    try std.testing.expectEqual(@as(u32, 0x080C_995C), coPortraitTilesAddr(1));
    try std.testing.expectEqual(@as(u32, 0x080C_CA3C), coPortraitSmallTilesAddr(0));
    try std.testing.expectEqual(@as(u32, 0x080C_CABC), coPortraitSmallTilesAddr(1));
    try std.testing.expectEqual(@as(usize, 2), @typeInfo(@TypeOf(unitModifierPtrNative)).@"fn".param_types.len);
    try std.testing.expectEqual(@as(usize, 3), @typeInfo(@TypeOf(getTerrainDefenseStarsNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(getTerrainDefenseStarsNative)).@"fn".return_type.? == i8);
    try std.testing.expect(@typeInfo(@TypeOf(canDirectUnitFireNative)).@"fn".return_type.? == bool);
    try std.testing.expect(@typeInfo(@TypeOf(canIndirectUnitFireNative)).@"fn".return_type.? == bool);
    try std.testing.expect(@TypeOf(getCoPowerCostNative) == fn (u8) i32);
    try std.testing.expect(@TypeOf(isCoPowerReadyNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(addCoPowerMeterNative) == fn (u8, i32) void);
    try std.testing.expect(@TypeOf(tryActivateCoPowerNative) == fn (u8) u8);
    try std.testing.expect(@TypeOf(applyCoPowerHealUnitNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(isCoPowerDirectCombatUnitNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(isCoPowerIndirectUnitNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(isCoPowerFootUnitNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(isCoPowerActedNonFootUnitNative) == fn (u32) bool);
    try std.testing.expect(@TypeOf(initCoPowerUnitEffectProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepCoPowerUnitEffectProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepCoPowerMassDamageProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(applyCoPowerMassDamageAllEnemiesNative) == fn () void);
    try std.testing.expect(@TypeOf(stepCoPowerFadeOutProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(stepCoPowerFadeInProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(applyAreaDamageAtTileNative) == fn (i32, i32, i32) void);
    try std.testing.expect(@TypeOf(selectAndFocusMeteorTargetNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(playMeteorImpactAtProcTargetNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(applyMeteorStrikeDiamondDamageNative) == fn (u32) void);
}

pub fn coProcTreeStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x0801B820)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[3] = abi.read32(0x0801B844);
    rt.r[1] = abi.read32(0x0801B848);
    rt.r[0] = abi.read32(0x0801B84C);
    rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.cpuSub(null, rt.r[0], 0x0, true);
    clusters.clusterProcTreeStep(if (rt.CPU_N == rt.CPU_V) 4 else 3);
}

pub fn coPortraitStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x0801B700)) return;
    clusters.clusterCoPortraitStep(0);
}

pub fn coFlashBankValidateAbi() callconv(.c) void {
    if (!abi.enter(0x0801B7F4)) return;
    var src = rt.r[0];
    var dst = rt.r[1];
    var rem = rt.r[2];
    while (rem != 0) : (rem -%= 1) {
        mem.writeU8(dst, mem.readU8(src));
        src +%= 1;
        dst +%= 1;
    }
    abi.retLr();
}

pub fn coFlashStatusQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0801B80C)) return;
    var dst = rt.r[0];
    var rem = rt.r[1];
    while (rem != 0) : (rem -%= 1) {
        mem.writeU8(dst, 0xFF);
        dst +%= 1;
    }
    abi.retLr();
}

pub fn coLookupRosterSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x0801BD04)) return;
    abi.fetches(12);
    rt.r[2] = abi.read32(0x0801BD18);
    rt.r[1] = abi.read32(0x0801BD1C);
    rt.r[3] = abi.read32(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[1], 0x68);
    abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    rt.r[0] = abi.read8(rt.r[0] +% 0x1D);
    rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
    rt.r[0] = abi.read8(rt.r[2] +% 0x0);
    rt.recompReturn(rt.r[14]); return;
}

pub fn coLookupRosterSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x0801BD20)) return;
    abi.fetches(4);
    rt.r[0] = abi.read32(0x0801BD24);
    rt.recompReturn(rt.r[14]); return;
}

fn coSaveRecordPopAndReturn() void {
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn coSaveRecordSyncStateTail() void {
    const arg = (rt.r[0] << 16) >> 16;
    if (arg == mem.readU32(0x0801B400)) {
        const base = mem.readU32(0x0801B404);
        for (0..16) |k| {
            const ku: u32 = @intCast(k);
            mem.writeU8(base +% ku +% 0x10, 0xFF);
            mem.writeU8(base +% ku, 0xFF);
        }
        if (mem.readU32(rt.r[13]) == 0) {
            if (!abi.call(state.init.stateSaveFlashSyncPrimaryAbi, 0x0801B3FF)) return;
        }
    } else {
        var best = arg;
        const tbl_a = mem.readU32(0x0801B46C);
        const tbl_b = tbl_a +% 0x10;
        var i: u32 = 0;
        while (i <= 0xF) : (i += 1) {
            if ((mem.readU8(tbl_a +% i) & 0x10) != 0) {
                if (mem.readU8(tbl_b +% i) < mem.readU8(tbl_b +% best)) {
                    best = i;
                }
            }
        }
        rt.r[0] = best;
        if (!abi.call(state.init.stateFlashSectorWriteVerifyAAbi, 0x0801B43D)) return;

        const src = mem.readU32(0x0801B470);
        const dst = mem.readU32(0x0801B474);
        for (0..16) |k| {
            const ku: u32 = @intCast(k);
            const v = mem.readU8(src +% ku);
            mem.writeU8(dst +% ku +% 0x10, v);
            mem.writeU8(dst +% ku, v);
        }
    }
    coSaveRecordPopAndReturn();
}

pub fn coSaveRecordSyncStateAbi() callconv(.c) void {
    if (!abi.enter(0x0801B3CE)) return;
    coSaveRecordSyncStateTail();
}

pub fn coSaveRecordCommitAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x0801B478)) return;
    const lr = rt.r[14];
    if (mem.readU8(mem.readU32(0x0801B4AC)) != 1) {
        rt.r[0] = 1;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = mem.readU8(mem.readU32(0x0801B4B0));
    rt.r[1] = mem.readU32(mem.readU32(0x0801B4B4));
    if (!abi.call(coFlashTimerInitAbi, 0x0801B48F)) return;

    const buf = mem.readU32(0x0801B4B8);
    const src_base = mem.readU32(0x0801B4BC);
    var sector: u32 = 0;
    while (sector <= 0xF) : (sector += 1) {
        rt.r[0] = (sector << 12) +% src_base;
        rt.r[1] = buf;
        rt.r[2] = 0x1000;
        if (!abi.call(coFlashBankValidateAbi, 0x0801B4A3)) return;

        var retry: i32 = 0;
        while (retry <= 3) : (retry += 1) {
            rt.r[0] = sector;
            rt.r[1] = buf;
            if (!abi.call(coPortraitStepClusterAbi, 0x0801B4CF)) return;
            rt.r[0] = sector;
            rt.r[1] = buf;
            if (!abi.call(coFlashSectorEraseAbi, 0x0801B4D7)) return;
            if (rt.r[0] == 0) break;
        }
        if (retry == 4) {
            rt.r[0] = 1;
            rt.recompReturn(lr);
            return;
        }
    }
    rt.r[0] = 1;
    if (!abi.call(coSaveRecordLoadPrimaryAbi, 0x0801B4EB)) return;
    rt.r[0] = 0;
    rt.recompReturn(lr);
}

pub fn coSaveRecordWriteAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x0801B57C)) return;
    const lr = rt.r[14];
    if (mem.readU8(mem.readU32(0x0801B5EC)) != 1) {
        rt.r[0] = 1;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = mem.readU8(mem.readU32(0x0801B5F0));
    rt.r[1] = mem.readU32(mem.readU32(0x0801B5F4));
    if (!abi.call(coFlashTimerInitAbi, 0x0801B59B)) return;

    const base = mem.readU32(0x0801B5F8);
    var p9 = base +% 0x30;
    var p8 = mem.readU32(0x0801B5FC);
    var sector: u32 = 0;
    while (sector <= 0xF) : (sector += 1) {
        mem.writeU8(base +% sector +% 0x10, 0xFF);
        mem.writeU8(base +% sector, 0xFF);
        mem.writeU8(base +% sector +% 0x20, 0);
        mem.writeU8(p9, 0);
        mem.writeU32(p8 +% 0x40, 0);
        mem.writeU32(p8, 0);
        rt.r[0] = mem.readU32(0x0801B600);
        rt.r[1] = 0x1000;
        if (!abi.call(coFlashStatusQueryAbi, 0x0801B5E5)) return;

        var retry: i32 = 0;
        while (retry <= 3) : (retry += 1) {
            rt.r[0] = sector;
            rt.r[1] = mem.readU32(0x0801B63C);
            if (!abi.call(coPortraitStepClusterAbi, 0x0801B613)) return;
            rt.r[0] = sector;
            rt.r[1] = mem.readU32(0x0801B63C);
            if (!abi.call(coFlashSectorEraseAbi, 0x0801B61B)) return;
            if (rt.r[0] == 0) break;
        }
        if (retry == 4) {
            rt.r[0] = 1;
            rt.recompReturn(lr);
            return;
        }
        mem.writeU8(p9 +% 0x10, mem.readU8(mem.readU32(0x0801B640)));
        p9 +%= 1;
        p8 +%= 4;
    }
    rt.r[0] = 0;
    rt.recompReturn(lr);
}

pub fn coNameCompareAndMeasureAbi() callconv(.c) void {
    if (!abi.enter(0x0801B910)) return;
    const lr = rt.r[14];
    const s = rt.r[0];
    const tag = rt.r[1];
    if (mem.readU8(s) == 0) {
        rt.recompReturn(lr);
        return;
    }

    const buf = mem.readU32(0x0801B9D4);
    var pos: u32 = 0;
    var idx: u32 = 0;
    var hdr_off = buf +% mem.readU32(0x0801B9D8);
    if (mem.readU8(buf) != 1) {
        while (true) {
            if (mem.readU8(hdr_off) == tag) {
                rt.r[0] = buf +% pos;
                rt.r[1] = s;
                if (!abi.call(crt.cStrcmp, 0x0801B941)) return;
                if (rt.r[0] == 0) {
                    rt.recompReturn(lr);
                    return;
                }
            }
            rt.r[0] = buf +% pos;
            if (!abi.call(crt.cStrlen, 0x0801B94B)) return;
            pos +%= rt.r[0] +% 1;
            hdr_off +%= 4;
            idx +%= 1;
            if (mem.readU8(buf +% pos) == 1) break;
        }
    }

    rt.r[0] = buf +% pos;
    rt.r[1] = s;
    if (!abi.call(crt.cStrcpy, 0x0801B965)) return;

    const flags = mem.readU32(mem.readU32(0x0801B9DC));
    const pal_bits = ((flags << 28) >> 30) << 14;
    const row_ptr = buf +% (0x8B << 2);
    const cur_tile = mem.readU16(row_ptr);
    rt.r[0] = s;
    rt.r[1] = pal_bits +% (cur_tile << 5) +% (0xC0 << 19);
    rt.r[2] = tag;
    if (!abi.call(coNameSplitAndInitSceneAbi, 0x0801B989)) return;

    const width = rt.r[0];
    const slot = buf +% (idx << 2);
    mem.writeU16(slot +% (0x96 << 1), cur_tile);
    mem.writeU8(slot +% (0x97 << 1), @truncate(rt.asrConst(width, 1)));
    mem.writeU8(slot +% (0x97 << 1) +% 1, @truncate(tag));
    mem.writeU16(row_ptr, @truncate(cur_tile +% width));

    rt.r[0] = s;
    if (!abi.call(crt.cStrlen, 0x0801B9BB)) return;
    mem.writeU8(buf +% pos +% rt.r[0] +% 1, 1);
    rt.recompReturn(lr);
}

pub fn coCursorStepAndCompareAbi() callconv(.c) void {
    if (!abi.enter(0x0801BAE4)) return;
    const lr = rt.r[14];
    const a0 = rt.r[0];
    const s = rt.r[1];
    const a2 = rt.r[2];
    const tag = rt.r[3];
    const buf = mem.readU32(0x0801BB08);

    while (true) {
        if (mem.readU8(s) == 0) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        }
        var pos: u32 = 0;
        var idx: u32 = 0;
        var found = false;
        var hdr_off = buf +% mem.readU32(0x0801BB1C);
        while (mem.readU8(buf +% pos) != 1) {
            if (mem.readU8(hdr_off) == tag) {
                rt.r[0] = buf +% pos;
                rt.r[1] = s;
                if (!abi.call(crt.cStrcmp, 0x0801BB49)) return;
                if (rt.r[0] == 0) {
                    found = true;
                    break;
                }
            }
            rt.r[0] = buf +% pos;
            if (!abi.call(crt.cStrlen, 0x0801BB29)) return;
            pos +%= rt.r[0] +% 1;
            hdr_off +%= 4;
            idx +%= 1;
        }
        if (found) {
            const slot = buf +% (idx << 2);
            const tile = (mem.readU16(slot +% (0x96 << 1)) +% a2) & 0xFFFF;
            const w = mem.readU8(slot +% (0x97 << 1));
            rt.r[0] = a0;
            rt.r[1] = tile;
            rt.r[2] = w;
            if (!abi.call(coNameSpanLengthAbi, 0x0801BB85)) return;
            rt.r[0] = s;
            if (!abi.call(crt.cStrlen, 0x0801BB8B)) return;
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = s;
        rt.r[1] = tag;
        if (!abi.call(coNameCompareAndMeasureAbi, 0x0801BB5F)) return;
    }
}

pub fn coCallbackTailDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0801BBE0)) return;
    rt.r[13] +%= 0xFFFF_FFF0;
    mem.writeU32(rt.r[13] +% 0x0, rt.r[0]);
    mem.writeU32(rt.r[13] +% 0x4, rt.r[1]);
    mem.writeU32(rt.r[13] +% 0x8, rt.r[3]);
    mem.writeU32(rt.r[13] +% 0xC, rt.r[14]);

    const pending = rt.r[2] & (rt.r[2] >> 16);
    var offset: u32 = 0;
    var irq_mask: u32 = 0;
    inline for (0..13) |bit| {
        const mask: u32 = @as(u32, 1) << bit;
        if ((pending & mask) != 0) {
            irq_mask = pending & mask;
            break;
        }
        offset +%= 4;
    } else {
        if ((pending & 0x2000) != 0) {
            mem.writeU8(rt.r[3] -% 0x17C, @truncate(pending & 0x2000));
            while (true) {
                mem.writeU8(rt.r[3] -% 0x200, 0);
                mem.writeU8(rt.r[3] -% 0x1FF, 0);
            }
        }
        irq_mask = 0;
    }

    mem.writeU16(rt.r[3] +% 0x2, @truncate(irq_mask));
    mem.writeU16(rt.r[3] +% 0x0, @truncate(mem.readU32(0x0801BCFC)));
    rt.cpu_set_cpsr((rt.cpu_get_cpsr() & ~@as(u32, 0xCF)) | 0x1F, 0x9);
    rt.r[1] = mem.readU32(0x0801BD00) +% offset;
    rt.r[0] = mem.readU32(rt.r[1]);
    coIndirectBranchAbi();
}

pub fn coSaveSlotReadPayloadAbi() callconv(.c) void {
    if (!abi.enter(0x0801B0F0)) return;
    const orig_arg = (rt.r[0] << 16) >> 16;
    const target = if (orig_arg == 0xFF) 0 else orig_arg;

    var counts: [16]u8 = std.mem.zeroes([16]u8);
    var copy: [16]u8 = std.mem.zeroes([16]u8);
    const tbl = mem.readU32(0x0801B190);
    for (0..16) |k| {
        const ku: u32 = @intCast(k);
        copy[k] = mem.readU8(tbl +% ku);
        mem.writeU8(tbl +% ku +% 0x20, mem.readU8(tbl +% ku +% 0x20) & 0xEF);
    }

    const pool_a = mem.readU32(0x0801B194);
    const pool_b = mem.readU32(0x0801B198);
    const pool_c = mem.readU32(0x0801B2A0);
    const pool_d = mem.readU32(0x0801B2A4);

    while (true) {
        var best: i32 = -1;
        var i: u32 = 0;
        while (i <= 0xF) : (i += 1) {
            if (copy[i] != target) continue;
            if (orig_arg == 0xFF and mem.readU32(pool_a +% (i << 2)) != 0) continue;

            var matched = false;
            if (best == -1) {
                best = @intCast(i);
                counts = std.mem.zeroes([16]u8);
                const flag_base = mem.readU32(0x0801B19C);
                for (0..16) |k| {
                    const addr = flag_base +% @as(u32, @intCast(k));
                    mem.writeU8(addr, mem.readU8(addr) & 0xEF);
                }
                matched = true;
            } else {
                const best_u: u32 = @intCast(best);
                const a_best = mem.readU32(pool_a +% (best_u << 2));
                const a_cur = mem.readU32(pool_a +% (i << 2));
                if (a_best < a_cur) {
                    best = @intCast(i);
                    counts = std.mem.zeroes([16]u8);
                    const flag_base = mem.readU32(0x0801B20C);
                    for (0..16) |k| {
                        const addr = flag_base +% @as(u32, @intCast(k));
                        mem.writeU8(addr, mem.readU8(addr) & 0xEF);
                    }
                    matched = true;
                } else if (a_best == a_cur) {
                    matched = true;
                }
            }
            if (matched) {
                const grp = mem.readU8(pool_b +% i) >> 4;
                counts[grp] +%= 1;
                const p_flag = mem.readU32(0x0801B20C) +% i;
                mem.writeU8(p_flag, mem.readU8(p_flag) | 0x10);
            }
        }

        if (best == -1) {
            rt.r[0] = mem.readU32(0x0801B210);
            abi.retLr();
            return;
        }

        const best_u: u32 = @intCast(best);
        const limit: u32 = @as(u32, mem.readU8(pool_b +% best_u) & 0xF) + 1;
        var valid = true;
        for (0..limit) |k| {
            if (counts[k] != 1) {
                valid = false;
                break;
            }
        }
        if (valid) {
            var k: u32 = limit;
            while (k <= 0xF) : (k += 1) {
                if (counts[k] != 0) {
                    valid = false;
                    break;
                }
            }
        }
        if (valid) {
            rt.r[0] = best_u & 0xFFFF;
            abi.retLr();
            return;
        }

        const target_a = mem.readU32(pool_a +% (best_u << 2));
        for (0..16) |j| {
            const ju: u32 = @intCast(j);
            if (copy[j] == target and mem.readU32(pool_d +% (ju << 2)) == target_a) {
                copy[j] |= 0xFF;
            }
            mem.writeU8(pool_c +% ju, mem.readU8(pool_c +% ju) & 0xEF);
        }
    }
}

fn coSaveRecordLoadCommon(comptime do_push: bool) void {
    if (do_push) {
        abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    }
    abi.pushRegs(&.{ 8, 9, 10 });
    rt.r[13] -%= 0x4;
    mem.writeU32(rt.r[13], rt.r[0]);

    var best: i32 = -1;
    const p_next_seq = mem.readU32(0x0801B3B0);
    const dst_u32 = mem.readU32(0x0801B3B4);
    for (0..16) |k| {
        mem.writeU32(dst_u32 +% 0x40 +% (@as(u32, @intCast(k)) << 2), 0);
    }
    mem.writeU32(p_next_seq, 0);

    const tbl_flag = mem.readU32(0x0801B3B8);
    const rec_buf = mem.readU32(0x0801B3BC);
    var sector: u32 = 0;
    while (sector <= 0xF) : (sector += 1) {
        mem.writeU8(tbl_flag +% sector +% 0x10, 0xFF);
        mem.writeU8(tbl_flag +% sector, 0xFF);
        mem.writeU8(tbl_flag +% sector +% 0x20, 0);
        rt.r[0] = sector;
        if (!abi.call(state.init.stateFlashSectorWriteVerifyAAbi, 0x0801B315)) return;

        if (rt.r[0] == 0) {
            const seq = mem.readU32(rec_buf +% 8);
            const tag = mem.readU8(rec_buf +% 0xD);
            const sub = mem.readU8(rec_buf +% 0xC);
            mem.writeU32(dst_u32 +% (sector << 2), seq);
            mem.writeU8(tbl_flag +% sector +% 0x10, tag);
            mem.writeU8(tbl_flag +% sector, tag);
            mem.writeU8(tbl_flag +% sector +% 0x30, sub);

            var update_best = false;
            if (best == -1) {
                update_best = true;
            } else {
                const best_u: u32 = @intCast(best);
                const best_seq = mem.readU32(dst_u32 +% (best_u << 2));
                if (best_seq < seq) {
                    update_best = true;
                } else if (best_seq == seq and mem.readU8(tbl_flag +% 0x30 +% best_u) > sub) {
                    update_best = true;
                }
            }
            if (update_best) {
                best = @intCast(sector);
                for (0..16) |k| {
                    const off: u32 = @as(u32, @intCast(k)) << 2;
                    mem.writeU32(dst_u32 +% 0x40 +% off, mem.readU32(rec_buf +% 0x10 +% off));
                }
                mem.writeU32(p_next_seq, seq +% 1);
            }
        }
        mem.writeU8(mem.readU32(0x0801B3C0) +% sector, mem.readU8(mem.readU32(0x0801B3C4)));
    }

    if (best == -1) {
        if (mem.readU32(rt.r[13]) == 0) {
            if (!abi.call(state.init.stateSaveFlashSyncPrimaryAbi, 0x0801B3AF)) return;
        }
        coSaveRecordPopAndReturn();
        return;
    }

    rt.r[0] = 0;
    if (!abi.call(coSaveSlotReadPayloadAbi, 0x0801B3CF)) return;
    coSaveRecordSyncStateTail();
}

pub fn coSaveRecordLoadPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0801B2B8)) return;
    coSaveRecordLoadCommon(true);
}

pub fn coSaveRecordLoadSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0801B2BA)) return;
    coSaveRecordLoadCommon(false);
}

pub fn coFlashTimerInitAbi() callconv(.c) void {
    if (!abi.enter(0x0801B654)) return;
    const lr = rt.r[14];
    const arg = (rt.r[0] << 24) >> 24;
    if (mem.readU8(mem.readU32(0x0801B670)) == 1) {
        rt.r[0] = arg;
        if (!abi.call(save_flash.initFlashTimer, 0x0801B669)) return;
        rt.r[0] = (rt.r[0] << 16) >> 16;
    } else {
        rt.r[0] = if (arg <= 3) 0 else 1;
    }
    rt.recompReturn(lr);
}

pub fn coFlashCallbackInvokeR0Abi() callconv(.c) void {
    if (!abi.enter(0x0801B684)) return;
    const lr = rt.r[14];
    if (mem.readU8(mem.readU32(0x0801B69C)) == 1) {
        rt.r[0] = mem.readU32(mem.readU32(0x0801B6B4));
        if (!abi.call(math.callViaR0, 0x0801B6AD)) return;
        rt.r[0] = (rt.r[0] << 16) >> 16;
    } else {
        rt.r[0] = mem.readU32(0x0801B6A0);
        rt.r[1] = 0x80 << 9;
        if (!abi.call(coFlashStatusQueryAbi, 0x0801B699)) return;
        rt.r[0] = 0;
    }
    rt.recompReturn(lr);
}

pub fn coFlashBankSelectAbi() callconv(.c) void {
    if (!abi.enter(0x0801B7B8)) return;
    const lr = rt.r[14];
    const sector = (rt.r[0] << 16) >> 16;
    const buf = rt.r[1];
    const a2 = rt.r[2];
    const a3 = rt.r[3];
    if (mem.readU8(mem.readU32(0x0801B7D4)) == 1) {
        rt.r[0] = sector;
        rt.r[1] = buf;
        if (!abi.call(save_flash.selectFlashBank, 0x0801B7D1)) return;
    } else {
        rt.r[0] = (sector << 12) +% buf +% mem.readU32(0x0801B7F0);
        rt.r[1] = a2;
        rt.r[2] = a3;
        if (!abi.call(coFlashBankValidateAbi, 0x0801B7E9)) return;
    }
    rt.recompReturn(lr);
}

pub fn coNameLengthQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0801B9E0)) return;
    const lr = rt.r[14];
    var p = rt.r[0];
    const tag = rt.r[1];
    while (mem.readU8(p) != 1) {
        rt.r[0] = p;
        rt.r[1] = tag;
        if (!abi.call(coNameCompareAndMeasureAbi, 0x0801B9F1)) return;
        rt.r[0] = p;
        if (!abi.call(crt.cStrlen, 0x0801B9F7)) return;
        p +%= rt.r[0] +% 1;
    }
    rt.recompReturn(lr);
}

pub fn coNameTokenSkipAbi() callconv(.c) void {
    if (!abi.enter(0x0801BA80)) return;
    const p_a = mem.readU32(0x0801BA9C);
    const p_b = mem.readU32(0x0801BAA0);
    const next_a = mem.readU32(p_a) +% rt.r[0];
    mem.writeU32(p_a, next_a);
    mem.writeU32(p_b, mem.readU32(p_b) +% rt.r[0]);
    if (@as(i32, @bitCast(next_a)) > 7) {
        mem.writeU32(p_a, next_a -% 8);
        rt.r[0] = 1;
    } else {
        rt.r[0] = 0;
    }
    abi.retLr();
}

pub fn coNameSpanLengthAbi() callconv(.c) void {
    if (!abi.enter(0x0801BB9C)) return;
    var dst = rt.r[0];
    var tile = (rt.r[1] << 16) >> 16;
    var n: i32 = @bitCast(rt.r[2]);
    if (n <= 0) {
        abi.retLr();
        return;
    }
    var tile_bot = tile +% 1;
    var dst_bot = dst +% 0x40;
    while (n != 0) : (n -= 1) {
        mem.writeU16(dst, @truncate(tile));
        mem.writeU16(dst_bot, @truncate(tile_bot));
        dst +%= 2;
        dst_bot +%= 2;
        tile +%= 2;
        tile_bot +%= 2;
    }
    abi.retLr();
}

pub fn coSaveBankEraseAndWriteAbi() callconv(.c) void {
    if (!abi.enter(0x0801B01C)) return;
    var r0 = rt.r[0];
    const r4 = rt.r[4];
    const r5 = rt.r[5];
    var r6 = rt.r[6];
    const r7 = rt.r[7];
    while (true) {
        if (r0 == 0) {
            if (!abi.call(coSaveSlotVerifyHeaderAbi, 0x0801B025)) return;
            if (rt.r[0] == 0) {
                mem.writeU8(r4, mem.readU8(r4) & 0xFA);
                rt.r[0] = 0;
            } else {
                mem.writeU8(r4, mem.readU8(r4) | 4);
                rt.r[0] = 4;
            }
            break;
        }
        r6 +%= 1;
        if (@as(i32, @bitCast(r6)) > 3) {
            const p = mem.readU32(0x0801B06C) +% 0x20 +% r5;
            mem.writeU8(p, mem.readU8(p) | 1);
            rt.r[0] = 1;
            break;
        }
        rt.r[0] = r5;
        rt.r[1] = 0;
        rt.r[2] = r7;
        rt.r[3] = 0x80 << 5;
        if (!abi.call(coFlashBankSelectAbi, 0x0801B015)) return;
        rt.r[0] = r5;
        rt.r[1] = r7;
        if (!abi.call(coFlashSectorEraseAbi, 0x0801B01D)) return;
        r0 = rt.r[0];
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn coSaveSlotVerifyHeaderAbi() callconv(.c) void {
    if (!abi.enter(0x0801B070)) return;
    const hdr = mem.readU32(0x0801B090);
    if (mem.readU32(hdr) != mem.readU32(0x0801B094)) {
        rt.r[0] = 1;
        abi.retLr();
        return;
    }
    const b4 = mem.readU8(hdr +% 4);
    const end_off = mem.readU32(0x0801B0E0);
    if (b4 == 0x55) {
        if (mem.readU8(hdr +% mem.readU32(0x0801B098)) != 0xAA) {
            rt.r[0] = 1;
            abi.retLr();
            return;
        }
    } else if (b4 == 0xAA) {
        if (mem.readU8(hdr +% end_off) != 0x55) {
            rt.r[0] = 1;
            abi.retLr();
            return;
        }
    } else {
        rt.r[0] = 1;
        abi.retLr();
        return;
    }

    const data = mem.readU32(0x0801B0E4);
    var sum: u8 = 0;
    var i: i32 = 0;
    while (i <= @as(i32, @bitCast(end_off))) : (i += 1) {
        sum +%= mem.readU8(data +% @as(u32, @bitCast(i)));
    }
    if (mem.readU8(hdr +% 6) != sum or mem.readU8(hdr +% 7) != (~sum) or mem.readU8(hdr +% 5) != 9) {
        rt.r[0] = 1;
        abi.retLr();
        return;
    }
    rt.r[0] = 0;
    abi.retLr();
}

pub fn coSaveRecordEraseAndInitAbi() callconv(.c) void {
    if (!abi.enter(0x0801B4F8)) return;
    const lr = rt.r[14];
    if (mem.readU8(mem.readU32(0x0801B51C)) != 1) {
        rt.r[0] = 1;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = mem.readU8(mem.readU32(0x0801B520));
    rt.r[1] = mem.readU32(mem.readU32(0x0801B524));
    if (!abi.call(coFlashTimerInitAbi, 0x0801B50F)) return;

    const buf = mem.readU32(0x0801B528);
    var sector: u32 = 0;
    while (sector <= 0xF) : (sector += 1) {
        var retry: i32 = 0;
        while (retry <= 3) : (retry += 1) {
            rt.r[0] = sector;
            rt.r[1] = 0;
            rt.r[2] = buf;
            rt.r[3] = 0x80 << 5;
            if (!abi.call(coFlashBankSelectAbi, 0x0801B541)) return;
            rt.r[0] = sector;
            rt.r[1] = buf;
            if (!abi.call(coFlashSectorEraseAbi, 0x0801B549)) return;
            if (rt.r[0] == 0) break;
        }
        if (retry == 4) {
            rt.r[0] = 1;
            rt.recompReturn(lr);
            return;
        }
        rt.r[0] = mem.readU32(0x0801B570);
        rt.r[1] = (sector << 12) +% mem.readU32(0x0801B56C);
        rt.r[2] = 0x80 << 5;
        if (!abi.call(coFlashBankValidateAbi, 0x0801B561)) return;
    }
    rt.r[0] = 0;
    rt.recompReturn(lr);
}

pub fn coFlashCallbackInvokeR1Abi() callconv(.c) void {
    if (!abi.enter(0x0801B6B8)) return;
    const lr = rt.r[14];
    const arg = (rt.r[0] << 16) >> 16;
    if (mem.readU8(mem.readU32(0x0801B6D8)) == 1) {
        rt.r[0] = arg;
        rt.r[1] = mem.readU32(mem.readU32(0x0801B6DC));
        if (!abi.call(math.callViaR1, 0x0801B6D3)) return;
        rt.r[0] = (rt.r[0] << 16) >> 16;
    } else if (arg <= 0xF) {
        rt.r[0] = (arg << 12) +% mem.readU32(0x0801B6FC);
        rt.r[1] = 0x80 << 5;
        if (!abi.call(coFlashStatusQueryAbi, 0x0801B6F7)) return;
        rt.r[0] = 0;
    } else {
        rt.r[0] = 1;
    }
    rt.recompReturn(lr);
}

pub fn coFlashSectorEraseAbi() callconv(.c) void {
    if (!abi.enter(0x0801B758)) return;
    const lr = rt.r[14];
    const sector = (rt.r[0] << 16) >> 16;
    const buf = rt.r[1];
    if (mem.readU8(mem.readU32(0x0801B770)) == 1) {
        rt.r[0] = sector;
        if (!abi.call(save_flash.eraseFlashSector, 0x0801B76F)) return;
        rt.recompReturn(lr);
        return;
    }

    const flash_ptr = (sector << 12) +% mem.readU32(0x0801B7A8);
    const limit = mem.readU32(0x0801B7AC);
    var i: u32 = 0;
    while (true) {
        if (mem.readU8(flash_ptr +% i) != mem.readU8(buf +% i)) break;
        i +%= 1;
        if (@as(i32, @bitCast(i)) >= @as(i32, @bitCast(limit))) break;
    }
    rt.r[0] = if (i == (0x80 << 5)) 0 else buf +% i;
    rt.recompReturn(lr);
}

pub fn coNameSplitAndInitSceneAbi() callconv(.c) void {
    if (!abi.enter(0x0801BA08)) return;
    const lr = rt.r[14];
    var s = rt.r[0];
    var dst = rt.r[1];
    const arg2 = rt.r[2];
    const p_col = mem.readU32(0x0801BA74);
    const p_row = mem.readU32(0x0801BA78);
    const p_bit = mem.readU32(0x0801BA7C);
    mem.writeU32(p_col, 0);
    mem.writeU32(p_row, 0);
    mem.writeU32(p_bit, 0);

    while (mem.readU8(s) != 0) {
        if (mem.readU32(p_bit) != 0) {
            rt.r[0] = 1;
            if (!abi.call(coNameTokenSkipAbi, 0x0801BA35)) return;
            if ((rt.r[0] << 24) != 0) dst +%= 0x40;
        }
        rt.r[0] = mem.readU8(s);
        s +%= 1;
        rt.r[1] = dst;
        rt.r[2] = mem.readU32(p_row);
        rt.r[3] = arg2;
        if (!abi.call(battle.scene_hud.sceneInitContextBuffersAbi, 0x0801BA4D)) return;
        mem.writeU32(p_col, rt.r[0]);
        if (!abi.call(coNameTokenSkipAbi, 0x0801BA55)) return;
        if ((rt.r[0] << 24) != 0) dst +%= 0x40;
    }
    const bits_p7: i32 = @bitCast(mem.readU32(p_bit) +% 7);
    rt.r[0] = @as(u32, @bitCast(@divTrunc(bits_p7, 8))) << 1;
    rt.recompReturn(lr);
}

pub fn coResolveFactionSelectAbi() callconv(.c) void {
    if (!abi.enter(0x0801BD28)) return;
    const lr = rt.r[14];
    var count: u32 = 0;
    const dst = mem.readU32(0x0801BD78);
    const src = mem.readU32(0x0801BD80);
    var i: u32 = 0;
    while (i <= 0xB) : (i = ((i +% 1) << 24) >> 24) {
        if (i == 0xA) continue;
        if (i == 0xB and mem.readU8(mem.readU32(0x0801BD7C) +% 1) == 2) continue;
        const val = mem.readU8(src +% i);
        rt.r[0] = val;
        if (!abi.call(campaign.world_map.campaignUnlockMapIdLookupAbi, 0x0801BD4B)) return;
        if ((rt.r[0] << 24) != 0) {
            mem.writeU8(dst +% count, val);
            count = ((count +% 1) << 24) >> 24;
        }
    }
    mem.writeU8(dst +% count, 0xFF);
    rt.r[0] = count;
    rt.recompReturn(lr);
}

pub fn coApplyRosterSelectionAbi() callconv(.c) void {
    if (!abi.enter(0x0801BD84)) return;
    const lr = rt.r[14];
    if (!abi.call(coResolveFactionSelectAbi, 0x0801BD8B)) return;
    var count: u32 = (rt.r[0] << 24) >> 24;
    const base = mem.readU32(0x0801BDD8);
    while (true) {
        const check = ((count +% 0xFF) << 24) >> 24;
        if (check > 5) {
            mem.writeU8(base +% count, 0xFF);
            break;
        }
        var k: u32 = 0;
        while (k < count) : (k = ((k +% 1) << 24) >> 24) {
            mem.writeU8(base +% count +% k, mem.readU8(base +% k));
        }
        count = ((count +% k) << 24) >> 24;
    }
    rt.recompReturn(lr);
}

pub fn coIndirectBranchAbi() callconv(.c) void {
    if (!abi.enter(0x0801BCB4)) return;
    abi.fetches(8);
    rt.r[13] -%= 8;
    abi.write32(rt.r[13], rt.r[12]);
    abi.write32(rt.r[13] +% 4, rt.r[14]);
    rt.r[15] = 0x0801BCC0;
    rt.r[14] = 0x0801BCC0;
    rt.g_ret = 0;
    dispatch.awre_cpu_bx(rt.r[0]);
    _ = rt.recompCalled(0x0801BCC0);
}










