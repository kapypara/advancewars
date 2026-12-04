//! Lifted Advance Wars cutscene & secondary script engine (`0x08016000..0x08017FFF`).

const std = @import("std");
const rt = @import("runtime");
const types = @import("types.zig");
const hw = @import("hw.zig");
const dma = @import("dma.zig");
const bios = @import("bios.zig");
const abi = @import("abi.zig");
const crt = @import("crt.zig");
const math = @import("math.zig");
const sound = @import("sound.zig");
const co = @import("co.zig");
const battle = @import("battle.zig");
const unit = @import("unit.zig");
const state = @import("state.zig");
const map = @import("map.zig");
const pathfinding = @import("pathfinding.zig");
const ui = @import("ui.zig");
const campaign = @import("campaign.zig");
const sprite_anim = @import("sprite_anim.zig");
const legacy_clusters = @import("legacy_clusters.zig");
const proc = @import("proc.zig");

/// Secondary script command no-op returning `0` (`0x08017104`).
pub fn cutsceneCmdNoopAbi() callconv(.c) void {
    if (!abi.enter(0x08017104)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Secondary script command: write 8-bit immediate (`[cmd+0xC] -> [cmd+4]`), step `cmd += 0x10` (`0x08017108`).
pub fn cutsceneCmdWriteImm8Abi() callconv(.c) void {
    if (!abi.enter(0x08017108)) return;
    abi.fetches(19);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const base = abi.read32(0x0801712C);
    const off: u32 = @bitCast(@as(i32, idx) *% @as(i32, types.script_slot_stride));
    const cur_ptr_addr = off +% (base +% 4);
    const cmd = abi.read32(cur_ptr_addr);
    const dst = abi.read32(cmd +% 4);
    const val = abi.read32(cmd +% 0xC);
    abi.write8(dst, @truncate(val));
    abi.write32(cur_ptr_addr, cmd +% 0x10);
    rt.r[1] = cur_ptr_addr;
    rt.r[2] = dst;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

fn scriptWrite16Or32(comptime width: u8, comptime pool_ptr_addr: u32) void {
    abi.fetches(18);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const base = abi.read32(pool_ptr_addr);
    const off: u32 = @bitCast(@as(i32, idx) *% @as(i32, types.script_slot_stride));
    const cur_ptr_addr = off +% (base +% 4);
    const cmd = abi.read32(cur_ptr_addr);
    const dst = abi.read32(cmd +% 4);
    const val = abi.read32(cmd +% 0xC);
    if (width == 16) {
        abi.write16(dst, @truncate(val));
    } else {
        abi.write32(dst, val);
    }
    abi.write32(cur_ptr_addr, cmd +% 0x10);
    rt.r[1] = cur_ptr_addr;
    rt.r[2] = val;
    rt.r[3] = dst;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Secondary script command: write 16-bit immediate (`[cmd+0xC] -> [cmd+4]`), step `cmd += 0x10` (`0x08017130`).
pub fn cutsceneCmdWriteImm16Abi() callconv(.c) void {
    if (!abi.enter(0x08017130)) return;
    scriptWrite16Or32(16, 0x08017150);
}

/// Secondary script command: write 32-bit immediate (`[cmd+0xC] -> [cmd+4]`), step `cmd += 0x10` (`0x08017154`).
pub fn cutsceneCmdWriteImm32Abi() callconv(.c) void {
    if (!abi.enter(0x08017154)) return;
    scriptWrite16Or32(32, 0x08017174);
}

/// Clear secondary script flag halfword `[0x0300_2F44] = 0` (`0x08016F18`).
pub fn cutsceneFlagClearAbi() callconv(.c) void {
    if (!abi.enter(0x08016F18)) return;
    abi.fetches(6);
    const dst = abi.read32(0x08016F20);
    abi.write16(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

fn scriptCopyFromPtr(comptime width: u8, comptime pool_ref: u32) void {
    abi.fetches(if (width == 8) 20 else 19);
    const base = abi.read32(pool_ref);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const off: u32 = @bitCast(@as(i32, idx) *% @as(i32, types.script_slot_stride));
    const cur_ptr_addr = off +% (base +% 4);
    const cmd = abi.read32(cur_ptr_addr);
    const dst = abi.read32(cmd +% 4);
    const src = abi.read32(cmd +% 0xC);
    switch (width) {
        8 => {
            const v = abi.read8(src);
            abi.write8(dst, v);
            rt.r[2] = dst;
        },
        16 => {
            const v = abi.read16(src);
            abi.write16(dst, v);
            rt.r[2] = v;
            rt.r[3] = dst;
        },
        32 => {
            const v = abi.read32(src);
            abi.write32(dst, v);
            rt.r[2] = v;
            rt.r[3] = dst;
        },
        else => unreachable,
    }
    abi.write32(cur_ptr_addr, cmd +% 0x10);
    rt.r[1] = cur_ptr_addr;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Secondary script command: copy 8-bit `*([cmd+0xC]) -> [cmd+4]`, step `cmd += 0x10` (`0x08017178`).
pub fn cutsceneCmdCopy8Abi() callconv(.c) void {
    if (!abi.enter(0x08017178)) return;
    scriptCopyFromPtr(8, 0x0801719C);
}

/// Secondary script command: copy 16-bit `*([cmd+0xC]) -> [cmd+4]`, step `cmd += 0x10` (`0x080171A0`).
pub fn cutsceneCmdCopy16Abi() callconv(.c) void {
    if (!abi.enter(0x080171A0)) return;
    scriptCopyFromPtr(16, 0x080171C4);
}

/// Secondary script command: copy 32-bit `*([cmd+0xC]) -> [cmd+4]`, step `cmd += 0x10` (`0x080171C8`).
pub fn cutsceneCmdCopy32Abi() callconv(.c) void {
    if (!abi.enter(0x080171C8)) return;
    scriptCopyFromPtr(32, 0x080171EC);
}

/// Secondary script command: write byte `[cmd+0xA]` into `battle_ui_state[+0x38 + slot]` and `entity[slot]+0x1B` (`0x08017EF8`).
pub fn cutsceneCmdWriteBattleUiAndEntityAbi() callconv(.c) void {
    if (!abi.enter(0x08017EF8)) return;
    abi.fetches(30);
    const pool = abi.read32(0x08017F30);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const off: u32 = @bitCast(@as(i32, idx) *% @as(i32, types.script_slot_stride));
    const cur_ptr_addr = off +% (pool +% 4);
    const cmd = abi.read32(cur_ptr_addr);
    const slot_byte = abi.read8(cmd +% 8);
    const val16 = abi.read16(cmd +% 0xA);
    const ui_base = abi.read32(0x08017F34);
    abi.write8(slot_byte +% (ui_base +% 0x38), @truncate(val16));
    const entity_base = abi.read32(abi.read32(0x08017F38));
    abi.write8((@as(u32, slot_byte) *% 0x68) +% entity_base +% 0x1B, @truncate(val16));
    abi.write32(cur_ptr_addr, cmd +% 0x10);
    rt.r[2] = cur_ptr_addr;
    rt.r[3] = slot_byte;
    rt.r[1] = val16;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Secondary script command: write byte `[cmd+0xA]` into `entity[read8(cmd+8)]+0x1D`, step `cmd += 0x10` (`0x08017F68`).
pub fn cutsceneCmdWriteEntityFlag1DAbi() callconv(.c) void {
    if (!abi.enter(0x08017F68)) return;
    abi.fetches(27);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const pool = abi.read32(0x08017F9C);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const off: u32 = @bitCast(@as(i32, idx) *% @as(i32, types.script_slot_stride));
    const cur_ptr_addr = off +% (pool +% 4);
    const cmd = abi.read32(cur_ptr_addr);
    const entity_base = abi.read32(abi.read32(0x08017FA0));
    const slot_byte = abi.read8(cmd +% 8);
    const val16 = abi.read16(cmd +% 0xA);
    abi.write8((@as(u32, slot_byte) *% 0x68) +% entity_base +% 0x1D, @truncate(val16));
    abi.write32(cur_ptr_addr, cmd +% 0x10);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[2] = val16;
    rt.r[3] = cmd;
    abi.setRegNz(&rt.r[0], 1);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Clear secondary script lock halfword `[0x0300_0DA4] = 0` (`0x080172F0`).
pub fn cutsceneLockClearAbi() callconv(.c) void {
    if (!abi.enter(0x080172F0)) return;
    abi.fetches(6);
    const dst = abi.read32(0x080172F8);
    abi.write16(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Sync display halfword `[0x0300_3358] = read16(0x0300_0DC0)` (`0x0801735C`).
pub fn cutsceneDisplayHalfwordSyncAbi() callconv(.c) void {
    if (!abi.enter(0x0801735C)) return;
    abi.fetches(7);
    const dst = abi.read32(0x08017368);
    const val = abi.read16(abi.read32(0x0801736C));
    abi.write16(dst, val);
    rt.r[0] = dst;
    rt.r[1] = val;
    abi.retLr();
}

/// Secondary script command: copy `[cmd+4]` word into global `[0x0300_31F8]`, step `cmd += 0x10`, return `0` (`0x08017E04`).
pub fn cutsceneCmdStoreGlobalWordAbi() callconv(.c) void {
    if (!abi.enter(0x08017E04)) return;
    abi.fetches(18);
    const dst = abi.read32(0x08017E24);
    const base = abi.read32(0x08017E28);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const off: u32 = @bitCast(@as(i32, idx) *% @as(i32, types.script_slot_stride));
    const cur_ptr_addr = off +% (base +% 4);
    const cmd = abi.read32(cur_ptr_addr);
    const val = abi.read32(cmd +% 4);
    abi.write32(dst, val);
    abi.write32(cur_ptr_addr, cmd +% 0x10);
    rt.r[1] = cur_ptr_addr;
    rt.r[2] = val;
    rt.r[3] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Secondary script command: store `[cmd+4]` word into slot `+0x08`, step `cmd += 0x10`, return `0` (`0x08017E2C`).
pub fn cutsceneCmdStoreSlotWordAbi() callconv(.c) void {
    if (!abi.enter(0x08017E2C)) return;
    abi.fetches(20);
    const base = abi.read32(0x08017E50);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const off: u32 = @bitCast(@as(i32, idx) *% @as(i32, types.script_slot_stride));
    const dst = off +% (base +% 8);
    const cur_ptr_addr = off +% (base +% 4);
    const cmd = abi.read32(cur_ptr_addr);
    const val = abi.read32(cmd +% 4);
    abi.write32(dst, val);
    abi.write32(cur_ptr_addr, cmd +% 0x10);
    rt.r[1] = cur_ptr_addr;
    rt.r[2] = val;
    rt.r[3] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Cutscene script opcode: query flag via `0x0801DE88(word4)` and write `state+2` (`0x08017070`).
pub fn cutsceneCmdQueryFlagAbi() callconv(.c) void {
    if (!abi.enter(0x08017070)) return;
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const entry_ptr = abi.read32(0x0801709C) +% 4 +% (slot * 24);
    rt.r[4] = entry_ptr;
    const script = abi.read32(entry_ptr);
    rt.r[0] = abi.read32(script +% 4);
    if (!abi.call(pathfinding.findTileInfoIndex, 0x0801708B)) return;

    abi.fetches(11);
    abi.write8(abi.read32(0x080170A0) +% 2, @truncate(rt.r[0]));
    abi.write32(entry_ptr, abi.read32(entry_ptr) +% 0x10);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    proc.popReturnValue();
}

/// Cutscene script opcode: spawn unit/effect `(i16 +8, i16 +10, i16 +12)` via `0x080242B8` (`0x08017254`).
pub fn cutsceneCmdSpawnUnitEffectAbi() callconv(.c) void {
    if (!abi.enter(0x08017254)) return;
    abi.fetches(20);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const entry_ptr = abi.read32(0x08017288) +% 4 +% (slot * 24);
    rt.r[4] = entry_ptr;
    const script = abi.read32(entry_ptr);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(script +% 8)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(script +% 0xA)));
    rt.r[2] = @bitCast(abi.signExtend16(abi.read16(script +% 0xC)));
    if (!abi.call(unit.records.spawnUnitAndRefreshMap, 0x08017279)) return;

    abi.fetches(9);
    abi.write32(entry_ptr, abi.read32(entry_ptr) +% 0x10);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    proc.popReturnValue();
}

/// Cutscene script opcode: dispatch `0x080172F0(slot)` and advance cursor `+0x10` (`0x080172FC`).
pub fn cutsceneCmdUnlockAbi() callconv(.c) void {
    if (!abi.enter(0x080172FC)) return;
    proc.runCutsceneStep10(.pass_slot_u16, 0, 0, cutsceneLockClearAbi, 0x08017328, 1, 0x08017309);
}

/// Cutscene script opcode: dispatch `0x080172E4(slot)` and advance cursor `+0x10` (`0x0801732C`).
pub fn cutsceneCmdLockAbi() callconv(.c) void {
    if (!abi.enter(0x0801732C)) return;
    proc.runCutsceneStep10(.pass_slot_u16, 0, 0, cutsceneLockSetAbi, 0x08017358, 1, 0x08017339);
}

/// Cutscene script opcode: set flag `[state+5] = 1`, call `0x0802EFD8`, advance `+0x10` (`0x08017AB0`).
pub fn cutsceneCmdSetStateFlag5Abi() callconv(.c) void {
    if (!abi.enter(0x08017AB0)) return;
    proc.runCutsceneStep10(.set_flag5_one_call, 0x08017AE0, 0, battle.scene_ui.battleCommitDisplayWindowRegsAbi, 0x08017AE4, 1, 0x08017AC3);
}

/// Cutscene script opcode: clear `[state+5] = 0`, call `0x0802EFD8`, advance `+0x10` (`0x08017AE8`).
pub fn cutsceneCmdClearStateFlag5Abi() callconv(.c) void {
    if (!abi.enter(0x08017AE8)) return;
    proc.runCutsceneStep10(.set_flag5_zero_call, 0x08017B18, 0, battle.scene_ui.battleCommitDisplayWindowRegsAbi, 0x08017B1C, 1, 0x08017AFB);
}

/// Cutscene script opcode: mark byte `8`, focus cursor via `0x08019970`, advance `+0x10` (`0x08017B80`).
pub fn cutsceneCmdFocusCursorMarkedAbi() callconv(.c) void {
    if (!abi.enter(0x08017B80)) return;
    proc.runCutsceneStep10(.set_byte8_read_u16, 0x08017BB4, 0x08017BB8, unit.overlay.unitArmyPaletteUploadAbi, 0x08017BBC, 1, 0x08017B97);
}

/// Cutscene script opcode: focus cursor via `0x0801990C`, advance `+0x10` (`0x08017C3C`).
pub fn cutsceneCmdFocusCursorAbi() callconv(.c) void {
    if (!abi.enter(0x08017C3C)) return;
    proc.runCutsceneStep10(.read_u16, 0x08017C6C, 0, state.init.stateUploadMapBgPaletteSlotAbi, 0x08017C70, 1, 0x08017C4D);
}

/// Cutscene script opcode: arm wait callback `0x08017D90` storing `(half8, halfA)` (`0x08017D50`).
pub fn cutsceneCmdArmWaitPairAbi() callconv(.c) void {
    if (!abi.enter(0x08017D50)) return;
    proc.attachCutsceneWaitCb(0x08017D8C, 0x08017D90, true, 0x08017D7D);
}

/// Cutscene script opcode: arm wait callback `0x08017E00` storing `half8` (`0x08017DC8`).
pub fn cutsceneCmdArmWaitSingleAbi() callconv(.c) void {
    if (!abi.enter(0x08017DC8)) return;
    proc.attachCutsceneWaitCb(0x08017DFC, 0x08017E00, false, 0x08017DEF);
}

/// Cutscene script opcode: reset state via `0x08018AAC(0)` and advance `+0x10` (`0x08017FD0`).
pub fn cutsceneCmdResetStateAbi() callconv(.c) void {
    if (!abi.enter(0x08017FD0)) return;
    proc.runCutsceneStep10(.zero_r0, 0, 0, state.init.stateSetScriptModeAndMaskAbi, 0x08017FFC, 1, 0x08017FDF);
}

/// Run cutscene script subsystem tear-down `0x08016438` then `0x08016820` (`0x080168D8`).
pub fn cutsceneSubsystemTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x080168D8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(cutsceneSceneTeardownAbi, 0x080168DF)) return;
    abi.fetches(4);
    if (!abi.call(cutsceneEntitiesReleaseAbi, 0x080168E3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Load cutscene script buffer `0x08016F40` via `0x08016F68` and flush DMA via `0x080178F4` (`0x08016F30`).
pub fn cutsceneScriptLoadAndFlushAbi() callconv(.c) void {
    if (!abi.enter(0x08016F30)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08016F40);
    if (!abi.call(cutsceneScriptBufferLoadAbi, 0x08016F39)) return;
    abi.fetches(4);
    if (!abi.call(dma.enqueuePaletteShadowCopy, 0x08016F3D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Fill `[0x08016FE4]` halfword array up to count `[0x08016FEC]` with `[0x08016FE8]` and set both cursor shadows to `[0x08016FF0]` (`0x08016FA8`).
pub fn cutsceneCursorShadowFillAbi() callconv(.c) void {
    if (!abi.enter(0x08016FA8)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    var idx: i32 = 0;
    const dst_a = abi.read32(0x08016FDC);
    const dst_b = abi.read32(0x08016FE0);
    const arr = abi.read32(0x08016FE4);
    const fill = abi.read32(0x08016FE8);
    const limit = abi.read32(0x08016FEC);
    while (true) {
        abi.fetches(13);
        const cur: u32 = @bitCast(idx);
        abi.write16(arr +% (cur << 1), @truncate(fill));
        const next: i32 = @as(i16, @truncate(idx +% 1));
        if (next > @as(i32, @bitCast(limit))) {
            break;
        }
        idx = next;
    }

    abi.fetches(9);
    const end_val = abi.read32(0x08016FF0);
    abi.setRegNz(&rt.r[0], end_val);
    abi.write16(dst_a, @truncate(end_val));
    abi.write16(dst_b, @truncate(end_val));
    rt.r[1] = end_val;
    rt.r[2] = limit;
    rt.r[3] = fill;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Cutscene script opcode: set handler `[0x080170E4]`, trigger `0x08035220` + `0x08027FB4`, advance `+0x10`, return `0` (`0x080170A4`).
pub fn cutsceneCmdSetHandlerTriggerAbi() callconv(.c) void {
    if (!abi.enter(0x080170A4)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const pool = abi.read32(0x080170E0);
    const slot_off = proc.scriptCursorFieldAddr(@bitCast(@as(u16, @truncate(rt.r[0])))) -% types.addr.script_pool -% 4;
    rt.r[5] = pool;
    rt.r[4] = slot_off;
    abi.write32(pool +% 8 +% slot_off, abi.read32(0x080170E4));
    if (!abi.call(state.init.stateIncrTurnSubCounterAAbi, 0x080170C1)) return;

    abi.fetches(10);
    rt.r[0] = abi.read8(abi.read32(0x080170E8) +% 2);
    const ptr_field = pool +% 4 +% slot_off;
    rt.r[1] = abi.read32(abi.read32(ptr_field) +% 4);
    if (!abi.call(unit.overlay.unitActionMenuProcSpawnBoundAbi, 0x080170D1)) return;

    abi.fetches(9);
    abi.write32(ptr_field, abi.read32(ptr_field) +% 0x10);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    proc.popReturnValue();
}

/// Cutscene script opcode: move cursor via `0x0802928C(i16 s+8, i16 s+0xA)`, set handler `[0x08017250]`, advance `+0x10` (`0x08017214`).
pub fn cutsceneCmdMoveCursorAbi() callconv(.c) void {
    if (!abi.enter(0x08017214)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const pool = abi.read32(0x0801724C);
    const slot_off = proc.scriptCursorFieldAddr(@bitCast(@as(u16, @truncate(rt.r[0])))) -% types.addr.script_pool -% 4;
    const ptr_field = pool +% 4 +% slot_off;
    const s = abi.read32(ptr_field);
    rt.r[6] = pool;
    rt.r[4] = slot_off;
    rt.r[5] = ptr_field;
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(s +% 8)));
    rt.r[1] = @bitCast(abi.signExtend16(abi.read16(s +% 0xA)));
    abi.setRegNz(&rt.r[2], 0xA);
    if (!abi.call(ui.hud.focusCursorAndPanCamera, 0x08017235)) return;

    abi.fetches(13);
    abi.write32(pool +% 8 +% slot_off, abi.read32(0x08017250));
    abi.write32(ptr_field, abi.read32(ptr_field) +% 0x10);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    proc.popReturnValue();
}

/// Cutscene script opcode: open window via `0x080123A8`, set flags/handler, advance `+0x10`, return `0` (`0x08017A40`).
pub fn cutsceneCmdOpenWindowAbi() callconv(.c) void {
    if (!abi.enter(0x08017A40)) return;
    abi.fetches(27);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const pool = abi.read32(0x08017AA0);
    const slot_off = proc.scriptCursorFieldAddr(@bitCast(@as(u16, @truncate(rt.r[0])))) -% types.addr.script_pool -% 4;
    rt.r[4] = slot_off;
    rt.r[5] = pool;
    rt.r[2] = abi.read32(0x08017A9C);
    rt.r[3] = abi.read32(pool +% 0x14 +% slot_off);
    abi.write32(rt.r[13], @as(u32, abi.read8(abi.read32(0x08017AA4))) << 28 >> 16);
    abi.write32(rt.r[13] +% 4, 0x100);
    abi.setRegNz(&rt.r[0], 7);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(sprite_anim.winOverlayProcAllocAbi, 0x08017A73)) return;

    abi.fetches(22);
    abi.write32(rt.r[0] +% 0x3C, abi.read32(0x08017AA8));
    abi.write8(rt.r[0] +% 0x38, 1);
    abi.write32(pool +% 8 +% slot_off, abi.read32(0x08017AAC));
    const ptr_field = pool +% 4 +% slot_off;
    abi.write32(ptr_field, abi.read32(ptr_field) +% 0x10);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    proc.popReturnValue();
}

pub fn cutsceneNoopReturnAbi() callconv(.c) void {
    if (!abi.enter(0x08016934)) return;
    abi.fetches(3);
    rt.recompReturn(rt.r[14]); return;
}

pub fn cutsceneScriptSlotSetAbi() callconv(.c) void {
    if (!abi.enter(0x08016990)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x080169A0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x10);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_C) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[2] +% 0x10, rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneFlagSetAbi() callconv(.c) void {
    if (!abi.enter(0x08016F0C)) return;
    abi.fetches(6);
    rt.r[1] = abi.read32(0x08016F14);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn cutsceneFlagGetAbi() callconv(.c) void {
    if (!abi.enter(0x08016F24)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x08016F2C);
    abi.setRegNz(&rt.r[1], 0x0);
    rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn cutsceneLockSetAbi() callconv(.c) void {
    if (!abi.enter(0x080172E4)) return;
    abi.fetches(6);
    rt.r[1] = abi.read32(0x080172EC);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn cutsceneEntityFieldWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08017E98)) return;
    abi.fetches(15);
    rt.r[2] = abi.read32(0x08017EB4);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
    abi.setRegNz(&rt.r[1], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[1], rt.r[1] << 3);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    rt.r[0] = abi.read32(rt.r[1] +% 0x0);
    rt.r[0] = abi.read32(rt.r[0] +% 0x4);
    abi.write32(rt.r[1] +% 0x0, rt.r[0]);
    abi.setRegNz(&rt.r[0], 0x1);
    rt.recompReturn(rt.r[14]); return;
}

pub fn cutsceneEntitiesReleaseAbi() callconv(.c) void {
    if (!abi.enter(0x08016820)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x080168C0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[9] = rt.r[2];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapSyncFieldSpritesAndCameraAbi, 0x080168A3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[8] = rt.r[2];
            rt.r[0] = abi.read32(0x080168C4);
            rt.r[12] = rt.r[0];
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(map.overlay.mapInitBattleGraphicsAndCursorAbi, 0x080168A7)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[6], rt.r[4] << 16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080168AB)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(6);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 15));
            rt.r[10] = rt.r[1];
            rt.r[5] = rt.r[12];
            continue :blk 9;
        },
        7 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        8 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080168D4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            if (!abi.call(state.init.stateUploadMapBgPaletteSlotAbi, 0x080168B3)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(30);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read32(0x080168C8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.r[0] +%= rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read32(0x080168CC);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x080168D0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 7;
        },
        10 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneFrameTickAbi() callconv(.c) void {
    if (!abi.enter(0x080169E4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(28);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[10] = rt.r[3];
            rt.r[2] = abi.read32(0x08016AEC);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x60, true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x13, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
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
        2 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x08016AF0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[1], rt.r[8], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            continue :blk 5;
        },
        4 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[5], rt.r[5] << 24);
            rt.r[9] = rt.r[5];
            rt.r[0] = abi.read32(0x08016AEC);
            rt.r[12] = rt.r[0];
            rt.r[6] = abi.read32(0x08016AF0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[5] << 24);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 17);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[2], rt.r[4] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.write32(rt.r[3] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 24));
            rt.cpuSub(null, rt.r[2], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (rt.CPU_C) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        8 => {
            abi.fetches(6);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 24));
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x3);
            rt.cpuSub(null, rt.r[4], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x08016AF0);
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 3);
            rt.r[12] = rt.r[1];
            continue :blk 12;
        },
        11 => {
            abi.fetches(17);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[3], 21));
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x08016AF0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.r[3] = rt.r[8];
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[3]));
            rt.r[0] = rt.r[10];
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 1;
        },
        12 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[3], rt.r[4] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.cpuSub(null, rt.r[3], rt.r[12], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn cutsceneSpritePassAAbi() callconv(.c) void {
    if (!abi.enter(0x08016AF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08016BC4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[4] = abi.read32(0x08016BC8);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x2F);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0xE2, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(47);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.r[0] = abi.read32(0x08016BCC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016BD0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08016BD4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[0] = abi.read32(0x08016BD8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016BDC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[0] = abi.read32(0x08016BE0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08016BE4);
            rt.r[2] = abi.read32(0x08016BE8);
            rt.r[0] = abi.read32(0x08016BEC);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08016BF0);
            rt.r[0] = abi.read32(0x08016BF4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read32(0x08016BF8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016BFC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(42);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.r[0] = abi.read32(0x08016C00);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016C04);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08016C08);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[0] = abi.read32(0x08016C0C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08016BE4);
            rt.r[2] = abi.read32(0x08016C10);
            rt.r[0] = abi.read32(0x08016C14);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08016BF0);
            rt.r[0] = abi.read32(0x08016C18);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08016C1C);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneSpritePassBAbi() callconv(.c) void {
    if (!abi.enter(0x08016C20)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x08016CF4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0xE1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08016D2C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6F, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(47);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.r[0] = abi.read32(0x08016CF8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016CFC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08016D00);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[0] = abi.read32(0x08016D04);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016D08);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[0] = abi.read32(0x08016D0C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08016D10);
            rt.r[2] = abi.read32(0x08016D14);
            rt.r[0] = abi.read32(0x08016D18);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08016D1C);
            rt.r[0] = abi.read32(0x08016D20);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read32(0x08016D24);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016D28);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(44);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.r[0] = abi.read32(0x08016D30);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016D34);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08016D38);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6, true);
            rt.r[0] = abi.read32(0x08016D3C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016D40);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[0] = abi.read32(0x08016D44);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08016D10);
            rt.r[2] = abi.read32(0x08016D48);
            rt.r[0] = abi.read32(0x08016D4C);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08016D1C);
            rt.r[0] = abi.read32(0x08016D50);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08016D54);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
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

pub fn cutsceneSpritePassCAbi() callconv(.c) void {
    if (!abi.enter(0x08016D58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x08016DFC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x08016E00);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xE2, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(0x08016E04);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x2F);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08016ECC);
            rt.r[0] = abi.read32(0x08016ED0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08016ED4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0xC, true);
            rt.r[0] = abi.read32(0x08016ED8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.r[0] = abi.read32(0x08016EDC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016EE0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[0] = abi.read32(0x08016EE4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[0] = abi.read32(0x08016EE8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016EEC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08016EF0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x71, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(34);
            rt.r[1] = abi.read32(0x08016E08);
            rt.r[0] = abi.read32(0x08016E0C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08016E10);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0xC, true);
            rt.r[0] = abi.read32(0x08016E14);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.r[0] = abi.read32(0x08016E18);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016E1C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[0] = abi.read32(0x08016E20);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[0] = abi.read32(0x08016E24);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016E28);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xE2, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(29);
            rt.r[1] = abi.read32(0x08016ECC);
            rt.r[0] = abi.read32(0x08016EF4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08016EF8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0xC, true);
            rt.r[0] = abi.read32(0x08016EFC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.r[0] = abi.read32(0x08016F00);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x08016F04);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08016F08);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(3);
            continue :blk 8;
        },
        10 => {
            abi.fetches(29);
            rt.r[1] = abi.read32(0x08016E08);
            rt.r[0] = abi.read32(0x08016E2C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08016E30);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0xC, true);
            rt.r[0] = abi.read32(0x08016E34);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08016E38);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn cutsceneSceneSetupAbi() callconv(.c) void {
    if (!abi.enter(0x08017680)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(90);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[2] = abi.read32(0x08017764);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[5] = abi.read32(0x08017768);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = abi.read32(0x0801776C);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = abi.read32(0x08017770);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[3], 0xD);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[4] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x20);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[2], 0xC);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[1]));
            rt.r[5] = abi.read32(0x08017774);
            rt.r[1] = abi.read32(0x08017778);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0xC);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.r[1] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[1]);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[2]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[3]));
            rt.r[2] = abi.read8(rt.r[5] +% 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[2]);
            abi.setRegNz(&rt.r[1], 0xD);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[4]));
            rt.r[3] = abi.read32(0x0801777C);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[6]));
            abi.setRegNz(&rt.r[1], 0x8);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            abi.setRegNz(&rt.r[2], 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[5] = abi.read8(rt.r[3] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[3] +% 0x1, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08017780);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = abi.read32(0x08017784);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = abi.read32(0x08017788);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = abi.read32(0x0801778C);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            rt.r[3] = abi.read32(0x08017790);
            rt.r[2] = abi.read32(0x08017794);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0xC);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[5], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08017798);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[1]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08017798);
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801779C);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(hw.registerIrqHandlers12Abi, 0x08017755)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080177A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(math.callViaR0, 0x08017761)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x08017818);
            rt.r[1] = abi.read32(0x0801781C);
            rt.r[2] = abi.read32(0x08017820);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 12);
            abi.setRegNz(&rt.r[5], 0xCC);
            abi.setRegNz(&rt.r[5], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.copyTileRectCall(0x080177C5)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08017818);
            rt.r[1] = abi.read32(0x08017824);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.enqueueOrCopyAbiCall(0x080177D1)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(state.init.stateTriggerTileRectTransitionAbi, 0x080177D5)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08017820);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            if (!abi.call(cutsceneCmdVramAndPaletteFlushAbi, 0x080177DF)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(16);
            rt.r[5] = abi.read32(0x08017828);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x2F);
            abi.write16(rt.r[0] +% 0xE, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0801782C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08017830);
            if (!abi.call(hw.resetWindowAndBlendShadowAbi, 0x080177FB)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x08017834);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneActorsTickAbi() callconv(.c) void {
    if (!abi.enter(0x080160A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x080160C4);
            rt.r[8] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08016130);
            rt.r[0] +%= rt.r[8];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080160C8);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(24);
            rt.r[1] = abi.read32(0x08016134);
            rt.r[1] +%= rt.r[8];
            rt.r[0] = abi.read32(0x08016138);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0801613C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x08016140);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08016144);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x87);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read32(0x08016148);
            abi.setRegNz(&rt.r[2], 0x48);
            if (!abi.call(crt.cMemcpy, 0x080160FF)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.r[0] = abi.read32(0x0801614C);
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[7] = abi.read32(0x08016150);
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[7], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            if (!abi.call(battle.combat_flow.isCombatMenuRootProcDef, 0x0801611F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08016154);
            rt.r[0] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            continue :blk 9;
        },
        8 => {
            abi.fetches(11);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x080163B8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            legacy_clusters.ldmRegs(0, &.{ 3, 4, 5 });
            legacy_clusters.stmRegs(1, &.{ 3, 4, 5 });
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[5] = abi.read32(0x080163BC);
            rt.r[0] = abi.read32(0x080163C0);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080163C4);
            rt.r[10] = rt.r[1];
            rt.r[2] = abi.read32(0x080163C8);
            rt.r[12] = rt.r[2];
            rt.r[7] = abi.read32(0x080163CC);
            rt.r[3] = abi.read32(0x080163D0);
            rt.r[3] +%= rt.r[8];
            rt.r[4] = abi.read32(0x080163D4);
            continue :blk 11;
        },
        11 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(20);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(0x080163D8);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = rt.r[9];
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(0x080163DC);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0xD1);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            rt.r[2] +%= rt.r[8];
            rt.r[4] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x4);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[5], 0x80);
            abi.setRegNz(&rt.r[5], rt.r[5] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x2C, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[4] = abi.read32(0x080163E0);
            rt.r[4] +%= rt.r[8];
            rt.r[5] = abi.read32(0x080163E4);
            continue :blk 15;
        },
        15 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.write32(rt.r[3] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(49);
            rt.r[2] = abi.read32(0x080163E8);
            rt.r[2] +%= rt.r[8];
            rt.r[6] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x4);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xDA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[1] +%= rt.r[8];
            rt.r[2] = abi.read32(0x080163EC);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x080163F0);
            rt.r[1] +%= rt.r[8];
            rt.r[3] = abi.read32(0x080163F4);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read32(0x080163F8);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[0], 0xDB);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            rt.r[0] = abi.read32(0x080163FC);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[2] +% 0x6);
            rt.r[0] = abi.read32(0x08016400);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[2] +% 0x10);
            rt.r[0] = abi.read32(0x08016404);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[4] = abi.read32(0x08016408);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x2);
            if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x0801626B)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 20;
        },
        19 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[5]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            rt.r[2] = abi.read32(0x08016428);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x14, true);
            abi.setRegNz(&rt.r[2], 0x68);
            if (!abi.call(crt.cMemcpy, 0x08016335)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x080163CC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.r[0] +%= rt.r[8];
            rt.r[4] = abi.read32(0x08016418);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(0x08016424);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x08016319)) return;
            continue :blk 18;
        },
        23 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[6], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[10] = rt.r[2];
            rt.r[3] = abi.read32(0x0801640C);
            rt.r[9] = rt.r[3];
            continue :blk 27;
        },
        25 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.r[1] +%= rt.r[12];
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x080163CC);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        26 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(0x0801642C);
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x08016430);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x99);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.r[9] = rt.r[2];
            continue :blk 28;
        },
        27 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x08016410);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[1] +%= rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[0] = abi.read32(0x08016414);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[3] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[7], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[7], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            continue :blk 31;
        },
        29 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[6] = abi.read32(0x08016418);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            rt.r[3] = abi.read32(0x0801641C);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[6] = rt.r[13];
            rt.r[6] = abi.read8(rt.r[6] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = abi.read32(0x08016420);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            continue :blk 30;
        },
        30 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 25;
        },
        31 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[3], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[1] +%= rt.r[8];
            rt.r[5] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] +%= rt.r[9];
            rt.r[0] +%= rt.r[10];
            legacy_clusters.ldmRegs(0, &.{ 2, 5, 6 });
            legacy_clusters.stmRegs(1, &.{ 2, 5, 6 });
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.cpuSub(null, rt.r[3], 0x32, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[6], 0x80);
            abi.setRegNz(&rt.r[6], rt.r[6] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[6], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08016434);
            rt.r[1] +%= rt.r[8];
            rt.r[0] = rt.r[12];
            legacy_clusters.ldmRegs(0, &.{ 2, 3, 4 });
            legacy_clusters.stmRegs(1, &.{ 2, 3, 4 });
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneSceneTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x08016438)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[0] = abi.read32(0x08016458);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0801645C);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x08016770);
            abi.setRegNz(&rt.r[0], 0xA);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08016460);
            abi.setRegNz(&rt.r[0], 0xB);
            continue :blk 3;
        },
        3 => {
            abi.fetches(36);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08016774);
            rt.r[0] = abi.read32(0x08016778);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x0801677C);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(0x08016780);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08016784);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x08016788);
            abi.setRegNz(&rt.r[0], rt.r[2] << 5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801678C);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08016790);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[4] = abi.read32(0x08016794);
            abi.setRegNz(&rt.r[1], 0x87);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x48);
            if (!abi.call(crt.cMemcpy, 0x080164AD)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x08016798);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            legacy_clusters.ldmRegs(0, &.{ 3, 5, 6 });
            legacy_clusters.stmRegs(1, &.{ 3, 5, 6 });
            rt.r[1] = abi.read32(0x0801679C);
            rt.r[0] = abi.read8(rt.r[4] +% 0x9);
            abi.write16(rt.r[1] +% 0x1A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = abi.read32(0x080167A0);
            rt.r[4] = abi.read32(0x080167A4);
            continue :blk 5;
        },
        5 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            legacy_clusters.ldmRegs(2, &.{ 3, 6, 7 });
            legacy_clusters.stmRegs(1, &.{ 3, 6, 7 });
            legacy_clusters.ldmRegs(2, &.{ 3, 6, 7 });
            legacy_clusters.stmRegs(1, &.{ 3, 6, 7 });
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[7] = abi.read32(0x08016794);
            rt.r[0] = abi.read32(0x080167A8);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080167AC);
            rt.r[10] = rt.r[1];
            rt.r[2] = abi.read32(0x080167B0);
            rt.r[12] = rt.r[2];
            rt.r[6] = abi.read32(0x080167B4);
            rt.r[5] = abi.read32(0x080167B8);
            rt.r[4] = abi.read32(0x080167BC);
            rt.r[4] +%= rt.r[8];
            continue :blk 7;
        },
        7 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(0x080167C0);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080167C4);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[4] = rt.r[10];
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xD1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = rt.r[12];
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.write32(rt.r[5] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = abi.read32(0x080167C8);
            rt.r[4] = abi.read32(0x080167CC);
            rt.r[4] +%= rt.r[8];
            continue :blk 9;
        },
        9 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            abi.write32(rt.r[3] +% 0x4, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[2], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(42);
            rt.r[0] = abi.read32(0x080167D0);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x080167D4);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0xDA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x080167D8);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x080167DC);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read32(0x080167E0);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read32(0x080167E4);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xDB);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080167E8);
            rt.r[0] +%= rt.r[8];
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x080167EC);
            rt.r[0] +%= rt.r[8];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.write16(rt.r[1] +% 0xE, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[3]));
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x080167F0);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[7] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x2);
            if (!abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x080165E9)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = abi.read32(0x08016818);
            continue :blk 19;
        },
        18 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[5] = abi.read32(0x080167F4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read32(0x080167F8);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[7] +% 0x2);
            if (!abi.call(map.cursor_fog.getTileInfoParamWord, 0x080165FD)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[0], 0x68);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[1] +%= rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x14, true);
            abi.setRegNz(&rt.r[2], 0x68);
            if (!abi.call(crt.cMemcpy, 0x080166FF)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceResetAbi, 0x08016605)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x2);
            if (!abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x0801660B)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x0801681C);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[4], 0x99);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.r[12] = rt.r[4];
            continue :blk 25;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(map.terrain.buildMapRowOffsetTable, 0x0801660F)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[5], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[6], rt.r[0] << 6);
            rt.r[10] = rt.r[6];
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            continue :blk 27;
        },
        26 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[3], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[7] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[1] +%= rt.r[9];
            rt.r[0] +%= rt.r[12];
            legacy_clusters.ldmRegs(0, &.{ 2, 6, 7 });
            legacy_clusters.stmRegs(1, &.{ 2, 6, 7 });
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.cpuSub(null, rt.r[3], 0x32, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 30;
        },
        28 => {
            abi.fetches(3);
            rt.r[10] = rt.r[6];
            continue :blk 31;
        },
        29 => {
            abi.fetches(4);
            if (!abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x0801667F)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[6], rt.r[3] << 16);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08016794);
            rt.r[0] = abi.read8(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 36;
        },
        33 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        34 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x080167B4);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[6], 16));
            rt.r[5] = abi.read32(0x080167FC);
            rt.r[4] = abi.read32(0x08016800);
            rt.r[12] = rt.r[4];
            continue :blk 37;
        },
        35 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 29;
        },
        36 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x08016808);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[1] = abi.read32(0x0801680C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(27);
            rt.r[0] = rt.r[9];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            rt.r[3] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.r[0] = abi.read32(0x08016804);
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[4] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 35;
        },
        38 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[9] = rt.r[1];
            rt.r[6] = abi.read32(0x080167B4);
            continue :blk 39;
        },
        39 => {
            abi.fetches(35);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[3], rt.r[2] << 2);
            rt.r[3] +%= rt.r[8];
            rt.r[7] = abi.read32(0x08016810);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x08016800);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read32(0x08016814);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[7], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08016804);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[1], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 14));
            rt.r[2] +%= rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[9], true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 17;
        },
        else => unreachable,
    }
}

pub fn cutsceneStateResetAbi() callconv(.c) void {
    if (!abi.enter(0x08016950)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x08016964);
            rt.r[3] = abi.read32(rt.r[1] +% 0x10);
            rt.r[4] = abi.read32(0x08016968);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x10, rt.r[0]);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.write32(rt.r[1] +% 0x10, rt.r[4]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(rt.r[1] +% 0x14);
            rt.r[4] = abi.read32(0x08016980);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.write32(rt.r[1] +% 0x14, rt.r[4]);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            abi.write32(rt.r[1] +% 0x14, rt.r[0]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneScrollSyncAbi() callconv(.c) void {
    if (!abi.enter(0x080169B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(0x080169DC);
            rt.r[1] = abi.read32(0x080169E0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xA8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdCallSubAbi() callconv(.c) void {
    if (!abi.enter(0x08017058)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(ui.hud.isCoStatusProcActive, 0x08017061)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdWaitFlagAbi() callconv(.c) void {
    if (!abi.enter(0x080171F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08017210);
            if (!proc.allocProcSlotCall(0x080171FB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdPaletteQueueAbi() callconv(.c) void {
    if (!abi.enter(0x080174A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(cutscenePaletteShadowQueueAbi, 0x080174B3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0xE);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(4);
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdPaletteAndOamSyncAbi() callconv(.c) void {
    if (!abi.enter(0x080174C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[4] +% 0xE);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(cutscenePaletteShadowQueueAbi, 0x080174D7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0xE);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x72, 0x080174E3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080174F8);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            if (!abi.call(cutsceneOamAndVramFlushAbi, 0x080174ED)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x080174FC);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn cutsceneWindowBlendResetAbi() callconv(.c) void {
    if (!abi.enter(0x08017638)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read16(rt.r[2] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[2] +% 0xE, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x08017670);
            rt.r[2] = abi.read16(rt.r[2] +% 0xE);
            abi.setRegNz(&rt.r[3], 0x70);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08017674);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08017678);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x0801767C);
            if (!abi.call(hw.resetWindowAndBlendShadowAbi, 0x0801766B)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.write32(rt.r[2] +% 0x8, rt.r[1]);
            abi.write16(rt.r[2] +% 0xE, @truncate(rt.r[1]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneWindowHwFlushAbi() callconv(.c) void {
    if (!abi.enter(0x0801786C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            abi.write16(rt.r[1] +% 0xE, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x2E, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x080178A8);
            abi.setRegNz(&rt.r[3], 0x70);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080178AC);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080178B0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x080178B4);
            if (!abi.call(hw.resetWindowAndBlendShadowAbi, 0x080178A3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            if (!abi.call(hw.flushHwStateBlockAbi, 0x08017887)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn cutsceneWindowCloseAbi() callconv(.c) void {
    if (!abi.enter(0x08017910)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(proc.winTextWindowCloseAbi, 0x08017919)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdSetCameraXAbi() callconv(.c) void {
    if (!abi.enter(0x08017C74)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08017C9C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08017CA0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdSetCameraYAbi() callconv(.c) void {
    if (!abi.enter(0x08017CA8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08017CD0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(15);
            rt.r[2] = abi.read32(0x08017CD4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdStepCameraAbi() callconv(.c) void {
    if (!abi.enter(0x08017D18)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08017D44);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x12);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08017D48);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x12);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08017D4C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x11);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdEntityAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08017D94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08017DC0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x11);
            if (!abi.call(state.init.stateEntityReadByte1EAbi, 0x08017DA7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08017DC4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn cutsceneActorInitAbi() callconv(.c) void {
    if (!abi.enter(0x08016008)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[6] = abi.read32(0x08016080);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08016015)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x08016084);
            rt.r[7] = abi.read32(0x08016088);
            rt.r[5] = abi.read32(0x0801608C);
            rt.r[0] = abi.read32(0x08016090);
            rt.cpuAdd(&rt.r[4], rt.r[6], rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08016084);
            abi.setRegNz(&rt.r[2], 0xD1);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[2], true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x24, true);
            abi.setRegNz(&rt.r[2], 0x22);
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            legacy_clusters.ldmRegs(1, &.{ 0 });
            legacy_clusters.stmRegs(4, &.{ 0 });
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(25);
            abi.setRegNz(&rt.r[1], 0xD0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[2] = abi.read32(0x08016094);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x21, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write32(rt.r[3] +% 0x10, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[7] +% 0x4);
            abi.write32(rt.r[3] +% 0x14, rt.r[0]);
            rt.r[1] = abi.read32(0x08016098);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x0801609C);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn cutsceneScriptBufferLoadAbi() callconv(.c) void {
    if (!abi.enter(0x08016F68)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[3], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[3], 10));
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x16, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdBranchCondAbi() callconv(.c) void {
    if (!abi.enter(0x0801701C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[2] = abi.read32(0x0801704C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR1, 0x0801703B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdBranchTableAbi() callconv(.c) void {
    if (!abi.enter(0x0801728C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x080172D8);
            rt.r[4] = abi.read32(0x080172DC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(16);
            rt.r[3] = abi.read32(0x080172E0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x8);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdSetPaletteModeAbi() callconv(.c) void {
    if (!abi.enter(0x08017370)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[2] = abi.read32(0x080173B8);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            rt.r[6] = abi.read32(0x080173BC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdSetBlendTargetAbi() callconv(.c) void {
    if (!abi.enter(0x080173C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x08017420);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x08017428);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(27);
            rt.r[5] = abi.read32(0x08017424);
            rt.r[3] = abi.read32(0x08017428);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write8(rt.r[5] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0xA);
            abi.write8(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.write16(rt.r[0] +% 0xE, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x8, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read32(0x0801742C);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            if (!sound.playSfxCall(0x73, 0x08017403)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn cutscenePaletteShadowQueueAbi() callconv(.c) void {
    if (!abi.enter(0x08017430)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x0801746C);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0xE6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read32(0x08017470);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[5], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            continue :blk 5;
        },
        5 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            if (!abi.call(dma.enqueuePaletteShadowCopy, 0x08017497)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdOamRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08017500)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x08017554);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x0801755C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(21);
            rt.r[3] = abi.read32(0x08017558);
            rt.r[2] = abi.read32(0x0801755C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x8);
            abi.write8(rt.r[3] +% 0x1, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0xA);
            abi.write8(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[3] +% 0x1);
            rt.r[1] = abi.read8(rt.r[3] +% 0x2);
            if (!abi.call(cutsceneOamAndVramFlushAbi, 0x08017537)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn cutsceneOamAndVramFlushAbi() callconv(.c) void {
    if (!abi.enter(0x08017560)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.cpuSub(null, rt.r[4], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coSubtableEntryReadAbi, 0x08017597)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08017588);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 28);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 30);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            rt.r[1] = abi.read32(0x0801758C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            if (!abi.call(hw.pushOamSpriteAffineAbi, 0x08017585)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x080175C0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.r[2] = abi.read32(0x080175C4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!dma.copyVramCheckedCall(0x080175A9)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coUnitPalettePtrAbi, 0x080175AF)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x90);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x080175B9)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdVramAndPaletteFlushAbi() callconv(.c) void {
    if (!abi.enter(0x080175C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(0x08017630);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0xE6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08017634);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = rt.r[9];
            rt.r[1] = rt.r[8];
            if (!abi.call(cutsceneOamAndVramFlushAbi, 0x08017621)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(dma.enqueuePaletteShadowCopy, 0x08017625)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdOpenDialogBoxAAbi() callconv(.c) void {
    if (!abi.enter(0x08017928)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[6] = abi.read32(0x0801799C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            if (!abi.call(proc.winTextBufferResetAbi, 0x08017945)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080179A0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080179A0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        4 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x080179A4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(0x080179A8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 28);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(sprite_anim.winOverlayProcAllocAbi, 0x08017977)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080179AC);
            abi.write32(rt.r[0] +% 0x3C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read32(0x080179B0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdOpenDialogBoxBAbi() callconv(.c) void {
    if (!abi.enter(0x080179B4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.r[6] = abi.read32(0x08017A28);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            if (!abi.call(proc.winTextBufferResetAbi, 0x080179D1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08017A2C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08017A2C);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        4 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x08017A30);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(0x08017A34);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 28);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!abi.call(sprite_anim.winOverlayProcAllocAbi, 0x08017A03)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x08017A38);
            abi.write32(rt.r[0] +% 0x3C, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read32(0x08017A3C);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdCopyPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x08017BC0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[2] = abi.read32(0x08017BE4);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[2] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[0] = abi.read32(0x08017C2C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x5);
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08017C30);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08017C34);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08017C0D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x08017C38);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdWaitCameraAbi() callconv(.c) void {
    if (!abi.enter(0x08017CDC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = abi.read32(0x08017D0C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x4, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x4);
            rt.r[0] = abi.read32(rt.r[0] +% 0xC);
            if (!abi.call(math.callViaR1, 0x08017CF9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdLockAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x08017E54)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08017E90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(rt.r[2] +% 0x4);
            rt.r[0] = abi.read32(0x08017E94);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(math.callViaR3, 0x08017E7D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(cutsceneLockSetAbi, 0x08017E81)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn cutsceneCmdEntityFieldWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08017EB8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[1] = abi.read32(0x08017EE4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0xC);
            if (!abi.call(math.callViaR0, 0x08017ED3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(cutsceneEntityFieldWriteAbi, 0x08017EEF)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}





