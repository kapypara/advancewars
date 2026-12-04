//! Lifted Advance Wars Commanding Officer (CO) portraits, palette & data table getters (`0x0801BDDC..0x0801BEE4`).

const std = @import("std");
const rt = @import("runtime");
const math = @import("math.zig");
const save_flash = @import("save_flash.zig");
const campaign = @import("campaign.zig");
const battle = @import("battle.zig");
const legacy_clusters = @import("legacy_clusters.zig");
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
    if (!abi.call(ui.legacy_wrap_2.func_08051E58, 0x0806CE91)) return;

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
    if (comptime hal.config.is_native) {
        initCoPowerUnitEffectProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[3] = types.addr.co_power_proc_table;
            rt.r[1] = types.addr.active_cursor_state;
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            if (!abi.call(unit.overlay.unitMarkerIconSpawnAAbi, 0x0801C3AF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(turn.phase_ui.turnDecrementRefLockAbi, 0x0801C387)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[5] +% 0x22, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[1]));
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = types.addr.co_power_proc_flag_31f4;
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(proc.procWakeByScriptDefAbi, 0x0801C391)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        stepCoPowerUnitEffectProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x1E);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = types.addr.co_power_wait_proc_def;
            if (!proc.allocProcSlotCall(0x0801C3D5)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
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
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[5] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(16);
            rt.r[2] = types.addr.unit_list_ptr;
            rt.r[1] = types.addr.active_army_unit_base;
            abi.setRegNz(&rt.r[3], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[3]));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            continue :blk 12;
        },
        10 => {
            abi.fetches(25);
            rt.r[7] = types.addr.co_power_proc_table;
            rt.r[9] = rt.r[7];
            rt.r[6] = types.addr.active_cursor_state;
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[8] = rt.r[1];
            rt.r[2] = abi.read16(rt.r[6] +% 0x0);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR1, 0x0801C447)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(5);
            rt.r[5] = abi.read16(rt.r[5] +% 0x22);
            rt.cpuSub(null, rt.r[5], 0x33, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[5] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x22, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0801C52F)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0801C533)) return;
            continue :blk 6;
        },
        16 => {
            abi.fetches(3);
            continue :blk 7;
        },
        17 => {
            abi.fetches(19);
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[4] +% 0x3);
            abi.setRegNz(&rt.r[7], rt.r[3] << 1);
            rt.r[12] = rt.r[7];
            rt.r[2] = types.MapWorkspace.row_table_off;
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] +%= rt.r[12];
            rt.r[2] = abi.read8(rt.r[4] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[7] = types.MapWorkspace.fog_visibility_layer_off +% types.MapWorkspace.fog_layer_stride;
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(19);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[6] = abi.read16(rt.r[6] +% 0x0);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR1, 0x0801C49B)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!abi.call(ui.hud.focusCursorAndPanCamera, 0x0801C4C9)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(3);
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = types.addr.co_power_wait_proc_def;
            if (!proc.allocProcSlotCall(0x0801C4CF)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[5] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x22, @truncate(rt.r[0]));
            continue :blk 11;
        },
        24 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(19);
            rt.r[7] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[6] = abi.read16(rt.r[6] +% 0x0);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[6]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR1, 0x0801C4FD)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            if (!abi.call(unit.overlay.unitMarkerIconSpawnBAbi, 0x0801C505)) return;
            continue :blk 23;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        stepCoPowerMassDamageProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[6] +% 0x22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x22, @truncate(rt.r[0]));
            rt.r[0] = types.addr.co_power_wait_proc_def;
            if (!proc.allocProcSlotCall(0x0801C651)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x22);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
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
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[6] +% 0x22, @truncate(rt.r[0]));
            rt.r[4] = abi.read16(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[5], 0x68);
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0801C681)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x0801C693)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(3);
            continue :blk 6;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(17);
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            rt.r[0] = types.addr.active_cursor_state;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            continue :blk 7;
        },
        14 => {
            abi.fetches(6);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[4]));
            rt.r[5] = abi.read16(rt.r[6] +% 0x1E);
            rt.cpuSub(null, rt.r[5], 0x32, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.r[2] = types.addr.unit_list_ptr;
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 17;
        },
        16 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(18);
            rt.r[1] = types.addr.army_unit_base_idx_table;
            abi.setRegNz(&rt.r[4], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[6] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[6] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[6] +% 0x20, @truncate(rt.r[0]));
            continue :blk 6;
        },
        19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0x32, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        21 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[2] << 25);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 25);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x1);
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 25);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xA, true);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            continue :blk 24;
        },
        24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            if (!abi.call(map.terrain.refreshViewportTerrainTiles, 0x0801C731)) return;
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            if (!abi.call(ui.hud.focusCursorAndPanCamera, 0x0801C739)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = types.addr.co_power_hit_proc_def;
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0801C741)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x2);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            rt.r[1] = abi.read8(rt.r[4] +% 0x3);
            abi.write16(rt.r[0] +% 0x20, @truncate(rt.r[1]));
            continue :blk 16;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        applyCoPowerMassDamageAllEnemiesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[0] = types.addr.active_cursor_state;
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x68);
            rt.r[8] = rt.r[1];
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x1, true);
            rt.r[2] = rt.r[9];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(18);
            rt.r[0] = types.addr.entity_table_ptr;
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            rt.r[4] = rt.r[9];
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.r[5] = types.addr.unit_list_ptr;
            rt.r[12] = rt.r[5];
            rt.r[0] = types.addr.army_unit_base_idx_table;
            rt.cpuAdd(&rt.r[6], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x80);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitOverlayScrollResetAndRefreshAbi, 0x0801C833)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[6] +% rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[2] = rt.r[12];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x32, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 3;
        },
        10 => {
            abi.fetches(7);
            rt.r[2] = abi.read8(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[2] << 25);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 25);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            continue :blk 9;
        },
        12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA, true);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[3] +% 0x4, @truncate(rt.r[1]));
            continue :blk 9;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        stepCoPowerFadeOutProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = types.addr.co_fade_level_1e60;
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.co_fade_inv_2f30;
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0801C8BD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        stepCoPowerFadeInProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0x1E);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = types.addr.co_fade_level_1e60;
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = types.addr.co_fade_inv_2f30;
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x1E, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = types.addr.active_proc_idx;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0801C901)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        applyAreaDamageAtTileNative(@bitCast(rt.r[0]), @bitCast(rt.r[1]), @bitCast(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = types.addr.camera_state_ptr;
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[6] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[6], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(21);
            rt.r[2] = types.addr.unit_list_ptr;
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[6] = types.MapWorkspace.row_table_off;
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[4] = types.MapWorkspace.unit_occupancy_layer_off;
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[3], rt.r[2] << 25);
            abi.setRegNz(&rt.r[1], rt.r[3] >> 25);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            continue :blk 1;
        },
        9 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x80);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[4] +% 0x4, @truncate(rt.r[1]));
            continue :blk 1;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        selectAndFocusMeteorTargetNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = types.addr.active_cursor_state;
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            if (!abi.call(ai.scoring.selectRandomMeteorTargetUnit, 0x0801C9E9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(14);
            rt.r[2] = types.addr.unit_list_ptr;
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            if (!abi.call(ui.hud.focusCursorAndPanCamera, 0x0801CA0B)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Trigger Meteor Strike impact effect at unit stored in `proc_ptr + 0x20` (`0x0801CB7C`).
pub fn playMeteorImpactAtProcTargetNative(proc_ptr: u32) void {
    const target_idx: i16 = @bitCast(mem.readU16(proc_ptr +% types.ProcSlot.param_20_off));
    if (target_idx == 0) return;
    const unit_ptr = mem.readU32(types.addr.unit_list_ptr) +%
        @as(u32, @bitCast(@as(i32, target_idx) *% @as(i32, types.unit_record_stride)));
    rt.r[0] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_x"));
    rt.r[1] = mem.readU8(unit_ptr +% @offsetOf(types.UnitRecord, "tile_y"));
    _ = callAbiPreservingLr(ui.legacy_wrap_2.func_0807427C, 0x0801CB9F);
}

/// Trigger Meteor Strike impact effect for proc `r0` (`0x0801CB7C`).
pub fn playMeteorImpactAtProcTarget() callconv(.c) void {
    if (!abi.enter(0x0801CB7C)) return;
    if (comptime hal.config.is_native) {
        playMeteorImpactAtProcTargetNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(13);
            rt.r[2] = types.addr.unit_list_ptr;
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x3);
            if (!abi.call(ui.legacy_wrap_2.func_0807427C, 0x0801CB9F)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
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
    if (comptime hal.config.is_native) {
        applyMeteorStrikeDiamondDamageNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitOverlayScrollResetAndRefreshAbi, 0x0801CC77)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            rt.r[2] = types.addr.unit_list_ptr;
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0x2);
            rt.r[5] = abi.read8(rt.r[0] +% 0x3);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CBD7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(11);
            rt.cpuSub(&rt.r[1], rt.r[6], 0x1, true);
            rt.r[9] = rt.r[1];
            rt.cpuSub(&rt.r[4], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CBE9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CBF5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC03)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC0F)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC1B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC27)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC33)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC3F)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC4D)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC59)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC65)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(applyAreaDamageAtTile, 0x0801CC73)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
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
    legacy_clusters.clusterProcTreeStep(if (rt.CPU_N == rt.CPU_V) 4 else 3);
}

pub fn coPortraitStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x0801B700)) return;
    legacy_clusters.clusterCoPortraitStep(0);
}

pub fn coFlashBankValidateAbi() callconv(.c) void {
    if (!abi.enter(0x0801B7F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn coFlashStatusQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0801B80C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0xFF);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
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

pub fn coSaveRecordSyncStateAbi() callconv(.c) void {
    if (!abi.enter(0x0801B3CE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0801B400);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[1] = abi.read32(0x0801B404);
            abi.setRegNz(&rt.r[4], 0xF);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B46C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[6], 0x10);
            continue :blk 4;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateSaveFlashSyncPrimaryAbi, 0x0801B3FF)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            continue :blk 7;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(state.init.stateFlashSectorWriteVerifyAAbi, 0x0801B43D)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            continue :blk 9;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B470);
            rt.r[2] = abi.read32(0x0801B474);
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 14;
        },
        14 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn coSaveRecordCommitAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x0801B478)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x0801B4AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801B4B0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801B4B4);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(coFlashTimerInitAbi, 0x0801B48F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[7] = abi.read32(0x0801B4B8);
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 12);
            rt.r[1] = abi.read32(0x0801B4BC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0801B4B8);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            if (!abi.call(coFlashBankValidateAbi, 0x0801B4A3)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(coPortraitStepClusterAbi, 0x0801B4CF)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(coFlashSectorEraseAbi, 0x0801B4D7)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 9;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(coSaveRecordLoadPrimaryAbi, 0x0801B4EB)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 7;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn coSaveRecordWriteAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x0801B57C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[0] = abi.read32(0x0801B5EC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801B5F0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801B5F4);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(coFlashTimerInitAbi, 0x0801B59B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[6] = abi.read32(0x0801B5F8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x30);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[9] = rt.r[1];
            rt.r[3] = abi.read32(0x0801B5FC);
            rt.r[8] = rt.r[3];
            continue :blk 5;
        },
        5 => {
            abi.fetches(30);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.r[3] = rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = rt.r[9];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = rt.r[10];
            rt.r[3] = rt.r[8];
            abi.write32(rt.r[3] +% 0x40, rt.r[1]);
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(0x0801B600);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!abi.call(coFlashStatusQueryAbi, 0x0801B5E5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read32(0x0801B63C);
            if (!abi.call(coPortraitStepClusterAbi, 0x0801B613)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = abi.read32(0x0801B63C);
            if (!abi.call(coFlashSectorEraseAbi, 0x0801B61B)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0801B640);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.write8(rt.r[3] +% 0x10, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] +%= rt.r[0];
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[8] +%= rt.r[1];
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 9;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn coNameCompareAndMeasureAbi() callconv(.c) void {
    if (!abi.enter(0x0801B910)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[8] = rt.r[1];
            rt.r[6] = abi.read32(0x0801B9D4);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[9] = rt.r[5];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0801B9D8);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[1], true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(crt.cStrcpy, 0x0801B965)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0801B9DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            abi.setRegNz(&rt.r[0], 0x8B);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 19);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[2] = rt.r[8];
            if (!abi.call(coNameSplitAndInitSceneAbi, 0x0801B989)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(crt.cStrcmp, 0x0801B941)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            if (!abi.call(crt.cStrlen, 0x0801B94B)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(27);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[6], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x96);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[1] = rt.r[9];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 1));
            abi.setRegNz(&rt.r[1], 0x97);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write8(rt.r[1] +% rt.r[2], @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(crt.cStrlen, 0x0801B9BB)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        11 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[9] +%= rt.r[2];
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn coCursorStepAndCompareAbi() callconv(.c) void {
    if (!abi.enter(0x0801BAE4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.r[8] = rt.r[3];
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801BB08);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[5] = abi.read32(0x0801BB1C);
            rt.r[5] +%= rt.r[9];
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            rt.r[3] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            if (!abi.call(crt.cStrlen, 0x0801BB29)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(crt.cStrcmp, 0x0801BB49)) return;
            continue :blk 13;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = rt.r[8];
            if (!abi.call(coNameCompareAndMeasureAbi, 0x0801BB5F)) return;
            continue :blk 14;
        },
        11 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.r[3] = rt.r[9];
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x96);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[3], 0x97);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            if (!abi.call(coNameSpanLengthAbi, 0x0801BB85)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            continue :blk 4;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(3);
            continue :blk 1;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(crt.cStrlen, 0x0801BB8B)) return;
            continue :blk 5;
        },
        16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[10] = rt.r[0];
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn coCallbackTailDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0801BBE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            {
                var _addr: u32 = rt.r[13] +% 0xFFFFFFF0;
                rt.r[13] +%= 0xFFFFFFF0;
                abi.write32(_addr, rt.r[0]); _addr +%= 4;
                abi.write32(_addr, rt.r[1]); _addr +%= 4;
                abi.write32(_addr, rt.r[3]); _addr +%= 4;
                abi.write32(_addr, rt.r[14]); _addr +%= 4;
            }
            rt.r[1] = rt.r[2] & (rt.r[2] >> 16);
            rt.r[2] = 0x0;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x1);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(22);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.r[15] = 0x0801BC98;
            rt.r[0] = abi.read32(rt.r[15] +% 0x64);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = rt.cpu_get_cpsr();
            rt.r[3] = rt.r[3] & ~@as(u32, 0xCF);
            rt.r[3] = rt.r[3] | 0x1F;
            rt.cpu_set_cpsr(rt.r[3], 0x9);
            rt.r[15] = 0x0801BCB0;
            rt.r[1] = abi.read32(rt.r[15] +% 0x50);
            rt.r[1] = rt.r[1] +% rt.r[2];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            coIndirectBranchAbi(); return;
        },
        2 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x2);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x4);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x8);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x10);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x20);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x40);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x80);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x100);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x200);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x400);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x800);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[2] = rt.r[2] +% 0x4;
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x1000);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] & 0x2000);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 1;
        },
        15 => {
            abi.fetches(12);
            abi.write8(rt.r[3] -% 0x17C, @truncate(rt.r[0]));
            rt.r[0] = 0x0;
            abi.write8(rt.r[3] -% 0x200, @truncate(rt.r[0]));
            abi.write8(rt.r[3] -% 0x1FF, @truncate(rt.r[0]));
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn coSaveSlotReadPayloadAbi() callconv(.c) void {
    if (!abi.enter(0x0801B0F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x28;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            abi.write32(rt.r[13] +% 0x20, rt.r[0]);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x10, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[2]);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[2] = abi.read32(0x0801B190);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            abi.setRegNz(&rt.r[5], 0xEF);
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0801B194);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(0x0801B198);
            rt.r[9] = rt.r[1];
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(rt.r[13] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[0] +%= rt.r[10];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x1, true);
            rt.r[4] = abi.read32(0x0801B19C);
            abi.setRegNz(&rt.r[5], 0xEF);
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(11);
            rt.r[0] = rt.r[12];
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[2], 0xF);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        15 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x0801B210);
            continue :blk 20;
        },
        16 => {
            abi.fetches(14);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(11);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.r[1] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[0] +%= rt.r[10];
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 22;
        },
        18 => {
            abi.fetches(4);
            rt.r[0] = rt.r[13];
            continue :blk 23;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        20 => {
            abi.fetches(10);
            rt.r[13] +%= 0x28;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        21 => {
            abi.fetches(3);
            continue :blk 26;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 27;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 19;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        25 => {
            abi.fetches(12);
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.r[0] +%= rt.r[10];
            rt.r[6] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0801B2A0);
            rt.r[12] = rt.r[0];
            rt.r[4] = abi.read32(0x0801B2A4);
            rt.r[5] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[7], 0xFF);
            continue :blk 31;
        },
        26 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 4);
            rt.r[0] +%= rt.r[13];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(0x0801B20C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x10);
            rt.r[6] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[6]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        27 => {
            abi.fetches(6);
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x0801B20C);
            abi.setRegNz(&rt.r[5], 0xEF);
            continue :blk 32;
        },
        28 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 33;
        },
        29 => {
            abi.fetches(5);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            continue :blk 34;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x10, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        32 => {
            abi.fetches(14);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 26;
        },
        33 => {
            abi.fetches(4);
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            continue :blk 23;
        },
        34 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 30;
        },
        35 => {
            abi.fetches(6);
            rt.r[6] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 20;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 39;
        },
        37 => {
            abi.fetches(12);
            rt.r[2] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0xEF);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 41;
        },
        39 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[7]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            continue :blk 37;
        },
        40 => {
            abi.fetches(3);
            continue :blk 5;
        },
        41 => {
            abi.fetches(4);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            continue :blk 34;
        },
        else => unreachable,
    }
}

pub fn coSaveRecordLoadPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0801B2B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[8] = rt.r[0];
            rt.r[5] = abi.read32(0x0801B3B0);
            rt.r[0] = abi.read32(0x0801B3B4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xF);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7C, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x0801B3B8);
            rt.r[1] = abi.read32(0x0801B3BC);
            rt.r[10] = rt.r[1];
            continue :blk 4;
        },
        4 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[6], rt.r[4], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(state.init.stateFlashSectorWriteVerifyAAbi, 0x0801B315)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x0801B3B4);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.r[1] +%= rt.r[12];
            rt.r[2] = abi.read32(0x0801B3BC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0xC);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0801B3C0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            rt.r[2] = abi.read32(0x0801B3C4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = rt.r[9];
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(12);
            rt.r[8] = rt.r[4];
            rt.r[5] = abi.read32(0x0801B3B0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[2];
            rt.r[1] = abi.read32(0x0801B3B4);
            rt.r[0] = abi.read32(0x0801B3BC);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.setRegNz(&rt.r[2], 0xF);
            continue :blk 12;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(7);
            legacy_clusters.ldmRegs(3, &.{ 0 });
            legacy_clusters.stmRegs(1, &.{ 0 });
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(coSaveSlotReadPayloadAbi, 0x0801B3CF)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 20;
        },
        16 => {
            abi.fetches(6);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 7;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateSaveFlashSyncPrimaryAbi, 0x0801B3AF)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        19 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0801B400);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0xC);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        21 => {
            abi.fetches(3);
            continue :blk 18;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[1] = abi.read32(0x0801B404);
            abi.setRegNz(&rt.r[4], 0xF);
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B46C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[6], 0x10);
            continue :blk 25;
        },
        24 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        26 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 28;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 31;
        },
        29 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateSaveFlashSyncPrimaryAbi, 0x0801B3FF)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            continue :blk 28;
        },
        31 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(state.init.stateFlashSectorWriteVerifyAAbi, 0x0801B43D)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(3);
            continue :blk 18;
        },
        33 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B470);
            rt.r[2] = abi.read32(0x0801B474);
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 34;
        },
        34 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 18;
        },
        else => unreachable,
    }
}

pub fn coSaveRecordLoadSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0801B2BA)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[8] = rt.r[0];
            rt.r[5] = abi.read32(0x0801B3B0);
            rt.r[0] = abi.read32(0x0801B3B4);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0xF);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7C, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[7] = abi.read32(0x0801B3B8);
            rt.r[1] = abi.read32(0x0801B3BC);
            rt.r[10] = rt.r[1];
            continue :blk 3;
        },
        3 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[6], rt.r[4], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(state.init.stateFlashSectorWriteVerifyAAbi, 0x0801B315)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x0801B3B4);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.r[1] +%= rt.r[12];
            rt.r[2] = abi.read32(0x0801B3BC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0xD);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x30, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0xC);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0801B3C0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            rt.r[2] = abi.read32(0x0801B3C4);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = rt.r[9];
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(12);
            rt.r[8] = rt.r[4];
            rt.r[5] = abi.read32(0x0801B3B0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[2];
            rt.r[1] = abi.read32(0x0801B3B4);
            rt.r[0] = abi.read32(0x0801B3BC);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            abi.setRegNz(&rt.r[2], 0xF);
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 8;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(7);
            legacy_clusters.ldmRegs(3, &.{ 0 });
            legacy_clusters.stmRegs(1, &.{ 0 });
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(coSaveSlotReadPayloadAbi, 0x0801B3CF)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(6);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            continue :blk 6;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateSaveFlashSyncPrimaryAbi, 0x0801B3AF)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        18 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0801B400);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[2] +% 0xC);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        20 => {
            abi.fetches(3);
            continue :blk 17;
        },
        21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[1] = abi.read32(0x0801B404);
            abi.setRegNz(&rt.r[4], 0xF);
            continue :blk 23;
        },
        22 => {
            abi.fetches(8);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B46C);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x10, true);
            abi.setRegNz(&rt.r[6], 0x10);
            continue :blk 24;
        },
        23 => {
            abi.fetches(12);
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 27;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateSaveFlashSyncPrimaryAbi, 0x0801B3FF)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            continue :blk 27;
        },
        30 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(state.init.stateFlashSectorWriteVerifyAAbi, 0x0801B43D)) return;
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            continue :blk 17;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801B470);
            rt.r[2] = abi.read32(0x0801B474);
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 33;
        },
        33 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 17;
        },
        else => unreachable,
    }
}

pub fn coFlashTimerInitAbi() callconv(.c) void {
    if (!abi.enter(0x0801B654)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x0801B670);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(save_flash.initFlashTimer, 0x0801B669)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn coFlashCallbackInvokeR0Abi() callconv(.c) void {
    if (!abi.enter(0x0801B684)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0801B69C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0801B6B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(math.callViaR0, 0x0801B6AD)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801B6A0);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            if (!abi.call(coFlashStatusQueryAbi, 0x0801B699)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn coFlashBankSelectAbi() callconv(.c) void {
    if (!abi.enter(0x0801B7B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x0801B7D4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(save_flash.selectFlashBank, 0x0801B7D1)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 12);
            rt.r[1] = abi.read32(0x0801B7F0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            if (!abi.call(coFlashBankValidateAbi, 0x0801B7E9)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn coNameLengthQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0801B9E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(coNameCompareAndMeasureAbi, 0x0801B9F1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(crt.cStrlen, 0x0801B9F7)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn coNameTokenSkipAbi() callconv(.c) void {
    if (!abi.enter(0x0801BA80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x0801BA9C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x0, rt.r[3]);
            rt.r[2] = abi.read32(0x0801BAA0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            rt.cpuSub(null, rt.r[3], 0x7, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn coNameSpanLengthAbi() callconv(.c) void {
    if (!abi.enter(0x0801BB9C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn coSaveBankEraseAndWriteAbi() callconv(.c) void {
    if (!abi.enter(0x0801B01C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(coSaveSlotVerifyHeaderAbi, 0x0801B025)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801B06C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 8;
        },
        5 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            if (!abi.call(coFlashBankSelectAbi, 0x0801B015)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFA);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(coFlashSectorEraseAbi, 0x0801B01D)) return;
            continue :blk 0;
        },
        else => unreachable,
    }
}

pub fn coSaveSlotVerifyHeaderAbi() callconv(.c) void {
    if (!abi.enter(0x0801B070)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0801B090);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801B094);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x55, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0801B098);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xAA, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xAA, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 2;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(0x0801B0E0);
            rt.r[3] = abi.read32(0x0801B0E4);
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0801B0E0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x55, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        9 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x6);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = ~rt.r[2]; rt.updateNz(rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[5] +% 0x5);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn coSaveRecordEraseAndInitAbi() callconv(.c) void {
    if (!abi.enter(0x0801B4F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[0] = abi.read32(0x0801B51C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801B520);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801B524);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(coFlashTimerInitAbi, 0x0801B50F)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[7] = abi.read32(0x0801B528);
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x3, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            if (!abi.call(coFlashBankSelectAbi, 0x0801B541)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(coFlashSectorEraseAbi, 0x0801B549)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], rt.r[6] << 12);
            rt.r[0] = abi.read32(0x0801B56C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0801B570);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 5);
            if (!abi.call(coFlashBankValidateAbi, 0x0801B561)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 8;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 6;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn coFlashCallbackInvokeR1Abi() callconv(.c) void {
    if (!abi.enter(0x0801B6B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x0801B6D8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801B6DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(math.callViaR1, 0x0801B6D3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 12);
            rt.r[1] = abi.read32(0x0801B6FC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            if (!abi.call(coFlashStatusQueryAbi, 0x0801B6F7)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn coFlashSectorEraseAbi() callconv(.c) void {
    if (!abi.enter(0x0801B758)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x0801B770);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read32(0x0801B7A8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 12);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(save_flash.eraseFlashSector, 0x0801B76F)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x0801B7AC);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        10 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn coNameSplitAndInitSceneAbi() callconv(.c) void {
    if (!abi.enter(0x0801BA08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x0801BA74);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(0x0801BA78);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(0x0801BA7C);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            abi.setRegNz(&rt.r[1], 0x8);
            if (!bios.divSwiCall(0x0801BA6D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0801BA7C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(coNameTokenSkipAbi, 0x0801BA35)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[1] = abi.read32(0x0801BA78);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!abi.call(battle.scene.sceneInitContextBuffersAbi, 0x0801BA4D)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0801BA74);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            if (!abi.call(coNameTokenSkipAbi, 0x0801BA55)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            continue :blk 5;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn coResolveFactionSelectAbi() callconv(.c) void {
    if (!abi.enter(0x0801BD28)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[7] = abi.read32(0x0801BD78);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0xB, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0801BD7C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801BD80);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(campaign.scoring.campaignUnlockMapIdLookupAbi, 0x0801BD4B)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801BD78);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn coApplyRosterSelectionAbi() callconv(.c) void {
    if (!abi.enter(0x0801BD84)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            if (!abi.call(coResolveFactionSelectAbi, 0x0801BD8B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0801BDD8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(3);
            rt.r[5] = abi.read32(0x0801BDD8);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (!rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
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










