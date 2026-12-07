//! Lifted Advance Wars battle/menu/entity state helpers (`0x0300_4310`, `0x0201_AB34`, etc.).

const std = @import("std");
const rt = @import("runtime");
const link_mod = @import("../link.zig");
const math = @import("../math.zig");
const menu = @import("../menu.zig");
const save_flash = @import("../save_flash.zig");
const dispatch = @import("../dispatch.zig");
const clusters = @import("../clusters.zig");
const crt = @import("../crt.zig");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const main_loop = @import("../main_loop.zig");
const map = @import("../map.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const cutscene = @import("../cutscene.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const turn = @import("../turn.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

/// Byte offset stride for entries in the battle entity/unit info table at `*[0x0828_2CBC]`.
const shared = @import("shared.zig");
const link = @import("link.zig");
const loop = @import("loop.zig");

/// Set `[0x0300_4280] = 0xFF` and `[0x0300_3580] = u8(r0)` (`0x08018AAC`).
pub fn stateSetScriptModeAndMaskAbi() callconv(.c) void {
    if (!abi.enter(0x08018AAC)) return;
    abi.fetches(8);
    const guard_addr = abi.read32(0x08018AB8);
    const sel_addr = abi.read32(0x08018ABC);
    abi.write8(guard_addr, 0xFF);
    abi.write8(sel_addr, @truncate(rt.r[0]));
    rt.r[2] = guard_addr;
    abi.setRegNz(&rt.r[1], 0xFF);
    rt.r[1] = sel_addr;
    abi.retLr();
}

/// Clear `[0x0300_4310 + 0x06] = 0` (`0x08018C60`).
pub fn stateClearBattleUiField6Abi() callconv(.c) void {
    if (!abi.enter(0x08018C60)) return;
    shared.writeBattleUiField6(0x08018C68, 0);
}

/// Set `[0x0300_4310 + 0x06] = 1` (`0x08018C6C`).
pub fn stateSetBattleUiField6Abi() callconv(.c) void {
    if (!abi.enter(0x08018C6C)) return;
    shared.writeBattleUiField6(0x08018C74, 1);
}

/// Clear `[0x0300_31F8] = 0` (`0x08018C9C`).
pub fn stateClearScriptGlobalWordAbi() callconv(.c) void {
    if (!abi.enter(0x08018C9C)) return;
    abi.fetches(6);
    const dst = abi.read32(0x08018CA4);
    abi.write32(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Constant false/zero predicate returning `0` (`0x08019248`).
pub fn stateConstFalsePredicateAbi() callconv(.c) void {
    if (!abi.enter(0x08019248)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Point `[0x0300_31FC]` at `0x0300_3240` (`0x08019A0C`).
pub fn statePointWorkPtrToBuf3240Abi() callconv(.c) void {
    if (!abi.enter(0x08019A0C)) return;
    abi.fetches(6);
    const dst = abi.read32(0x08019A14);
    const val = abi.read32(0x08019A18);
    abi.write32(dst, val);
    rt.r[1] = dst;
    rt.r[0] = val;
    abi.retLr();
}

/// Read byte `+0x25` of entity slot `u8(r0)` (`*(0x0828_2CBC)`) (`0x0801C108`).
pub fn stateEntityReadByte25Abi() callconv(.c) void {
    if (!abi.enter(0x0801C108)) return;
    abi.fetches(12);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const table_base = abi.read32(abi.read32(0x0801C11C));
    rt.r[2] = table_base;
    rt.r[1] = shared.entity_stride;
    rt.r[0] = abi.read8(shared.entityFieldAddr(table_base, slot_idx, 0x25));
    abi.retLr();
}

/// Clear bit 0 of `[r0 + 0x01]` byte (`0x0801C34C`).
pub fn stateClearBit0AtByte1Abi() callconv(.c) void {
    if (!abi.enter(0x0801C34C)) return;
    abi.fetches(7);
    const prev = abi.read8(rt.r[0] +% 1);
    const cleared: u32 = prev & 0xFE;
    abi.write8(rt.r[0] +% 1, @truncate(cleared));
    rt.r[2] = prev;
    abi.setRegNz(&rt.r[1], cleared);
    abi.retLr();
}

/// State helper no-op preserving registers (`0x0801C358`).
pub fn stateNoopPreserveRegsAbi() callconv(.c) void {
    if (!abi.enter(0x0801C358)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Increment `[0x0300_4310 + 0x02]` by `1` (`0x08022888`).
pub fn stateIncrBattleUiCounter1Abi() callconv(.c) void {
    if (!abi.enter(0x08022888)) return;
    shared.addBattleUiCounter(0x08022894, 1);
}

/// Increment `[0x0300_4310 + 0x02]` by `5` (`0x080228DC`).
pub fn stateIncrBattleUiCounter5Abi() callconv(.c) void {
    if (!abi.enter(0x080228DC)) return;
    shared.addBattleUiCounter(0x080228E8, 5);
}

/// Add table `[0x0828_9DB8][state.0x3E]` to `state.0x02` (`0x080228EC`).
pub fn stateAddBattleUiCounterTableAAbi() callconv(.c) void {
    if (!abi.enter(0x080228EC)) return;
    shared.addBattleUiCounterFromTable(0x08022904, 0x08022908);
}

/// Add table `[0x0828_9DBD][state.0x3E]` to `state.0x02` (`0x0802290C`).
pub fn stateAddBattleUiCounterTableBAbi() callconv(.c) void {
    if (!abi.enter(0x0802290C)) return;
    shared.addBattleUiCounterFromTable(0x08022924, 0x08022928);
}

/// Initialize default 4-entry player order `[0, 1, 2, 3]` at `0x0300_4310 + 0x43..0x46` (`0x08024EC4`).
pub fn stateInitDefaultPlayerOrderAbi() callconv(.c) void {
    if (!abi.enter(0x08024EC4)) return;
    abi.fetches(17);
    const base = abi.read32(0x08024EE4);
    var p = base +% 0x43;
    abi.write8(p, 0);
    p +%= 1;
    abi.write8(p, 1);
    p +%= 1;
    abi.write8(p, 2);
    p +%= 1;
    abi.write8(p, 3);
    rt.r[2] = base;
    rt.r[1] = p;
    abi.setRegNz(&rt.r[0], 3);
    abi.retLr();
}

/// Mark byte `+0x2D = 1` on entity slot `u8(r0)` (`*(0x0828_2CBC)`) (`0x0802C540`).
pub fn stateEntityMarkByte2DAbi() callconv(.c) void {
    if (!abi.enter(0x0802C540)) return;
    abi.fetches(13);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const table_base = abi.read32(abi.read32(0x0802C558));
    const dst = shared.entityFieldAddr(table_base, slot_idx, 0x2D);
    abi.write8(dst, 1);
    rt.r[2] = table_base;
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], 1);
    abi.retLr();
}

/// Clear `[0x0300_43C8] = 0` (`u16`) (`0x08035240`).
pub fn stateClearTurnSubCounterAAbi() callconv(.c) void {
    if (!abi.enter(0x08035240)) return;
    abi.fetches(6);
    const dst = abi.read32(0x08035248);
    abi.write16(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Set `[0x0300_3200] = 1` (`0x080369F8`).
pub fn stateWritePoolCmdOneAAbi() callconv(.c) void {
    if (!abi.enter(0x080369F8)) return;
    shared.writeWordOneAtPool(0x08036A00);
}

/// Set `[0x0300_3200] = 1` (`0x08036A04`).
pub fn stateWritePoolCmdOneBAbi() callconv(.c) void {
    if (!abi.enter(0x08036A04)) return;
    shared.writeWordOneAtPool(0x08036A0C);
}

/// Set `[0x0300_3200] = 1` (`0x08036A84`).
pub fn stateWritePoolCmdOneCAbi() callconv(.c) void {
    if (!abi.enter(0x08036A84)) return;
    shared.writeWordOneAtPool(0x08036A8C);
}

/// Set `[0x0300_3200] = 1` (`0x08036A90`).
pub fn stateWritePoolCmdOneDAbi() callconv(.c) void {
    if (!abi.enter(0x08036A90)) return;
    shared.writeWordOneAtPool(0x08036A98);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x0C` (`0x0803798C`).
pub fn stateSetBattleUiSubmode0C_AAbi() callconv(.c) void {
    if (!abi.enter(0x0803798C)) return;
    shared.writeByteAtPoolPtr(7, 0x08037998, 0x31, 0x0C);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x0F` (`0x08037ADC`).
pub fn stateSetBattleUiSubmode0F_AAbi() callconv(.c) void {
    if (!abi.enter(0x08037ADC)) return;
    shared.writeByteAtPoolPtr(7, 0x08037AE8, 0x31, 0x0F);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x10` (`0x08037BB8`).
pub fn stateSetBattleUiSubmode10Abi() callconv(.c) void {
    if (!abi.enter(0x08037BB8)) return;
    shared.writeByteAtPoolPtr(7, 0x08037BC4, 0x31, 0x10);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x0C` (`0x08037BE8`).
pub fn stateSetBattleUiSubmode0C_BAbi() callconv(.c) void {
    if (!abi.enter(0x08037BE8)) return;
    shared.writeByteAtPoolPtr(7, 0x08037BF4, 0x31, 0x0C);
}

/// Set battle UI submode `[0x0300_4310 + 0x31] = 0x0F` (`0x08037C98`).
pub fn stateSetBattleUiSubmode0F_BAbi() callconv(.c) void {
    if (!abi.enter(0x08037C98)) return;
    shared.writeByteAtPoolPtr(7, 0x08037CA4, 0x31, 0x0F);
}

/// Set battle UI byte `[0x0300_4310 + 0x2D] = 0x02` (`0x08038000`).
pub fn stateSetBattleUiByte2DTwoAbi() callconv(.c) void {
    if (!abi.enter(0x08038000)) return;
    shared.writeByteAtPoolPtr(7, 0x0803800C, 0x2D, 0x02);
}

/// Clear `[0x0300_47E4] = 0` (`u16` frame gate flags) (`0x080385B0`).
pub fn stateClearFrameGateFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x080385B0)) return;
    abi.fetches(6);
    mem.writeU16(types.addr.frame_gate_flags, 0);
    rt.r[1] = types.addr.frame_gate_flags;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Install main loop & VBlank callbacks (`0x080383A1`, `0x080383F9`) and initialize frame state (`0x080386B4`).
pub fn stateInstallMainLoopAndVBlankAbi() callconv(.c) void {
    if (!abi.enter(0x080386B4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(loop.resetEngineAndEnterTitle, 0x080386BB)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080386D0);
    if (!abi.call(loop.setVBlankCallback, 0x080386C1)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080386D4);
    if (!abi.call(stateSetActiveSceneCallbackAbi, 0x080386C7)) return;
    abi.fetches(4);
    if (!abi.call(battle.scene_anim.sceneAudioStepClusterAbi, 0x080386CB)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Snapshot `[0x0300_36AC]` (`u16`) into `[r0 + 0x1E]` and set `[r0 + 0x20] = 1` (`0x0803FD78`).
pub fn stateSnapshotCursorAndMarkAbi() callconv(.c) void {
    if (!abi.enter(0x0803FD78)) return;
    abi.fetches(8);
    const val = abi.read16(abi.read32(0x0803FD84));
    abi.write16(rt.r[0] +% 0x1E, val);
    abi.write16(rt.r[0] +% 0x20, 1);
    abi.setRegNz(&rt.r[1], 1);
    abi.retLr();
}

/// Sync `[0x0300_4310 + 0x3E]` byte from `[0x0201_FD1D]` (`0x0801BDF0`).
pub fn stateSyncUiCursorToByte3EAbi() callconv(.c) void {
    if (!abi.enter(0x0801BDF0)) return;
    abi.fetches(8);
    const base = abi.read32(0x0801BDFC);
    const val = abi.read8(abi.read32(0x0801BE00));
    const dst = base +% 0x3E;
    abi.write8(dst, val);
    rt.r[0] = dst;
    rt.r[1] = val;
    abi.retLr();
}

/// Read byte `+0x1E` of entity slot `u8(r0)` (`*(0x0828_2CBC)`) (`0x0801BFD0`).
pub fn stateEntityReadByte1EAbi() callconv(.c) void {
    if (!abi.enter(0x0801BFD0)) return;
    abi.fetches(11);
    const slot_idx: u8 = @truncate(rt.r[0]);
    const table_base = abi.read32(abi.read32(0x0801BFE4));
    rt.r[2] = table_base;
    rt.r[1] = shared.entity_stride;
    rt.r[0] = abi.read8(shared.entityFieldAddr(table_base, slot_idx, 0x1E));
    abi.retLr();
}

fn returnConstOne() void {
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Constant predicate returning `1` (`0x0801C1C4`).
pub fn stateConstTruePredicateAAbi() callconv(.c) void {
    if (!abi.enter(0x0801C1C4)) return;
    returnConstOne();
}

/// Constant predicate returning `1` (`0x0801C1C8`).
pub fn stateConstTruePredicateBAbi() callconv(.c) void {
    if (!abi.enter(0x0801C1C8)) return;
    returnConstOne();
}

/// Set `[0x0300_0D8C] = 0x0801_CD01` callback pointer (`0x0801CCF0`).
pub fn stateSetMainCallbackPtrAbi() callconv(.c) void {
    if (!abi.enter(0x0801CCF0)) return;
    abi.fetches(6);
    const dst = abi.read32(0x0801CCF8);
    const cb = abi.read32(0x0801CCFC);
    abi.write32(dst, cb);
    rt.r[1] = dst;
    rt.r[0] = cb;
    abi.retLr();
}

/// Clear `[0x0300_4310 + 0x32] = 0` (`0x08034C64`).
pub fn stateClearBattleUiByte32Abi() callconv(.c) void {
    if (!abi.enter(0x08034C64)) return;
    shared.writeByteAtPoolPtr(7, 0x08034C70, 0x32, 0);
}

/// Set turn phase `[0x0300_357C] = 0x0F` (`u16`) (`0x080351BC`).
pub fn stateSetTurnPhase0FAbi() callconv(.c) void {
    if (!abi.enter(0x080351BC)) return;
    abi.fetches(6);
    const dst = abi.read32(0x080351C4);
    abi.write16(dst, 0xF);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0xF);
    abi.retLr();
}

fn incU16AtPool(comptime pool_ref: u32) void {
    abi.fetches(7);
    const dst = abi.read32(pool_ref);
    const next: u32 = @as(u32, abi.read16(dst)) +% 1;
    abi.write16(dst, @truncate(next));
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], next);
    abi.retLr();
}

/// Increment `[0x0300_43C8]` (`u16`) (`0x08035220`).
pub fn stateIncrTurnSubCounterAAbi() callconv(.c) void {
    if (!abi.enter(0x08035220)) return;
    incU16AtPool(0x0803522C);
}

/// Increment `[0x0300_4474]` (`u16`) (`0x0803524C`).
pub fn stateIncrTurnSubCounterBAbi() callconv(.c) void {
    if (!abi.enter(0x0803524C)) return;
    incU16AtPool(0x08035258);
}

/// Set `[0x0300_4310 + 0x2D] = 1` (`0x08035804`).
pub fn stateSetBattleUiByte2DOneAbi() callconv(.c) void {
    if (!abi.enter(0x08035804)) return;
    shared.writeByteAtPoolPtr(7, 0x08035810, 0x2D, 1);
}

/// No-op state callback (`0x0803626C`).
pub fn stateNoopCallbackAAbi() callconv(.c) void {
    if (!abi.enter(0x0803626C)) return;
    abi.fetches(3);
    abi.retLr();
}

/// No-op state callback (`0x08036270`).
pub fn stateNoopCallbackBAbi() callconv(.c) void {
    if (!abi.enter(0x08036270)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Set `[0x0300_3200] = 1` (`0x08036AE4`).
pub fn stateWritePoolCmdOneEAbi() callconv(.c) void {
    if (!abi.enter(0x08036AE4)) return;
    shared.writeWordOneAtPool(0x08036AEC);
}

/// Set `[0x0300_3200] = 1` (`0x08036B38`).
pub fn stateWritePoolCmdOneFAbi() callconv(.c) void {
    if (!abi.enter(0x08036B38)) return;
    shared.writeWordOneAtPool(0x08036B40);
}

/// Set `[0x0300_3200] = 1` (`0x08036E44`).
pub fn stateWritePoolCmdOneGAbi() callconv(.c) void {
    if (!abi.enter(0x08036E44)) return;
    shared.writeWordOneAtPool(0x08036E4C);
}

/// Set `[0x0300_3200] = 1` (`0x08037048`).
pub fn stateWritePoolCmdOneHAbi() callconv(.c) void {
    if (!abi.enter(0x08037048)) return;
    shared.writeWordOneAtPool(0x08037050);
}

/// Set `[0x0300_3200] = 1` (`0x080370A4`).
pub fn stateWritePoolCmdOneIAbi() callconv(.c) void {
    if (!abi.enter(0x080370A4)) return;
    shared.writeWordOneAtPool(0x080370AC);
}

/// Set `[0x0300_3200] = 1` (`0x08037124`).
pub fn stateWritePoolCmdOneJAbi() callconv(.c) void {
    if (!abi.enter(0x08037124)) return;
    shared.writeWordOneAtPool(0x0803712C);
}

/// Set `[0x0300_3200] = 1` (`0x08037218`).
pub fn stateWritePoolCmdOneKAbi() callconv(.c) void {
    if (!abi.enter(0x08037218)) return;
    shared.writeWordOneAtPool(0x08037220);
}

/// Set `[0x0300_3200] = 1` (`0x08037248`).
pub fn stateWritePoolCmdOneLAbi() callconv(.c) void {
    if (!abi.enter(0x08037248)) return;
    shared.writeWordOneAtPool(0x08037250);
}

/// Set `[0x0300_3200] = 1` (`0x08037398`).
pub fn stateWritePoolCmdOneMAbi() callconv(.c) void {
    if (!abi.enter(0x08037398)) return;
    shared.writeWordOneAtPool(0x080373A0);
}

/// Set `[0x0300_3200] = 1` (`0x080373C8`).
pub fn stateWritePoolCmdOneNAbi() callconv(.c) void {
    if (!abi.enter(0x080373C8)) return;
    shared.writeWordOneAtPool(0x080373D0);
}

/// Set `[0x0300_3200] = 1` (`0x0803741C`).
pub fn stateWritePoolCmdOneOAbi() callconv(.c) void {
    if (!abi.enter(0x0803741C)) return;
    shared.writeWordOneAtPool(0x08037424);
}

/// Set `[0x0300_3200] = 1` (`0x08037548`).
pub fn stateWritePoolCmdOnePAbi() callconv(.c) void {
    if (!abi.enter(0x08037548)) return;
    shared.writeWordOneAtPool(0x08037550);
}

/// Set `[0x0300_3200] = 1` (`0x08037578`).
pub fn stateWritePoolCmdOneQAbi() callconv(.c) void {
    if (!abi.enter(0x08037578)) return;
    shared.writeWordOneAtPool(0x08037580);
}

/// Zero 10 command words (`0x28` bytes) at `0x0300_3200` (`0x08037F98`).
pub fn stateZeroPoolCmdWordsAbi() callconv(.c) void {
    if (!abi.enter(0x08037F98)) return;
    abi.fetches(15);
    const base = abi.read32(0x08037FB4);
    var i: u32 = 0;
    while (i < 10) : (i += 1) {
        abi.write32(base +% (i << 2), 0);
    }
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Set `[0x0300_4310 + 0x0D] = 1` (`0x08037FB8`).
pub fn stateSetBattleUiByte0DOneAbi() callconv(.c) void {
    if (!abi.enter(0x08037FB8)) return;
    abi.fetches(6);
    const base = abi.read32(0x08037FC0);
    abi.write8(base +% 0xD, 1);
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

fn writeBattleUiField7(comptime pool_ref: u32, comptime val: u8) void {
    abi.fetches(6);
    const base = abi.read32(pool_ref);
    abi.write8(base +% 7, val);
    rt.r[1] = base;
    abi.setRegNz(&rt.r[0], val);
    abi.retLr();
}

/// Set `[0x0300_4310 + 0x07] = 1` (`0x08038010`).
pub fn stateSetBattleUiByte07OneAbi() callconv(.c) void {
    if (!abi.enter(0x08038010)) return;
    writeBattleUiField7(0x08038018, 1);
}

/// Clear `[0x0300_4310 + 0x07] = 0` (`0x0803801C`).
pub fn stateClearBattleUiByte07Abi() callconv(.c) void {
    if (!abi.enter(0x0803801C)) return;
    writeBattleUiField7(0x08038024, 0);
}

/// Set active scene callback `[0x0300_4478] = r0` (`0x08038260`).
pub fn stateSetActiveSceneCallbackAbi() callconv(.c) void {
    if (!abi.enter(0x08038260)) return;
    abi.fetches(5);
    const dst = abi.read32(0x08038268);
    abi.write32(dst, rt.r[0]);
    rt.r[1] = dst;
    abi.retLr();
}

/// Clear UI scroll halfword `[0x0300_47E4] = 0` (`0x080385BC`).
pub fn stateClearUiScrollHalfwordAbi() callconv(.c) void {
    if (!abi.enter(0x080385BC)) return;
    abi.fetches(6);
    const dst = abi.read32(0x080385C4);
    abi.write16(dst, 0);
    rt.r[1] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// No-op state callback (`0x0803A2E0`).
pub fn stateNoopCallbackCAbi() callconv(.c) void {
    if (!abi.enter(0x0803A2E0)) return;
    abi.fetches(3);
    abi.retLr();
}

/// Clear `[0x0300_1D44] = 0` and call `0x08035230` (`0x08018CB4`).
pub fn stateClearLockAndDecrementRefAbi() callconv(.c) void {
    if (!abi.enter(0x08018CB4)) return;
    abi.fetches(8);
    abi.pushLr();
    abi.write32(abi.read32(0x08018CC4), 0);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(turn.phase_ui.turnDecrementRefLockAbi, 0x08018CC1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Read signed byte at flag/slot `i8(r0)` resolved via `0x08015DD4` (`0x08015E10`).
pub fn stateReadPoolSlotByteAbi() callconv(.c) void {
    if (!abi.enter(0x08015E10)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    if (!abi.call(sprite_anim.spritePoolClearSlotAbi, 0x08015E1B)) return;
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], @bitCast(abi.signExtend8(abi.read8(rt.r[0]))));
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Write byte `u8(r1)` to flag/slot `i8(r0)` resolved via `0x08015DD4` (`0x08015E24`).
pub fn stateWritePoolSlotByteAbi() callconv(.c) void {
    if (!abi.enter(0x08015E24)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[1] & 0xFF;
    rt.r[0] = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    if (!abi.call(sprite_anim.spritePoolClearSlotAbi, 0x08015E35)) return;

    abi.fetches(6);
    abi.write8(rt.r[0], @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn `0x08016930` proc storing `u16(r0)` at `+0x1E` (`0x08016918`).
pub fn stateSpawnCutsceneFlagProcAbi() callconv(.c) void {
    if (!abi.enter(0x08016918)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0] & 0xFFFF;
    rt.r[0] = abi.read32(0x08016930);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x08016929)) return;

    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Trigger transition via `0x08010C70` with `(0x08016F64, 0, 0, 0x1E, stack: 6, 0x174)` (`0x08016F44`).
pub fn stateTriggerTileRectTransitionAbi() callconv(.c) void {
    if (!abi.enter(0x08016F44)) return;
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 8;
    rt.r[0] = abi.read32(0x08016F64);
    abi.write32(rt.r[13], 6);
    abi.write32(rt.r[13] +% 4, 0xBA << 1);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0x1E);
    if (!hw.fillTileRectCall(0x08016F5F)) return;
    abi.fetches(5);
    rt.r[13] +%= 8;
    abi.popReturn();
}

fn setBattleSubmodeAfter19608(comptime mode: u8, comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, ret_addr)) return;
    abi.fetches(8);
    abi.write8(abi.read32(abi.read32(ptr_ref)), mode);
    abi.popReturn();
}

/// Switch active script table to `0x0803E23C` and dispatch `0x0803E170` with `0x0803E240` (`0x0803E224`).
pub fn stateSwitchScriptTableAndCallAbi() callconv(.c) void {
    if (!abi.enter(0x0803E224)) return;
    abi.fetches(9);
    abi.pushLr();
    const val = abi.read32(0x0803E23C);
    abi.write32(abi.read32(0x0803E238), val);
    rt.r[0] = val;
    rt.r[1] = abi.read32(0x0803E240);
    if (!abi.call(campaign.world_map.campaignSaveCallbackInvokeR0Abi, 0x0803E233)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset battle/UI state block `0x0803E438` preserving field `+0x0C` across `0x08034C74` (`0x0803E400`).
pub fn stateResetUiBlockPreserve0CAbi() callconv(.c) void {
    if (!abi.enter(0x0803E400)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[5] = abi.read32(0x0803E438);
    rt.r[4] = abi.read8(rt.r[5] +% 0xC);
    if (!abi.call(turn.phase_ui.turnEnterPhaseAndSyncUiAbi, 0x0803E40B)) return;

    abi.fetches(25);
    abi.write8(rt.r[5] +% 0xC, @truncate(rt.r[4]));
    rt.r[2] = 0;
    inline for ([_]u32{ 0x39, 0x3A, 0x3B, 0x3C, 0x2C }) |off| {
        abi.write8(rt.r[5] +% off, 0);
    }
    rt.r[1] = 1;
    inline for ([_]u32{ 0xD, 0x7, 0x8, 0x2D, 0x0 }) |off| {
        abi.write8(rt.r[5] +% off, 1);
    }
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Refresh HUD via `0x08019608` and enter phase `2` (`0x0803E43C`).
pub fn stateRefreshHudEnterPhase2Abi() callconv(.c) void {
    if (!abi.enter(0x0803E43C)) return;
    setBattleSubmodeAfter19608(2, 0x0803E450, 0x0803E443);
}

/// Refresh HUD via `0x08019608` and enter phase `3` (`0x0803E454`).
pub fn stateRefreshHudEnterPhase3Abi() callconv(.c) void {
    if (!abi.enter(0x0803E454)) return;
    setBattleSubmodeAfter19608(3, 0x0803E468, 0x0803E45B);
}

/// Refresh HUD via `0x08019608` and enter phase `4` (`0x0803E46C`).
pub fn stateRefreshHudEnterPhase4Abi() callconv(.c) void {
    if (!abi.enter(0x0803E46C)) return;
    setBattleSubmodeAfter19608(4, 0x0803E480, 0x0803E473);
}

/// Run turn/AI step helper `0x080247DC` (`0x0803E5DC`).
pub fn stateRunTurnAiFillSlotsAbi() callconv(.c) void {
    if (!abi.enter(0x0803E5DC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.actions.fillEmptyArmySlotsWithRandomAiCos, 0x0803E5E3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Resolve message block `0x0803FCDC` via `0x08018400` and copy `u8(arg->+0x1E)` into `+0x10` (`0x0803FCC8`).
pub fn stateResolveMsgAndCopyByte1EAbi() callconv(.c) void {
    if (!abi.enter(0x0803FCC8)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x0803FCDC);
    if (!abi.call(stateLookupTextResourceAbi, 0x0803FCD3)) return;

    abi.fetches(7);
    abi.write8(rt.r[0] +% 0x10, @truncate(abi.read16(rt.r[4] +% 0x1E)));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear/flush campaign state helper `0x0800FC58` (`0x0803FCE0`).
pub fn stateFlushPaletteShadowWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0803FCE0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x0803FCE7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear/reset state structure `0x0804B43C` via `0x0800FC74` (`0x0804B430`).
pub fn stateResetStructVBlankHookAbi() callconv(.c) void {
    if (!abi.enter(0x0804B430)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0804B43C);
    if (!abi.call(hw.setVBlankHookAbi, 0x0804B439)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear/reset state structure `0x08042DD0` via `0x0800FC74` (`0x08042DC4`).
pub fn stateResetStructAndSpawnMenuAbi() callconv(.c) void {
    if (!abi.enter(0x08042DC4)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08042DD0);
    if (!abi.call(hw.setVBlankHookAbi, 0x08042DCD)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn popReturnR1State() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

fn setModeByteOpen19608AndSpawn(
    comptime mode_val: u8,
    comptime flag_ref: u32,
    comptime proc_ref: u32,
    comptime call_39a0c: bool,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(8);
    abi.pushLr();
    const dst = abi.read32(flag_ref);
    abi.write8(dst +% 1, mode_val);
    rt.r[0] = dst;
    abi.setRegNz(&rt.r[1], mode_val);
    if (!abi.call(proc.procScriptDispatchHandleAbi, r0)) return;
    if (call_39a0c) {
        abi.fetches(4);
        if (!abi.call(stateTeardownBg3AndSpawnSubmenuAbi, r1)) return;
    }
    abi.fetches(6);
    rt.r[0] = abi.read32(proc_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnChildAbi, if (call_39a0c) r2 else r1)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn close19608ThenVoid(comptime target_fn: fn () callconv(.c) void, comptime r0: u32, comptime r1: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, r0)) return;
    abi.fetches(4);
    if (!abi.call(target_fn, r1)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Bind CO portrait slots for active pair (`+0xED`, `+0x155`) via `0x08018984` (`0x08037ED0`).
pub fn stateBindCoPortraitsActivePairAbi() callconv(.c) void {
    if (!abi.enter(0x08037ED0)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st_slot = abi.read32(0x08037F08);
    rt.r[4] = st_slot;
    const t0 = abi.read32(0x08037F04);
    const id0 = abi.read8(abi.read32(st_slot) +% 0xD0 +% 0x1D);
    rt.r[0] = abi.read32(t0 +% (id0 << 2));
    if (!abi.call(stateCreateCoPairAndRefreshAbi, 0x08037EE7)) return;

    abi.fetches(13);
    const t1 = abi.read32(0x08037F0C);
    const id1 = abi.read8(abi.read32(st_slot) +% (0x9C << 1) +% 0x1D);
    rt.r[0] = abi.read32(t1 +% (id1 << 2));
    if (!abi.call(stateCreateCoPairAndRefreshAbi, 0x08037EFD)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Sync battle transition states via `0x08024D58` and `0x08024EB8` (`0x08037F58`).
pub fn stateSyncBattleTransitionPairAbi() callconv(.c) void {
    if (!abi.enter(0x08037F58)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(turn.cycle.advanceActiveArmyAndDay, 0x08037F5F)) return;
    abi.fetches(4);
    if (!abi.call(battle.scene_ui.battleBeginArmyTurnForwardAbi, 0x08037F63)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Update phase cursor via `0x08034CC0` and redraw map HUD via `0x08020D6C` (`0x080381B4`).
pub fn stateUpdatePhaseCursorAndHudAbi() callconv(.c) void {
    if (!abi.enter(0x080381B4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(turn.phase_ui.turnTeardownTacticalSubPanelsAbi, 0x080381BB)) return;
    abi.fetches(4);
    if (!abi.call(map.overlay.mapInitBattleGraphicsAndCursorAbi, 0x080381BF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Initialize battle submenu windows (`0x0800FC58`, `0x0803826C`, `0x08038260`) (`0x08038240`).
pub fn stateInitBattleSubmenuWindowsAbi() callconv(.c) void {
    if (!abi.enter(0x08038240)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x08038247)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08038258);
    if (!abi.call(loop.setVBlankCallback, 0x0803824D)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0803825C);
    if (!abi.call(stateSetActiveSceneCallbackAbi, 0x08038253)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset and configure secondary menu buffers via `0x0803826C`, `0x08038260`, and `0x080385B0` (`0x08038674`).
pub fn stateResetSecondaryMenuBuffersAbi() callconv(.c) void {
    if (!abi.enter(0x08038674)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803868C);
    if (!abi.call(loop.setVBlankCallback, 0x0803867D)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08038690);
    if (!abi.call(stateSetActiveSceneCallbackAbi, 0x08038683)) return;
    abi.fetches(4);
    if (!abi.call(stateClearFrameGateFlagsAbi, 0x08038687)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Tear down stats screen (`0x080385CC`, `0x0801B8D4(0)`) and spawn proc `[0x08038860]` (`0x08038848`).
pub fn stateTeardownStatsAndSpawnProcAbi() callconv(.c) void {
    if (!abi.enter(0x08038848)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(loop.resetEngineAndEnterTitle, 0x0803884F)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!unit.records.lookupUnitRecordCall(0x08038855)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x08038860);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x0803885D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Enter map/status submenu mode `0` (`0x0803892C`).
pub fn stateEnterStatusSubmenuMode0Abi() callconv(.c) void {
    if (!abi.enter(0x0803892C)) return;
    setModeByteOpen19608AndSpawn(0, 0x08038948, 0x0803894C, true, 0x08038939, 0x0803893D, 0x08038945);
}

/// Enter map/status submenu mode `1` (`0x08038950`).
pub fn stateEnterStatusSubmenuMode1Abi() callconv(.c) void {
    if (!abi.enter(0x08038950)) return;
    setModeByteOpen19608AndSpawn(1, 0x0803896C, 0x08038970, true, 0x0803895D, 0x08038961, 0x08038969);
}

/// Enter map/status submenu mode `2` (`0x08038974`).
pub fn stateEnterStatusSubmenuMode2Abi() callconv(.c) void {
    if (!abi.enter(0x08038974)) return;
    setModeByteOpen19608AndSpawn(2, 0x08038990, 0x08038994, true, 0x08038981, 0x08038985, 0x0803898D);
}

/// Enter map/status submenu mode `3` (`0x08038998`).
pub fn stateEnterStatusSubmenuMode3Abi() callconv(.c) void {
    if (!abi.enter(0x08038998)) return;
    setModeByteOpen19608AndSpawn(3, 0x080389B4, 0x080389B8, true, 0x080389A5, 0x080389A9, 0x080389B1);
}

/// Close overlay `0x08019608`, query slot `0x08015E3C`, and activate `0x08016918` (`0x080389BC`).
pub fn stateCloseOverlayAndActivateFlagAbi() callconv(.c) void {
    if (!abi.enter(0x080389BC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x080389C3)) return;
    abi.fetches(6);
    rt.r[0] = abi.read8(abi.read32(0x080389D8) +% 1);
    if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x080389CB)) return;
    abi.fetches(7);
    const val: u16 = @bitCast(@as(i16, @as(i8, @bitCast(@as(u8, @truncate(rt.r[0]))))));
    abi.setRegNz(&rt.r[0], val);
    if (!abi.call(stateSpawnCutsceneFlagProcAbi, 0x080389D5)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Close overlay `0x08019608` and enter screen `0x0804DA34` (`0x080389E8`).
pub fn stateCloseOverlayEnterScreenAAbi() callconv(.c) void {
    if (!abi.enter(0x080389E8)) return;
    close19608ThenVoid(ui.screens.uiSpawnProc4DA44Abi, 0x080389EF, 0x080389F3);
}

/// Close overlay `0x08019608` and enter screen `0x08045074` (`0x080389F8`).
pub fn stateCloseOverlayEnterScreenBAbi() callconv(.c) void {
    if (!abi.enter(0x080389F8)) return;
    close19608ThenVoid(ui.screens.uiSpawnProc45084Abi, 0x080389FF, 0x08038A03);
}

/// Enter map/status submenu mode `5` (`0x08038A08`).
pub fn stateEnterStatusSubmenuMode5Abi() callconv(.c) void {
    if (!abi.enter(0x08038A08)) return;
    setModeByteOpen19608AndSpawn(5, 0x08038A20, 0x08038A24, false, 0x08038A15, 0x08038A1D, 0);
}

/// Close overlay `0x08019608` and enter screen `0x080347A8` (`0x08038A28`).
pub fn stateCloseOverlayEnterScreenCAbi() callconv(.c) void {
    if (!abi.enter(0x08038A28)) return;
    close19608ThenVoid(ui.screens.uiSpawnOverlayProc347B8Abi, 0x08038A2F, 0x08038A33);
}

/// Close overlay `0x08019608` and notify `0x08027FA0(1)` (`0x08038A38`).
pub fn stateCloseOverlayNotifyUnitMenuAbi() callconv(.c) void {
    if (!abi.enter(0x08038A38)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08038A3F)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(unit.overlay.unitActionMenuProcSpawnAbi, 0x08038A45)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Set bits `0x05` on `[0x08038A6C]+1`, refresh `0x080204B4`, `0x0801269C(0)`, and `0x080199A0(0)` (`0x08038A48`).
pub fn stateRefreshMapMarkersAndTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08038A48)) return;
    abi.fetches(12);
    abi.pushLr();
    const ptr = abi.read32(0x08038A6C);
    const old_v = abi.read8(ptr +% 1);
    abi.write8(ptr +% 1, old_v | 5);
    rt.r[0] = ptr;
    rt.r[2] = 4;
    abi.setRegNz(&rt.r[1], old_v | 5);
    if (!abi.call(map.overlay.mapLoadMarkerGraphicsAndPalettesAbi, 0x08038A5D)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(sprite_anim.winTileChain2SegAAbi, 0x08038A63)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(map.overlay.mapDecompressTilesetAndApplyAbi, 0x08038A69)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear/restore BG layer registers `0x0801193C` and `0x08011814` (`0x08038FB4`).
pub fn stateClearBg1LayerAndDirtyAbi() callconv(.c) void {
    if (!abi.enter(0x08038FB4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.winBoxStyleInitBAbi, 0x08038FBB)) return;
    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x08038FBF)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset panel `[0x08039068]` and spawn prompt box via `0x08039004` + `0x08039080` (`0x0803902C`).
pub fn stateResetPanelAndSpawnPromptAbi() callconv(.c) void {
    if (!abi.enter(0x0803902C)) return;
    abi.fetches(15);
    abi.pushLr();
    const saved_r4 = rt.r[4];
    const saved_r5 = rt.r[5];
    const saved_r6 = rt.r[6];
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r6);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r5);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r4);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 4;

    const a0 = rt.r[0];
    const a1 = rt.r[1];
    const a2 = rt.r[2];
    const a3 = rt.r[3];
    const a4 = abi.read32(rt.r[13] +% 0x1C);
    rt.r[5] = a0;
    rt.r[6] = a1;
    rt.r[8] = a2;
    rt.r[9] = a3;
    rt.r[4] = a4;
    rt.r[0] = abi.read32(0x08039068);
    if (!abi.call(hw.setVBlankHookAbi, 0x08039047)) return;

    abi.fetches(5);
    rt.r[0] = a0;
    if (!abi.call(map.overlay.mapSpawnOverlayProcWithArgAbi, 0x0803904D)) return;

    abi.fetches(9);
    abi.write32(rt.r[13], a4);
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    if (!abi.call(map.overlay.mapDrawLayerEntryPrimaryAbi, 0x0803905B)) return;

    abi.fetches(9);
    rt.r[13] +%= 4;
    const pop_r8 = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const pop_r9 = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = pop_r8;
    rt.r[9] = pop_r9;
    rt.r[3] = pop_r8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Unpack screen buffer `[0x0803907C]` via `0x0800FC9C` and clear via `0x0803901C` (`0x0803906C`).
pub fn stateUnpackScreenBufAndEndProcAbi() callconv(.c) void {
    if (!abi.enter(0x0803906C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0803907C);
    if (!abi.call(hw.setHBlankHookAbi, 0x08039075)) return;
    abi.fetches(4);
    if (!abi.call(map.overlay.mapEndOverlayProcAbi, 0x08039079)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Store palette slot `r0` at `[0x08039178]`, upload via `0x08011330`, reset `[0x08039180]`, and update `0x0803FB00` (`0x08039154`).
pub fn stateUploadPaletteAndUpdateSaveAbi() callconv(.c) void {
    if (!abi.enter(0x08039154)) return;
    abi.fetches(12);
    abi.pushLr();
    const slot = rt.r[0];
    abi.write32(abi.read32(0x08039178), slot);
    rt.r[0] = abi.read32(0x0803917C);
    rt.r[1] = (slot << 21) >> 16;
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08039169)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08039180);
    if (!abi.call(hw.setVBlankHookAbi, 0x0803916F)) return;

    abi.fetches(4);
    if (!abi.call(campaign.world_map.campaignSaveRecordSlotWriteAbi, 0x08039173)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Clear screen/tiles `0x08043C64(0, 0)` and switch to BG slot `3` (`0x080117EC`) (`0x080399CC`).
pub fn stateClearScreenSwitchBg3Abi() callconv(.c) void {
    if (!abi.enter(0x080399CC)) return;
    abi.fetches(7);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(ui.dialogs.uiDlgDmaPaletteUpload10Abi, 0x080399D7)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 3);
    if (!abi.call(proc.bgControlShadowSetAbi, 0x080399DD)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Tear down BG slot `3` via `stateClearScreenSwitchBg3Abi` and spawn submenu proc `[0x08039A20]` (`0x08039A0C`).
pub fn stateTeardownBg3AndSpawnSubmenuAbi() callconv(.c) void {
    if (!abi.enter(0x08039A0C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(stateClearScreenSwitchBg3Abi, 0x08039A13)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x08039A20);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnRootAbi, 0x08039A1B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Sync window/display (`0x080104D4`, `0x080104B0`) then activate screen `0x08051CD8(i8(r0))` (`0x08039A34`).
pub fn stateSyncWinAndActivateScreenAAbi() callconv(.c) void {
    if (!abi.enter(0x08039A34)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const val = rt.r[0] & 0xFF;
    rt.r[4] = val;
    rt.updateNz(val);
    if (!abi.call(proc.fadeChannelInitAbi, 0x08039A41)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08039A45)) return;
    abi.fetches(7);
    const arg: u32 = @bitCast(abi.signExtend8(@truncate(val)));
    rt.r[4] = arg;
    abi.setRegNz(&rt.r[0], arg);
    if (!abi.call(ui.screens.uiSetByte2ESpawn51CF4Abi, 0x08039A4F)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Sync window/display (`0x080104D4`, `0x080104B0`) then activate screen `0x08051CF8(1)` (`0x08039A54`).
pub fn stateSyncWinAndActivateScreenBAbi() callconv(.c) void {
    if (!abi.enter(0x08039A54)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.fadeChannelInitAbi, 0x08039A5B)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08039A5F)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(ui.screens.uiSetByte2ESpawn51D14Abi, 0x08039A65)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Query state `0x0803A0E8`, forward `i16` result to `0x080397B8`, return `i16` result (`0x0803A128`).
pub fn stateCalcCampaignRankScoreAbi() callconv(.c) void {
    if (!abi.enter(0x0803A128)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(campaign.world_map.campaignFlowScoringDivAbi, 0x0803A12F)) return;
    abi.fetches(6);
    const v0: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[0], v0);
    if (!abi.call(turn.cycle.scoreToRankGrade, 0x0803A137)) return;
    abi.fetches(6);
    const v1: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[0], v1);
    popReturnR1State();
}

/// Query cursor slot `0x08015E3C(read8([0x0803A23C]+1))` and submit to `0x0803FB84(..., [0x0803A240])` (`0x0803A224`).
pub fn stateQueryCursorAndSubmitAudioAbi() callconv(.c) void {
    if (!abi.enter(0x0803A224)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read8(abi.read32(0x0803A23C) +% 1);
    if (!abi.call(sprite_anim.spritePoolTickCallbacksAbi, 0x0803A22F)) return;
    abi.fetches(7);
    const v: u32 = @bitCast(abi.signExtend8(@truncate(rt.r[0])));
    abi.setRegNz(&rt.r[0], v);
    rt.r[1] = abi.read32(0x0803A240);
    if (!abi.call(campaign.world_map.campaignSaveAudioCueAndProcAbi, 0x0803A239)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn weather/tactical overlay particle via `0x0801D930` using indexed struct offsets (`0x0803AB5C`).
pub fn stateSpawnWeatherParticleSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0803AB5C)) return;
    abi.fetches(38);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const p = abi.read32(abi.read32(0x0803ABB0));
    const idx_u: u32 = @bitCast(abi.signExtend8(abi.read8(p +% 0x42)));
    const a1: u32 = @bitCast(abi.signExtend8(abi.read8(p +% 0x20 +% idx_u)));
    const a2: u32 = @bitCast(abi.signExtend8(abi.read8(p +% 0x2B +% idx_u)));
    const a3 = abi.read8(abi.read32(abi.read32(0x0803ABB4)));
    const s0: u32 = @bitCast(abi.signExtend8(abi.read8(p +% 0x36 +% idx_u)));
    abi.write32(rt.r[13], s0);
    abi.write32(rt.r[13] +% 4, 1);

    rt.r[0] = (abi.read8(abi.read32(0x0803ABAC)) >> 6) +% 1;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    abi.setRegNz(&rt.r[4], 1);
    rt.r[5] = idx_u;
    if (!abi.call(unit.overlay.unitCallbackWithSavedSlotAbi, 0x0803ABA5)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset BG/VRAM via `0x0800FC58` and update states `[0x0804F93C]` / `[0x0804F940]` (`0x0804F924`).
pub fn stateResetBgVramAndCallbacksAbi() callconv(.c) void {
    if (!abi.enter(0x0804F924)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x0804F92B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x0804F93C);
    if (!abi.call(loop.setVBlankCallback, 0x0804F931)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x0804F940);
    if (!abi.call(stateSetActiveSceneCallbackAbi, 0x0804F937)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Reset field state `0x08015A6C`/`0x08015CA8`, apply palette slot `0x0801A7A4`, and sync `0x0803F87C` (`0x08015F8C`).
pub fn stateResetFieldAndPaletteSyncAbi() callconv(.c) void {
    if (!abi.enter(0x08015F8C)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(sprite_anim.spritePoolResetCursorAbi, 0x08015F93)) return;

    abi.fetches(6);
    const tbl = abi.read32(0x08015FB0);
    rt.r[4] = tbl;
    abi.copyRegFlags(&rt.r[0], tbl);
    if (!abi.call(sprite_anim.spritePoolCopyEntryAAbi, 0x08015F9B)) return;

    abi.fetches(7);
    rt.r[2] = rt.r[0];
    abi.setRegNz(&rt.r[0], 0);
    abi.copyRegFlags(&rt.r[1], tbl);
    if (!abi.call(stateSaveFlashEraseAndSyncAbi, 0x08015FA5)) return;

    abi.fetches(4);
    if (!abi.call(campaign.world_map.campaignMissionEntryWrapAbi, 0x08015FA9)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Transition tactical UI state (`0x0801F058`, `0x08015EF8`, `0x08024D88`, `0x08020D6C`, `0x080381C4`, `0x0801BE88`) (`0x080168E8`).
pub fn stateTransitionTacticalUiAbi() callconv(.c) void {
    if (!abi.enter(0x080168E8)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st_ptr = rt.r[0];
    rt.r[4] = st_ptr;
    if (!abi.call(map.overlay.mapResetDisplayStateAndUnitsAbi, 0x080168F1)) return;

    abi.fetches(5);
    rt.r[0] = abi.read16(st_ptr +% 0x1E);
    if (!abi.call(sprite_anim.spritePoolTeardownAndClearAbi, 0x080168F7)) return;

    abi.fetches(4);
    if (!abi.call(battle.scene_ui.battleClearSlotAndUpdateFogAbi, 0x080168FB)) return;

    abi.fetches(4);
    if (!abi.call(map.overlay.mapInitBattleGraphicsAndCursorAbi, 0x080168FF)) return;

    abi.fetches(4);
    if (!abi.call(campaign.world_map.campaignWorldBgLayersInitAbi, 0x08016903)) return;

    abi.fetches(6);
    rt.r[0] = abi.read16(abi.read32(0x08016910));
    if (!abi.call(co.coThemeBgmTriggerAbi, 0x0801690B)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Enable state flag 1 (`0x0803A6C8`), clear overlay state `stateSpawnWeatherParticleSlotAbi`, update `0x0801DC38`, and run `0x0803A9B8` (`0x0803ABB8`).
pub fn stateEnableFlag1AndRecalcPathAbi() callconv(.c) void {
    if (!abi.enter(0x0803ABB8)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(campaign.world_map.campaignFlowRouteBoundsCheckAbi, 0x0803ABC1)) return;

    abi.fetches(4);
    if (!abi.call(stateSpawnWeatherParticleSlotAbi, 0x0803ABC5)) return;

    abi.fetches(8);
    const pair_ptr = abi.read32(0x0803ABD8);
    rt.r[0] = abi.read16(pair_ptr);
    rt.r[1] = abi.read16(pair_ptr +% 2);
    rt.r[2] = abi.read32(0x0803ABDC);
    if (!abi.call(pathfinding.reconstructShortestPath, 0x0803ABD1)) return;

    abi.fetches(4);
    if (!abi.call(campaign.world_map.campaignFlowRouteDispatchEvalAbi, 0x0803ABD5)) return;

    abi.fetches(4);
    abi.popReturn();
}


pub fn stateIdentifyFlashAndSyncAbi() callconv(.c) void {
    if (!abi.enter(0x0801A768)) return;
    abi.fetches(16);
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[5] = abi.read32(rt.r[13] +% 0xC);
    rt.r[4] = abi.read32(0x0801A790);
    abi.write32(rt.r[4] +% 0x0, rt.r[0]);
    rt.r[0] = abi.read32(0x0801A794);
    abi.write32(rt.r[0] +% 0x0, rt.r[1]);
    rt.r[0] = abi.read32(0x0801A798);
    abi.write32(rt.r[0] +% 0x0, rt.r[2]);
    rt.r[0] = abi.read32(0x0801A79C);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
    rt.r[0] = abi.read32(0x0801A7A0);
    abi.write32(rt.r[0] +% 0x0, rt.r[5]);
    if (!abi.call(stateIdentifyFlashChipAbi, 0x0801A785)) return;
    runSaveRecordLoadBody();
}

pub fn stateSaveRecordLoadEntryAbi() callconv(.c) void {
    if (!abi.enter(0x0801A784)) return;
    runSaveRecordLoadBody();
}

pub fn stateSaveRecordTailNoopAbi() callconv(.c) void {
    if (!abi.enter(0x0801A78A)) return;
    runSaveRecordTailBody();
}

pub fn stateAnimatorFlagClearAbi() callconv(.c) void {
    if (!abi.enter(0x0801A1FC)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[1], 0x0);
    rt.r[3] = abi.read32(0x0801A214);
    abi.setRegNz(&rt.r[2], 0x0);
    while (true) {
        abi.fetches(10);
        abi.setRegNz(&rt.r[0], rt.r[1] << 1);
        rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
        abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
        rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
        abi.setRegNz(&rt.r[0], rt.r[0] << 16);
        abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
        rt.cpuSub(null, rt.r[1], 0x1F, true);
        if (rt.CPU_C and !rt.CPU_Z) break;
    }
    abi.fetches(3);
    abi.retLr();
}

pub fn stateSetAnimatorFlagWordAbi() callconv(.c) void {
    if (!abi.enter(0x0801A03C)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[0] = abi.read32(0x0801A060);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write32(rt.r[0] +% 0x0, rt.r[1]);
    rt.r[0] = abi.read32(0x0801A064);
    abi.setRegNz(&rt.r[2], 0x0);
    abi.setRegNz(&rt.r[1], 0x27);
    rt.r[3] = abi.read32(0x0801A068);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    while (true) {
        abi.fetches(7);
        abi.write32(rt.r[0] +% 0x0, rt.r[2]);
        rt.cpuSub(&rt.r[0], rt.r[0], 0x4C, true);
        rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
        rt.cpuSub(null, rt.r[1], 0x0, true);
        if (rt.CPU_N != rt.CPU_V) break;
    }
    abi.fetches(4);
    if (!abi.call(stateAnimatorFlagClearAbi, 0x0801A05D)) return;
    abi.fetches(4);
    abi.popReturnTo(0);
}

pub fn stateMainInitClusterAbi() callconv(.c) void {
    if (!abi.enter(0x08018290)) return;
    clusters.clusterStateMainInit(0);
}

pub fn stateProcFadeStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x0801A69C)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    rt.r[5] = abi.read32(0x0801A6D0);
    rt.r[4] = abi.read32(0x0801A6D4);
    var i: u32 = 0;
    while (i <= 0x80) : (i +%= 1) {
        abi.write32(rt.r[5] +% (i *% 12), 0);
    }
    clusters.clusterProcFadeStep(4);
}

pub fn stateScriptPoolHelperAbi() callconv(.c) void {
    if (!abi.enter(0x080183A8)) return;
    abi.fetches(12);
    rt.r[2] = abi.read32(0x080183BC);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
    abi.setRegNz(&rt.r[1], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[1], rt.r[1] << 3);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.write32(rt.r[1] +% 0x0, rt.r[0]);
    rt.recompReturn(rt.r[14]); return;
}

pub fn stateKillAllWinOverlaysAbi() callconv(.c) void {
    if (!abi.enter(0x08018614)) return;
    abi.pushLr();
    if (abi.read8(abi.read32(0x08018628)) == 1) {
        if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08018623)) return;
    }
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn stateWinOverlayFlagSetAAbi() callconv(.c) void {
    if (!abi.enter(0x08018E04)) return;
    abi.fetches(6);
    rt.r[1] = abi.read32(0x08018E0C);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn stateWinOverlayFlagSetBAbi() callconv(.c) void {
    if (!abi.enter(0x08018E10)) return;
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], rt.r[0] << 24);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
    rt.r[1] = abi.read32(0x08018E1C);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn stateWinOverlayFlagSetCAbi() callconv(.c) void {
    if (!abi.enter(0x08018E20)) return;
    abi.fetches(6);
    rt.r[1] = abi.read32(0x08018E28);
    rt.r[0] = abi.read8(rt.r[1] +% 0x2);
    abi.write8(rt.r[1] +% 0x3, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn stateWinOverlayFlagSetDAbi() callconv(.c) void {
    if (!abi.enter(0x08018E2C)) return;
    abi.fetches(6);
    rt.r[1] = abi.read32(0x08018E34);
    rt.r[0] = abi.read8(rt.r[1] +% 0x3);
    abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn stateWinOverlayFlagSetEAbi() callconv(.c) void {
    if (!abi.enter(0x08018E38)) return;
    abi.fetches(9);
    rt.r[1] = abi.read32(0x08018E48);
    abi.setRegNz(&rt.r[0], 0x21);
    rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
    rt.r[2] = abi.read8(rt.r[1] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
    abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn stateClearCursorOverlaySlotAbi() callconv(.c) void {
    if (!abi.enter(0x08019058)) return;
    const base = abi.read32(0x08019070);
    const val: u16 = 0xBA << 1;
    var i: u32 = 0;
    while (i < (0x80 << 3)) : (i +%= 1) {
        abi.write16(base +% (i << 1), val);
    }
    rt.recompReturn(rt.r[14]);
}

pub fn stateStepAnimatorAndOamAbi() callconv(.c) void {
    if (!abi.enter(0x0801A250)) return;
    const idx = rt.sext16(@truncate(rt.r[0]));
    if (@as(i32, @bitCast(idx)) != -1) {
        abi.write16(abi.read32(0x0801A268) +% (idx << 1), 0);
    }
    rt.recompReturn(rt.r[14]);
}

pub fn stateFlashChipQueryStatusAbi() callconv(.c) void {
    if (!abi.enter(0x0801AFD0)) return;
    abi.write8(rt.r[4], @truncate(rt.r[0]));
    const next: u8 = if ((rt.r[0] & 0xFF) == 0) 1 else 0;
    abi.write8(rt.r[4], next);
    abi.popRegsSeq(&.{ 4 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn stateStepDialogFlagFlowAbi() callconv(.c) void {
    if (!abi.enter(0x08018530)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    if (!abi.call(cutscene.cutsceneFlagGetAbi, 0x08018537)) return;
    const flag = rt.sext16(@truncate(rt.r[0]));
    if (flag == 0) {
        abi.write16(abi.read32(0x080185B0), @truncate(flag));
        const tbl = abi.read32(0x080185B4);
        var idx: i16 = 0;
        while (idx <= 9) : (idx +%= 1) {
            const entry_ptr = tbl +% (@as(u32, @bitCast(@as(i32, idx))) *% 24);
            const cb1 = abi.read32(entry_ptr);
            if (cb1 != 0) {
                const cb2 = abi.read32(entry_ptr +% 8);
                if (cb2 != 0) {
                    rt.r[0] = entry_ptr;
                    rt.r[1] = cb2;
                    if (!abi.call(math.callViaR1, 0x0801856D)) return;
                }
                rt.r[0] = @bitCast(@as(i32, idx));
                rt.r[1] = cb1;
                if (!abi.call(stateInvokeCallbackR1Abi, 0x08018573)) return;
            }
        }
        if (!abi.call(stateDispatchMenuPromptAbi, 0x08018585)) return;
        if (rt.sext16(abi.read16(abi.read32(0x080185B8))) != 0) {
            const dst = abi.read32(abi.read32(0x080185BC));
            const val = abi.read16(abi.read32(0x080185B0));
            abi.write16(dst +% 2, val);
            abi.write16(dst +% 4, val);
            abi.write16(dst +% 0, val);
            abi.write16(dst +% 6, val);
            abi.write16(abi.read32(0x080185C0), 0);
            abi.write16(abi.read32(0x080185C4), 0);
        }
    }
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn stateCreateCoPairAndRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08018984)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];

    var ptr = rt.r[0];
    const saved_val = abi.read16(abi.read32(0x080189C0));
    const mask_80: u8 = 0x80;
    while (abi.read8(ptr) != 0xFF) : (ptr +%= 0xC) {
        if (abi.read8(ptr) == 0xFE) {
            const v = abi.read8(ptr +% 1);
            abi.write16(abi.read32(0x080189C0), v);
            abi.write16(abi.read32(0x080189C4), @truncate((@as(u32, v) -% 1) << 6));
            continue;
        }
        rt.r[0] = abi.read8(ptr +% 0);
        rt.r[1] = abi.read8(ptr +% 1);
        rt.r[2] = abi.read8(ptr +% 2);
        if (!abi.call(unit.records.createAndRegisterUnit, 0x080189D3)) return;
        const u = rt.r[0];
        if (u == 0) break;

        abi.write8(u +% 4, (abi.read8(u +% 4) & mask_80) | (abi.read8(ptr +% 4) & 0x7F));
        abi.write8(u +% 6, (abi.read8(u +% 6) & mask_80) | (abi.read8(ptr +% 6) & 0x7F));
        const f5 = abi.read8(ptr +% 5);
        const hw4_mask = abi.read32(0x08018A9C);
        const hw4: u16 = if (f5 == 0x63)
            @truncate((@as(u32, 0xF0) << 3) | abi.read16(u +% 4))
        else
            @truncate((@as(u32, abi.read16(u +% 4)) & hw4_mask) | (@as(u32, f5 & 0xF) << 7));
        abi.write16(u +% 4, hw4);
        abi.write8(u +% 1, abi.read8(ptr +% 3));
        abi.write8(u +% 9, 0);
        abi.write8(u +% 0xA, 0);
        abi.write8(u +% 0xB, abi.read8(ptr +% 0xA));

        const u_b6 = abi.read8(u +% 6);
        const u_type: u32 = abi.read8(u +% 0);
        const stats = abi.read32(0x08018AA0) +% ((u_type *% 7) << 4);
        const max_ammo = abi.read8(stats +% 0x12);
        if ((u_b6 & 0x7F) > max_ammo) {
            abi.write8(u +% 6, (u_b6 & mask_80) | (max_ammo & 0x7F));
        }
        const u_hw4 = abi.read16(u +% 4);
        const max_fuel = abi.read8(stats +% 0xD);
        if (((@as(u32, u_hw4) << 21) >> 28) > max_fuel) {
            abi.write16(u +% 4, @truncate((@as(u32, u_hw4) & hw4_mask) | (@as(u32, max_fuel & 0xF) << 7)));
        }
    }

    if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08018A7D)) return;
    const out_ptr = abi.read32(0x08018AA4);
    abi.write16(out_ptr, saved_val);
    abi.write16(abi.read32(0x08018AA8), @truncate((@as(u32, abi.read16(out_ptr)) -% 1) << 6));

    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn stateLockCutsceneScriptAbi() callconv(.c) void {
    if (!abi.enter(0x08018BA8)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const target = rt.r[0] & 0xFF;
    if (target == 0) {
        rt.r[0] = 0;
        abi.popRegsSeq(&.{ 4, 5 });
        abi.popRegsSeq(&.{ 1 });
        rt.r[15] = rt.r[1];
        rt.recompReturn(rt.r[1]);
        return;
    }

    const tbl = abi.read32(0x08018BEC);
    var idx: u32 = 0;
    while (idx <= 0xE) : (idx +%= 1) {
        const entry = tbl +% (idx << 3);
        if (abi.read8(entry) == 0xFF) break;
        if (abi.read8(entry +% 1) == target) break;
    }

    const found_ptr = if (idx > 0xE) abi.read32(0x08018C14) else tbl +% (idx << 3);
    const res = abi.read8(found_ptr);
    if (res == 2) {
        const extra = abi.read32(tbl +% (idx << 3) +% 4);
        if (extra != 0) {
            abi.write32(abi.read32(0x08018C18) +% 4, extra);
        }
        if (!abi.call(cutscene.cutsceneLockSetAbi, 0x08018C0D)) return;
    }

    rt.r[0] = res;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn stateKillProcPlaySfxAndLockAbi() callconv(.c) void {
    if (!abi.enter(0x08018EA0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const ctx = rt.r[0];
    const flags = abi.read16(abi.read32(abi.read32(0x08018EDC)) +% 4);

    if ((flags & 4) != 0) {
        const r5 = abi.read8(ctx +% 0x40);
        const r3 = abi.read8(ctx +% 0x30 +% r5);
        const cb = abi.read32(abi.read32(ctx +% 0x20) +% (r3 << 5) +% 0x10);
        if (cb != 0) {
            rt.r[0] = r3;
            rt.r[1] = r5;
            rt.r[2] = abi.read8(ctx +% 0x24 +% r3);
            rt.r[4] = cb;
            if (!clusters.callViaR4Call(0x08018EDB)) return;
        }
    } else if ((flags & 1) != 0) {
        const r5_off = ctx +% 0x30;
        const r4_off = ctx +% 0x40;
        const slot = abi.read8(r5_off +% abi.read8(r4_off));
        rt.r[0] = abi.read8(abi.read32(ctx +% 0x20) +% (@as(u32, slot) << 5));
        if (!abi.call(stateLockCutsceneScriptAbi, 0x08018F03)) return;
        if (rt.r[0] != 2) {
            const idx_val = abi.read8(r5_off +% abi.read8(r4_off));
            if ((abi.read8(ctx +% 0x24 +% idx_val) & 2) != 0) {
                if (!sound.playSfxCall(0x68, 0x08018F25)) return;
            } else {
                if (!sound.playSfxCall(0x65, 0x08018F2D)) return;
            }
            const r3_b = abi.read8(r4_off);
            const r5_b = abi.read8(r5_off +% r3_b);
            const cb = abi.read32(abi.read32(ctx +% 0x20) +% (@as(u32, r5_b) << 5) +% 0x14);
            if (cb != 0) {
                rt.r[0] = r5_b;
                rt.r[1] = r3_b;
                rt.r[2] = abi.read8(ctx +% 0x24 +% r5_b);
                rt.r[4] = cb;
                if (!clusters.callViaR4Call(0x08018F4B)) return;
            }
        }
    } else if ((flags & 2) != 0) {
        rt.r[0] = abi.read32(0x08018F90);
        if (!proc.killProcByCallbackCall(0x08018F5B)) return;
        const r5 = abi.read8(ctx +% 0x40);
        const r3 = abi.read8(ctx +% 0x30 +% r5);
        const cb = abi.read32(abi.read32(ctx +% 0x20) +% (@as(u32, r3) << 5) +% 0x18);
        if (cb != 0) {
            rt.r[0] = r3;
            rt.r[1] = r5;
            rt.r[2] = abi.read8(ctx +% 0x24 +% r3);
            rt.r[4] = cb;
            if (!clusters.callViaR4Call(0x08018F83)) return;
        }
        if (!sound.playSfxCall(0x66, 0x08018F89)) return;
    }

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn statePlaySfxAndForwardAbi() callconv(.c) void {
    if (!abi.enter(0x08018FC4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const ctx = rt.r[0];
    var played = false;
    const count = abi.read8(ctx +% 0x3F);

    if (count > 1) {
        const up_src = abi.read32(abi.read32(0x08019044));
        const up_btn = abi.read16(up_src +% 2);
        var aborted = false;
        if ((up_btn & 0x40) != 0) {
            const idx_ptr = ctx +% 0x40;
            if (abi.read8(idx_ptr) == 0) {
                if (count != abi.read16(up_src +% 4)) {
                    aborted = true;
                } else {
                    abi.write8(idx_ptr, count);
                }
            }
            if (!aborted) {
                abi.write8(idx_ptr, abi.read8(idx_ptr) -% 1);
                played = true;
                if (!sound.playSfxCall(0x67, 0x08019003)) return;
            }
        }
        if (!aborted) {
            const dn_src = abi.read32(abi.read32(0x08019044));
            const dn_btn = abi.read16(dn_src +% 2);
            if ((dn_btn & 0x80) != 0) {
                const idx_ptr = ctx +% 0x40;
                if (abi.read8(idx_ptr) == count -% 1) {
                    if (count != abi.read16(dn_src +% 4)) {
                        aborted = true;
                    } else {
                        abi.write8(idx_ptr, 0xFF);
                    }
                }
                if (!aborted) {
                    abi.write8(idx_ptr, abi.read8(idx_ptr) +% 1);
                    played = true;
                    if (!sound.playSfxCall(0x67, 0x0801903D)) return;
                }
            }
            if (!aborted and played) {
                rt.r[0] = ctx;
                if (!abi.call(stateInvokeR4HelperAbi, 0x0801904F)) return;
                rt.r[0] = 1;
                abi.popRegsSeq(&.{ 4, 5, 6, 7 });
                abi.popRegsSeq(&.{ 1 });
                rt.r[15] = rt.r[1];
                rt.recompReturn(rt.r[1]);
                return;
            }
        }
    }

    rt.r[0] = 0;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn stateDrawAndInitCursorPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08019074)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[13] -%= 8;
    const ctx = rt.r[0];

    const p2 = abi.read32(0x08019110);
    const p1 = abi.read32(0x08019114);
    abi.write16(p1, 0);
    abi.write16(p2, abi.read16(p1));
    if (!abi.call(stateClearCursorOverlaySlotAbi, 0x0801908B)) return;

    const count: i16 = @intCast(abi.read8(ctx +% 0x3F));
    var i: i16 = 0;
    while (i < count) : (i +%= 1) {
        const slot = abi.read8(ctx +% 0x30 +% @as(u32, @bitCast(@as(i32, i))));
        const flags = abi.read8(ctx +% 0x24 +% slot);
        rt.r[0] = rt.sext16(abi.read16(ctx +% 0x48) +% 1);
        rt.r[1] = rt.sext16(abi.read16(ctx +% 0x4A) +% 1 +% (@as(u16, @bitCast(i)) << 1));
        rt.r[2] = abi.read32(0x08019118);
        rt.r[3] = abi.read32(abi.read32(ctx +% 0x20) +% (@as(u32, slot) << 5) +% 0x1C);
        abi.write32(rt.r[13] +% 0, @as(u32, 0x80) << 8);
        abi.write32(rt.r[13] +% 4, @intFromBool((flags & 2) != 0));
        if (!abi.call(proc.winPanelDrawAndInitAbi, 0x080190E9)) return;
    }

    rt.r[0] = abi.read32(0x08019118);
    rt.r[1] = abi.read32(0x0801911C);
    rt.r[2] = @as(u32, 0x80) << 4;
    if (!dma.enqueueOrCopyAbiCall(0x08019107)) return;

    rt.r[13] +%= 8;
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn stateBuildWindowMenuPanelAAbi() callconv(.c) void {
    if (!abi.enter(0x080192F0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];

    rt.r[0] = abi.read32(0x08019310);
    if (!abi.call(battle.fx.linkFxPanelStateReadAbi, 0x08019309)) return;
    const ctx = rt.r[0];
    var r6: u32 = 0;
    var r7: u32 = 0;
    var r8_val: u32 = 0;
    var r9_val: u32 = 0x10;
    const list_base = abi.read32(ctx +% 0x20);

    while (true) : (r6 +%= 1) {
        const entry = list_base +% (r6 << 5);
        const id = abi.read8(entry);
        if (id == 0xFF) break;

        rt.r[0] = id;
        if (!abi.call(menu.setup.menuGuardLookupByteAbi, 0x0801931B)) return;
        if ((rt.r[0] & 0xFF) == 1) {
            abi.write8(ctx +% 0x24 +% r6, 1);
            continue;
        }

        rt.r[0] = abi.read32(entry +% 4);
        if (!abi.call(math.callViaR0, 0x08019333)) return;
        abi.write8(ctx +% 0x24 +% r6, @truncate(rt.r[0]));
        if ((rt.r[0] & 1) == 0) {
            const slot_idx: i16 = @bitCast(@as(u16, @truncate(r7)));
            r7 = (r7 +% 1) & 0xFFFF;
            abi.write8(ctx +% 0x30 +% @as(u32, @bitCast(@as(i32, slot_idx))), @truncate(r6));
            rt.r[0] = abi.read32(entry +% 0x1C);
            if (!abi.call(proc.procScriptCountToWordSizeAbi, 0x08019361)) return;
            const w = rt.r[0] & 0xFFFF;
            if (r8_val < w) r8_val = w;
            r9_val = (r9_val +% 0x10) & 0xFFFF;
        }
    }

    abi.write8(ctx +% 0x3E, @truncate(r6));
    abi.write8(ctx +% 0x3F, @truncate(r7));
    rt.r[0] = ctx;
    if (!abi.call(stateDrawAndInitCursorPanelAbi, 0x08019393)) return;

    rt.r[0] = rt.sext16(abi.read16(ctx +% 0x48));
    rt.r[1] = rt.sext16(abi.read16(ctx +% 0x4A));
    rt.r[2] = rt.sext16(@truncate(r8_val +% 2));
    rt.r[3] = r9_val >> 3;
    if (!abi.call(stateDrawFramedWindowBoxAAbi, 0x080193B3)) return;

    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn stateCopyWindowRowDataBAbi() callconv(.c) void {
    if (!abi.enter(0x080196D4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    rt.r[13] -%= 0x10;

    var dst = rt.r[0];
    const w: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[1]))));
    const mode: i16 = @truncate(@as(i32, @bitCast(rt.r[2])));

    const copies = [_]struct { off: u32, src_ptr: u32, ret_addr: u32 }{
        .{ .off = 0x0, .src_ptr = 0x0801976C, .ret_addr = 0x080196F7 },
        .{ .off = 0x4, .src_ptr = 0x08019770, .ret_addr = 0x08019703 },
        .{ .off = 0x8, .src_ptr = 0x08019774, .ret_addr = 0x0801970F },
        .{ .off = 0xC, .src_ptr = 0x08019778, .ret_addr = 0x0801971B },
    };
    inline for (copies) |c| {
        rt.r[0] = rt.r[13] +% c.off;
        rt.r[1] = abi.read32(c.src_ptr);
        rt.r[2] = 4;
        if (!abi.call(crt.cMemcpy, c.ret_addr)) return;
    }

    const mode_off: u32 = @bitCast(@as(i32, mode) << 1);
    abi.write16(dst, abi.read16(rt.r[13] +% mode_off));
    dst +%= 2;
    const inner = w - 3;
    if (inner > 0) {
        const fill = abi.read16(rt.r[13] +% 4 +% mode_off);
        var i: i32 = 0;
        while (i < inner) : (i += 1) {
            abi.write16(dst, fill);
            dst +%= 2;
        }
    }
    abi.write16(dst +% 0, abi.read16(rt.r[13] +% 8 +% mode_off));
    abi.write16(dst +% 2, abi.read16(rt.r[13] +% 0xC +% mode_off));

    rt.r[13] +%= 0x10;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn drawFramedWindowBoxCore(
    comptime base_ptr: u32,
    comptime ret_a: u32,
    comptime ret_b: u32,
    comptime ret_c: u32,
) bool {
    const x: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const y: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[1]))));
    const w: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[2]))));
    const h: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[3]))));

    var row_ptr: u32 = abi.read32(base_ptr) +% @as(u32, @bitCast(x << 1)) +% @as(u32, @bitCast(y << 6));
    rt.r[0] = row_ptr;
    rt.r[1] = @bitCast(w);
    if (!abi.call(stateCopyWindowRowDataAAbi, ret_a)) return false;

    row_ptr +%= 0x40;
    var toggle: u16 = 1;
    const inner_h = h - 2;
    var row: i32 = 0;
    while (row < inner_h) : (row += 1) {
        rt.r[0] = row_ptr;
        rt.r[1] = @bitCast(w);
        rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(toggle))));
        if (!abi.call(stateCopyWindowRowDataBAbi, ret_b)) return false;
        row_ptr +%= 0x40;
        toggle = 1 -% toggle;
    }

    rt.r[0] = row_ptr;
    rt.r[1] = @bitCast(w);
    return abi.call(stateCopyWindowRowDataCAbi, ret_c);
}

pub fn stateDrawFramedWindowBoxAAbi() callconv(.c) void {
    if (!abi.enter(0x080197D8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    if (!drawFramedWindowBoxCore(0x08019864, 0x0801980B, 0x0801982B, 0x0801984B)) return;
    rt.r[0] = 2;
    if (!abi.call(proc.bgControlShadowSetAbi, 0x08019851)) return;
    if (!abi.call(ui.dialogs.uiDlgBgTileSetup7Abi, 0x08019855)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn stateDrawFramedWindowBoxBAbi() callconv(.c) void {
    if (!abi.enter(0x08019868)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    if (!drawFramedWindowBoxCore(0x080198F4, 0x0801989B, 0x080198BB, 0x080198DB)) return;
    rt.r[0] = abi.read32(0x080198F4);
    rt.r[1] = abi.read32(0x080198F8);
    rt.r[2] = @as(u32, 0x80) << 2;
    if (!dma.copyAutoAbiCall(0x080198E7)) return;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn stateAllocOamQueueEntrySlotAbi() callconv(.c) void {
    if (!abi.enter(0x08019E60)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;

    const arg0 = rt.r[0];
    const arg1 = rt.r[1];
    const arg2 = rt.r[2];
    const arg3 = rt.r[3];
    var slot_type = abi.read32(rt.r[13] +% 0x18);
    if (@as(i32, @bitCast(slot_type)) > 0x1F) {
        if (!abi.call(sprite_anim.oamQueueSlotAllocAbi, 0x08019E79)) return;
        slot_type = rt.r[0];
        if (@as(i32, @bitCast(slot_type)) == -1) {
            rt.r[0] = slot_type;
            rt.r[13] +%= 4;
            rt.r[8] = saved_r8;
            abi.popRegsSeq(&.{ 4, 5, 6, 7 });
            abi.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        }
    }

    const entry = abi.read32(0x08019EF8) +% (arg0 *% 0x4C);
    abi.write16(entry +% 0x2, 0);
    abi.write16(entry +% 0x0, 0);
    abi.write32(entry +% 0x8, arg1);
    abi.write32(entry +% 0x4, arg1);
    abi.write32(entry +% 0x10, 0);
    abi.write32(entry +% 0xC, 0);
    abi.write32(entry +% 0x18, 0);
    abi.write32(entry +% 0x14, 0);
    abi.write16(entry +% 0x1C, 0);
    abi.write32(entry +% 0x20, arg2);
    abi.write8(entry +% 0x1E, @truncate(arg3));
    abi.write8(entry +% 0x28, @truncate(slot_type));
    abi.write16(entry +% 0x26, 0);
    abi.write32(entry +% 0x2C, 0);
    abi.write16(entry +% 0x24, 0);

    const flags_or: u16 = @truncate(abi.read32(0x08019EFC));
    abi.write16(entry +% 0x38, abi.read16(entry +% 0x38) | flags_or);
    abi.write16(entry +% 0x3A, abi.read16(entry +% 0x3A) | flags_or);
    abi.write16(entry +% 0x3C, 0x100);
    abi.write16(entry +% 0x3E, 0x100);
    abi.write16(entry +% 0x40, 0);
    abi.write32(entry +% 0x44, 0);
    abi.write32(entry +% 0x30, 0);
    abi.write32(entry +% 0x34, 0);

    const cnt_ptr = abi.read32(0x08019F00);
    if (@as(i32, @bitCast(arg0)) >= @as(i32, @bitCast(abi.read32(cnt_ptr)))) {
        abi.write32(cnt_ptr, arg0 +% 1);
    }
    rt.r[0] = arg0;

    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 1 });
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

inline fn sext16i(v: u32) i32 {
    return @as(i16, @bitCast(@as(u16, @truncate(v))));
}

pub fn stateStepTrigAnimatorOamAbi() callconv(.c) void {
    if (!abi.enter(0x0801A26C)) return;
    const saved_lr = rt.r[14];
    const idx = sext16i(rt.r[0]);
    const entry = abi.read32(0x0801A338) +% @as(u32, @bitCast(idx *% 0x4C));
    const anim_id = sext16i(abi.read16(entry +% 0x3A));
    if (anim_id < 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    var sx = sext16i(abi.read16(entry +% 0x3C));
    if (sx == 0) sx = 2;
    var sy = sext16i(abi.read16(entry +% 0x3E));
    if (sy == 0) sy = 2;

    const angle: u32 = @bitCast(sext16i(abi.read16(entry +% 0x40)));
    rt.r[0] = angle;
    _ = math.cosDegCall(0);
    const pa: i16 = @truncate(math.divSigned32(sext16i(rt.r[0]) << 2, sx));

    rt.r[0] = angle;
    _ = math.sinDegCall(0);
    const pb: i16 = @truncate(math.divSigned32(-(sext16i(rt.r[0]) << 2), sy));

    rt.r[0] = angle;
    _ = math.sinDegCall(0);
    const pc: i16 = @truncate(math.divSigned32(sext16i(rt.r[0]) << 2, sx));

    rt.r[0] = angle;
    _ = math.cosDegCall(0);
    const pd: i16 = @truncate(math.divSigned32(sext16i(rt.r[0]) << 2, sy));

    rt.r[13] -%= 4;
    abi.write32(rt.r[13], @bitCast(@as(i32, pd)));
    rt.r[0] = @bitCast(anim_id);
    rt.r[1] = @bitCast(@as(i32, pa));
    rt.r[2] = @bitCast(@as(i32, pb));
    rt.r[3] = @bitCast(@as(i32, pc));
    _ = sprite_anim.stepSpriteAnimCall(0);
    rt.r[13] +%= 4;
    rt.recompReturn(saved_lr);
}

pub fn stateSaveSlotLoadAndVerifyAbi() callconv(.c) void {
    if (!abi.enter(0x0801AC1C)) return;
    const saved_lr = rt.r[14];
    const slot: u8 = @truncate(rt.r[0]);
    const flags_base = abi.read32(0x0801AC78);

    var saved_bit4: [16]u8 = undefined;
    for (0..16) |i| {
        saved_bit4[i] = @as(u8, @truncate(abi.read8(flags_base +% @as(u32, @truncate(i))))) & 0x10;
    }

    rt.r[0] = slot;
    _ = abi.call(stateSaveSlotReadPayloadCoreAbi, 0);
    const read_err = rt.r[0];

    for (0..16) |i| {
        const addr = flags_base +% @as(u32, @truncate(i));
        const cur: u8 = @truncate(abi.read8(addr));
        abi.write8(addr, (cur & 0xEF) | saved_bit4[i]);
    }

    if (read_err != 0) {
        rt.r[0] = 1;
        rt.recompReturn(saved_lr);
        return;
    }

    const r9_ptr = abi.read32(0x0801AD20);
    const slot_table = abi.read32(0x0801AD24);
    for (0..16) |i| {
        const idx: u32 = @truncate(i);
        if (slot != abi.read8(slot_table +% idx)) continue;

        rt.r[0] = @as(u16, @truncate(idx));
        _ = abi.call(stateFlashSectorWriteVerifyAAbi, 0);
        if (rt.r[0] != 0) {
            rt.r[0] = 1;
            rt.recompReturn(saved_lr);
            return;
        }

        const hdr = abi.read32(0x0801AD28);
        if (abi.read16(r9_ptr) != 0) {
            const payload_dst_base = abi.read16(hdr +% 0xE) +% abi.read32(abi.read32(0x0801AD2C));
            const payload_len = abi.read16(hdr +% 0x50);
            var j: u32 = 0;
            while (j < payload_len) : (j += 1) {
                abi.write8(payload_dst_base +% j, @truncate(abi.read8(hdr +% 0x52 +% j)));
            }
        }

        if ((abi.read8(hdr +% 0xC) & 0xF0) == 0 and slot == 0) {
            const dst_base = abi.read32(0x0801AD30);
            const src_base = abi.read32(0x0801AD34);
            for (0..16) |j| {
                const j32: u32 = @truncate(j);
                abi.write8(dst_base +% j32, @truncate(abi.read8(src_base +% j32)));
            }
        }
    }

    if (slot == 0) {
        for (0..16) |i| {
            const addr = slot_table +% @as(u32, @truncate(i));
            abi.write8(addr, @truncate(abi.read8(addr +% 0x10)));
        }
    }
    rt.r[0] = 0;
    rt.recompReturn(saved_lr);
}

fn spawnMapEntity(ptr: u32, a1: u32, a2: u32, a3: u32) u32 {
    rt.r[0] = ptr;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    _ = abi.call(stateSpawnMapEntityHelperAbi, 0);
    return rt.r[0];
}

fn configureSpawnedUnit(unit_ptr: u32, unit_type: u8) void {
    const b4 = abi.read8(unit_ptr +% 0x4);
    abi.write8(unit_ptr +% 0x4, @truncate((b4 & 0x80) | 0x64));
    const b6 = abi.read8(unit_ptr +% 0x6);
    abi.write8(unit_ptr +% 0x6, @truncate((b6 & 0x80) | 0x63));
    const u16_4 = abi.read16(unit_ptr +% 0x4);
    abi.write16(unit_ptr +% 0x4, @truncate(u16_4 | 0x780));
    abi.write8(unit_ptr +% 0x1, 0);
    abi.write8(unit_ptr +% 0x9, 0);
    abi.write8(unit_ptr +% 0xA, 0);
    abi.write8(unit_ptr +% 0xB, if (unit_type == 1 or unit_type == 2) 0 else 4);

    const new_b6 = abi.read8(unit_ptr +% 0x6);
    const udata = abi.read32(0x08018908) +% (@as(u32, abi.read8(unit_ptr)) *% 0x70);
    const max_fuel = abi.read8(udata +% 0x12);
    if ((new_b6 & 0x7F) > max_fuel) {
        abi.write8(unit_ptr +% 0x6, @truncate((new_b6 & 0x80) | (max_fuel & 0x7F)));
    }

    const new_u16_4: u32 = abi.read16(unit_ptr +% 0x4);
    const max_ammo = abi.read8(udata +% 0xD);
    if (((new_u16_4 >> 7) & 0xF) > max_ammo) {
        const mask = abi.read32(0x0801890C);
        abi.write16(unit_ptr +% 0x4, @truncate((new_u16_4 & mask) | (@as(u32, max_ammo & 0xF) << 7)));
    }
}

fn runUnitSpawnSlots(r4_start: u32, r7_start: u32, slot_start: u32) struct { r4: u32, r7: u32 } {
    var r4 = r4_start;
    var r7 = r7_start;
    var slot = slot_start;
    while (slot <= 7) : (slot += 1) {
        if (abi.read8(r7) == 0xFF) {
            r4 = spawnMapEntity(r4, 0, 1, 1);
            r7 +%= 1;
        } else {
            const unit_type: u8 = @truncate(abi.read8(r4));
            if (unit_type == 0) {
                r7 = spawnMapEntity(r7, 0xFF, 1, 2);
                r4 +%= 1;
            } else {
                rt.r[0] = abi.read8(r7);
                rt.r[1] = abi.read8(r7 +% 1);
                rt.r[2] = unit_type;
                _ = abi.call(unit.records.createAndRegisterUnit, 0);
                if (rt.r[0] != 0) {
                    configureSpawnedUnit(rt.r[0], unit_type);
                }
                r7 +%= 2;
                r4 +%= 1;
            }
        }
    }
    return .{ .r4 = r4, .r7 = r7 };
}

fn finishCreateUnitAndRefresh(saved_slot: u32, r5_start: u32, r7_start: u32) void {
    const tbl_base = abi.read32(0x08018974);
    const state_ptr = abi.read32(0x08018978);
    var player_idx = r5_start;
    var r7 = r7_start;

    while (true) {
        const map_idx: u32 = abi.read8(state_ptr +% 0x2);
        const count = abi.read8(tbl_base +% (map_idx *% 0x3C) +% 0x1C);
        if (player_idx > count) break;

        const players_ptr = abi.read32(abi.read32(0x080187D0));
        const player = players_ptr +% (player_idx *% 0x68);
        if (abi.read8(player +% 0x1B) == 0) {
            r7 = spawnMapEntity(r7, 0xFF, 8, 2);
            player_idx +%= 1;
            continue;
        }

        abi.write16(abi.read32(0x080187F8), @truncate(player_idx));
        abi.write16(abi.read32(0x080187FC), @truncate((player_idx -% 1) << 6));

        const co_table = abi.read32(0x08018800);
        const co_off: u32 = if (abi.read8(state_ptr +% 0x8) == 0)
            0x124
        else
            @as(u32, abi.read8(player +% 0x1D)) *% 0x124;
        var r4 = abi.read32(co_table +% 0x1C +% co_off);

        const grp_idx = abi.read8(tbl_base +% (@as(u32, abi.read8(state_ptr +% 0x2)) *% 0x3C));
        player_idx +%= 1;

        if (grp_idx != 0) {
            var rem: u8 = @truncate(grp_idx);
            while (rem != 0) : (rem -%= 1) {
                var k: u32 = 0;
                while (k <= 7) : (k += 1) {
                    const b = abi.read8(r4);
                    r4 +%= 1;
                    if (b != 0) {
                        while (abi.read8(r4) != 0) {
                            r4 +%= 1;
                        }
                        r4 +%= 1;
                    }
                }
            }
        }

        const res = runUnitSpawnSlots(r4, r7, 0);
        r7 = res.r7;
    }

    _ = abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0);
    abi.write16(abi.read32(0x0801897C), @truncate(saved_slot));
    abi.write16(abi.read32(0x08018980), @truncate((saved_slot -% 1) << 6));
}

pub fn stateCreateUnitAndRefreshAAbi() callconv(.c) void {
    if (!abi.enter(0x08018768)) return;
    const saved_lr = rt.r[14];
    const tbl_base = abi.read32(0x080187A0);
    const state_ptr = abi.read32(0x080187A4);
    const map_idx: u32 = abi.read8(state_ptr +% 0x2);
    const r3 = abi.read32(tbl_base +% (map_idx *% 0x3C) +% 0x8);
    if (r3 == 0) {
        rt.recompReturn(saved_lr);
        return;
    }
    const saved_slot = abi.read8(abi.read32(0x080187A8));
    finishCreateUnitAndRefresh(saved_slot, 1, r3);
    rt.recompReturn(saved_lr);
}

pub fn stateCreateUnitAndRefreshBAbi() callconv(.c) void {
    if (!abi.enter(0x08018866)) return;
    const saved_lr = rt.r[14];
    if (rt.r[0] != 0) {
        configureSpawnedUnit(rt.r[0], @truncate(abi.read8(rt.r[4])));
    }
    const r7_next = rt.r[7] +% 2;
    const r4_next = rt.r[4] +% 1;
    const slot_next = (rt.r[9] & 0xFF) +% 1;
    const res = runUnitSpawnSlots(r4_next, r7_next, slot_next);
    const saved_slot = abi.read16(rt.r[13]);
    finishCreateUnitAndRefresh(saved_slot, rt.r[10] & 0xFF, res.r7);
    rt.recompReturn(saved_lr);
}

pub fn stateBuildWindowMenuPanelBAbi() callconv(.c) void {
    if (!abi.enter(0x08019424)) return;
    const saved_lr = rt.r[14];
    const menu_ptr = rt.r[0];
    const x: u16 = @truncate(rt.r[1]);
    const y: u16 = @truncate(rt.r[2]);
    const kind: u16 = @truncate(rt.r[3]);
    const sp0_arg: u16 = @truncate(abi.read32(rt.r[13]));

    rt.r[0] = abi.read32(0x0801946C);
    rt.r[1] = 0;
    _ = proc.spawnProcCall(0);
    const panel_proc = rt.r[0];

    abi.write8(panel_proc +% 0x4C, @truncate(kind));
    if (kind == 0) {
        abi.write32(panel_proc +% 0xC, abi.read32(0x08019474));
    } else if (kind == 1) {
        abi.write32(panel_proc +% 0xC, abi.read32(0x080194D0));
    }
    abi.write32(panel_proc +% 0x20, menu_ptr);

    var idx: u32 = 0;
    var visible_count: u16 = 0;
    var max_w: u16 = 0;
    var height_px: u16 = 0x10;

    while (true) : (idx += 1) {
        const item_ptr = menu_ptr +% (idx << 5);
        const first_byte = abi.read8(item_ptr);
        if (first_byte == 0xFF) break;

        rt.r[0] = first_byte;
        _ = abi.call(menu.setup.menuGuardLookupByteAbi, 0);
        const guard: u8 = @truncate(rt.r[0]);
        if (guard == 1) {
            abi.write8(panel_proc +% 0x24 +% idx, 1);
            continue;
        }

        rt.r[0] = abi.read32(item_ptr +% 0x4);
        _ = abi.call(math.callViaR0, 0);
        const entry_flags = rt.r[0];
        abi.write8(panel_proc +% 0x24 +% idx, @truncate(entry_flags));
        if ((entry_flags & 1) != 0) continue;

        const vis_idx: u32 = @bitCast(@as(i32, @as(i16, @bitCast(visible_count))));
        visible_count +%= 1;
        abi.write8(panel_proc +% 0x30 +% vis_idx, @truncate(idx));

        rt.r[0] = abi.read32(item_ptr +% 0x1C);
        _ = abi.call(proc.procScriptCountToWordSizeAbi, 0);
        const w: u16 = @truncate(rt.r[0]);
        if (max_w < w) max_w = w;
        height_px +%= 0x10;
    }

    abi.write8(panel_proc +% 0x3E, @truncate(idx));
    abi.write8(panel_proc +% 0x3F, @truncate(visible_count));
    abi.write8(panel_proc +% 0x41, @truncate(sp0_arg));
    abi.write8(panel_proc +% 0x40, @truncate(sp0_arg));
    abi.write8(panel_proc +% 0x3C, 0);
    abi.write16(panel_proc +% 0x48, x);
    abi.write16(panel_proc +% 0x4A, y);

    rt.r[0] = abi.read32(0x080195A8);
    rt.r[1] = 0;
    _ = proc.spawnProcCall(0);
    const cursor_proc = rt.r[0];

    abi.write32(panel_proc +% 0x44, cursor_proc);
    abi.write16(cursor_proc +% 0x24, @truncate((@as(u32, x) + 1) << 3));
    abi.write16(cursor_proc +% 0x26, @truncate((@as(u32, y) + 1) << 3));
    abi.write16(cursor_proc +% 0x22, sp0_arg);

    rt.r[0] = panel_proc;
    _ = abi.call(stateDrawAndInitCursorPanelAbi, 0);

    rt.r[0] = @bitCast(sext16i(abi.read16(panel_proc +% 0x48)));
    rt.r[1] = @bitCast(sext16i(abi.read16(panel_proc +% 0x4A)));
    rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(max_w +% 2))));
    rt.r[3] = height_px >> 3;
    _ = abi.call(stateDrawFramedWindowBoxAAbi, 0);

    _ = sound.playSfxCall(0x65, 0);
    rt.r[0] = panel_proc;
    rt.recompReturn(saved_lr);
}

fn enqueueLayeredSprite(entry: u32, frame_idx: u32, vis_flag_ptr_addr: u32) void {
    const flags = abi.read8(entry +% 0x31);
    if ((flags & 0x10) != 0) return;
    if ((flags & 0x20) != 0) {
        if ((abi.read32(abi.read32(vis_flag_ptr_addr)) & 1) == 0) return;
    }

    const oam_ptr = abi.read32(abi.read32(entry +% 0x20) +% (frame_idx << 2));
    const pal = abi.read8(entry +% 0x1E);
    const x_fixed: i32 = @bitCast(abi.read32(entry +% 0x14) +% abi.read32(entry +% 0xC));
    const y_fixed: i32 = @bitCast(abi.read32(entry +% 0x18) +% abi.read32(entry +% 0x10));
    const x = @divTrunc(x_fixed, 256);
    const y = @divTrunc(y_fixed, 256);

    rt.r[13] -%= 0xC;
    abi.write32(rt.r[13] +% 0x0, abi.read32(entry +% 0x30));
    abi.write32(rt.r[13] +% 0x4, abi.read32(entry +% 0x34));
    abi.write32(rt.r[13] +% 0x8, @bitCast(sext16i(abi.read16(entry +% 0x38))));
    rt.r[0] = pal;
    rt.r[1] = @bitCast(x);
    rt.r[2] = @bitCast(y);
    rt.r[3] = oam_ptr;
    _ = abi.call(sprite_anim.oamEnqueueLayeredEntryAbi, 0);
    rt.r[13] +%= 0xC;
}

pub fn stateEnqueueLayeredAnimOamAbi() callconv(.c) void {
    if (!abi.enter(0x0801A420)) return;
    const saved_lr = rt.r[14];
    const idx = rt.r[0];
    const mode = rt.r[1];
    abi.write16(abi.read32(0x0801A470), @truncate(idx));
    const entry = abi.read32(0x0801A474) +% (idx *% 0x4C);
    var pc_ptr = abi.read32(entry +% 0x8);
    if (pc_ptr == 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const mask_all = abi.read32(0x0801A478);
    const mask_hi = abi.read32(0x0801A47C);

    while (pc_ptr != 0) {
        const op: u32 = abi.read16(pc_ptr);
        const tag: i32 = @bitCast(op & mask_hi);
        const val = op & mask_all;

        if (tag == 0x2000) {
            pc_ptr = abi.read32(entry +% 0x4) +% (val << 1);
            continue;
        }
        if (tag < 0x2000) {
            if (tag == 0) {
                if (mode != 0) {
                    const prev = abi.read16(entry +% 0x1C);
                    const next_cnt: u16 = @truncate(if (sext16i(prev) == 0) (val -% 1) else (prev -% 1));
                    abi.write16(entry +% 0x1C, next_cnt);
                    if (sext16i(next_cnt) == 0) {
                        abi.write32(entry +% 0x8, pc_ptr +% 2);
                    }
                }
                break;
            }
            if (tag == 0x1000) {
                const frame = op & 0xFF;
                abi.write16(entry +% 0x24, @truncate(frame));
                pc_ptr +%= 2;
                if (mode == 0) {
                    enqueueLayeredSprite(entry, frame, 0x0801A53C);
                }
                continue;
            }
            continue;
        }

        if (tag == 0xE000) {
            abi.write32(entry +% 0x2C, val);
            pc_ptr +%= 2;
            abi.write32(entry +% 0x8, pc_ptr);
            continue;
        }
        if (tag == 0xF000) {
            const sub: i32 = @bitCast(op & 0xF00);
            if (sub == 0xA00) {
                abi.write8(entry +% 0x1E, @truncate(op));
                pc_ptr +%= 2;
                continue;
            }
            if (sub < 0xA00) {
                if (sub == 0x900) {
                    pc_ptr +%= 2;
                    abi.write32(entry +% 0x8, pc_ptr);
                }
                continue;
            }
            if (sub == 0xE00) {
                if (mode != 0) {
                    rt.r[0] = idx;
                    _ = abi.call(stateReleaseAnimatorSlotWrapAbi, 0);
                }
                break;
            }
            if (sub == 0xF00) {
                abi.write32(entry +% 0x8, pc_ptr);
                if (mode == 0) {
                    enqueueLayeredSprite(entry, abi.read16(entry +% 0x24), 0x0801A5DC);
                }
                break;
            }
        }
    }
    rt.recompReturn(saved_lr);
}

fn syncFlashSectorRange(
    base_ptr_addr: u32,
    src_ptr_addr: u32,
    clear_ptr_addr: u32,
    flag_mask: u8,
    flag_expected: u8,
) void {
    var i: u32 = 0;
    while (i <= 0xF) : (i += 1) {
        const base = abi.read32(base_ptr_addr);
        const flag_addr = base +% 0x20 +% i;
        const flags: u8 = @truncate(abi.read8(flag_addr));
        if ((flags & flag_mask) != flag_expected) continue;
        if (abi.read8(base +% i) != 0) continue;

        const r9_addr = base +% 0x40 +% i;
        const r6_addr = base +% 0x10 +% i;
        const r10_ptr = abi.read32(src_ptr_addr);

        var attempt: u32 = 0;
        while (attempt <= 3) : (attempt += 1) {
            rt.r[0] = i;
            rt.r[1] = base;
            _ = abi.call(co.coFlashCallbackInvokeR1Abi, 0);

            rt.r[0] = i;
            _ = abi.call(stateFlashSectorWriteVerifyAAbi, 0);
            if (rt.r[0] != 0) {
                abi.write8(r9_addr, @truncate(abi.read8(r10_ptr)));
                const slot_addr = base +% 0x10 +% i;
                abi.write8(slot_addr, @truncate(abi.read8(slot_addr) | 0xFF));
                abi.write8(r6_addr, @truncate(abi.read8(r6_addr) | 0xFF));
                abi.write8(flag_addr, @truncate(abi.read8(flag_addr) | 0x4));
                const clear_base = abi.read32(clear_ptr_addr);
                abi.write32(clear_base +% (i << 2), 0);
                break;
            }
        }
    }
}

fn saveFlashSyncCore() void {
    abi.write32(abi.read32(0x0801AE04), 0);
    rt.r[0] = abi.read32(abi.read32(0x0801AE08));
    _ = abi.call(math.callViaR0, 0);

    rt.r[0] = abi.read32(abi.read32(0x0801AE10));
    rt.r[1] = abi.read32(abi.read32(0x0801AE0C));
    _ = abi.call(math.callViaR1, 0);
    const r4 = rt.r[0];

    const flags_base = abi.read32(0x0801AE14);
    for (0..16) |i| {
        const addr = flags_base +% @as(u32, @truncate(i));
        abi.write8(addr, @truncate(abi.read8(addr) & 0xF7));
    }

    rt.r[0] = 0xFF;
    _ = abi.call(co.coSaveSlotReadPayloadAbi, 0);
    if ((rt.r[0] << 16) == abi.read32(0x0801AE18)) {
        rt.r[0] = 0;
        rt.r[1] = abi.read32(abi.read32(0x0801AE10));
        rt.r[2] = r4;
        _ = abi.call(stateSaveFlashEraseAndSyncAbi, 0);
    } else {
        const base = abi.read32(0x0801AEC8);
        for (0..16) |i| {
            const addr = base +% 0x20 +% @as(u32, @truncate(i));
            const val = abi.read8(addr);
            if ((val & 0x10) != 0) {
                abi.write8(addr, @truncate((val | 0x8) & 0xEF));
            }
        }
    }

    rt.r[0] = 0;
    _ = abi.call(co.coSaveSlotReadPayloadAbi, 0);

    syncFlashSectorRange(0x0801AEC8, 0x0801AECC, 0x0801AED0, 0x18, 0x00);
    syncFlashSectorRange(0x0801AF64, 0x0801AF68, 0x0801AF6C, 0x18, 0x10);

    const base = abi.read32(0x0801AFC4);
    for (0..16) |i| {
        const idx: u32 = @truncate(i);
        if ((abi.read8(base +% 0x20 +% idx) & 0x8) != 0) continue;
        if (abi.read8(base +% idx) == 0xFF) continue;
        abi.write8(base +% 0x10 +% idx, @truncate(abi.read8(base +% 0x10 +% idx) | 0xFF));
        abi.write8(base +% idx, @truncate(abi.read8(base +% idx) | 0xFF));
    }
}

pub fn stateSaveFlashSyncPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0801AD94)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = abi.read8(abi.read32(0x0801ADFC));
    rt.r[1] = abi.read32(abi.read32(0x0801AE00));
    _ = abi.call(co.coFlashTimerInitAbi, 0);
    saveFlashSyncCore();
    rt.recompReturn(saved_lr);
}

pub fn stateSaveFlashSyncSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0801ADAC)) return;
    const saved_lr = rt.r[14];
    saveFlashSyncCore();
    rt.recompReturn(saved_lr);
}

fn enqueueTransformSprite(entry: u32, frame_idx: u32) void {
    if ((abi.read8(entry +% 0x31) & 0x10) != 0) return;
    const oam_ptr = abi.read32(abi.read32(entry +% 0x20) +% (frame_idx << 2));
    const x_fixed: i32 = @bitCast(abi.read32(entry +% 0x14) +% abi.read32(entry +% 0xC));
    const y_fixed: i32 = @bitCast(abi.read32(entry +% 0x18) +% abi.read32(entry +% 0x10));

    rt.r[13] -%= 0x14;
    abi.write32(rt.r[13] +% 0x0, abi.read8(entry +% 0x1E));
    abi.write32(rt.r[13] +% 0x4, abi.read8(entry +% 0x28));
    abi.write32(rt.r[13] +% 0x8, abi.read32(entry +% 0x30));
    abi.write32(rt.r[13] +% 0xC, abi.read32(entry +% 0x34));
    abi.write32(rt.r[13] +% 0x10, @bitCast(sext16i(abi.read16(entry +% 0x38))));
    rt.r[0] = abi.read16(entry +% 0x26);
    rt.r[1] = @bitCast(@divTrunc(x_fixed, 256));
    rt.r[2] = @bitCast(@divTrunc(y_fixed, 256));
    rt.r[3] = oam_ptr;
    _ = abi.call(stateEnqueueOamDepthOrSimpleAbi, 0);
    rt.r[13] +%= 0x14;
}

pub fn stateUpdateOamSpriteTransformAbi() callconv(.c) void {
    if (!abi.enter(0x08019B04)) return;
    const saved_lr = rt.r[14];
    const idx = rt.r[0];
    const mode = rt.r[1];
    abi.write16(abi.read32(0x08019B64), @truncate(idx));
    const entry = abi.read32(0x08019B68) +% (idx *% 0x4C);
    var pc_ptr = abi.read32(entry +% 0x8);
    if (pc_ptr == 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const mask_hi = abi.read32(0x08019B6C);
    while (pc_ptr != 0) {
        const op: u32 = abi.read16(pc_ptr);
        const tag: i32 = @bitCast(op & mask_hi);

        if (tag == 0x5000) {
            const sub = op & abi.read32(0x08019CA4);
            pc_ptr +%= 2;
            const flags2 = abi.read16(entry +% 0x2);
            if (sub != 0) {
                if ((flags2 & 0x8) == 0) {
                    abi.write16(entry +% 0x2, @truncate(flags2 | 0x8));
                    rt.r[0] = abi.read8(entry +% 0x28);
                    rt.r[2] = @bitCast(sext16i(abi.read16(pc_ptr)));
                    _ = abi.call(sprite_anim.oamQueueSetFieldsCToEAbi, 0);
                }
            } else if ((flags2 & 0x4) == 0) {
                abi.write16(entry +% 0x2, @truncate(flags2 | 0x4));
                rt.r[0] = abi.read8(entry +% 0x28);
                rt.r[1] = @bitCast(sext16i(abi.read16(pc_ptr)));
                _ = abi.call(sprite_anim.oamEntrySetAttrRefreshAbi, 0);
            }
            pc_ptr +%= 2;
            continue;
        }

        if (tag < 0x5000) {
            if (tag == 0x1000) {
                const frame = op & 0xFF;
                abi.write16(entry +% 0x24, @truncate(frame));
                pc_ptr +%= 2;
                if (mode == 0) {
                    enqueueTransformSprite(entry, frame);
                }
                continue;
            }
            if (tag == 0) {
                if (mode != 0) {
                    const prev = abi.read16(entry +% 0x1C);
                    const next_cnt: u16 = @truncate(if (sext16i(prev) != 0)
                        (prev -% 1)
                    else
                        ((op & abi.read32(0x08019BE8)) -% 1));
                    abi.write16(entry +% 0x1C, next_cnt);
                    if (sext16i(next_cnt) == 0) {
                        abi.write32(entry +% 0x8, pc_ptr +% 2);
                        abi.write16(entry +% 0x2, 0);
                    }
                }
                break;
            }
            if (tag == 0x2000) {
                const off = op & abi.read32(0x08019BFC);
                pc_ptr = abi.read32(entry +% 0x4) +% (off << 1);
            }
            continue;
        }

        if (tag == 0xD000) {
            abi.write16(entry +% 0x26, @truncate(op & abi.read32(0x08019D90)));
            pc_ptr +%= 2;
            continue;
        }
        if (tag < 0xD000) {
            if (tag == 0x6000) {
                const sub = op & abi.read32(0x08019D28);
                pc_ptr +%= 2;
                const arg0 = sext16i(abi.read16(pc_ptr));
                pc_ptr +%= 2;
                const flags2 = abi.read16(entry +% 0x2);
                if (sub != 0) {
                    if ((flags2 & 0x20) == 0) {
                        abi.write16(entry +% 0x2, @truncate(flags2 | 0x20));
                        const d0 = sext16i(@bitCast(math.divSigned32(arg0 << 8, 100)));
                        const d1 = sext16i(@bitCast(math.divSigned32(sext16i(abi.read16(pc_ptr)) << 8, 100)));
                        rt.r[0] = abi.read8(entry +% 0x28);
                        rt.r[1] = op;
                        rt.r[2] = @bitCast(d0);
                        rt.r[3] = @bitCast(d1);
                        _ = abi.call(sprite_anim.oamQueueSetFields6ToAAbi, 0);
                    }
                } else if ((flags2 & 0x10) == 0) {
                    abi.write16(entry +% 0x2, @truncate(flags2 | 0x10));
                    const d0 = sext16i(@bitCast(math.divSigned32(arg0 << 8, 100)));
                    const d1 = sext16i(@bitCast(math.divSigned32(sext16i(abi.read16(pc_ptr)) << 8, 100)));
                    rt.r[0] = abi.read8(entry +% 0x28);
                    rt.r[1] = @bitCast(d0);
                    rt.r[2] = @bitCast(d1);
                    _ = abi.call(sprite_anim.oamEntrySetPosRefreshAbi, 0);
                }
                pc_ptr +%= 2;
            }
            continue;
        }

        if (tag == 0xE000) {
            abi.write32(entry +% 0x2C, op & abi.read32(0x08019D80));
            pc_ptr +%= 2;
            abi.write32(entry +% 0x8, pc_ptr);
            continue;
        }
        if (tag == 0xF000) {
            const sub: i32 = @bitCast(op & 0xF00);
            if (sub == 0xA00) {
                abi.write8(entry +% 0x1E, @truncate(op));
                pc_ptr +%= 2;
                continue;
            }
            if (sub == 0x900) {
                pc_ptr +%= 2;
                abi.write32(entry +% 0x8, pc_ptr);
                continue;
            }
            if (sub == 0xE00) {
                if (mode != 0) {
                    rt.r[0] = idx;
                    _ = abi.call(stateReleaseAnimatorSlotWrapAbi, 0);
                }
                break;
            }
            if (sub == 0xF00) {
                abi.write32(entry +% 0x8, pc_ptr);
                if (mode == 0) {
                    enqueueTransformSprite(entry, abi.read16(entry +% 0x24));
                }
                break;
            }
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn stateSaveFlashEraseAndSyncAbi() callconv(.c) void {
    if (!abi.enter(0x0801A7A4)) return;
    const saved_lr = rt.r[14];
    var tag: u32 = rt.r[0] & 0xFF;
    var rem_size: i32 = @bitCast(rt.r[2]);

    rt.r[0] = abi.read8(abi.read32(0x0801A7E4));
    rt.r[1] = abi.read32(abi.read32(0x0801A7E8));
    _ = abi.call(co.coFlashTimerInitAbi, 0);

    var free_sectors: [16]u8 = undefined;
    var used_mask: [16]u8 = @splat(0);
    var free_count: u8 = 0;

    const sector_tbl = abi.read32(0x0801A7EC);
    for (0..16) |i| {
        const idx: u32 = @truncate(i);
        const b = abi.read8(sector_tbl +% idx);
        if (b == tag or b == 0) {
            abi.write8(sector_tbl +% 0x10 +% idx, 0xFF);
        } else if (b == 0xFF) {
            free_sectors[free_count] = @truncate(idx);
            free_count +%= 1;
        }
    }

    const wear_tbl = abi.read32(0x0801A8F0);
    if (free_count > 1) {
        var i: usize = 0;
        while (i < free_count - 1) : (i += 1) {
            var j: usize = i + 1;
            while (j < free_count) : (j += 1) {
                const wi = abi.read32(wear_tbl +% (@as(u32, free_sectors[i]) << 2));
                const wj = abi.read32(wear_tbl +% (@as(u32, free_sectors[j]) << 2));
                if (wj < wi) {
                    const tmp = free_sectors[i];
                    free_sectors[i] = free_sectors[j];
                    free_sectors[j] = tmp;
                }
            }
        }
    }

    while (true) {
        var chunk_sizes: [16]u32 = undefined;
        var chunk_offsets: [16]u32 = undefined;
        var chunk_count: i32 = 0;
        var cur_off: u32 = 0;

        while (rem_size != 0) {
            var max_chunk: i32 = @bitCast(abi.read32(0x0801A8F4));
            if (chunk_count == 0 and tag == 0) {
                max_chunk -%= 0x10;
            }
            const take = if (max_chunk <= rem_size) max_chunk else rem_size;
            rem_size -%= take;
            chunk_sizes[@intCast(chunk_count)] = @bitCast(take);
            chunk_offsets[@intCast(chunk_count)] = cur_off;
            cur_off +%= @bitCast(take);
            chunk_count += 1;
        }

        var chunk_idx: i32 = chunk_count - 1;
        if (chunk_idx >= 0) {
            const sector_hdr_base = abi.read32(0x0801A8F8);
            const flash_buf = abi.read32(0x0801A8FC);
            const flash_state = abi.read32(0x0801A900);
            var fail_streak: u8 = 0;
            var cur_sector: u32 = 0;

            while (chunk_idx >= 0) {
                if (fail_streak == 0) {
                    if (free_count == 0) {
                        for (0..16) |k| {
                            const idx: u32 = @truncate(k);
                            abi.write8(sector_hdr_base +% 0x10 +% idx, @truncate(abi.read8(sector_hdr_base +% idx)));
                        }
                        rt.r[0] = 1;
                        rt.recompReturn(saved_lr);
                        return;
                    }
                    free_count -%= 1;
                    cur_sector = free_sectors[free_count];
                } else if (fail_streak == 4) {
                    const bad_addr = abi.read32(0x0801A904) +% cur_sector;
                    abi.write8(bad_addr, @truncate(abi.read8(bad_addr) | 0x2));
                    fail_streak = 0;
                    continue;
                }

                fail_streak +%= 1;
                const seq_ptr = abi.read32(0x0801A98C) +% (cur_sector << 2);
                const seq_val = abi.read32(seq_ptr);
                if (seq_val != 0xFFFFFFFF) {
                    abi.write32(seq_ptr, seq_val +% 1);
                }

                abi.write8(abi.read32(0x0801A990) +% 0x10 +% cur_sector, @truncate(tag));
                const fill_end = abi.read32(0x0801A994);
                var fill_i: u32 = 0;
                while (fill_i <= fill_end) : (fill_i += 1) {
                    abi.write8(flash_buf +% fill_i, 0xFF);
                }

                abi.write32(flash_buf, abi.read32(0x0801A99C));
                const magic_addr = abi.read32(0x0801A990) +% 0x40 +% cur_sector;
                if (abi.read8(magic_addr) == 0x55) {
                    abi.write8(flash_buf +% 4, 0x55);
                    abi.write8(flash_buf +% abi.read32(0x0801A994), 0xAA);
                } else {
                    abi.write8(flash_buf +% 4, 0xAA);
                    abi.write8(flash_buf +% abi.read32(0x0801AA60), 0x55);
                }

                abi.write8(flash_buf +% 5, 9);
                abi.write8(flash_buf +% 6, 0);
                abi.write8(flash_buf +% 7, 0xFF);
                abi.write32(flash_buf +% 8, abi.read32(abi.read32(0x0801AA64)));
                const seq_byte: u32 = @as(u32, @bitCast(chunk_idx << 4)) +% @as(u32, @bitCast(chunk_count)) -% 1;
                abi.write8(flash_buf +% 0xC, @truncate(seq_byte));
                abi.write8(flash_buf +% 0xD, @truncate(tag));
                const cur_offset = chunk_offsets[@intCast(chunk_idx)];
                abi.write16(flash_buf +% 0xE, @truncate(cur_offset));

                const state_dst_base = abi.read32(0x0801AA68) +% 0x10;
                for (0..16) |w| {
                    const w_off: u32 = @as(u32, @truncate(w)) << 2;
                    abi.write32(state_dst_base +% w_off, abi.read32(flash_state +% 0x40 +% w_off));
                }

                const cur_len: i32 = @bitCast(chunk_sizes[@intCast(chunk_idx)]);
                abi.write16(flash_buf +% 0x50, @truncate(@as(u32, @bitCast(cur_len))));
                if (cur_len > 0) {
                    const payload_src = abi.read32(abi.read32(0x0801AA6C)) +% cur_offset;
                    var k: u32 = 0;
                    while (k < @as(u32, @bitCast(cur_len))) : (k += 1) {
                        abi.write8(flash_buf +% 0x52 +% k, @truncate(abi.read8(payload_src +% k)));
                    }
                }

                if (chunk_idx == 0) {
                    if (tag == 0) {
                        const copy_base = abi.read32(0x0801AA70);
                        for (0..16) |k| {
                            const k32: u32 = @truncate(k);
                            abi.write8(copy_base +% k32, @truncate(abi.read8(copy_base +% k32 +% 0x10)));
                        }
                    }
                    if (abi.read32(abi.read32(0x0801AA64)) != 0) {
                        const dst = abi.read32(0x0801AB30);
                        const src = abi.read32(0x0801AB34);
                        for (0..16) |k| {
                            const k32: u32 = @truncate(k);
                            abi.write8(dst +% k32, @truncate(abi.read8(src +% k32)));
                        }
                    } else {
                        const base_out = abi.read32(0x0801AA68) +% abi.read32(0x0801AA74);
                        const map_src = abi.read32(0x0801AA8C);
                        for (0..16) |k| {
                            const k32: u32 = @truncate(k);
                            if (used_mask[k] != 0 or k32 == cur_sector) {
                                abi.write8(base_out +% k32, @truncate(abi.read8(map_src +% k32)));
                            } else {
                                abi.write8(base_out +% k32, 0xFF);
                            }
                        }
                    }
                }

                var csum: u8 = 0;
                const csum_len = abi.read32(0x0801AB38);
                const csum_base = abi.read32(0x0801AB3C);
                var ci: u32 = 0;
                while (ci <= csum_len) : (ci += 1) {
                    csum +%= @truncate(abi.read8(csum_base +% ci));
                }
                abi.write8(flash_buf +% 0x6, csum);
                abi.write8(flash_buf +% 0x7, ~csum);

                rt.r[0] = cur_sector;
                _ = abi.call(co.coPortraitStepClusterAbi, 0);
                rt.r[0] = cur_sector;
                rt.r[1] = flash_buf;
                _ = abi.call(co.coFlashSectorEraseAbi, 0);

                if (rt.r[0] == 0) {
                    const flag_addr = abi.read32(0x0801AB40) +% cur_sector;
                    abi.write8(flag_addr, @truncate((abi.read8(flag_addr) | 0x8) & 0xFB));
                    abi.write8(sector_hdr_base +% 0x30 +% cur_sector, @truncate(abi.read8(flash_buf +% 0xC)));
                    abi.write8(sector_hdr_base +% 0x40 +% cur_sector, @truncate(abi.read8(flash_buf +% abi.read32(0x0801AB38))));
                    abi.write32(abi.read32(0x0801AB44) +% (cur_sector << 2), abi.read32(flash_buf +% 0x8));
                    fail_streak = 0;
                    used_mask[cur_sector] = 1;
                    chunk_idx -= 1;
                } else {
                    abi.write8(sector_hdr_base +% 0x10 +% cur_sector, 0xFF);
                    abi.write8(sector_hdr_base +% 0x40 +% cur_sector, @truncate(abi.read8(flash_buf +% abi.read32(0x0801AB9C))));
                    fail_streak +%= 1;
                }
            }
        }

        const g_ptr = abi.read32(0x0801ABA0);
        const g_val = abi.read32(g_ptr);
        if (g_val <= 0xFFFFFFFE) {
            abi.write32(g_ptr, g_val +% 1);
        }
        if (tag == 0) {
            rt.r[0] = 0;
            rt.recompReturn(saved_lr);
            return;
        }
        tag = 0;
        rt.r[0] = abi.read32(abi.read32(0x0801ABA8));
        rt.r[1] = abi.read32(abi.read32(0x0801ABA4));
        _ = abi.call(math.callViaR1, 0);
        rem_size = @bitCast(rt.r[0]);
    }
}

pub fn stateCheckNoCombatAnimActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0801820C)) return;
    const saved_lr = rt.r[14];
    const idx = sext16i(rt.r[0]);
    _ = abi.call(battle.combat_flow.isNoCombatAnimationProcActive, 0);
    if ((rt.r[0] & 0xFF) == 0) {
        const ptr = abi.read32(0x0801823C) +% 0x4 +% @as(u32, @bitCast(idx *% 24));
        abi.write32(ptr, abi.read32(ptr) +% 0x10);
    }
    rt.r[0] = 0;
    rt.recompReturn(saved_lr);
}

pub fn stateScriptPoolLookupAAbi() callconv(.c) void {
    if (!abi.enter(0x0801833C)) return;
    const base = abi.read32(0x08018358);
    for (0..10) |i| {
        if (abi.read32(base +% (@as(u32, @truncate(i)) *% 24)) != 0) {
            rt.r[0] = 1;
            abi.retLr();
            return;
        }
    }
    rt.r[0] = 0;
    abi.retLr();
}

pub fn stateScriptPoolLookupBAbi() callconv(.c) void {
    if (!abi.enter(0x0801836C)) return;
    const target = rt.r[0];
    const base = abi.read32(0x08018388);
    for (0..10) |i| {
        if (abi.read32(base +% (@as(u32, @truncate(i)) *% 24)) == target) {
            rt.r[0] = @truncate(i);
            abi.retLr();
            return;
        }
    }
    rt.r[0] = 0xFFFFFFFF;
    abi.retLr();
}

pub fn stateInvokeR0AndStepCounterAbi() callconv(.c) void {
    if (!abi.enter(0x08018CC8)) return;
    const saved_lr = rt.r[14];
    const slot: u32 = abi.read16(abi.read32(0x08018CF8));
    const players = abi.read32(abi.read32(0x08018CFC));
    if (abi.read8(players +% (slot *% 0x68) +% 0x1B) != 2) {
        const cb = abi.read32(abi.read32(0x08018D00));
        if (cb != 0) {
            rt.r[0] = cb;
            _ = abi.call(math.callViaR0, 0);
            if ((rt.r[0] & 0xFF) != 0) {
                _ = abi.call(stateIncrTurnSubCounterAAbi, 0);
            }
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn stateInvokeR4WithModeAbi() callconv(.c) void {
    if (!abi.enter(0x08018D2C)) return;
    const saved_lr = rt.r[14];
    const map_idx: u32 = abi.read8(abi.read32(0x08018D58) +% 0x2);
    const entry_addr = abi.read32(0x08018D54) +% 0x10 +% (map_idx *% 0x3C);
    const cb = abi.read32(entry_addr);
    rt.r[0] = entry_addr;
    _ = abi.call(stateWinOverlayFlagSetCAbi, 0);
    if (cb != 0) {
        rt.r[4] = cb;
        _ = clusters.callViaR4Call(0);
    }
    rt.recompReturn(saved_lr);
}

pub fn stateInvokeCallbackR0Abi() callconv(.c) void {
    if (!abi.enter(0x08018D5C)) return;
    const saved_lr = rt.r[14];
    const map_idx: u32 = abi.read8(abi.read32(0x08018D80) +% 0x2);
    const cb = abi.read32(abi.read32(0x08018D7C) +% 0x14 +% (map_idx *% 0x3C));
    if (cb != 0) {
        rt.r[0] = cb;
        _ = abi.call(math.callViaR0, 0);
    }
    rt.recompReturn(saved_lr);
}

pub fn stateInvokeR4HelperAbi() callconv(.c) void {
    if (!abi.enter(0x08018F94)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const slot_idx: u32 = abi.read8(proc_ptr +% 0x40);
    const item_idx: u32 = abi.read8(proc_ptr +% 0x30 +% slot_idx);
    const cb = abi.read32(abi.read32(proc_ptr +% 0x20) +% (item_idx << 5) +% 0xC);
    if (cb != 0) {
        rt.r[0] = item_idx;
        rt.r[1] = slot_idx;
        rt.r[2] = abi.read8(proc_ptr +% 0x24 +% item_idx);
        rt.r[4] = cb;
        _ = clusters.callViaR4Call(0);
    }
    rt.recompReturn(saved_lr);
}

pub fn stateRefreshProcScriptHandleAbi() callconv(.c) void {
    if (!abi.enter(0x0801926C)) return;
    const saved_lr = rt.r[14];
    const ptr = abi.read32(0x08019284);
    const sum = abi.read8(ptr +% 0x1) +% abi.read8(ptr);
    if (sum == 0) {
        _ = abi.call(proc.procScriptDispatchHandleAbi, 0);
    }
    rt.recompReturn(saved_lr);
}

pub fn stateReadLinkFxPanelStateAbi() callconv(.c) void {
    if (!abi.enter(0x08019A1C)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = abi.read32(0x08019A64);
    _ = abi.call(battle.fx.linkFxPanelStateReadAbi, 0);
    const panel = rt.r[0];
    if (panel != 0) {
        const dst_ptr_addr = abi.read32(0x08019A68);
        const dst = abi.read32(dst_ptr_addr);
        abi.write32(dst +% 0x4, abi.read32(panel +% 0x20));
        abi.write8(dst +% 0x2, @truncate(abi.read8(panel +% 0x40)));
        abi.write8(dst +% 0x0, @truncate(abi.read16(panel +% 0x48)));
        abi.write8(dst +% 0x1, @truncate(abi.read16(panel +% 0x4A)));
        abi.write8(dst +% 0x3, @truncate(abi.read8(panel +% 0x4C)));
        abi.write32(dst_ptr_addr, dst +% 0x8);
    }
    rt.recompReturn(saved_lr);
}

fn stepAnimatorSlots(
    count_ptr_addr: u32,
    base_ptr_addr: u32,
    step_fn: *const fn () callconv(.c) void,
) void {
    const base = abi.read32(base_ptr_addr);
    var i: i32 = 0;
    while (i < @as(i32, @bitCast(abi.read32(abi.read32(count_ptr_addr))))) : (i += 1) {
        const idx: u32 = @bitCast(i);
        if (abi.read32(base +% (idx *% 0x4C)) != 0) {
            rt.r[0] = idx;
            rt.r[1] = 1;
            _ = abi.call(step_fn, 0);
        }
    }
}

pub fn stateReleaseAnimatorSlotWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08019FA8)) return;
    const saved_lr = rt.r[14];
    const slot = rt.r[0];
    const entry = abi.read32(0x08019FC8) +% (slot *% 0x4C);
    const val = sext16i(abi.read16(entry +% 0x38));
    if (val == -1) {
        rt.r[0] = slot;
        _ = abi.call(stateReleaseAnimatorSlotCoreAbi, 0);
    } else {
        rt.r[0] = @bitCast(val);
        _ = abi.call(proc.procSlotReleaseAbi, 0);
    }
    rt.recompReturn(saved_lr);
}

pub fn stateUpdatePrimaryOamTransformAbi() callconv(.c) void {
    if (!abi.enter(0x0801A06C)) return;
    stepAnimatorSlots(0x0801A0A0, 0x0801A0A4, stateUpdateOamSpriteTransformAbi);
    abi.retLr();
}

pub fn stateAnimatorPosQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0801A124)) return;
    const out_x = rt.r[1];
    const out_y = rt.r[2];
    const entry = abi.read32(0x0801A158) +% (rt.r[0] *% 0x4C);
    const x_fixed: i32 = @bitCast(abi.read32(entry +% 0x14) +% abi.read32(entry +% 0xC));
    const y_fixed: i32 = @bitCast(abi.read32(entry +% 0x18) +% abi.read32(entry +% 0x10));
    abi.write16(out_x, @truncate(@as(u32, @bitCast(@divTrunc(x_fixed, 256)))));
    abi.write16(out_y, @truncate(@as(u32, @bitCast(@divTrunc(y_fixed, 256)))));
    abi.retLr();
}

pub fn stateStepAnimatorSlotCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0801A15C)) return;
    const out_x = rt.r[1];
    const out_y = rt.r[2];
    const entry = abi.read32(0x0801A180) +% (rt.r[0] *% 0x4C);
    const x_fixed: i32 = @bitCast(abi.read32(entry +% 0x14));
    const y_fixed: i32 = @bitCast(abi.read32(entry +% 0x18));
    abi.write16(out_x, @truncate(@as(u32, @bitCast(@divTrunc(x_fixed, 256)))));
    abi.write16(out_y, @truncate(@as(u32, @bitCast(@divTrunc(y_fixed, 256)))));
    abi.retLr();
}

pub fn stateEnqueueAnimOamWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0801A660)) return;
    stepAnimatorSlots(0x0801A694, 0x0801A698, stateEnqueueLayeredAnimOamAbi);
    abi.retLr();
}

pub fn stateIdentifyFlashChipAbi() callconv(.c) void {
    if (!abi.enter(0x0801AFC8)) return;
    const saved_lr = rt.r[14];
    const dst = abi.read32(0x0801AFDC);
    _ = abi.call(save_flash.identifyFlashChip, 0);
    const detected = (rt.r[0] & 0xFF) != 0;
    const out: u8 = if (detected) 0 else 1;
    abi.write8(dst, out);
    rt.r[0] = out;
    rt.recompReturn(saved_lr);
}

pub fn stateForwardMenuLookupAbi() callconv(.c) void {
    if (!abi.enter(0x08018098)) return;
    const saved_lr = rt.r[14];
    const idx = sext16i(rt.r[0]);
    const base = abi.read32(0x080180B4);
    const slot_ptr = base +% 0x4 +% @as(u32, @bitCast(idx *% 24));
    var entry_ptr = abi.read32(abi.read32(slot_ptr) +% 0x4);
    while (true) {
        const key = abi.read8(entry_ptr);
        if (key == 0xFF) break;
        rt.r[0] = 2;
        rt.r[1] = key;
        rt.r[2] = abi.read32(entry_ptr +% 0x4);
        _ = abi.call(menu.setup.menuGuardInsertOrUpdateAbi, 0);
        entry_ptr +%= 0x8;
    }
    const slot2_ptr = abi.read32(0x080180E8) +% 0x4 +% @as(u32, @bitCast(idx *% 24));
    abi.write32(slot2_ptr, abi.read32(slot2_ptr) +% 0x10);
    rt.r[0] = 1;
    rt.recompReturn(saved_lr);
}

pub fn stateLoadScriptResourceAbi() callconv(.c) void {
    if (!abi.enter(0x08018184)) return;
    const saved_lr = rt.r[14];
    const idx = sext16i(rt.r[0]);
    if (abi.read8(abi.read32(0x080181CC)) != 1) {
        rt.r[0] = abi.read32(0x080181D0);
        _ = abi.call(stateLookupTextResourceAbi, 0);
        const res = rt.r[0];
        const slot_ptr = abi.read32(0x080181D4) +% 0x4 +% @as(u32, @bitCast(idx *% 24));
        abi.write32(res +% 0x14, abi.read32(slot_ptr));
    }
    const slot2_ptr = abi.read32(0x080181D4) +% 0x4 +% @as(u32, @bitCast(idx *% 24));
    abi.write32(slot2_ptr, abi.read32(slot2_ptr) +% 0x10);
    rt.r[0] = 1;
    rt.recompReturn(saved_lr);
}

pub fn stateResolveAssetStringAbi() callconv(.c) void {
    if (!abi.enter(0x080183C0)) return;
    const saved_lr = rt.r[14];
    const target = rt.r[0];
    const base = abi.read32(0x080183E4);
    for (0..10) |i| {
        const idx: i32 = @intCast(i);
        if (abi.read32(base +% @as(u32, @bitCast(idx *% 24))) == target) {
            rt.r[0] = @bitCast(idx);
            _ = abi.call(stateScriptPoolHelperAbi, 0);
            rt.r[0] = @bitCast(idx);
            rt.recompReturn(saved_lr);
            return;
        }
    }
    rt.r[0] = 0xFFFFFFFF;
    rt.recompReturn(saved_lr);
}

pub fn stateLookupTextResourceAbi() callconv(.c) void {
    if (!abi.enter(0x08018400)) return;
    const saved_lr = rt.r[14];
    const src = rt.r[0];
    _ = abi.call(stateClearScriptGlobalWordAbi, 0);
    rt.r[0] = 0;
    _ = abi.call(stateScriptPoolLookupBAbi, 0);
    const idx = sext16i(rt.r[0]);
    if (idx == -1) {
        rt.r[0] = 0;
    } else {
        const entry = abi.read32(0x08018440) +% @as(u32, @bitCast(idx *% 24));
        abi.write32(entry +% 0x0, src);
        abi.write32(entry +% 0x8, 0);
        abi.write32(entry +% 0x4, src);
        abi.write16(entry +% 0xC, 0);
        rt.r[0] = entry;
    }
    rt.recompReturn(saved_lr);
}

pub fn stateInvokeCallbackR1Abi() callconv(.c) void {
    if (!abi.enter(0x0801844C)) return;
    const saved_lr = rt.r[14];
    const idx = sext16i(rt.r[0]);
    const base = abi.read32(0x080184B0);
    const entry = base +% @as(u32, @bitCast(idx *% 24));
    if (abi.read32(entry) == 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const cnt = abi.read16(entry +% 0xC);
    if (cnt != 0) {
        const next: u16 = @truncate(cnt -% 1);
        abi.write16(entry +% 0xC, next);
        if (next != 0) {
            rt.recompReturn(saved_lr);
            return;
        }
    }

    if (abi.read32(entry +% 0x8) != 0 or abi.read32(entry) == 0 or abi.read32(entry +% 0x4) == 0) {
        rt.recompReturn(saved_lr);
        return;
    }

    const table = abi.read32(0x080184B4);
    while (true) {
        const op_idx: u32 = abi.read8(abi.read32(entry +% 0x4));
        rt.r[0] = @bitCast(idx);
        rt.r[1] = abi.read32(table +% (op_idx << 2));
        _ = abi.call(math.callViaR1, 0);
        if ((rt.r[0] & 0xFFFF) == 0) break;
    }
    rt.recompReturn(saved_lr);
}

pub fn stateDispatchMenuPromptAbi() callconv(.c) void {
    if (!abi.enter(0x080184B8)) return;
    const saved_lr = rt.r[14];
    const table = abi.read32(0x08018524);
    const sentinel = abi.read32(0x08018528);
    if (abi.read16(table) == sentinel) {
        rt.recompReturn(saved_lr);
        return;
    }

    var i: i32 = 0;
    while (true) {
        rt.r[0] = abi.read8(table +% @as(u32, @bitCast(i << 1)));
        _ = abi.call(menu.setup.menuGuardLookupByteAbi, 0);
        if ((rt.r[0] & 0xFF) == 1) {
            const key_struct = abi.read32(abi.read32(0x0801852C));
            const mask: u16 = @truncate(~abi.read16(table +% @as(u32, @bitCast((i + 1) << 1))));
            abi.write16(key_struct +% 0x2, abi.read16(key_struct +% 0x2) & mask);
            abi.write16(key_struct +% 0x4, abi.read16(key_struct +% 0x4) & mask);
            abi.write16(key_struct +% 0x0, abi.read16(key_struct +% 0x0) & mask);
            abi.write16(key_struct +% 0x6, abi.read16(key_struct +% 0x6) & mask);
        }
        i += 2;
        if (abi.read16(table +% @as(u32, @bitCast(i << 1))) == sentinel) break;
    }
    rt.recompReturn(saved_lr);
}

pub fn stateCheckOverlayAndScriptLoadAbi() callconv(.c) void {
    if (!abi.enter(0x080185C8)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const key_ptr_addr = abi.read32(0x0801860C);
    if ((abi.read16(abi.read32(key_ptr_addr) +% 0xC) & 0x9) == 0) {
        rt.recompReturn(saved_lr);
        return;
    }
    _ = abi.call(proc.winPanelOverlayCheckAbi, 0);
    if ((rt.r[0] & 0xFF) != 0 and (abi.read16(abi.read32(key_ptr_addr) +% 0xC) & 0x8) != 0) {
        abi.write8(abi.read32(0x08018610), 1);
    }
    rt.r[0] = abi.read32(proc_ptr +% 0x28);
    _ = abi.call(cutscene.cutsceneScriptBufferLoadAbi, 0);
    rt.r[0] = abi.read32(proc_ptr +% 0x2C);
    _ = abi.call(math.callViaR0, 0);
    abi.write32(proc_ptr +% 0x8, 0);
    rt.recompReturn(saved_lr);
}

pub fn stateCloseOverlayPlaySfxLoadAbi() callconv(.c) void {
    if (!abi.enter(0x080186AC)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    const cur = sext16i(abi.read16(proc_ptr +% 0x1E));
    const key_ptr_addr = abi.read32(if (cur == 0) @as(u32, 0x080186F4) else @as(u32, 0x080186D0));

    if (cur == 0) {
        if ((abi.read16(abi.read32(key_ptr_addr) +% 0xC) & 0x12) != 0) {
            abi.write16(proc_ptr +% 0x1E, 1);
            rt.r[0] = proc_ptr;
            _ = abi.call(ui.dialogs.uiDlgCursorUpdate1Abi, 0);
            _ = sound.playSfxCall(0x67, 0);
            rt.recompReturn(saved_lr);
            return;
        }
    } else if (cur == 1) {
        if ((abi.read16(abi.read32(key_ptr_addr) +% 0xC) & 0x20) != 0) {
            abi.write16(proc_ptr +% 0x1E, 0);
            rt.r[0] = proc_ptr;
            _ = abi.call(ui.dialogs.uiDlgCursorUpdate1Abi, 0);
            _ = sound.playSfxCall(0x67, 0);
            rt.recompReturn(saved_lr);
            return;
        }
    }

    if ((abi.read16(abi.read32(key_ptr_addr) +% 0xC) & 0x1) != 0) {
        abi.write16(abi.read32(0x0801872C), abi.read16(proc_ptr +% 0x1E));
        rt.r[0] = abi.read32(proc_ptr +% 0x28);
        _ = abi.call(cutscene.cutsceneScriptBufferLoadAbi, 0);
        rt.r[0] = abi.read32(proc_ptr +% 0x2C);
        _ = abi.call(math.callViaR0, 0);
        rt.r[0] = abi.read8(abi.read32(0x08018730));
        _ = proc.clearProcSlotCall(0);
        _ = sound.playSfxCall(0x65, 0);
    }
    rt.recompReturn(saved_lr);
}

pub fn stateSpawnMapEntityHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08018734)) return;
    var ptr = rt.r[0];
    const sentinel = rt.r[1] & 0xFF;
    const count: u8 = @truncate(rt.r[2]);
    const stride = rt.r[3] & 0xFF;
    if (count == 0) {
        rt.r[0] = ptr;
        abi.retLr();
        return;
    }

    var seen: u8 = 0;
    while (true) {
        if (abi.read8(ptr) == sentinel) {
            ptr +%= 1;
            seen +%= 1;
            if (seen >= count) break;
        } else {
            ptr +%= stride;
        }
    }
    rt.r[0] = ptr;
    abi.retLr();
}

pub fn stateCheckArmyVictoryAndAdvanceAbi() callconv(.c) void {
    if (!abi.enter(0x08018D84)) return;
    const saved_lr = rt.r[14];
    const ally: u32 = rt.r[0] & 0xFF;
    const mode: u32 = rt.r[1] & 0xFF;
    const players_ptr_addr = abi.read32(0x08018DDC);

    var army: u8 = 1;
    while (army <= 4) : (army +%= 1) {
        const players = abi.read32(players_ptr_addr);
        if (abi.read8(players +% (@as(u32, army) *% 0x68) +% 0x26) != abi.read8(players +% (ally *% 0x68) +% 0x26)) {
            rt.r[0] = army;
            _ = abi.call(unit.records.isArmyAlive, 0);
            if ((rt.r[0] & 0xFF) != 0) {
                rt.r[0] = army;
                rt.r[1] = mode;
                _ = abi.call(battle.combat_flow.markArmyDefeated, 0);
            }
        }
    }

    _ = abi.call(battle.combat_flow.finishBattleAndAdvancePhase, 0);
    abi.write16(abi.read32(0x08018DE0), 0xE);
    rt.recompReturn(saved_lr);
}

pub fn stateAllocProcAndTransitionAbi() callconv(.c) void {
    if (!abi.enter(0x0801912C)) return;
    const saved_lr = rt.r[14];
    const proc_ptr = rt.r[0];
    _ = abi.call(statePlaySfxAndForwardAbi, 0);
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = proc_ptr;
        _ = abi.call(stateKillProcPlaySfxAndLockAbi, 0);
    }
    rt.r[0] = abi.read32(0x08019164);
    _ = proc.allocProcSlotCall(0);
    const slot: i8 = @bitCast(@as(u8, @truncate(rt.r[0])));
    if (slot != -1) {
        abi.write16(abi.read32(proc_ptr +% 0x44) +% 0x22, abi.read8(proc_ptr +% 0x40));
    }
    rt.recompReturn(saved_lr);
}

pub fn stateCursorBracketCountQueryAbi() callconv(.c) void {
    if (!abi.enter(0x08019288)) return;
    var ptr = rt.r[0];
    var width: u16 = 0;
    var had_break: u32 = 0;
    const tbl = abi.read32(0x080192B0);
    while (true) {
        const ch = abi.read8(ptr);
        if (ch == 0) break;
        if (ch <= 9) {
            width +%= 0x10;
            ptr +%= 2;
            had_break += 1;
        } else {
            if (width != 0 and had_break != 0) {
                width +%= 1;
            }
            width +%= @as(u16, @truncate(abi.read8(tbl +% ch)));
            ptr +%= 1;
        }
    }
    rt.r[0] = width;
    abi.retLr();
}

pub fn stateWindowLayoutSetupHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08019640)) return;
    const ptr = rt.r[0];
    const r1 = abi.read8(ptr +% 0x1);
    const r3: u8 = @truncate(r1 -% abi.read8(ptr +% 0x2));
    const r0 = abi.read8(ptr +% 0x0);
    if (r1 <= r0) {
        rt.r[0] = 0;
        abi.retLr();
        return;
    }

    const next0 = r0 +% 1;
    abi.write8(ptr +% 0x0, @truncate(next0));
    const cur3 = abi.read8(ptr +% 0x3);
    const diff: i32 = @as(i32, @intCast(next0)) - @as(i32, @intCast(cur3));
    if (diff > @as(i32, @intCast(abi.read8(ptr +% 0x5))) and cur3 <= r3) {
        abi.write8(ptr +% 0x3, @truncate(cur3 +% 1));
    }
    rt.r[0] = 1;
    abi.retLr();
}

fn copyWindowRowDataCore(
    dst_start: u32,
    count_u16: u16,
    pair_src_addr: u32,
    left_cap_addr: u32,
    right_cap_addr: u32,
) void {
    const pair_src = abi.read32(pair_src_addr);
    const pair0 = abi.read16(pair_src);
    const pair1 = abi.read16(pair_src +% 2);
    var dst = dst_start;
    abi.write16(dst, @truncate(abi.read32(left_cap_addr)));
    dst +%= 2;
    const mid_count = sext16i(count_u16) - 2;
    var i: i32 = 0;
    while (i < mid_count) : (i += 1) {
        abi.write16(dst, if ((i & 1) == 0) pair0 else pair1);
        dst +%= 2;
    }
    abi.write16(dst, @truncate(abi.read32(right_cap_addr)));
}

pub fn stateCopyWindowRowDataAAbi() callconv(.c) void {
    if (!abi.enter(0x08019678)) return;
    copyWindowRowDataCore(rt.r[0], @truncate(rt.r[1]), 0x080196C8, 0x080196CC, 0x080196D0);
    abi.retLr();
}

pub fn stateCopyWindowRowDataCAbi() callconv(.c) void {
    if (!abi.enter(0x0801977C)) return;
    copyWindowRowDataCore(rt.r[0], @truncate(rt.r[1]), 0x080197CC, 0x080197D0, 0x080197D4);
    abi.retLr();
}

pub fn stateUploadMapBgPaletteSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0801990C)) return;
    const saved_lr = rt.r[14];
    const slot: u32 = rt.r[0] & 0xFFFF;
    if (slot == 0) {
        rt.r[0] = abi.read32(0x08019924);
        rt.r[1] = 0x100;
        rt.r[2] = 0x20;
        _ = dma.copyPaletteCall(0);
    } else {
        const players_ptr_addr = abi.read32(0x08019964);
        const pal_off1 = (abi.read8(abi.read32(players_ptr_addr) +% (slot *% 0x68) +% 0x1A) -% 1) << 5;
        rt.r[0] = abi.read32(0x08019968) +% pal_off1;
        rt.r[1] = 0x100;
        rt.r[2] = 0x20;
        _ = dma.copyPaletteCall(0);

        const pal_off2 = (abi.read8(abi.read32(players_ptr_addr) +% (slot *% 0x68) +% 0x1A) -% 1) << 5;
        rt.r[0] = abi.read32(0x0801996C) +% pal_off2;
        rt.r[1] = 0x2E0;
        rt.r[2] = 0x20;
        _ = dma.copyPaletteCall(0);
    }
    rt.recompReturn(saved_lr);
}

pub fn stateOpenDefaultFramedWindowAbi() callconv(.c) void {
    if (!abi.enter(0x08019A6C)) return;
    const saved_lr = rt.r[14];
    const ptr_addr = abi.read32(0x08019AB0);
    var p = abi.read32(ptr_addr);
    if (p == abi.read32(0x08019AB4)) {
        rt.recompReturn(saved_lr);
        return;
    }
    p -%= 8;
    abi.write32(ptr_addr, p);

    const sext8ToU16 = struct {
        inline fn f(v: u8) u16 {
            return @bitCast(@as(i16, @as(i8, @bitCast(v))));
        }
    }.f;

    rt.r[0] = abi.read32(p +% 0x4);
    rt.r[1] = sext8ToU16(@truncate(abi.read8(p +% 0x0)));
    rt.r[2] = sext8ToU16(@truncate(abi.read8(p +% 0x1)));
    rt.r[3] = sext8ToU16(@truncate(abi.read8(p +% 0x3)));
    const arg4: u32 = sext8ToU16(@truncate(abi.read8(p +% 0x2)));
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], arg4);
    _ = abi.call(stateBuildWindowMenuPanelBAbi, 0);
    rt.r[13] +%= 4;
    rt.recompReturn(saved_lr);
}

pub fn stateEnqueueOamDepthOrSimpleAbi() callconv(.c) void {
    if (!abi.enter(0x08019ABC)) return;
    const saved_lr = rt.r[14];
    const flags = rt.r[0];
    const x = rt.r[1];
    const y = rt.r[2];
    const oam = rt.r[3];
    const sp0 = abi.read32(rt.r[13] +% 0x0);
    const sp4 = abi.read32(rt.r[13] +% 0x4);
    const sp8 = abi.read32(rt.r[13] +% 0x8);
    const sp12 = abi.read32(rt.r[13] +% 0xC);
    const sp16 = abi.read32(rt.r[13] +% 0x10);

    rt.r[13] -%= 0xC;
    if ((flags & 1) == 0) {
        abi.write32(rt.r[13] +% 0x0, sp8);
        abi.write32(rt.r[13] +% 0x4, sp12);
        abi.write32(rt.r[13] +% 0x8, @bitCast(sext16i(sp16)));
        rt.r[0] = sp0;
        rt.r[1] = x;
        rt.r[2] = y;
        rt.r[3] = oam;
        _ = abi.call(sprite_anim.oamEnqueueEntryBlendDepthAbi, 0);
    } else {
        abi.write32(rt.r[13] +% 0x0, sp4);
        rt.r[0] = sp0;
        rt.r[1] = x;
        rt.r[2] = y;
        rt.r[3] = oam;
        _ = abi.call(sprite_anim.oamEnqueueEntrySimpleAbi, 0);
    }
    rt.r[13] +%= 0xC;
    rt.recompReturn(saved_lr);
}

pub fn stateAllocOamQueueAndInitAbi() callconv(.c) void {
    if (!abi.enter(0x08019F18)) return;
    const saved_lr = rt.r[14];
    const a0 = rt.r[0];
    const a1 = rt.r[1];
    const a2 = rt.r[2];
    const a3 = rt.r[3];
    const start: i32 = @bitCast(abi.read32(rt.r[13] +% 0x0));
    const end: i32 = @bitCast(abi.read32(rt.r[13] +% 0x4));
    const base = abi.read32(0x08019F48);

    var i: i32 = start;
    while (i <= end) : (i += 1) {
        const idx: u32 = @bitCast(i);
        if (abi.read32(base +% (idx *% 0x4C)) == 0) {
            rt.r[13] -%= 4;
            abi.write32(rt.r[13], a3);
            rt.r[0] = idx;
            rt.r[1] = a0;
            rt.r[2] = a1;
            rt.r[3] = a2;
            _ = abi.call(stateAllocOamQueueEntrySlotAbi, 0);
            rt.r[13] +%= 4;
            rt.recompReturn(saved_lr);
            return;
        }
    }
    rt.r[0] = 0xFFFFFFFF;
    rt.recompReturn(saved_lr);
}

pub fn stateReleaseAnimatorSlotCoreAbi() callconv(.c) void {
    if (!abi.enter(0x08019FD8)) return;
    const slot: i32 = @bitCast(rt.r[0]);
    const base = abi.read32(0x0801A014) +% 0x8;
    abi.write32(base +% @as(u32, @bitCast(slot *% 0x4C)), 0);

    const count_ptr = abi.read32(0x0801A018);
    if (@as(i32, @bitCast(abi.read32(count_ptr))) == slot + 1) {
        var j: i32 = slot - 1;
        while (j >= 0) : (j -= 1) {
            if (abi.read32(base +% @as(u32, @bitCast(j *% 0x4C))) != 0) break;
        }
        abi.write32(count_ptr, @bitCast(j + 1));
    }
    abi.retLr();
}

pub fn stateStepAnimAndTransformAbi() callconv(.c) void {
    if (!abi.enter(0x0801A0A8)) return;
    const saved_lr = rt.r[14];
    const base = abi.read32(0x0801A0E8);
    var i: i32 = 0;
    while (i < @as(i32, @bitCast(abi.read32(abi.read32(0x0801A0E4))))) : (i += 1) {
        const idx: u32 = @bitCast(i);
        if (abi.read32(base +% (idx *% 0x4C)) != 0) {
            rt.r[0] = idx;
            rt.r[1] = 0;
            _ = abi.call(stateUpdateOamSpriteTransformAbi, 0);
            rt.r[0] = @bitCast(sext16i(idx));
            _ = abi.call(stateStepTrigAnimatorOamAbi, 0);
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn stateBindAnimatorPaletteAttrAbi() callconv(.c) void {
    if (!abi.enter(0x0801A218)) return;
    const tbl = abi.read32(0x0801A238);
    var i: i32 = 0x1F;
    while (i >= 0) : (i -= 1) {
        const addr = tbl +% @as(u32, @bitCast(i << 1));
        if (sext16i(abi.read16(addr)) == 0) {
            abi.write16(addr, 1);
            rt.r[0] = @bitCast(i);
            abi.retLr();
            return;
        }
    }
    rt.r[0] = 0xFFFFFFFF;
    abi.retLr();
}

pub fn stateSpawnEntitySlotAnimAAbi() callconv(.c) void {
    if (!abi.enter(0x0801A33C)) return;
    const saved_lr = rt.r[14];
    const a0 = rt.r[0];
    const a1 = sext16i(rt.r[1]);
    const a2 = sext16i(rt.r[2]);
    const base = abi.read32(0x0801A370) +% 0x8;
    for (0..0x29) |u| {
        const idx: i32 = @intCast(u);
        if (abi.read32(base +% @as(u32, @bitCast(idx *% 0x4C))) == 0) {
            rt.r[0] = @bitCast(idx);
            rt.r[1] = a0;
            rt.r[2] = @bitCast(a1);
            rt.r[3] = @bitCast(a2);
            _ = abi.call(stateSpawnEntitySlotAnimBAbi, 0);
            rt.r[0] = @bitCast(sext16i(rt.r[0]));
            rt.recompReturn(saved_lr);
            return;
        }
    }
    rt.r[0] = 0xFFFFFFFF;
    rt.recompReturn(saved_lr);
}

pub fn stateSpawnEntitySlotAnimBAbi() callconv(.c) void {
    if (!abi.enter(0x0801A38C)) return;
    const slot = sext16i(rt.r[0]);
    const script_tbl = rt.r[1];
    const anim_idx = sext16i(rt.r[2]);
    const pal = rt.r[3];
    const entry = abi.read32(0x0801A414) +% @as(u32, @bitCast(slot *% 0x4C));

    abi.write16(entry +% 0x2, 0);
    abi.write16(entry +% 0x0, 0);
    abi.write32(entry +% 0x10, 0);
    abi.write32(entry +% 0xC, 0);
    abi.write32(entry +% 0x18, 0);
    abi.write32(entry +% 0x14, 0);
    abi.write16(entry +% 0x1C, 0);
    abi.write32(entry +% 0x48, script_tbl);

    const script_ptr = abi.read32(script_tbl +% @as(u32, @bitCast(anim_idx << 2)) +% 0x4);
    abi.write32(entry +% 0x4, script_ptr);
    abi.write32(entry +% 0x8, script_ptr);
    abi.write32(entry +% 0x20, abi.read32(script_tbl));
    abi.write8(entry +% 0x1E, @truncate(pal));
    abi.write16(entry +% 0x26, 0);
    abi.write32(entry +% 0x2C, 0);
    abi.write16(entry +% 0x24, 0);

    const sentinel = abi.read32(0x0801A418);
    abi.write16(entry +% 0x38, @truncate(abi.read16(entry +% 0x38) | sentinel));
    abi.write16(entry +% 0x3A, @truncate(abi.read16(entry +% 0x3A) | sentinel));
    abi.write16(entry +% 0x3C, 0x100);
    abi.write16(entry +% 0x3E, 0x100);
    abi.write16(entry +% 0x40, 0);
    abi.write8(entry +% 0x28, 0);
    abi.write32(entry +% 0x44, 0);
    abi.write32(entry +% 0x30, 0);
    abi.write32(entry +% 0x34, 0);

    const count_ptr = abi.read32(0x0801A41C);
    if (slot >= @as(i32, @bitCast(abi.read32(count_ptr)))) {
        abi.write32(count_ptr, @bitCast(slot + 1));
    }
    rt.r[0] = @bitCast(slot);
    abi.retLr();
}

pub fn stateStepTrigAndEnqueueOamAbi() callconv(.c) void {
    if (!abi.enter(0x0801A61C)) return;
    const saved_lr = rt.r[14];
    const base = abi.read32(0x0801A65C);
    var i: i32 = 0;
    while (i < @as(i32, @bitCast(abi.read32(abi.read32(0x0801A658))))) : (i += 1) {
        const idx: u32 = @bitCast(i);
        if (abi.read32(base +% (idx *% 0x4C)) != 0) {
            rt.r[0] = idx;
            rt.r[1] = 0;
            _ = abi.call(stateEnqueueLayeredAnimOamAbi, 0);
            rt.r[0] = @bitCast(sext16i(idx));
            _ = abi.call(stateStepTrigAnimatorOamAbi, 0);
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn stateOamQueueAnchorPushAbi() callconv(.c) void {
    if (!abi.enter(0x0801A6F0)) return;
    const ptr = rt.r[0];
    const prio: u16 = @truncate(rt.r[1]);
    const hdr = abi.read32(0x0801A70C);
    const count = sext16i(abi.read16(hdr));
    if (count > 0x80) {
        rt.r[0] = 0xFFFFFFFF;
        abi.retLr();
        return;
    }

    const base = abi.read32(0x0801A734);
    const node = base +% @as(u32, @bitCast(count *% 12));
    abi.write32(node +% 0x0, ptr);
    abi.write16(node +% 0x8, prio);

    var cur = base -% 0xC;
    var prev: u32 = 0;
    const prio_s = sext16i(prio);
    while (true) {
        const cur_prio = sext16i(abi.read16(cur +% 0x8));
        if (prio_s <= cur_prio) {
            abi.write32(node +% 0x4, cur);
            if (prev != 0) {
                abi.write32(prev +% 0x4, node);
                abi.write32(node +% 0x4, cur);
                break;
            }
        }
        const next = abi.read32(cur +% 0x4);
        if (next == 0) {
            abi.write32(node +% 0x4, 0);
            abi.write32(cur +% 0x4, node);
            break;
        }
        prev = cur;
        cur = next;
    }

    abi.write16(hdr, @truncate(abi.read16(hdr) +% 1));
    abi.write32(hdr +% 0x4, abi.read32(base -% 0xC +% 0x4));
    rt.r[0] = 0;
    abi.retLr();
}

pub fn stateSaveFlashInvokeR1Abi() callconv(.c) void {
    if (!abi.enter(0x0801ABC0)) return;
    const saved_lr = rt.r[14];
    const val = rt.r[0] & 0xFF;
    if (val == 0) {
        rt.r[0] = 1;
        rt.recompReturn(saved_lr);
        return;
    }

    rt.r[0] = abi.read32(abi.read32(0x0801AC0C));
    rt.r[1] = abi.read32(abi.read32(0x0801AC08));
    _ = abi.call(math.callViaR1, 0);
    const r6 = rt.r[0];

    const tbl = abi.read32(0x0801AC10);
    for (0..16) |i| {
        const idx: u32 = @truncate(i);
        const b = abi.read8(tbl +% idx);
        if (b == val) {
            abi.write8(tbl +% 0x10 +% idx, @truncate(abi.read8(tbl +% 0x10 +% idx) | 0xFF));
            abi.write8(tbl +% idx, @truncate(b | 0xFF));
        }
    }

    rt.r[0] = 0;
    rt.r[1] = abi.read32(abi.read32(0x0801AC0C));
    rt.r[2] = r6;
    _ = abi.call(stateSaveFlashEraseAndSyncAbi, 0);
    rt.recompReturn(saved_lr);
}

pub fn stateSaveSlotReadPayloadCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0801AD38)) return;
    const saved_lr = rt.r[14];
    const slot = rt.r[0] & 0xFF;
    if (slot == 0xFF) {
        rt.r[0] = 1;
        rt.recompReturn(saved_lr);
        return;
    }

    rt.r[0] = slot;
    _ = abi.call(co.coSaveSlotReadPayloadAbi, 0);
    if ((rt.r[0] << 16) == abi.read32(0x0801AD54)) {
        rt.r[0] = 1;
        rt.recompReturn(saved_lr);
        return;
    }

    const base = abi.read32(0x0801AD78);
    for (0..16) |i| {
        const idx: u32 = @truncate(i);
        const has_bit4 = (abi.read8(base +% 0x20 +% idx) & 0x10) != 0;
        const eq = (abi.read8(base +% idx) == slot);
        if ((has_bit4 and !eq) or (!has_bit4 and eq)) {
            rt.r[0] = 1;
            rt.recompReturn(saved_lr);
            return;
        }
    }
    rt.r[0] = 0;
    rt.recompReturn(saved_lr);
}

fn flashSectorWriteVerifyCore(sector: u32) u32 {
    const buf = abi.read32(0x0801B03C);
    const flag_addr = sector +% abi.read32(0x0801B040);
    var attempt: u32 = 0;
    while (attempt <= 3) : (attempt += 1) {
        rt.r[0] = sector;
        rt.r[1] = 0;
        rt.r[2] = buf;
        rt.r[3] = 0x1000;
        _ = abi.call(co.coFlashBankSelectAbi, 0);

        rt.r[0] = sector;
        rt.r[1] = buf;
        _ = abi.call(co.coFlashSectorEraseAbi, 0);
        if (rt.r[0] == 0) {
            _ = abi.call(co.coSaveSlotVerifyHeaderAbi, 0);
            if (rt.r[0] == 0) {
                abi.write8(flag_addr, @truncate(abi.read8(flag_addr) & 0xFA));
                return 0;
            }
            abi.write8(flag_addr, @truncate(abi.read8(flag_addr) | 0x4));
            return 4;
        }
    }
    const bad_addr = abi.read32(0x0801B06C) +% 0x20 +% sector;
    abi.write8(bad_addr, @truncate(abi.read8(bad_addr) | 0x1));
    return 1;
}

pub fn stateFlashSectorWriteVerifyAAbi() callconv(.c) void {
    if (!abi.enter(0x0801AFEC)) return;
    const saved_lr = rt.r[14];
    const sector: u32 = @bitCast(sext16i(rt.r[0]));
    rt.r[0] = abi.read8(abi.read32(0x0801B034));
    rt.r[1] = abi.read32(abi.read32(0x0801B038));
    _ = abi.call(co.coFlashTimerInitAbi, 0);
    rt.r[0] = flashSectorWriteVerifyCore(sector);
    rt.recompReturn(saved_lr);
}

pub fn stateFlashSectorWriteVerifyBAbi() callconv(.c) void {
    if (!abi.enter(0x0801AFFE)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = flashSectorWriteVerifyCore(rt.r[5]);
    rt.recompReturn(saved_lr);
}




fn runSaveRecordTailBody() void {
    abi.fetches(5);
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popReturnTo(0);
}

fn runSaveRecordLoadBody() void {
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0x0);
    if (!abi.call(co.coSaveRecordLoadPrimaryAbi, 0x0801A78B)) return;
    runSaveRecordTailBody();
}

