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
const clusters = @import("clusters.zig");
const proc = @import("proc.zig");
const mem = @import("mem.zig");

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
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn cutsceneScriptSlotSetAbi() callconv(.c) void {
    if (!abi.enter(0x08016990)) return;
    const step = rt.r[0];
    const base = mem.readU32(0x080169A0);
    const cur = mem.readU32(base +% 0x10);
    const next: u32 = if (cur >= step) cur -% step else 0;
    mem.writeU32(base +% 0x10, next);
    rt.r[0] = next;
    abi.retLr();
}

pub fn cutsceneFlagSetAbi() callconv(.c) void {
    if (!abi.enter(0x08016F0C)) return;
    abi.fetches(6);
    rt.r[1] = abi.read32(0x08016F14);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn cutsceneFlagGetAbi() callconv(.c) void {
    if (!abi.enter(0x08016F24)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x08016F2C);
    abi.setRegNz(&rt.r[1], 0x0);
    rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn cutsceneLockSetAbi() callconv(.c) void {
    if (!abi.enter(0x080172E4)) return;
    abi.fetches(6);
    rt.r[1] = abi.read32(0x080172EC);
    abi.setRegNz(&rt.r[0], 0x1);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
    return;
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
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn cutsceneEntitiesReleaseAbi() callconv(.c) void {
    if (!abi.enter(0x08016820)) return;
    const saved_lr = rt.r[14];
    const map_ptr_addr = mem.readU32(0x080168C0);
    const tbl_ptr_addr = mem.readU32(0x080168C4);
    const off_y_tbl = mem.readU32(0x080168C8);
    const dst_off = mem.readU32(0x080168CC);
    const src_off = mem.readU32(0x080168D0);

    const h: i32 = @intCast(mem.readU16(mem.readU32(map_ptr_addr) +% 2));
    var y: i32 = 0;
    while (y < h) : (y += 1) {
        const w: i32 = @intCast(mem.readU16(mem.readU32(map_ptr_addr)));
        var x: i32 = 0;
        while (x < w) : (x += 1) {
            const base = mem.readU32(map_ptr_addr);
            const row_idx: i32 = @intCast(mem.readU16(base +% off_y_tbl +% @as(u32, @bitCast(y << 1))));
            const cell_idx: u32 = @bitCast(row_idx + x);
            const val = mem.readU8(mem.readU32(tbl_ptr_addr) +% mem.readU16(base +% src_off +% (cell_idx << 1)));
            mem.writeU8(base +% dst_off +% cell_idx, val);
        }
    }

    _ = abi.call(map.overlay.mapSyncFieldSpritesAndCameraAbi, 0x080168A3);
    _ = abi.call(map.overlay.mapInitBattleGraphicsAndCursorAbi, 0x080168A7);
    _ = abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080168AB);
    rt.r[0] = mem.readU16(mem.readU32(0x080168D4));
    _ = abi.call(state.init.stateUploadMapBgPaletteSlotAbi, 0x080168B3);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneFrameTickAbi() callconv(.c) void {
    if (!abi.enter(0x080169E4)) return;
    const kind: u8 = @truncate(rt.r[0]);
    const row: u16 = @truncate(rt.r[1]);
    const col_y: u16 = @truncate(rt.r[2]);
    const x_val: u16 = @truncate(rt.r[3]);

    const shadow = mem.readU32(0x08016AEC);
    mem.writeU16(shadow +% 4, 0);
    const row_idx: u16 = row -% 0x60;
    if (row_idx > 0x13) {
        abi.retLr();
        return;
    }

    const tbl = mem.readU32(0x08016AF0);
    const row_off: u32 = @as(u32, row_idx) * 40;
    var slot_idx: i32 = 0;
    while (slot_idx <= 4) : (slot_idx += 1) {
        const cur_y = mem.readU16(tbl +% row_off +% @as(u32, @intCast(slot_idx << 3)) +% 4);
        if (cur_y < col_y) break;
    }

    var s: u32 = 0;
    while (s <= 4) : (s += 1) {
        const src = tbl +% row_off +% (s << 3);
        const dst = shadow +% (s << 3);
        mem.writeU32(dst +% 0, mem.readU32(src +% 0));
        mem.writeU32(dst +% 4, mem.readU32(src +% 4));
    }

    if (slot_idx == 5) {
        abi.retLr();
        return;
    }

    var i: i32 = 3;
    while (i >= slot_idx) : (i -= 1) {
        const src = tbl +% row_off +% @as(u32, @intCast(i << 3));
        const dst = tbl +% row_off +% @as(u32, @intCast((i + 1) << 3));
        mem.writeU32(dst +% 0, mem.readU32(src +% 0));
        mem.writeU32(dst +% 4, mem.readU32(src +% 4));
    }

    const entry = tbl +% row_off +% @as(u32, @intCast(slot_idx << 3));
    mem.writeU8(entry +% 0, kind);
    mem.writeU16(entry +% 4, col_y);
    mem.writeU16(entry +% 2, x_val);
    abi.retLr();
}

fn writeCutsceneHwBlockA(p0: u32, p1: u32, p2: u32, p3: u32, p4: u32, p5: u32, reg_pair: [3]u32, win_dst: u32, p6: u32, p7: u32, p8: u32) void {
    var io: u32 = 0x80 << 19;
    mem.writeU16(io, mem.readU16(mem.readU32(p0)));
    io +%= 8;
    mem.writeU16(io, mem.readU16(mem.readU32(p1)));
    io +%= 4;
    mem.writeU16(io, mem.readU16(mem.readU32(p2)));
    io +%= 6;
    mem.writeU16(io, mem.readU16(mem.readU32(p3)));
    io +%= 8;
    mem.writeU16(io, mem.readU16(mem.readU32(p4)));
    io +%= 0x36;
    mem.writeU16(io, mem.readU16(mem.readU32(p5)));

    const v_lo = mem.readU16(mem.readU32(reg_pair[1]));
    const v_hi = mem.readU16(mem.readU32(reg_pair[2])) << 8;
    mem.writeU16(mem.readU32(reg_pair[0]), v_lo +% v_hi);

    const win_reg = mem.readU32(win_dst);
    mem.writeU16(win_reg, mem.readU16(mem.readU32(p6)));
    mem.writeU16(win_reg -% 0x44, mem.readU16(mem.readU32(p7)));
    mem.writeU16(win_reg -% 0x3C, mem.readU16(mem.readU32(p8)));
}

fn writeCutsceneHwBlockB(p0: u32, p1: u32, p2: u32, p3_val: u16, p4_val: u16, p5: u32, reg_pair: [3]u32, win_dst: u32, p6: u32, clear_ptr: u32) void {
    var io: u32 = 0x80 << 19;
    mem.writeU16(io, mem.readU16(mem.readU32(p0)));
    io +%= 8;
    mem.writeU16(io, mem.readU16(mem.readU32(p1)));
    io +%= 4;
    mem.writeU16(io, mem.readU16(mem.readU32(p2)));
    io +%= 6;
    mem.writeU16(io, p3_val);
    io +%= 8;
    mem.writeU16(io, p4_val);
    io +%= 0x36;
    mem.writeU16(io, mem.readU16(mem.readU32(p5)));

    const v_lo = mem.readU16(mem.readU32(reg_pair[1]));
    const v_hi = mem.readU16(mem.readU32(reg_pair[2])) << 8;
    mem.writeU16(mem.readU32(reg_pair[0]), v_lo +% v_hi);

    mem.writeU16(mem.readU32(win_dst), mem.readU16(mem.readU32(p6)));
    const clr = mem.readU32(clear_ptr);
    mem.writeU16(clr, 0);
    mem.writeU16(clr +% 8, 0);
}

pub fn cutsceneSpritePassAAbi() callconv(.c) void {
    if (!abi.enter(0x08016AF4)) return;
    const v: u32 = @as(u8, @truncate(mem.readU16(mem.readU32(0x08016BC4))));
    const off_ptr = mem.readU32(0x08016BC8);
    const target: i32 = 0x2F - @as(i32, mem.readI16(off_ptr));
    if (@as(i32, @intCast(v)) == target) {
        writeCutsceneHwBlockA(0x08016BCC, 0x08016BD0, 0x08016BD4, 0x08016BD8, 0x08016BDC, 0x08016BE0, .{ 0x08016BE4, 0x08016BE8, 0x08016BEC }, 0x08016BF0, 0x08016BF4, 0x08016BF8, 0x08016BFC);
    }
    if (v == 0xE2) {
        const off_val = mem.readU16(off_ptr);
        writeCutsceneHwBlockB(0x08016C00, 0x08016C04, 0x08016C08, off_val, off_val, 0x08016C0C, .{ 0x08016BE4, 0x08016C10, 0x08016C14 }, 0x08016BF0, 0x08016C18, 0x08016C1C);
    }
    abi.retLr();
}

pub fn cutsceneSpritePassBAbi() callconv(.c) void {
    if (!abi.enter(0x08016C20)) return;
    const v: u32 = @as(u8, @truncate(mem.readU16(mem.readU32(0x08016CF4))));
    if (v == 0xE1) {
        writeCutsceneHwBlockA(0x08016CF8, 0x08016CFC, 0x08016D00, 0x08016D04, 0x08016D08, 0x08016D0C, .{ 0x08016D10, 0x08016D14, 0x08016D18 }, 0x08016D1C, 0x08016D20, 0x08016D24, 0x08016D28);
    }
    const target: i32 = @as(i32, mem.readI16(mem.readU32(0x08016D2C))) + 0x6F;
    if (@as(i32, @intCast(v)) == target) {
        writeCutsceneHwBlockB(0x08016D30, 0x08016D34, 0x08016D38, mem.readU16(mem.readU32(0x08016D3C)), mem.readU16(mem.readU32(0x08016D40)), 0x08016D44, .{ 0x08016D10, 0x08016D48, 0x08016D4C }, 0x08016D1C, 0x08016D50, 0x08016D54);
    }
    abi.retLr();
}

fn writePassCBlock1(base_addr: u32, p0: u32, p1: u32, p2: u32, p3: u32, p4: u32, p5: u32, p6: u32, p7: u32) void {
    var reg = mem.readU32(base_addr);
    mem.writeU16(reg, mem.readU16(mem.readU32(p0)));
    reg +%= 4;
    mem.writeU16(reg, mem.readU16(mem.readU32(p1)));
    reg -%= 0xC;
    mem.writeU16(reg, mem.readU16(mem.readU32(p2)));
    reg +%= 0x12;
    mem.writeU16(reg, mem.readU16(mem.readU32(p3)));
    reg +%= 8;
    mem.writeU16(reg, mem.readU16(mem.readU32(p4)));
    reg +%= 0x36;
    mem.writeU16(reg, mem.readU16(mem.readU32(p5)));
    reg -%= 0x40;
    mem.writeU16(reg, mem.readU16(mem.readU32(p6)));
    reg +%= 8;
    mem.writeU16(reg, mem.readU16(mem.readU32(p7)));
}

pub fn cutsceneSpritePassCAbi() callconv(.c) void {
    if (!abi.enter(0x08016D58)) return;
    const v: u32 = @as(u8, @truncate(mem.readU16(mem.readU32(0x08016DFC))));
    const flag = mem.readI16(mem.readU32(0x08016E00));
    if (flag == 0) {
        const off_ptr = mem.readU32(0x08016E04);
        const target: i32 = 0x2F - @as(i32, mem.readI16(off_ptr));
        if (@as(i32, @intCast(v)) == target) {
            writePassCBlock1(0x08016E08, 0x08016E0C, 0x08016E10, 0x08016E14, 0x08016E18, 0x08016E1C, 0x08016E20, 0x08016E24, 0x08016E28);
        }
        if (v == 0xE2) {
            var reg = mem.readU32(0x08016E08);
            mem.writeU16(reg, mem.readU16(mem.readU32(0x08016E2C)));
            reg +%= 4;
            mem.writeU16(reg, mem.readU16(mem.readU32(0x08016E30)));
            reg -%= 0xC;
            mem.writeU16(reg, mem.readU16(mem.readU32(0x08016E34)));
            reg +%= 0x12;
            const off_p2 = mem.readU16(off_ptr) +% 2;
            mem.writeU16(reg, off_p2);
            reg +%= 8;
            mem.writeU16(reg, off_p2);
            var clr = mem.readU32(0x08016E38);
            mem.writeU16(clr, 0);
            clr -%= 0x40;
            mem.writeU16(clr, 0);
            clr +%= 8;
            mem.writeU16(clr, 0);
        }
        abi.retLr();
        return;
    }

    if (v == 0xE2) {
        writePassCBlock1(0x08016ECC, 0x08016ED0, 0x08016ED4, 0x08016ED8, 0x08016EDC, 0x08016EE0, 0x08016EE4, 0x08016EE8, 0x08016EEC);
    }
    const target: i32 = @as(i32, mem.readI16(mem.readU32(0x08016EF0))) + 0x71;
    if (@as(i32, @intCast(v)) == target) {
        var reg = mem.readU32(0x08016ECC);
        mem.writeU16(reg, mem.readU16(mem.readU32(0x08016EF4)));
        reg +%= 4;
        mem.writeU16(reg, mem.readU16(mem.readU32(0x08016EF8)));
        reg -%= 0xC;
        mem.writeU16(reg, mem.readU16(mem.readU32(0x08016EFC)));
        reg +%= 0x12;
        mem.writeU16(reg, mem.readU16(mem.readU32(0x08016F00)));
        reg +%= 8;
        mem.writeU16(reg, mem.readU16(mem.readU32(0x08016F04)));
        var clr = mem.readU32(0x08016F08);
        mem.writeU16(clr, 0);
        clr -%= 0x40;
        mem.writeU16(clr, 0);
        clr +%= 8;
        mem.writeU16(clr, 0);
    }
    abi.retLr();
}

pub fn cutsceneSceneSetupAbi() callconv(.c) void {
    if (!abi.enter(0x08017680)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const saved_lr = rt.r[14];

    mem.writeU8(mem.readU32(0x08017764), 0);
    const bg0 = mem.readU32(0x08017768);
    mem.writeU16(bg0, 0);
    mem.writeU16(mem.readU32(0x0801776C), 0);

    const bits1 = @as(u8, @truncate(mem.readU32(mem.readU32(0x08017770)) & 0xC));
    mem.writeU8(bg0 +% 0, (mem.readU8(bg0 +% 0) & 0xF3) | bits1);
    mem.writeU8(bg0 +% 1, (mem.readU8(bg0 +% 1) & 0xE0) | 0x0C);

    const bg1 = mem.readU32(0x08017774);
    const bits2 = @as(u8, @truncate(mem.readU32(mem.readU32(0x08017778)) & 0xC));
    mem.writeU8(bg1 +% 0, (mem.readU8(bg1 +% 0) & 0xF3) | bits2);
    mem.writeU8(bg1 +% 1, (mem.readU8(bg1 +% 1) & 0xE0) | 0x0D);

    const bld = mem.readU32(0x0801777C);
    mem.writeU16(bld, 0);
    mem.writeU8(bld +% 0, (mem.readU8(bld +% 0) & 0xF8) | 0x40);
    mem.writeU8(bld +% 1, mem.readU8(bld +% 1) | 0x0F);

    mem.writeU16(mem.readU32(0x08017780), 0);
    mem.writeU16(mem.readU32(0x08017784), 0);
    mem.writeU16(mem.readU32(0x08017788), 0);
    mem.writeU16(mem.readU32(0x0801778C), 0);

    const mode_reg = mem.readU32(0x08017790);
    const slots_base = mem.readU32(0x08017794);
    const off: u32 = @bitCast(idx * 24);
    const cmd_ptr_addr = slots_base +% 4 +% off;
    const cmd = mem.readU32(cmd_ptr_addr);

    mem.writeU16(mode_reg, @truncate(mem.readU32(cmd +% 0xC)));
    const tbl = mem.readU32(0x08017798);
    const p8 = mem.readI16(cmd +% 8);
    if (p8 >= 0) mem.writeU8(tbl +% 1, @truncate(@as(u16, @bitCast(p8))));
    const pA = mem.readI16(cmd +% 0xA);
    if (pA >= 0) mem.writeU8(tbl +% 2, @truncate(@as(u16, @bitCast(pA))));

    const handler_tbl = mem.readU32(0x0801779C);
    const mode_idx: i32 = @as(i16, @bitCast(mem.readU16(mode_reg)));
    rt.r[0] = mem.readU32(handler_tbl +% @as(u32, @bitCast(mode_idx << 2)));
    _ = abi.call(hw.registerIrqHandlers12Abi, 0x08017755);

    const hook = mem.readU32(mem.readU32(0x080177A0));
    if (hook != 0) {
        rt.r[0] = hook;
        _ = abi.call(math.callViaR0, 0x08017761);
    }

    const saved_sp = rt.r[13];
    rt.r[13] -%= 4;
    const tbl_20 = mem.readU32(0x08017820);
    const tile_attr: u16 = @truncate((@as(u32, mem.readU8(tbl_20)) << 12) | (0xCC << 2));
    mem.writeU32(rt.r[13], tile_attr);
    rt.r[0] = mem.readU32(0x08017818);
    rt.r[1] = mem.readU32(0x0801781C);
    rt.r[2] = 0;
    rt.r[3] = 0;
    _ = hw.copyTileRectCall(0x080177C5);
    rt.r[13] = saved_sp;

    rt.r[0] = mem.readU32(0x08017818);
    rt.r[1] = mem.readU32(0x08017824);
    rt.r[2] = 0x80 << 2;
    _ = dma.enqueueOrCopyAbiCall(0x080177D1);
    _ = abi.call(state.init.stateTriggerTileRectTransitionAbi, 0x080177D5);

    rt.r[0] = mem.readU8(tbl_20 +% 1);
    rt.r[1] = mem.readU8(tbl_20 +% 2);
    _ = abi.call(cutsceneCmdVramAndPaletteFlushAbi, 0x080177DF);

    const slots2 = mem.readU32(0x08017828);
    mem.writeU16(slots2 +% off +% 0xE, 0x2F);
    mem.writeU16(mem.readU32(0x0801782C), 0x2F);
    rt.r[0] = mem.readU32(0x08017830);
    _ = abi.call(hw.resetWindowAndBlendShadowAbi, 0x080177FB);

    mem.writeU32(slots2 +% 8 +% off, mem.readU32(0x08017834));
    const cmd_ptr2 = slots2 +% 4 +% off;
    mem.writeU32(cmd_ptr2, mem.readU32(cmd_ptr2) +% 0x10);
    rt.r[14] = saved_lr;
    rt.r[0] = 0;
    abi.retLr();
}

fn copyWords(dst: u32, src: u32, count: u32) void {
    var i: u32 = 0;
    while (i < count) : (i += 1) {
        mem.writeU32(dst +% i *% 4, mem.readU32(src +% i *% 4));
    }
}

pub fn cutsceneActorsTickAbi() callconv(.c) void {
    if (!abi.enter(0x080160A0)) return;
    const saved_lr = rt.r[14];
    const flag: u8 = @truncate(rt.r[0]);
    const base = mem.readU32(0x080160C4);
    if (flag == 0) {
        mem.writeU8(mem.readU32(0x08016130) +% base, flag);
    } else {
        mem.writeU8(mem.readU32(0x080160C8) +% base, 1);
    }

    mem.writeU32(mem.readU32(0x08016134) +% base, mem.readU32(mem.readU32(0x08016138)));
    mem.writeU32(base +% 4, mem.readU32(mem.readU32(0x0801613C)));
    mem.writeU16(base +% 0, mem.readU16(mem.readU32(0x08016140)));
    mem.writeU16(base +% 2, mem.readU16(mem.readU32(0x08016144)));

    rt.r[0] = base +% (0x87 << 2);
    rt.r[1] = mem.readU32(0x08016148);
    rt.r[2] = 0x48;
    _ = abi.call(crt.cMemcpy, 0x080160FF);

    copyWords(base +% 8, mem.readU32(0x0801614C), 3);

    const proc_table = mem.readU32(0x08016150);
    const proc_dst_off = mem.readU32(0x080163B8);
    const proc_clr_base = mem.readU32(0x08016154);
    var slot_idx: i16 = 0;
    while (slot_idx <= 9) : (slot_idx += 1) {
        const off: u32 = @bitCast(@as(i32, slot_idx) * 24);
        const slot_ptr = proc_table +% off;
        rt.r[0] = mem.readU32(slot_ptr);
        _ = abi.call(battle.combat_flow.isCombatMenuRootProcDef, 0x0801611F);
        if (@as(u8, @truncate(rt.r[0])) == 0) {
            copyWords(base +% off +% proc_dst_off, slot_ptr, 6);
        } else {
            mem.writeU32(proc_clr_base +% base +% off, 0);
        }
    }

    const tbl1_dst = mem.readU32(0x080163D0) +% base;
    const tbl1_src = mem.readU32(0x080163D4);
    var i: u32 = 0;
    while (i <= 9) : (i += 1) {
        mem.writeU32(tbl1_dst +% i *% 4, mem.readU32(tbl1_src +% i *% 4));
    }

    mem.writeU16(mem.readU32(0x080163D8) +% base, mem.readU16(mem.readU32(0x080163BC)));
    mem.writeU16(mem.readU32(0x080163DC) +% base, mem.readU16(mem.readU32(0x080163C0)));
    copyWords(base +% (0xD1 << 4), mem.readU32(0x080163C4), 2);

    const tbl2_dst = mem.readU32(0x080163E0) +% base;
    const tbl2_src = mem.readU32(0x080163E4);
    i = 0;
    while (i <= 0xF) : (i += 1) {
        copyWords(tbl2_dst +% i *% 8, tbl2_src +% i *% 8, 2);
    }

    const pair_src = mem.readU32(0x080163C8);
    copyWords(mem.readU32(0x080163E8) +% base, pair_src, 2);
    mem.writeU32(base +% (0xDA << 4), mem.readU32(mem.readU32(0x080163EC)));
    mem.writeU32(mem.readU32(0x080163F0) +% base, mem.readU32(mem.readU32(0x080163F4)));

    const map_ptr_holder = mem.readU32(0x080163CC);
    const map_hdr = mem.readU32(map_ptr_holder);
    mem.writeU16(mem.readU32(0x080163F8) +% base, mem.readU16(map_hdr +% 0));
    mem.writeU16(base +% (0xDB << 4), mem.readU16(map_hdr +% 2));
    mem.writeU16(mem.readU32(0x080163FC) +% base, mem.readU16(map_hdr +% 4));
    mem.writeU16(mem.readU32(0x08016400) +% base, mem.readU16(map_hdr +% 6));
    mem.writeU16(mem.readU32(0x08016404) +% base, mem.readU16(map_hdr +% 0x10));

    const cat_byte = mem.readU8(mem.readU32(0x08016408) +% 2);
    if ((cat_byte +% 0x5C) > 0xB) {
        rt.r[0] = cat_byte;
        _ = abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x0801626B);

        var saved_count: i16 = 0;
        const row_off_field = mem.readU32(0x08016410);
        const tile_field = mem.readU32(0x08016414);
        const ref_tbl_ptr = mem.readU32(0x99 << 2);
        const out_val_off = mem.readU32(0x08016418);
        const out_y_off = mem.readU32(0x0801641C);
        const out_x_off = mem.readU32(0x08016420);

        const width: i16 = @bitCast(mem.readU16(mem.readU32(map_ptr_holder) +% 0));
        var y: i16 = 0;
        while (y < width) : (y += 1) {
            const cur_hdr = mem.readU32(map_ptr_holder);
            const height: i16 = @bitCast(mem.readU16(cur_hdr +% 2));
            var x: i16 = 0;
            while (x < height) : (x += 1) {
                const cur_hdr2 = mem.readU32(map_ptr_holder);
                const x_u32: u32 = @bitCast(@as(i32, x));
                const y_u32: u32 = @bitCast(@as(i32, y));
                const row_off = mem.readU16(cur_hdr2 +% row_off_field +% (x_u32 << 1));
                const idx = (row_off +% y_u32) << 1;
                const tile_val = mem.readU16(cur_hdr2 +% tile_field +% idx);
                const ref_val = mem.readU16(ref_tbl_ptr +% idx +% 4);
                if (tile_val != ref_val) {
                    const entry = base +% (@as(u32, @bitCast(@as(i32, saved_count))) << 2);
                    mem.writeU16(entry +% out_val_off, tile_val);
                    mem.writeU8(entry +% out_y_off, @truncate(y_u32));
                    mem.writeU8(entry +% out_x_off, @truncate(x_u32));
                    saved_count += 1;
                }
            }
        }
        const term_entry = base +% (@as(u32, @bitCast(@as(i32, saved_count))) << 2) +% out_val_off;
        mem.writeU16(term_entry, @truncate(mem.readU32(0x08016424)));
        _ = abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x08016319);
    }

    const blk_src = mem.readU32(0x08016428);
    var blk_idx: u32 = 0;
    while (blk_idx <= 4) : (blk_idx += 1) {
        const off = blk_idx *% 0x68;
        rt.r[0] = base +% off +% 0x14;
        rt.r[1] = blk_src +% off;
        rt.r[2] = 0x68;
        _ = abi.call(crt.cMemcpy, 0x08016335);
    }

    const grid_dst = base +% mem.readU32(0x0801642C);
    const grid_src = mem.readU32(0x08016430);
    var row: u32 = 0;
    while (row <= 3) : (row += 1) {
        var col: u32 = 0;
        while (col <= 0x32) : (col += 1) {
            const dst_off = (row *% 51 +% col) *% 12;
            const src_off = (row *% 64 +% col) *% 12;
            copyWords(grid_dst +% dst_off, grid_src +% src_off, 3);
        }
    }

    copyWords(mem.readU32(0x08016434) +% base, pair_src, 3);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneSceneTeardownAbi() callconv(.c) void {
    if (!abi.enter(0x08016438)) return;
    const saved_lr = rt.r[14];
    const base = mem.readU32(0x08016458);
    if (mem.readU8(mem.readU32(0x0801645C) +% base) == 0) {
        mem.writeU16(mem.readU32(0x08016770), 0xA);
    } else {
        mem.writeU16(mem.readU32(0x08016460), 0xB);
    }

    mem.writeU32(mem.readU32(0x08016774), mem.readU32(mem.readU32(0x08016778) +% base));
    mem.writeU32(mem.readU32(0x0801677C), mem.readU32(base +% 4));
    mem.writeU16(mem.readU32(0x08016780), mem.readU16(base +% 0));
    const hw_w_dst = mem.readU32(0x08016784);
    const cur_h = mem.readU16(base +% 2);
    mem.writeU16(hw_w_dst, cur_h);
    mem.writeU16(mem.readU32(0x08016788), cur_h << 5);
    mem.writeU16(mem.readU32(0x0801678C), (mem.readU16(hw_w_dst) -% 1) << 6);
    mem.writeU16(mem.readU32(0x08016790), cur_h);

    const state_ptr = mem.readU32(0x08016794);
    rt.r[0] = state_ptr;
    rt.r[1] = base +% (0x87 << 2);
    rt.r[2] = 0x48;
    _ = abi.call(crt.cMemcpy, 0x080164AD);

    copyWords(mem.readU32(0x08016798), base +% 8, 3);
    mem.writeU16(mem.readU32(0x0801679C) +% 0x1A, mem.readU8(state_ptr +% 9));

    const proc_table = mem.readU32(0x080167A0);
    const proc_src_off = mem.readU32(0x080167A4);
    var slot_idx: u32 = 0;
    while (slot_idx <= 9) : (slot_idx += 1) {
        const off = slot_idx *% 24;
        copyWords(proc_table +% off, base +% off +% proc_src_off, 6);
    }

    const tbl1_dst = mem.readU32(0x080167B8);
    const tbl1_src = mem.readU32(0x080167BC) +% base;
    var i: u32 = 0;
    while (i <= 9) : (i += 1) {
        mem.writeU32(tbl1_dst +% i *% 4, mem.readU32(tbl1_src +% i *% 4));
    }

    mem.writeU16(mem.readU32(0x080167A8), mem.readU16(mem.readU32(0x080167C0) +% base));
    mem.writeU16(mem.readU32(0x080167AC), mem.readU16(mem.readU32(0x080167C4) +% base));
    const pair_dst = mem.readU32(0x080167B0);
    copyWords(pair_dst, base +% (0xD1 << 4), 2);

    const tbl2_dst = mem.readU32(0x080167C8);
    const tbl2_src = mem.readU32(0x080167CC) +% base;
    i = 0;
    while (i <= 0xF) : (i += 1) {
        copyWords(tbl2_dst +% i *% 8, tbl2_src +% i *% 8, 2);
    }

    copyWords(mem.readU32(0x080167D4), mem.readU32(0x080167D0) +% base, 2);
    mem.writeU32(mem.readU32(0x080167D8), mem.readU32(base +% (0xDA << 4)));
    mem.writeU32(mem.readU32(0x080167E0), mem.readU32(mem.readU32(0x080167DC) +% base));

    const map_ptr_holder = mem.readU32(0x080167B4);
    const map_hdr = mem.readU32(map_ptr_holder);
    mem.writeU16(map_hdr +% 0, mem.readU16(mem.readU32(0x080167E4) +% base));
    mem.writeU16(map_hdr +% 2, mem.readU16(base +% (0xDB << 4)));
    const x_dim = mem.readU16(mem.readU32(0x080167E8) +% base);
    mem.writeU16(map_hdr +% 4, x_dim);
    const y_dim = mem.readU16(mem.readU32(0x080167EC) +% base);
    mem.writeU16(map_hdr +% 6, y_dim);
    const signed_x: i16 = @bitCast(mem.readU16(map_hdr +% 4));
    const adj_x: i32 = if (signed_x < 0) @as(i32, signed_x) + 15 else signed_x;
    mem.writeU16(map_hdr +% 0xC, @truncate(@as(u32, @bitCast(adj_x >> 4))));
    const signed_y: i16 = @bitCast(mem.readU16(map_hdr +% 6));
    const adj_y: i32 = if (signed_y < 0) @as(i32, signed_y) + 15 else signed_y;
    mem.writeU16(map_hdr +% 0xE, @truncate(@as(u32, @bitCast(adj_y >> 4))));
    mem.writeU16(map_hdr +% 8, x_dim);
    mem.writeU16(map_hdr +% 0xA, y_dim);
    mem.writeU16(map_hdr +% 0x10, mem.readU16(mem.readU32(0x080167F0) +% base));

    const cat_byte = mem.readU8(state_ptr +% 2);
    if ((cat_byte +% 0x5C) > 0xB) {
        rt.r[0] = cat_byte;
        _ = abi.call(map.cursor_fog.getTileInfoCategoryByte, 0x080165E9);
        const cur_hdr = mem.readU32(map_ptr_holder);
        mem.writeU8(cur_hdr +% mem.readU32(0x080167F4), @truncate(rt.r[0]));
        const param_dst = mem.readU32(map_ptr_holder) +% mem.readU32(0x080167F8);
        rt.r[0] = mem.readU8(state_ptr +% 2);
        _ = abi.call(map.cursor_fog.getTileInfoParamWord, 0x080165FD);
        rt.r[1] = rt.r[0];
        rt.r[0] = param_dst;
        _ = abi.call(campaign.world_map.campaignMapWorkspaceResetAbi, 0x08016605);
        rt.r[0] = mem.readU8(state_ptr +% 2);
        _ = abi.call(map.cursor_fog.openTileInfoScreenOrMapTiles, 0x0801660B);
        _ = abi.call(map.terrain.buildMapRowOffsetTable, 0x0801660F);

        const row_off_field = mem.readU32(0x08016800);
        const tile_field = mem.readU32(0x08016804);
        const ref_holder = mem.readU32(0x080167FC);
        const width: i16 = @bitCast(mem.readU16(mem.readU32(map_ptr_holder) +% 0));
        var y: i16 = 0;
        while (y < width) : (y += 1) {
            const cur_h2 = mem.readU32(map_ptr_holder);
            const height: i16 = @bitCast(mem.readU16(cur_h2 +% 2));
            var x: i16 = 0;
            while (x < height) : (x += 1) {
                const cur_h3 = mem.readU32(map_ptr_holder);
                const x_u32: u32 = @bitCast(@as(i32, x));
                const y_u32: u32 = @bitCast(@as(i32, y));
                const row_off = mem.readU16(cur_h3 +% row_off_field +% (x_u32 << 1));
                const idx = (row_off +% y_u32) << 1;
                const val = mem.readU16(mem.readU32(ref_holder) +% idx +% 4);
                mem.writeU16(cur_h3 +% tile_field +% idx, val);
            }
        }
        _ = abi.call(battle.scene_ui.battleUiProc4228ReleaseAbi, 0x0801667F);
    }

    const cat_after = mem.readU8(mem.readU32(0x08016794) +% 2);
    if ((cat_after +% 0x5C) > 0xB) {
        const diff_val_off = mem.readU32(0x08016808);
        const diff_term: u16 = @truncate(mem.readU32(0x0801680C));
        if (mem.readU16(base +% diff_val_off) != diff_term) {
            const diff_y_off = mem.readU32(0x08016810);
            const diff_x_off = mem.readU32(0x08016814);
            const row_off_field = mem.readU32(0x08016800);
            const tile_field = mem.readU32(0x08016804);
            var idx_diff: i16 = 0;
            while (true) {
                const entry = base +% (@as(u32, @bitCast(@as(i32, idx_diff))) << 2);
                const cur_hdr = mem.readU32(map_ptr_holder);
                const x_val = mem.readU8(entry +% diff_x_off);
                const y_val = mem.readU8(entry +% diff_y_off);
                const row_off = mem.readU16(cur_hdr +% row_off_field +% (@as(u32, x_val) << 1));
                const tile_idx = (y_val +% row_off) << 1;
                mem.writeU16(cur_hdr +% tile_field +% tile_idx, mem.readU16(entry +% diff_val_off));
                idx_diff += 1;
                const next_entry = base +% (@as(u32, @bitCast(@as(i32, idx_diff))) << 2);
                if (mem.readU16(next_entry +% diff_val_off) == diff_term) break;
            }
        }
    }

    const blk_dst = mem.readU32(0x08016818);
    var blk_idx: u32 = 0;
    while (blk_idx <= 4) : (blk_idx += 1) {
        const off = blk_idx *% 0x68;
        rt.r[0] = blk_dst +% off;
        rt.r[1] = base +% off +% 0x14;
        rt.r[2] = 0x68;
        _ = abi.call(crt.cMemcpy, 0x080166FF);
    }

    const grid_src = base +% (0x99 << 2);
    const grid_dst = mem.readU32(0x0801681C);
    var row: u32 = 0;
    while (row <= 3) : (row += 1) {
        var col: u32 = 0;
        while (col <= 0x32) : (col += 1) {
            const src_off = (row *% 51 +% col) *% 12;
            const dst_off = (row *% 64 +% col) *% 12;
            copyWords(grid_dst +% dst_off, grid_src +% src_off, 3);
        }
    }

    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneStateResetAbi() callconv(.c) void {
    if (!abi.enter(0x08016950)) return;
    const step = rt.r[0];
    const base = mem.readU32(0x08016964);
    const v10 = mem.readU32(base +% 0x10);
    const lim10 = mem.readU32(0x08016968);
    mem.writeU32(base +% 0x10, if ((lim10 -% v10) >= step) (v10 +% step) else lim10);
    const v14 = mem.readU32(base +% 0x14);
    const lim14 = mem.readU32(0x08016980);
    mem.writeU32(base +% 0x14, if ((lim14 -% v14) >= step) (v14 +% step) else lim14);
    abi.retLr();
}

pub fn cutsceneScrollSyncAbi() callconv(.c) void {
    if (!abi.enter(0x080169B8)) return;
    const val: u8 = @truncate(rt.r[1]);
    const base = mem.readU32(0x080169DC);
    const slot_ptr = mem.readU8(mem.readU32(0x080169E0) +% 2) +% base +% (0xA8 << 1);
    const cur = mem.readU8(slot_ptr);
    if (cur == 0xFF or cur < val) {
        mem.writeU8(slot_ptr, val);
    }
    abi.retLr();
}

pub fn cutsceneCmdCallSubAbi() callconv(.c) void {
    if (!abi.enter(0x08017058)) return;
    const cmd = rt.r[0];
    const saved_lr = rt.r[14];
    _ = abi.call(ui.hud.isCoStatusProcActive, 0x08017061);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        mem.writeU32(cmd +% 8, 0);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneCmdWaitFlagAbi() callconv(.c) void {
    if (!abi.enter(0x080171F0)) return;
    const cmd = rt.r[0];
    const saved_lr = rt.r[14];
    rt.r[0] = mem.readU32(0x08017210);
    _ = proc.allocProcSlotCall(0x080171FB);
    if (@as(i8, @bitCast(@as(u8, @truncate(rt.r[0])))) == -1) {
        mem.writeU32(cmd +% 8, 0);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneCmdPaletteQueueAbi() callconv(.c) void {
    if (!abi.enter(0x080174A0)) return;
    const cmd = rt.r[0];
    const cnt: u16 = mem.readU16(cmd +% 0xE) -% 1;
    mem.writeU16(cmd +% 0xE, cnt);
    const saved_lr = rt.r[14];
    rt.r[0] = @as(u8, @truncate(cnt));
    _ = abi.call(cutscenePaletteShadowQueueAbi, 0x080174B3);
    if (mem.readI16(cmd +% 0xE) == 0) {
        mem.writeU16(cmd +% 0xE, 0);
        mem.writeU32(cmd +% 8, 0);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneCmdPaletteAndOamSyncAbi() callconv(.c) void {
    if (!abi.enter(0x080174C4)) return;
    const cmd = rt.r[0];
    const cnt: u16 = mem.readU16(cmd +% 0xE) +% 1;
    mem.writeU16(cmd +% 0xE, cnt);
    const saved_lr = rt.r[14];
    rt.r[0] = @as(u8, @truncate(cnt));
    _ = abi.call(cutscenePaletteShadowQueueAbi, 0x080174D7);
    if (mem.readU16(cmd +% 0xE) == 0xF) {
        _ = sound.playSfxCall(0x72, 0x080174E3);
        const tbl = mem.readU32(0x080174F8);
        rt.r[0] = mem.readU8(tbl +% 1);
        rt.r[1] = mem.readU8(tbl +% 2);
        _ = abi.call(cutsceneOamAndVramFlushAbi, 0x080174ED);
        mem.writeU32(cmd +% 8, mem.readU32(0x080174FC));
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

fn writeWindowShadowAndReset(val: u16, reg0_addr: u32, reg1_addr: u32, reg2_addr: u32, shadow_addr: u32, comptime ret_addr: u32) void {
    const inv: u16 = @truncate(@as(u32, 0) -% @as(u32, 0x70) -% @as(u32, val));
    mem.writeU16(mem.readU32(reg0_addr), inv);
    mem.writeU16(mem.readU32(reg1_addr), inv);
    mem.writeU16(mem.readU32(reg2_addr), val);
    rt.r[0] = mem.readU32(shadow_addr);
    _ = abi.call(hw.resetWindowAndBlendShadowAbi, ret_addr);
}

pub fn cutsceneWindowBlendResetAbi() callconv(.c) void {
    if (!abi.enter(0x08017638)) return;
    const cmd = rt.r[0];
    const saved_lr = rt.r[14];
    var val: i16 = @bitCast(mem.readU16(cmd +% 0xE) -% 4);
    if (val <= 0) {
        val = 0;
        mem.writeU32(cmd +% 8, 0);
    }
    mem.writeU16(cmd +% 0xE, @bitCast(val));
    writeWindowShadowAndReset(@bitCast(val), 0x08017670, 0x08017674, 0x08017678, 0x0801767C, 0x0801766B);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneWindowHwFlushAbi() callconv(.c) void {
    if (!abi.enter(0x0801786C)) return;
    const cmd = rt.r[0];
    const saved_lr = rt.r[14];
    const val: i16 = @bitCast(mem.readU16(cmd +% 0xE) +% 4);
    mem.writeU16(cmd +% 0xE, @bitCast(val));
    if (val <= 0x2E) {
        writeWindowShadowAndReset(@bitCast(val), 0x080178A8, 0x080178AC, 0x080178B0, 0x080178B4, 0x080178A3);
    } else {
        mem.writeU32(cmd +% 8, 0);
        _ = abi.call(hw.flushHwStateBlockAbi, 0x08017887);
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneWindowCloseAbi() callconv(.c) void {
    if (!abi.enter(0x08017910)) return;
    const cmd = rt.r[0];
    const saved_lr = rt.r[14];
    _ = abi.call(proc.winTextWindowCloseAbi, 0x08017919);
    if (mem.readI16(cmd +% 0xE) == 0 or @as(i16, @bitCast(@as(u16, @truncate(rt.r[0])))) == 0) {
        if (@as(i16, @bitCast(@as(u16, @truncate(rt.r[0])))) == 0) {
            mem.writeU32(cmd +% 8, 0);
        }
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}

fn stepCameraCmdSlot(idx_u16: u16, flag_addr: u32, slots_addr: u32, step_if_eq_a: bool) u32 {
    const flag_val = mem.readU16(mem.readU32(flag_addr));
    if ((flag_val == 0xA) != step_if_eq_a) return 0;
    const idx: i32 = @as(i16, @bitCast(idx_u16));
    const slot_ptr = mem.readU32(slots_addr) +% 4 +% @as(u32, @bitCast(idx * 24));
    mem.writeU32(slot_ptr, mem.readU32(slot_ptr) +% 0x10);
    return 1;
}

pub fn cutsceneCmdSetCameraXAbi() callconv(.c) void {
    if (!abi.enter(0x08017C74)) return;
    rt.r[0] = stepCameraCmdSlot(@truncate(rt.r[0]), 0x08017C9C, 0x08017CA0, true);
    abi.retLr();
}

pub fn cutsceneCmdSetCameraYAbi() callconv(.c) void {
    if (!abi.enter(0x08017CA8)) return;
    rt.r[0] = stepCameraCmdSlot(@truncate(rt.r[0]), 0x08017CD0, 0x08017CD4, false);
    abi.retLr();
}

pub fn cutsceneCmdStepCameraAbi() callconv(.c) void {
    if (!abi.enter(0x08017D18)) return;
    const cmd = rt.r[0];
    if (mem.readU16(mem.readU32(0x08017D44)) == 0xA) {
        const expected = mem.readI16(cmd +% 0x12);
        if (expected < 0 or mem.readU16(mem.readU32(0x08017D48)) == @as(u16, @bitCast(expected))) {
            if (mem.readU16(mem.readU32(0x08017D4C)) == mem.readU8(cmd +% 0x11)) {
                mem.writeU32(cmd +% 8, 0);
            }
        }
    }
    abi.retLr();
}

pub fn cutsceneCmdEntityAnimAbi() callconv(.c) void {
    if (!abi.enter(0x08017D94)) return;
    const cmd = rt.r[0];
    if (mem.readU16(mem.readU32(0x08017DC0)) == 0xA) {
        const saved_lr = rt.r[14];
        rt.r[0] = mem.readU8(cmd +% 0x11);
        _ = abi.call(state.init.stateEntityReadByte1EAbi, 0x08017DA7);
        rt.r[14] = saved_lr;
        if (@as(u16, @truncate(rt.r[0])) != 0 and mem.readU16(mem.readU32(0x08017DC4)) == 1) {
            mem.writeU32(cmd +% 8, 0);
        }
    }
    abi.retLr();
}

pub fn cutsceneActorInitAbi() callconv(.c) void {
    if (!abi.enter(0x08016008)) return;
    const save_buf = mem.readU32(0x08016080);
    const saved_lr = rt.r[14];
    rt.r[0] = 0;
    rt.r[1] = save_buf;
    _ = abi.call(state.init.stateSaveSlotLoadAndVerifyAbi, 0x08016015);
    rt.r[14] = saved_lr;
    if (rt.r[0] != 0) {
        abi.retLr();
        return;
    }

    const dst_base = mem.readU32(0x08016084);
    const meta_ptr = mem.readU32(0x08016088);
    const hdr_dst = mem.readU32(0x0801608C);
    const hdr_src = save_buf +% mem.readU32(0x08016090);
    var i: u32 = 0;
    while (i <= 3) : (i += 1) {
        mem.writeU8(hdr_dst +% i, mem.readU8(hdr_src +% i));
    }

    const words_src = save_buf +% (0xD1 << 2);
    const words_dst = dst_base +% 0x24;
    var w: u32 = 0;
    while (w <= 0x22) : (w += 1) {
        mem.writeU32(words_dst +% (w << 2), mem.readU32(words_src +% (w << 2)));
    }

    mem.writeU8(dst_base +% 0x20, mem.readU8(save_buf +% (0xD0 << 2)));
    mem.writeU8(dst_base +% 0x21, mem.readU8(save_buf +% mem.readU32(0x08016094)));
    mem.writeU32(dst_base +% 0x10, mem.readU32(meta_ptr +% 0));
    mem.writeU32(dst_base +% 0x14, mem.readU32(meta_ptr +% 4));
    mem.writeU8(dst_base +% mem.readU32(0x0801609C), mem.readU8(save_buf +% mem.readU32(0x08016098)));
    abi.retLr();
}

pub fn cutsceneScriptBufferLoadAbi() callconv(.c) void {
    if (!abi.enter(0x08016F68)) return;
    const base = rt.r[0];
    const fill: u16 = 0xBA << 1;
    var row: i16 = 0;
    while (row <= 3) : (row += 1) {
        const row_off: u32 = @bitCast(@as(i32, row) << 6);
        var col: i16 = 0;
        while (col <= 0x16) : (col += 1) {
            const col_off: u32 = @bitCast(@as(i32, col) << 1);
            mem.writeU16(base +% row_off +% col_off, fill);
        }
    }
    abi.retLr();
}

pub fn cutsceneCmdBranchCondAbi() callconv(.c) void {
    if (!abi.enter(0x0801701C)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const slot = mem.readU32(0x0801704C) +% @as(u32, @bitCast(idx * 24));
    const cmd_ptr_addr = slot +% 4;
    const cmd = mem.readU32(cmd_ptr_addr);
    const saved_lr = rt.r[14];
    rt.r[0] = slot;
    rt.r[1] = mem.readU32(cmd +% 4);
    _ = abi.call(math.callViaR1, 0x0801703B);
    rt.r[14] = saved_lr;
    mem.writeU32(cmd_ptr_addr, mem.readU32(cmd_ptr_addr) +% 0x10);
    rt.r[0] = if (mem.readU32(slot) != 0) 1 else 0;
    abi.retLr();
}

pub fn cutsceneCmdBranchTableAbi() callconv(.c) void {
    if (!abi.enter(0x0801728C)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const slots_base = mem.readU32(0x080172DC);
    const slot = slots_base +% @as(u32, @bitCast(idx * 24));
    const cmd_ptr_addr = slot +% 4;
    const cmd = mem.readU32(cmd_ptr_addr);
    if (mem.readU8(mem.readU32(0x080172D8)) != 1) {
        mem.writeU16(mem.readU32(0x080172E0), mem.readU16(cmd +% 8));
        mem.writeU16(slot +% 0xC, @truncate(mem.readU32(cmd +% 0xC)));
    }
    mem.writeU32(cmd_ptr_addr, cmd +% 0x10);
    rt.r[0] = 0;
    abi.retLr();
}

pub fn cutsceneCmdSetPaletteModeAbi() callconv(.c) void {
    if (!abi.enter(0x08017370)) return;
    mem.writeU32(mem.readU32(0x080173B8), 0);
    const slots_base = mem.readU32(0x080173BC);
    const skip_idx: u32 = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))))));
    var i: u32 = 0;
    while (i <= 9) : (i += 1) {
        if (i != skip_idx) {
            mem.writeU32(slots_base +% (i * 24), 0);
        }
    }
    const slot_ptr = slots_base +% 4 +% (skip_idx * 24);
    mem.writeU32(slot_ptr, mem.readU32(slot_ptr) +% 0x10);
    rt.r[0] = 0;
    abi.retLr();
}

pub fn cutsceneCmdSetBlendTargetAbi() callconv(.c) void {
    if (!abi.enter(0x080173C0)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const slots_base = mem.readU32(0x08017428);
    const slot = slots_base +% @as(u32, @bitCast(idx * 24));
    const cmd_ptr_addr = slot +% 4;
    const saved_lr = rt.r[14];
    if (mem.readU8(mem.readU32(0x08017420)) != 1) {
        const cmd = mem.readU32(cmd_ptr_addr);
        const tbl = mem.readU32(0x08017424);
        mem.writeU8(tbl +% 1, @truncate(mem.readU16(cmd +% 8)));
        mem.writeU8(tbl +% 2, @truncate(mem.readU16(cmd +% 0xA)));
        mem.writeU16(slot +% 0xE, 0);
        mem.writeU32(slot +% 8, mem.readU32(0x0801742C));
        _ = sound.playSfxCall(0x73, 0x08017403);
    }
    mem.writeU32(cmd_ptr_addr, mem.readU32(cmd_ptr_addr) +% 0x10);
    rt.r[14] = saved_lr;
    rt.r[0] = 0;
    abi.retLr();
}

pub fn cutscenePaletteShadowQueueAbi() callconv(.c) void {
    if (!abi.enter(0x08017430)) return;
    const step: u32 = @as(u8, @truncate(rt.r[0]));
    const pal_base = mem.readU32(0x0801746C);
    const base_tile: u32 = mem.readU32(0x08017470);
    const blank_tile: u16 = 0xBA << 1;
    var row: u8 = 0;
    while (row <= 5) : (row += 1) {
        var col: u8 = 0;
        while (col <= 5) : (col += 1) {
            const tile: u16 = if (@as(i32, @intCast(col)) + @as(i32, @intCast(step)) <= 5)
                @truncate((@as(u32, col) +% (0xE6 << 1) +% step +% (@as(u32, row) * 6)) +% base_tile)
            else
                blank_tile;
            mem.writeU16(pal_base +% (((@as(u32, row) << 5) +% col) << 1), tile);
        }
    }
    const saved_lr = rt.r[14];
    _ = abi.call(dma.enqueuePaletteShadowCopy, 0x08017497);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneCmdOamRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08017500)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const slots_base = mem.readU32(0x0801755C);
    const cmd_ptr_addr = slots_base +% 4 +% @as(u32, @bitCast(idx * 24));
    const saved_lr = rt.r[14];
    if (mem.readU8(mem.readU32(0x08017554)) != 1) {
        const cmd = mem.readU32(cmd_ptr_addr);
        const tbl = mem.readU32(0x08017558);
        mem.writeU8(tbl +% 1, @truncate(mem.readU16(cmd +% 8)));
        mem.writeU8(tbl +% 2, @truncate(mem.readU16(cmd +% 0xA)));
        rt.r[0] = mem.readU8(tbl +% 1);
        rt.r[1] = mem.readU8(tbl +% 2);
        _ = abi.call(cutsceneOamAndVramFlushAbi, 0x08017537);
    }
    mem.writeU32(cmd_ptr_addr, mem.readU32(cmd_ptr_addr) +% 0x10);
    rt.r[14] = saved_lr;
    rt.r[0] = 0;
    abi.retLr();
}

pub fn cutsceneOamAndVramFlushAbi() callconv(.c) void {
    if (!abi.enter(0x08017560)) return;
    const a: u8 = @truncate(rt.r[0]);
    const b: u8 = @truncate(rt.r[1]);
    const saved_lr = rt.r[14];
    if (a == 0xC) {
        const vram_off = ((mem.readU32(mem.readU32(0x08017588)) & 0xC) >> 2) << 14;
        rt.r[0] = vram_off +% mem.readU32(0x0801758C);
        rt.r[1] = 0x90 << 3;
        _ = abi.call(hw.pushOamSpriteAffineAbi, 0x08017585);
    } else {
        rt.r[0] = a;
        rt.r[1] = b;
        _ = abi.call(co.coSubtableEntryReadAbi, 0x08017597);
        const vram_off = ((mem.readU32(mem.readU32(0x080175C0)) & 0xC) >> 2) << 14;
        rt.r[1] = vram_off +% mem.readU32(0x080175C4);
        _ = dma.copyVramCheckedCall(0x080175A9);
    }
    rt.r[0] = a;
    _ = abi.call(co.coUnitPalettePtrAbi, 0x080175AF);
    rt.r[1] = 0x90 << 1;
    rt.r[2] = 0x20;
    _ = dma.copyPaletteCall(0x080175B9);
    rt.r[14] = saved_lr;
    abi.retLr();
}

pub fn cutsceneCmdVramAndPaletteFlushAbi() callconv(.c) void {
    if (!abi.enter(0x080175C8)) return;
    const a: u8 = @truncate(rt.r[0]);
    const b: u8 = @truncate(rt.r[1]);
    const pal_base = mem.readU32(0x08017630);
    const tile_base = mem.readU32(0x08017634);
    var row: u16 = 0;
    while (row <= 5) : (row += 1) {
        var col: u16 = 0;
        while (col <= 5) : (col += 1) {
            const tile: u16 = @truncate((@as(u32, col) +% (0xE6 << 1) +% (@as(u32, row) * 6)) +% tile_base);
            mem.writeU16(pal_base +% (((@as(u32, row) << 5) +% col) << 1), tile);
        }
    }
    const saved_lr = rt.r[14];
    rt.r[0] = a;
    rt.r[1] = b;
    _ = abi.call(cutsceneOamAndVramFlushAbi, 0x08017621);
    _ = abi.call(dma.enqueuePaletteShadowCopy, 0x08017625);
    rt.r[14] = saved_lr;
    abi.retLr();
}

fn openDialogBoxCommon(
    idx_u16: u16,
    slots_addr: u32,
    flag_addr: u32,
    param_addr: u32,
    tile_addr: u32,
    cb_addr: u32,
    slot_cb_addr: u32,
    arg1: u32,
    comptime ret_reset: u32,
    comptime ret_alloc: u32,
) void {
    const idx: i32 = @as(i16, @bitCast(idx_u16));
    const slots_base = mem.readU32(slots_addr);
    const off: u32 = @bitCast(idx * 24);
    const cmd_ptr_addr = slots_base +% 4 +% off;
    const cmd = mem.readU32(cmd_ptr_addr);
    const saved_lr = rt.r[14];

    rt.r[0] = mem.readU32(cmd +% 4);
    _ = abi.call(proc.winTextBufferResetAbi, ret_reset);

    const flag_ptr = mem.readU32(flag_addr);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        mem.writeU8(flag_ptr, 2);
    }
    if (mem.readU8(flag_ptr) != 1) {
        const saved_sp = rt.r[13];
        rt.r[13] -%= 8;
        const tile_val: u32 = @as(u32, (mem.readU8(mem.readU32(tile_addr)) & 0xF)) << 12;
        mem.writeU32(rt.r[13] +% 0, tile_val);
        mem.writeU32(rt.r[13] +% 4, 0x100);
        rt.r[0] = 7;
        rt.r[1] = arg1;
        rt.r[2] = mem.readU32(param_addr);
        rt.r[3] = mem.readU32(cmd +% 4);
        _ = abi.call(sprite_anim.winOverlayProcAllocAbi, ret_alloc);
        rt.r[13] = saved_sp;
        const proc_ptr = rt.r[0];
        mem.writeU32(proc_ptr +% 0x3C, mem.readU32(cb_addr));
        mem.writeU8(proc_ptr +% 0x38, 1);
        mem.writeU32(slots_base +% 8 +% off, mem.readU32(slot_cb_addr));
    }

    mem.writeU32(cmd_ptr_addr, mem.readU32(cmd_ptr_addr) +% 0x10);
    rt.r[14] = saved_lr;
    rt.r[0] = 0;
}

pub fn cutsceneCmdOpenDialogBoxAAbi() callconv(.c) void {
    if (!abi.enter(0x08017928)) return;
    openDialogBoxCommon(@truncate(rt.r[0]), 0x0801799C, 0x080179A0, 0x080179A4, 0x080179A8, 0x080179AC, 0x080179B0, 1, 0x08017945, 0x08017977);
    abi.retLr();
}

pub fn cutsceneCmdOpenDialogBoxBAbi() callconv(.c) void {
    if (!abi.enter(0x080179B4)) return;
    openDialogBoxCommon(@truncate(rt.r[0]), 0x08017A28, 0x08017A2C, 0x08017A30, 0x08017A34, 0x08017A38, 0x08017A3C, 0xF, 0x080179D1, 0x08017A03);
    abi.retLr();
}

pub fn cutsceneCmdCopyPaletteAbi() callconv(.c) void {
    if (!abi.enter(0x08017BC0)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const cmd_ptr_addr = mem.readU32(0x08017BE4) +% 4 +% @as(u32, @bitCast(idx * 24));
    const cmd = mem.readU32(cmd_ptr_addr);
    const param = mem.readI16(cmd +% 8);
    const pal_idx: u32 = if (param != 0)
        mem.readU8(mem.readU32(mem.readU32(0x08017C2C)) +% @as(u32, @bitCast(@as(i32, param) * 0x68)) +% 0x1A)
    else
        5;

    const saved_lr = rt.r[14];
    rt.r[0] = ((pal_idx -% 1) << 5) +% mem.readU32(0x08017C30);
    rt.r[1] = @as(u32, mem.readU8(mem.readU32(0x08017C34))) << 5;
    rt.r[2] = 0x20;
    _ = dma.copyPaletteCall(0x08017C0D);
    rt.r[14] = saved_lr;

    const cmd_ptr2 = mem.readU32(0x08017C38) +% 4 +% @as(u32, @bitCast(idx * 24));
    mem.writeU32(cmd_ptr2, mem.readU32(cmd_ptr2) +% 0x10);
    rt.r[0] = 1;
    abi.retLr();
}

pub fn cutsceneCmdWaitCameraAbi() callconv(.c) void {
    if (!abi.enter(0x08017CDC)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const slot = mem.readU32(0x08017D0C) +% @as(u32, @bitCast(idx * 24));
    const cmd_ptr_addr = slot +% 4;
    const cmd = mem.readU32(cmd_ptr_addr);
    const saved_lr = rt.r[14];
    rt.r[0] = mem.readU32(cmd +% 0xC);
    rt.r[1] = mem.readU32(cmd +% 4);
    _ = abi.call(math.callViaR1, 0x08017CF9);
    rt.r[14] = saved_lr;
    mem.writeU32(cmd_ptr_addr, mem.readU32(cmd_ptr_addr) +% 0x10);
    rt.r[0] = if (mem.readU32(slot) != 0) 1 else 0;
    abi.retLr();
}

pub fn cutsceneCmdLockAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x08017E54)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const cmd_ptr_addr = mem.readU32(0x08017E90) +% 4 +% @as(u32, @bitCast(idx * 24));
    const cmd = mem.readU32(cmd_ptr_addr);
    const key_mask = mem.readU16(mem.readU32(mem.readU32(0x08017E94)) +% 0xC);
    if ((mem.readU32(cmd +% 0xC) & key_mask) != 0) {
        const saved_lr = rt.r[14];
        rt.r[3] = mem.readU32(cmd +% 4);
        _ = abi.call(math.callViaR3, 0x08017E7D);
        _ = abi.call(cutsceneLockSetAbi, 0x08017E81);
        rt.r[14] = saved_lr;
        mem.writeU32(cmd_ptr_addr, mem.readU32(cmd_ptr_addr) +% 0x10);
    }
    rt.r[0] = 0;
    abi.retLr();
}

pub fn cutsceneCmdEntityFieldWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08017EB8)) return;
    const idx: i32 = @as(i16, @bitCast(@as(u16, @truncate(rt.r[0]))));
    const cmd_ptr_addr = mem.readU32(0x08017EE4) +% 4 +% @as(u32, @bitCast(idx * 24));
    const saved_lr = rt.r[14];
    while (true) {
        const cmd = mem.readU32(cmd_ptr_addr);
        rt.r[0] = mem.readU32(cmd +% 0xC);
        _ = abi.call(math.callViaR0, 0x08017ED3);
        if (@as(u16, @truncate(rt.r[0])) == 0) {
            mem.writeU32(cmd_ptr_addr, mem.readU32(cmd_ptr_addr) +% 0x10);
            rt.r[0] = 1;
            break;
        }
    }
    rt.r[14] = saved_lr;
    abi.retLr();
}
