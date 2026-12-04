//! Lifted Advance Wars battle/menu/entity state helpers (`0x0300_4310`, `0x0201_AB34`, etc.).

const std = @import("std");
const rt = @import("runtime");
const link_mod = @import("../link.zig");
const math = @import("../math.zig");
const menu = @import("../menu.zig");
const save_flash = @import("../save_flash.zig");
const dispatch = @import("../dispatch.zig");
const legacy_clusters = @import("../legacy_clusters.zig");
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
    if (!abi.call(battle.scene.sceneAudioStepClusterAbi, 0x080386CB)) return;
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
    if (!abi.call(campaign.scoring.campaignSaveCallbackInvokeR0Abi, 0x0803E233)) return;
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
    if (!abi.call(campaign.scoring.campaignSaveRecordSlotWriteAbi, 0x08039173)) return;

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
    if (!abi.call(ui.legacy_wrap_2.func_08043C64, 0x080399D7)) return;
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
    if (!abi.call(campaign.flow.calcAverageCampaignScore, 0x0803A12F)) return;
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
    if (!abi.call(campaign.scoring.campaignSaveAudioCueAndProcAbi, 0x0803A239)) return;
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
    if (!abi.call(campaign.scoring.campaignMissionEntryWrapAbi, 0x08015FA9)) return;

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
    if (!abi.call(campaign.scoring.campaignWorldBgLayersInitAbi, 0x08016903)) return;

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
    if (!abi.call(campaign.flow.recalcMovePathRemainingCost, 0x0803ABC1)) return;

    abi.fetches(4);
    if (!abi.call(stateSpawnWeatherParticleSlotAbi, 0x0803ABC5)) return;

    abi.fetches(8);
    const pair_ptr = abi.read32(0x0803ABD8);
    rt.r[0] = abi.read16(pair_ptr);
    rt.r[1] = abi.read16(pair_ptr +% 2);
    rt.r[2] = abi.read32(0x0803ABDC);
    if (!abi.call(pathfinding.reconstructShortestPath, 0x0803ABD1)) return;

    abi.fetches(4);
    if (!abi.call(campaign.flow.applyPathStepBufToMovePath, 0x0803ABD5)) return;

    abi.fetches(4);
    abi.popReturn();
}


pub fn stateIdentifyFlashAndSyncAbi() callconv(.c) void {
    if (!abi.enter(0x0801A768)) return;
    abi.fetches(16);
    legacy_clusters.pushRegs(&.{ 4, 5, 14 });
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
    legacy_clusters.popReturnTo(0);
}

pub fn stateMainInitClusterAbi() callconv(.c) void {
    if (!abi.enter(0x08018290)) return;
    legacy_clusters.clusterStateMainInit(0);
}

pub fn stateProcFadeStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x0801A69C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = abi.read32(0x0801A6D0);
            rt.r[4] = abi.read32(0x0801A6D4);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            legacy_clusters.clusterProcFadeStep(4); return;
        },
        else => unreachable,
    }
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
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08018628);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.winOverlayProcsKillAllAbi, 0x08018623)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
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
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x08019070);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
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

pub fn stateStepAnimatorAndOamAbi() callconv(.c) void {
    if (!abi.enter(0x0801A250)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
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
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801A268);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateFlashChipQueryStatusAbi() callconv(.c) void {
    if (!abi.enter(0x0801AFD0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn stateStepDialogFlagFlowAbi() callconv(.c) void {
    if (!abi.enter(0x08018530)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            if (!abi.call(cutscene.cutsceneFlagGetAbi, 0x08018537)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[1], 0x0, true);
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
            rt.r[0] = abi.read32(0x080185B0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[6] = abi.read32(0x080185B4);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x8, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(math.callViaR1, 0x0801856D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(stateInvokeCallbackR1Abi, 0x08018573)) return;
            continue :blk 6;
        },
        9 => {
            abi.fetches(4);
            if (!abi.call(stateDispatchMenuPromptAbi, 0x08018585)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080185B8);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x080185BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x080185B0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080185C0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.r[0] = abi.read32(0x080185C4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn stateCreateCoPairAndRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08018984)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080189C0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08018A7D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[9] = rt.r[2];
            continue :blk 4;
        },
        3 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08018AA4);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08018AA8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xFE, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080189C0);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x080189C4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x2);
            if (!abi.call(unit.records.createAndRegisterUnit, 0x080189D3)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[5] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[5] = abi.read8(rt.r[4] +% 0x6);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            rt.r[5] = abi.read8(rt.r[4] +% 0x5);
            rt.cpuSub(null, rt.r[5], 0x63, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            continue :blk 12;
        },
        11 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], 0xF);
            rt.r[5] = abi.read8(rt.r[4] +% 0x5);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[2] = abi.read32(0x08018A9C);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[5] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            continue :blk 12;
        },
        12 => {
            abi.fetches(23);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x3);
            abi.write8(rt.r[3] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[3] +% 0x9, @truncate(rt.r[0]));
            rt.r[0] = rt.r[9];
            abi.write8(rt.r[3] +% 0xA, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[4] +% 0xA);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[0]));
            rt.r[6] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[1], rt.r[6] << 25);
            rt.r[2] = abi.read32(0x08018AA0);
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x12);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 25);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            continue :blk 14;
        },
        14 => {
            abi.fetches(8);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[1] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[5] = abi.read32(0x08018A9C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn stateLockCutsceneScriptAbi() callconv(.c) void {
    if (!abi.enter(0x08018BA8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = abi.read32(0x08018BEC);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x1);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xE, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[5], 0x0, true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08018C14);
            continue :blk 10;
        },
        9 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 4;
        },
        12 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 5;
        },
        14 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08018C18);
            abi.write32(rt.r[0] +% 0x4, rt.r[1]);
            continue :blk 15;
        },
        15 => {
            abi.fetches(4);
            if (!abi.call(cutscene.cutsceneLockSetAbi, 0x08018C0D)) return;
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn stateKillProcPlaySfxAndLockAbi() callconv(.c) void {
    if (!abi.enter(0x08018EA0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08018EDC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x10);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x30, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[1] = abi.read32(rt.r[6] +% 0x20);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(stateLockCutsceneScriptAbi, 0x08018F03)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!legacy_clusters.callViaR4Call(0x08018EDB)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08018F90);
            if (!proc.killProcByCallbackCall(0x08018F5B)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            continue :blk 6;
        },
        10 => {
            abi.fetches(14);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x68, 0x08018F25)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08018F2D)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!legacy_clusters.callViaR4Call(0x08018F83)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x66, 0x08018F89)) return;
            continue :blk 6;
        },
        16 => {
            abi.fetches(3);
            continue :blk 17;
        },
        17 => {
            abi.fetches(11);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[5] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x14);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[5], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            if (!legacy_clusters.callViaR4Call(0x08018F4B)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(3);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn statePlaySfxAndForwardAbi() callconv(.c) void {
    if (!abi.enter(0x08018FC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08019044);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08019044);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[3] +% 0x4);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            if (!sound.playSfxCall(0x67, 0x08019003)) return;
            continue :blk 5;
        },
        8 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(3);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[5]));
            continue :blk 7;
        },
        11 => {
            abi.fetches(5);
            rt.r[4] = abi.read16(rt.r[4] +% 0x4);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x1);
            if (!sound.playSfxCall(0x67, 0x0801903D)) return;
            continue :blk 9;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(stateInvokeR4HelperAbi, 0x0801904F)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn stateDrawAndInitCursorPanelAbi() callconv(.c) void {
    if (!abi.enter(0x08019074)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x08019110);
            rt.r[1] = abi.read32(0x08019114);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(stateClearCursorOverlaySlotAbi, 0x0801908B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08019118);
            rt.r[1] = abi.read32(0x0801911C);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.enqueueOrCopyAbiCall(0x08019107)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(43);
            abi.setRegNz(&rt.r[5], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[4], 0x2);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.cpuSub(&rt.r[4], 0, rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4A, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(rt.r[6] +% 0x20);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[3] +% 0x1C);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 31);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            rt.r[2] = abi.read32(0x08019118);
            if (!abi.call(proc.winPanelDrawAndInitAbi, 0x080190E9)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.r[5] >> 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn stateBuildWindowMenuPanelAAbi() callconv(.c) void {
    if (!abi.enter(0x080192F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(0x08019310);
            if (!abi.call(link_mod.linkFxPanelStateReadAbi, 0x08019309)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[4] = abi.read32(rt.r[5] +% 0x20);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(menu.setup.menuGuardLookupByteAbi, 0x0801931B)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(stateDrawAndInitCursorPanelAbi, 0x08019393)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4A, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[4] >> 3);
            if (!abi.call(stateDrawFramedWindowBoxAAbi, 0x080193B3)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            if (!abi.call(math.callViaR0, 0x08019333)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(8);
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.r[1] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            continue :blk 2;
        },
        11 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x1C);
            if (!abi.call(proc.procScriptCountToWordSizeAbi, 0x08019361)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(3);
            rt.r[8] = rt.r[0];
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn stateCopyWindowRowDataBAbi() callconv(.c) void {
    if (!abi.enter(0x080196D4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x10;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[9] = rt.r[2];
            rt.r[1] = abi.read32(0x0801976C);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x080196F7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x08019770);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x08019703)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[6] = rt.r[13] +% 0x8;
            rt.r[1] = abi.read32(0x08019774);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x0801970F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.r[5] = rt.r[13] +% 0xC;
            rt.r[1] = abi.read32(0x08019778);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x0801971B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 15));
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x3, true);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(18);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[7] +% 0x2, @truncate(rt.r[0]));
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn stateDrawFramedWindowBoxAAbi() callconv(.c) void {
    if (!abi.enter(0x080197D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[10] = rt.r[2];
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 10));
            rt.r[2] = abi.read32(0x08019864);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(stateCopyWindowRowDataAAbi, 0x0801980B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x40, true);
            abi.setRegNz(&rt.r[7], 0x1);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(stateCopyWindowRowDataCAbi, 0x0801984B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[9] = rt.r[4];
            rt.r[4] = rt.r[8];
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(proc.bgControlShadowSetAbi, 0x08019851)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            if (!abi.call(stateCopyWindowRowDataBAbi, 0x0801982B)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(ui.legacy_wrap_2.func_080221D0, 0x08019855)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x40, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 2;
        },
        8 => {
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

pub fn stateDrawFramedWindowBoxBAbi() callconv(.c) void {
    if (!abi.enter(0x08019868)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(27);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[10] = rt.r[2];
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 10));
            rt.r[2] = abi.read32(0x080198F4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(stateCopyWindowRowDataAAbi, 0x0801989B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x40, true);
            abi.setRegNz(&rt.r[7], 0x1);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuSub(null, rt.r[6], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(stateCopyWindowRowDataCAbi, 0x080198DB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.r[9] = rt.r[4];
            rt.r[4] = rt.r[8];
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080198F4);
            rt.r[1] = abi.read32(0x080198F8);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            if (!dma.copyAutoAbiCall(0x080198E7)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.r[7] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            if (!abi.call(stateCopyWindowRowDataBAbi, 0x080198BB)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x40, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn stateAllocOamQueueEntrySlotAbi() callconv(.c) void {
    if (!abi.enter(0x08019E60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[3];
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[4], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(50);
            abi.setRegNz(&rt.r[0], 0x4C);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = abi.read32(0x08019EF8);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[2]));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            abi.write32(rt.r[3] +% 0x8, rt.r[6]);
            abi.write32(rt.r[3] +% 0x4, rt.r[6]);
            abi.write32(rt.r[3] +% 0x10, rt.r[2]);
            abi.write32(rt.r[3] +% 0xC, rt.r[2]);
            abi.write32(rt.r[3] +% 0x18, rt.r[2]);
            abi.write32(rt.r[3] +% 0x14, rt.r[2]);
            abi.write16(rt.r[3] +% 0x1C, @truncate(rt.r[2]));
            abi.write32(rt.r[3] +% 0x20, rt.r[7]);
            rt.r[0] = rt.r[8];
            abi.write8(rt.r[3] +% 0x1E, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x28, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.write16(rt.r[3] +% 0x26, @truncate(rt.r[2]));
            abi.write32(rt.r[3] +% 0x2C, rt.r[2]);
            abi.write16(rt.r[3] +% 0x24, @truncate(rt.r[2]));
            rt.r[1] = abi.read32(0x08019EFC);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x38);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write16(rt.r[3] +% 0x38, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[3] +% 0x3A);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[3] +% 0x3C, @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x3E, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.write32(rt.r[3] +% 0x44, rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[3] +% 0x30, rt.r[0]);
            abi.write32(rt.r[3] +% 0x34, rt.r[1]);
            rt.r[1] = abi.read32(0x08019F00);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(sprite_anim.oamQueueSlotAllocAbi, 0x08019E79)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn stateStepTrigAnimatorOamAbi() callconv(.c) void {
    if (!abi.enter(0x0801A26C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x0801A338);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(8);
            rt.r[6] = abi.read16(rt.r[7] +% 0x3E);
            rt.r[4] = abi.read16(rt.r[7] +% 0x3C);
            abi.setRegNz(&rt.r[2], 0x3C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x2);
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!math.cosDegCall(0x0801A2AD)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0801A2BB)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(12);
            rt.r[8] = rt.r[0];
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[8] = rt.r[2];
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.sinDegCall(0x0801A2CF)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[6], 16));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!math.divSigned32Call(0x0801A2DF)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.sinDegCall(0x0801A2EF)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!math.divSigned32Call(0x0801A2F9)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            if (!math.cosDegCall(0x0801A309)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!math.divSigned32Call(0x0801A313)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], 0x3A);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x0801A329)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateSaveSlotLoadAndVerifyAbi() callconv(.c) void {
    if (!abi.enter(0x0801AC1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[3] = abi.read32(0x0801AC78);
            abi.setRegNz(&rt.r[5], 0x10);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = rt.r[8];
            if (!abi.call(stateSaveSlotReadPayloadCoreAbi, 0x0801AC4F)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[5] = abi.read32(0x0801AC78);
            abi.setRegNz(&rt.r[6], 0xEF);
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[4], true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x0801AD20);
            rt.r[9] = rt.r[0];
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801AD24);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(stateFlashSectorWriteVerifyAAbi, 0x0801AC95)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            rt.r[2] = rt.r[8];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x0801AD28);
            rt.r[1] = rt.r[9];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0801AD24);
            abi.setRegNz(&rt.r[3], 0xF);
            continue :blk 19;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        17 => {
            abi.fetches(9);
            rt.r[12] = rt.r[2];
            rt.r[7] = abi.read32(0x0801AD2C);
            rt.r[10] = rt.r[7];
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x52, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x50, true);
            continue :blk 20;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xF0);
            rt.r[2] = abi.read8(rt.r[2] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 16;
        },
        20 => {
            abi.fetches(15);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[7] = rt.r[12];
            rt.r[7] = abi.read16(rt.r[7] +% 0xE);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 18;
        },
        21 => {
            abi.fetches(5);
            rt.r[1] = rt.r[8];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = abi.read32(0x0801AD30);
            rt.r[2] = abi.read32(0x0801AD34);
            continue :blk 23;
        },
        23 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 11;
        },
        else => unreachable,
    }
}

pub fn stateCreateUnitAndRefreshAAbi() callconv(.c) void {
    if (!abi.enter(0x08018768)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x080187A0);
            rt.r[1] = abi.read32(0x080187A4);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080187A8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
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
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08018953)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080187D0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0801897C);
            rt.r[5] = rt.r[13];
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x08018980);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(stateSpawnMapEntityHelperAbi, 0x080187C9)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080187F8);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x080187FC);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08018800);
            rt.r[0] = abi.read8(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[10] = rt.r[5];
            continue :blk 14;
        },
        12 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            continue :blk 15;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            continue :blk 15;
        },
        14 => {
            abi.fetches(13);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x08018974);
            rt.r[1] = abi.read32(0x08018978);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 3;
        },
        15 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[10] = rt.r[5];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x1, true);
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[8] = rt.r[2];
            continue :blk 19;
        },
        18 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[9] = rt.r[0];
            continue :blk 22;
        },
        20 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(stateSpawnMapEntityHelperAbi, 0x08018901)) return;
            continue :blk 26;
        },
        25 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            continue :blk 29;
        },
        27 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.r[1] = abi.read8(rt.r[7] +% 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(unit.records.createAndRegisterUnit, 0x08018863)) return;
            continue :blk 30;
        },
        28 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(stateSpawnMapEntityHelperAbi, 0x08018923)) return;
            continue :blk 31;
        },
        29 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 14;
        },
        30 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            continue :blk 32;
        },
        31 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 29;
        },
        32 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(28);
            rt.r[0] = rt.r[8];
            rt.r[5] = abi.read8(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[1], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x63);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xF0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[5] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[3] +% 0x1, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[3] +% 0x9, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[0]));
            continue :blk 37;
        },
        36 => {
            abi.fetches(4);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[1]));
            continue :blk 37;
        },
        37 => {
            abi.fetches(14);
            rt.r[6] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 25);
            rt.r[2] = abi.read32(0x08018908);
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            continue :blk 39;
        },
        39 => {
            abi.fetches(8);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[1] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        40 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[5] = abi.read32(0x0801890C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            continue :blk 41;
        },
        41 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 22;
        },
        else => unreachable,
    }
}

pub fn stateCreateUnitAndRefreshBAbi() callconv(.c) void {
    if (!abi.enter(0x08018866)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(28);
            rt.r[0] = rt.r[8];
            rt.r[5] = abi.read8(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[1], 0x64);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x63);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0xF0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[5] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[3] +% 0x1, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[3] +% 0x9, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[0]));
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[9] = rt.r[0];
            continue :blk 9;
        },
        6 => {
            abi.fetches(13);
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[2] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x08018974);
            rt.r[1] = abi.read32(0x08018978);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            abi.write8(rt.r[3] +% 0xB, @truncate(rt.r[1]));
            continue :blk 8;
        },
        8 => {
            abi.fetches(14);
            rt.r[6] = abi.read8(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 25);
            rt.r[2] = abi.read32(0x08018908);
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[5] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x7F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.r[2] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 21);
            rt.r[1] = abi.read8(rt.r[5] +% 0xD);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 28);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x1);
            if (!abi.call(stateSpawnMapEntityHelperAbi, 0x08018901)) return;
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(3);
            continue :blk 22;
        },
        16 => {
            abi.fetches(4);
            if (!abi.call(map.cursor_fog.refreshMapFogAndDisplay, 0x08018953)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[5] = abi.read32(0x0801890C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            continue :blk 2;
        },
        20 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[7] +% 0x0);
            rt.r[1] = abi.read8(rt.r[7] +% 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            if (!abi.call(unit.records.createAndRegisterUnit, 0x08018863)) return;
            continue :blk 24;
        },
        21 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(stateSpawnMapEntityHelperAbi, 0x08018923)) return;
            continue :blk 25;
        },
        22 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080187D0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0801897C);
            rt.r[5] = rt.r[13];
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x08018980);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 28;
        },
        24 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            continue :blk 0;
        },
        25 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 2;
        },
        26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.setRegNz(&rt.r[2], 0x8);
            abi.setRegNz(&rt.r[3], 0x2);
            if (!abi.call(stateSpawnMapEntityHelperAbi, 0x080187C9)) return;
            continue :blk 29;
        },
        27 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080187F8);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(0x080187FC);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x08018800);
            rt.r[0] = abi.read8(rt.r[6] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        28 => {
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
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[10] = rt.r[5];
            continue :blk 6;
        },
        30 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            continue :blk 32;
        },
        31 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            continue :blk 32;
        },
        32 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1C, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[6] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[10] = rt.r[5];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        33 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuSub(&rt.r[1], rt.r[0], 0x1, true);
            continue :blk 35;
        },
        34 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[8] = rt.r[2];
            continue :blk 5;
        },
        35 => {
            abi.fetches(7);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 35;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 34;
        },
        else => unreachable,
    }
}

pub fn stateBuildWindowMenuPanelBAbi() callconv(.c) void {
    if (!abi.enter(0x08019424)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(30);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x2C;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x10);
            abi.write32(rt.r[13] +% 0x8, rt.r[1]);
            rt.r[10] = rt.r[0];
            rt.r[0] = abi.read32(0x0801946C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0801945D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08019474);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x080194D0);
            continue :blk 4;
        },
        7 => {
            abi.fetches(31);
            abi.write32(rt.r[4] +% 0x20, rt.r[7]);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x0, true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3E, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[2]);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x3F, true);
            abi.write32(rt.r[13] +% 0x18, rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x41, true);
            abi.write32(rt.r[13] +% 0x20, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.write32(rt.r[13] +% 0x1C, rt.r[2]);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x3, true);
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x48, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9, true);
            abi.write32(rt.r[13] +% 0x24, rt.r[1]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[13] +% 0x28, rt.r[2]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.write32(rt.r[13] +% 0xC, rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            if (!abi.call(menu.setup.menuGuardLookupByteAbi, 0x080194BD)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x14);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[6]));
            rt.r[1] = rt.r[9];
            rt.r[5] = abi.read32(rt.r[13] +% 0x18);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[13] +% 0x20);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.r[5] = abi.read32(rt.r[13] +% 0x1C);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = rt.r[13];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[2]));
            rt.r[3] = rt.r[13];
            rt.r[5] = abi.read16(rt.r[3] +% 0x4);
            rt.r[3] = abi.read32(rt.r[13] +% 0x24);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(0x080195A8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!proc.spawnProcCall(0x0801955D)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(14);
            abi.write32(rt.r[4] +% 0x44, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0x28);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            abi.write16(rt.r[0] +% 0x24, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[1], rt.r[3] << 3);
            abi.write16(rt.r[0] +% 0x26, @truncate(rt.r[1]));
            rt.r[5] = rt.r[8];
            abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(stateDrawAndInitCursorPanelAbi, 0x08019575)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 15;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x4);
            if (!abi.call(math.callViaR0, 0x080194DB)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            rt.r[2] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[3], rt.r[5] >> 3);
            if (!abi.call(stateDrawFramedWindowBoxAAbi, 0x0801958F)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        16 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x24, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08019595)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(18);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x1C);
            if (!abi.call(proc.procScriptCountToWordSizeAbi, 0x0801950B)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[13] +%= 0x2C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[10], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(3);
            rt.r[10] = rt.r[0];
            continue :blk 22;
        },
        22 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn stateEnqueueLayeredAnimOamAbi() callconv(.c) void {
    if (!abi.enter(0x0801A420)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(0x0801A470);
            rt.r[1] = rt.r[9];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x4C);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = abi.read32(0x0801A474);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.r[3] = abi.read32(0x0801A478);
            rt.r[10] = rt.r[3];
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[2] = abi.read16(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(0x0801A47C);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[5] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(5);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        13 => {
            abi.fetches(8);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            continue :blk 9;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 21;
        },
        15 => {
            abi.fetches(3);
            continue :blk 4;
        },
        16 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x1C);
            abi.setRegNz(&rt.r[3], 0x1C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        17 => {
            abi.fetches(3);
            continue :blk 9;
        },
        18 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write16(rt.r[4] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(3);
            continue :blk 9;
        },
        20 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0xF0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(3);
            continue :blk 3;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            continue :blk 28;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 28;
        },
        24 => {
            abi.fetches(3);
            continue :blk 9;
        },
        25 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(rt.r[4] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 27);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(5);
            abi.write8(rt.r[4] +% 0x1E, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            continue :blk 9;
        },
        28 => {
            abi.fetches(7);
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        29 => {
            abi.fetches(3);
            continue :blk 9;
        },
        30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[1] << 26);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        31 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        33 => {
            abi.fetches(3);
            continue :blk 4;
        },
        34 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x2, true);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 4;
        },
        35 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801A53C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 41;
        },
        36 => {
            abi.fetches(8);
            rt.r[7] = abi.read8(rt.r[4] +% 0x1E);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        37 => {
            abi.fetches(3);
            continue :blk 9;
        },
        38 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 9;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 44;
        },
        40 => {
            abi.fetches(5);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 45;
        },
        41 => {
            abi.fetches(3);
            continue :blk 9;
        },
        42 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 43;
        },
        43 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 8));
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        44 => {
            abi.fetches(6);
            abi.write32(rt.r[4] +% 0x8, rt.r[5]);
            rt.r[3] = rt.r[8];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 48;
        },
        45 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            if (!abi.call(stateReleaseAnimatorSlotWrapAbi, 0x0801A5ED)) return;
            continue :blk 49;
        },
        46 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 47;
        },
        47 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 8));
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            rt.r[1] = abi.read32(rt.r[4] +% 0x34);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(sprite_anim.oamEnqueueLayeredEntryAbi, 0x0801A53B)) return;
            continue :blk 50;
        },
        48 => {
            abi.fetches(12);
            rt.r[3] = abi.read32(rt.r[4] +% 0x20);
            rt.r[1] = abi.read16(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 27);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 51;
        },
        49 => {
            abi.fetches(3);
            continue :blk 4;
        },
        50 => {
            abi.fetches(3);
            continue :blk 9;
        },
        51 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[1] << 26);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        52 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801A5DC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 53;
        },
        53 => {
            abi.fetches(8);
            rt.r[6] = abi.read8(rt.r[4] +% 0x1E);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        54 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 55;
        },
        55 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[1], 8));
            rt.r[1] = abi.read32(rt.r[4] +% 0x18);
            rt.r[0] = abi.read32(rt.r[4] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        56 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 57;
        },
        57 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 8));
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x30);
            rt.r[1] = abi.read32(rt.r[4] +% 0x34);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.oamEnqueueLayeredEntryAbi, 0x0801A5DB)) return;
            continue :blk 58;
        },
        58 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn stateSaveFlashSyncPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x0801AD94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[0] = abi.read32(0x0801ADFC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801AE00);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(co.coFlashTimerInitAbi, 0x0801ADAD)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0801AE04);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0801AE08);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(math.callViaR0, 0x0801ADBB)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0801AE0C);
            rt.r[0] = abi.read32(0x0801AE10);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.callViaR1, 0x0801ADC7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0801AE14);
            abi.setRegNz(&rt.r[3], 0xF7);
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(co.coSaveSlotReadPayloadAbi, 0x0801ADE5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0801AE18);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801AE10);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(stateSaveFlashEraseAndSyncAbi, 0x0801ADF9)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            abi.setRegNz(&rt.r[6], 0x10);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], 0xF);
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(co.coSaveSlotReadPayloadAbi, 0x0801AE4F)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0xEF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        14 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 15;
        },
        15 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x18);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x0801AECC);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[5], rt.r[1], true);
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 21;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            if (!abi.call(co.coFlashCallbackInvokeR1Abi, 0x0801AE8B)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801AF64);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(stateFlashSectorWriteVerifyAAbi, 0x0801AE91)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0801AF64);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0801AFC4);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x10, true);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            continue :blk 31;
        },
        28 => {
            abi.fetches(27);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AED0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            continue :blk 17;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 17;
        },
        30 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[6] = abi.read32(0x0801AF68);
            rt.r[10] = rt.r[6];
            rt.cpuAdd(&rt.r[6], rt.r[5], rt.r[1], true);
            continue :blk 32;
        },
        31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            if (!abi.call(co.coFlashCallbackInvokeR1Abi, 0x0801AF25)) return;
            continue :blk 35;
        },
        33 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 37;
        },
        35 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(stateFlashSectorWriteVerifyAAbi, 0x0801AF2B)) return;
            continue :blk 38;
        },
        36 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 34;
        },
        37 => {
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
        38 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(27);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AF6C);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            continue :blk 24;
        },
        40 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 24;
        },
        else => unreachable,
    }
}

pub fn stateSaveFlashSyncSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x0801ADAC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x0801AE04);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0801AE08);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(math.callViaR0, 0x0801ADBB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0801AE0C);
            rt.r[0] = abi.read32(0x0801AE10);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.callViaR1, 0x0801ADC7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = abi.read32(0x0801AE14);
            abi.setRegNz(&rt.r[3], 0xF7);
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(co.coSaveSlotReadPayloadAbi, 0x0801ADE5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0801AE18);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801AE10);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(stateSaveFlashEraseAndSyncAbi, 0x0801ADF9)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x20, true);
            abi.setRegNz(&rt.r[6], 0x10);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[5], 0xF);
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(co.coSaveSlotReadPayloadAbi, 0x0801AE4F)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0xEF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x18);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x0801AEC8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[0] = abi.read32(0x0801AECC);
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[5], rt.r[1], true);
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 20;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            if (!abi.call(co.coFlashCallbackInvokeR1Abi, 0x0801AE8B)) return;
            continue :blk 21;
        },
        20 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801AF64);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[1], true);
            rt.r[2] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(stateFlashSectorWriteVerifyAAbi, 0x0801AE91)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(0x0801AF64);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x0801AFC4);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x10, true);
            abi.setRegNz(&rt.r[3], 0xFF);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            continue :blk 30;
        },
        27 => {
            abi.fetches(27);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AED0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            continue :blk 16;
        },
        28 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 16;
        },
        29 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[7], 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[9] = rt.r[0];
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.r[6] = abi.read32(0x0801AF68);
            rt.r[10] = rt.r[6];
            rt.cpuAdd(&rt.r[6], rt.r[5], rt.r[1], true);
            continue :blk 31;
        },
        30 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            if (!abi.call(co.coFlashCallbackInvokeR1Abi, 0x0801AF25)) return;
            continue :blk 34;
        },
        32 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 35;
        },
        33 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 36;
        },
        34 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(stateFlashSectorWriteVerifyAAbi, 0x0801AF2B)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 33;
        },
        36 => {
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
        37 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(27);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AF6C);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[6]);
            continue :blk 23;
        },
        39 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 23;
        },
        else => unreachable,
    }
}

pub fn stateUpdateOamSpriteTransformAbi() callconv(.c) void {
    if (!abi.enter(0x08019B04)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x18;
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.r[10] = rt.r[1];
            rt.r[0] = abi.read32(0x08019B64);
            rt.r[1] = rt.r[13];
            rt.r[1] = abi.read16(rt.r[1] +% 0x14);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x4C);
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = abi.read32(0x08019B68);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[8] = rt.r[1];
            rt.r[7] = abi.read32(rt.r[1] +% 0x8);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x28);
            rt.r[3] +%= rt.r[8];
            rt.r[9] = rt.r[3];
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 4;
        },
        3 => {
            abi.fetches(11);
            rt.r[1] = abi.read16(rt.r[7] +% 0x0);
            rt.r[4] = abi.read32(0x08019B6C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x18;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08019CA4);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xD0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(9);
            rt.r[3] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            abi.setRegNz(&rt.r[3], 0x8);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(9);
            rt.r[4] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        13 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = rt.r[8];
            abi.write16(rt.r[1] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.r[2] = rt.r[10];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        14 => {
            abi.fetches(3);
            continue :blk 24;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        16 => {
            abi.fetches(3);
            continue :blk 19;
        },
        17 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            rt.r[4] = rt.r[8];
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[0]));
            rt.r[6] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[7] +% rt.r[3]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            if (!abi.call(sprite_anim.oamQueueSetFieldsCToEAbi, 0x08019CA3)) return;
            continue :blk 27;
        },
        18 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            rt.r[6] = rt.r[8];
            abi.write16(rt.r[6] +% 0x2, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[7] +% rt.r[2]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            if (!abi.call(sprite_anim.oamEntrySetAttrRefreshAbi, 0x08019CCD)) return;
            continue :blk 28;
        },
        19 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            continue :blk 29;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 31;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        22 => {
            abi.fetches(3);
            continue :blk 29;
        },
        23 => {
            abi.fetches(12);
            rt.r[3] = abi.read32(rt.r[1] +% 0x20);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 27);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        24 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08019D90);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = rt.r[8];
            abi.write16(rt.r[3] +% 0x26, @truncate(rt.r[0]));
            continue :blk 19;
        },
        25 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        27 => {
            abi.fetches(3);
            continue :blk 29;
        },
        28 => {
            abi.fetches(3);
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 40;
        },
        30 => {
            abi.fetches(5);
            rt.r[6] = rt.r[10];
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        31 => {
            abi.fetches(3);
            continue :blk 29;
        },
        32 => {
            abi.fetches(3);
            continue :blk 29;
        },
        33 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x08019BFC);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            rt.r[6] = rt.r[8];
            rt.r[7] = abi.read32(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[7], rt.r[7], rt.r[0], true);
            continue :blk 29;
        },
        34 => {
            abi.fetches(3);
            continue :blk 29;
        },
        35 => {
            abi.fetches(9);
            rt.r[5] = abi.read16(rt.r[1] +% 0x26);
            rt.r[1] = abi.read32(rt.r[1] +% 0x14);
            rt.r[6] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[6] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        36 => {
            abi.fetches(3);
            continue :blk 45;
        },
        37 => {
            abi.fetches(3);
            continue :blk 29;
        },
        38 => {
            abi.fetches(3);
            continue :blk 46;
        },
        39 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xF0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 49;
        },
        41 => {
            abi.fetches(3);
            continue :blk 4;
        },
        42 => {
            abi.fetches(8);
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[0] +% 0x1C);
            abi.setRegNz(&rt.r[3], 0x1C);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        43 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 44;
        },
        44 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 8));
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x18);
            rt.r[0] = abi.read32(rt.r[0] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        45 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(0x08019D28);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[7] +% rt.r[6]));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        46 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08019D80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[2] +% 0x2C, rt.r[0]);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            abi.write32(rt.r[2] +% 0x8, rt.r[7]);
            continue :blk 29;
        },
        47 => {
            abi.fetches(3);
            continue :blk 56;
        },
        48 => {
            abi.fetches(3);
            continue :blk 29;
        },
        49 => {
            abi.fetches(3);
            continue :blk 3;
        },
        50 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            rt.r[4] = rt.r[8];
            abi.write16(rt.r[4] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 57;
        },
        51 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08019BE8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[6] = rt.r[8];
            abi.write16(rt.r[6] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 57;
        },
        52 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 53;
        },
        53 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 8));
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read8(rt.r[1] +% 0x1E);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[6] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x30);
            rt.r[1] = abi.read32(rt.r[1] +% 0x34);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[6], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[6]));
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(stateEnqueueOamDepthOrSimpleAbi, 0x08019C71)) return;
            continue :blk 58;
        },
        54 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[3], 0x20);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 59;
        },
        55 => {
            abi.fetches(9);
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            abi.setRegNz(&rt.r[2], 0x10);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 60;
        },
        56 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0xF0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        57 => {
            abi.fetches(7);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], 0x1C);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        58 => {
            abi.fetches(3);
            continue :blk 29;
        },
        59 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            rt.r[2] = rt.r[8];
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[3] = rt.r[9];
            rt.r[5] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08019D03)) return;
            continue :blk 65;
        },
        60 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            rt.r[3] = rt.r[8];
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            rt.r[6] = rt.r[9];
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 8);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08019D4F)) return;
            continue :blk 66;
        },
        61 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        62 => {
            abi.fetches(5);
            rt.r[3] = rt.r[8];
            abi.write8(rt.r[3] +% 0x1E, @truncate(rt.r[1]));
            continue :blk 19;
        },
        63 => {
            abi.fetches(3);
            continue :blk 4;
        },
        64 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            rt.r[3] = rt.r[8];
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[1]));
            continue :blk 4;
        },
        65 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08019D15)) return;
            continue :blk 69;
        },
        66 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[7] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.divSigned32Call(0x08019D61)) return;
            continue :blk 70;
        },
        67 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 72;
            }
            continue :blk 71;
        },
        68 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 74;
            }
            continue :blk 73;
        },
        69 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.oamQueueSetFields6ToAAbi, 0x08019D27)) return;
            continue :blk 75;
        },
        70 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.oamEntrySetPosRefreshAbi, 0x08019D71)) return;
            continue :blk 76;
        },
        71 => {
            abi.fetches(3);
            continue :blk 29;
        },
        72 => {
            abi.fetches(8);
            rt.r[4] = rt.r[8];
            abi.write32(rt.r[4] +% 0x8, rt.r[7]);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x2, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 29;
        },
        73 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 77;
        },
        74 => {
            abi.fetches(5);
            rt.r[2] = rt.r[10];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 78;
        },
        75 => {
            abi.fetches(3);
            continue :blk 29;
        },
        76 => {
            abi.fetches(3);
            continue :blk 29;
        },
        77 => {
            abi.fetches(7);
            rt.r[4] = rt.r[8];
            abi.write32(rt.r[4] +% 0x8, rt.r[7]);
            rt.r[6] = rt.r[10];
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 79;
        },
        78 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            if (!abi.call(stateReleaseAnimatorSlotWrapAbi, 0x08019E2F)) return;
            continue :blk 80;
        },
        79 => {
            abi.fetches(12);
            rt.r[3] = abi.read32(rt.r[4] +% 0x20);
            rt.r[1] = abi.read16(rt.r[4] +% 0x24);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 27);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 81;
        },
        80 => {
            abi.fetches(3);
            continue :blk 4;
        },
        81 => {
            abi.fetches(8);
            rt.r[5] = abi.read16(rt.r[4] +% 0x26);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        82 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 83;
        },
        83 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 8));
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[2] +% 0x18);
            rt.r[0] = abi.read32(rt.r[2] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        84 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xFF, true);
            continue :blk 85;
        },
        85 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[1], 8));
            rt.r[3] = abi.read32(rt.r[3] +% 0x0);
            rt.r[6] = rt.r[8];
            rt.r[0] = abi.read8(rt.r[6] +% 0x1E);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[6] +% 0x30);
            rt.r[1] = abi.read32(rt.r[6] +% 0x34);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x38);
            rt.r[0] = rt.sext16(abi.read16(rt.r[6] +% rt.r[1]));
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(stateEnqueueOamDepthOrSimpleAbi, 0x08019E21)) return;
            continue :blk 86;
        },
        86 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn stateSaveFlashEraseAndSyncAbi() callconv(.c) void {
    if (!abi.enter(0x0801A7A4)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xD0;
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[0] = abi.read32(0x0801A7E4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801A7E8);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(co.coFlashTimerInitAbi, 0x0801A7C3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.write32(rt.r[13] +% 0xA4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0xA8, rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x90, true);
            abi.write32(rt.r[13] +% 0xC4, rt.r[1]);
            rt.r[2] = abi.read32(0x0801A7EC);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(11);
            rt.r[0] = rt.r[13] +% 0x80;
            rt.r[1] = abi.read32(rt.r[13] +% 0xA8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0xA8, rt.r[0]);
            continue :blk 6;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0xA8);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0xB8, rt.r[1]);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x1, true);
            rt.r[10] = rt.r[6];
            rt.r[2] = abi.read32(rt.r[13] +% 0xA8);
            rt.cpuSub(null, rt.r[6], rt.r[2], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[6], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0xA0, rt.r[4]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(7);
            rt.r[4] = rt.r[13] +% 0x80;
            rt.r[12] = rt.r[4];
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read32(0x0801A8F0);
            rt.r[8] = rt.r[0];
            continue :blk 15;
        },
        12 => {
            abi.fetches(6);
            rt.r[3] = rt.r[10];
            rt.r[2] = abi.read32(rt.r[13] +% 0xB8);
            rt.cpuSub(null, rt.r[3], rt.r[2], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        13 => {
            abi.fetches(3);
            rt.r[0] = rt.r[13];
            continue :blk 16;
        },
        14 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0xAC, rt.r[2]);
            rt.r[6] = abi.read32(rt.r[13] +% 0xA0);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(14);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.r[1] +%= rt.r[8];
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[6], true);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[0] +%= rt.r[8];
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0801A8F4);
            rt.r[1] = abi.read32(rt.r[13] +% 0xA0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        17 => {
            abi.fetches(3);
            continue :blk 23;
        },
        18 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(0x0801A8F8);
            abi.write32(rt.r[13] +% 0xB0, rt.r[4]);
            rt.r[0] = abi.read32(0x0801A8FC);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[6] << 2);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[13] +% 0xC8, rt.r[1]);
            abi.write32(rt.r[13] +% 0xCC, rt.r[0]);
            rt.r[2] = abi.read32(0x0801A900);
            abi.write32(rt.r[13] +% 0xB4, rt.r[2]);
            continue :blk 24;
        },
        19 => {
            abi.fetches(4);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[2]));
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[3]));
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xA8);
            rt.cpuSub(null, rt.r[6], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 12;
        },
        21 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[13] +% 0xA4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x0801ABA0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        24 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[13] +% 0xAC);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        25 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x10, true);
            continue :blk 22;
        },
        26 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            continue :blk 27;
        },
        27 => {
            abi.fetches(12);
            rt.cpuSub(&rt.r[7], rt.r[7], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            abi.write32(rt.r[0] +% 0x40, rt.r[6]);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0xA0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0xA0, rt.r[1]);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 14;
        },
        28 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0xA4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        31 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0xA8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 37;
        },
        32 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0xA4, rt.r[1]);
            rt.r[1] = abi.read32(0x0801ABA4);
            rt.r[0] = abi.read32(0x0801ABA8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.callViaR1, 0x0801AB97)) return;
            continue :blk 38;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 39;
        },
        34 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801A904);
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[1], 0x2);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0xAC, rt.r[4]);
            continue :blk 31;
        },
        35 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[13] +% 0xAC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0xAC, rt.r[0]);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.r[4] = abi.read32(0x0801A98C);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.write32(rt.r[13] +% 0xBC, rt.r[0]);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        36 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[13] +% 0xA8);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0xA8, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x80;
            rt.r[1] = abi.read32(rt.r[13] +% 0xA8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[9] = rt.r[0];
            continue :blk 35;
        },
        37 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0801A8F8);
            abi.setRegNz(&rt.r[3], 0xF);
            continue :blk 42;
        },
        38 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            continue :blk 10;
        },
        39 => {
            abi.fetches(10);
            rt.r[13] +%= 0xD0;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        40 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            continue :blk 41;
        },
        41 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0801A990);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.r[0] +%= rt.r[9];
            rt.r[1] = rt.r[13] +% 0xA4;
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x0801A994);
            rt.r[0] = rt.r[13] +% 0x40;
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x0801A998);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[7], rt.r[6] << 4);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.write32(rt.r[13] +% 0xC0, rt.r[0]);
            rt.r[5] = rt.r[8];
            abi.setRegNz(&rt.r[3], 0xFF);
            continue :blk 43;
        },
        42 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 44;
        },
        43 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 45;
        },
        44 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 39;
        },
        45 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0801A99C);
            rt.r[1] = rt.r[8];
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x0801A990);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[0] +%= rt.r[9];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x55, true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        46 => {
            abi.fetches(7);
            abi.write8(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801A994);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], 0xAA);
            continue :blk 48;
        },
        47 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xAA);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AA60);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], 0x55);
            continue :blk 48;
        },
        48 => {
            abi.fetches(30);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[4] = rt.r[10];
            abi.write8(rt.r[4] +% 0x5, @truncate(rt.r[0]));
            abi.write8(rt.r[4] +% 0x6, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.write8(rt.r[4] +% 0x7, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801AA64);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            rt.r[2] = abi.read32(rt.r[13] +% 0xA0);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[2], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            rt.r[0] = rt.r[13] +% 0xA4;
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0xCC);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801AA68);
            rt.r[1] = abi.read32(rt.r[13] +% 0xB4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x10, true);
            abi.setRegNz(&rt.r[3], 0xF);
            continue :blk 49;
        },
        49 => {
            abi.fetches(7);
            legacy_clusters.ldmRegs(1, &.{ 0 });
            legacy_clusters.stmRegs(2, &.{ 0 });
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 49;
            }
            continue :blk 50;
        },
        50 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC8);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x50, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 52;
            }
            continue :blk 51;
        },
        51 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x2, true);
            rt.r[4] = abi.read32(0x0801AA6C);
            rt.r[5] = abi.read32(rt.r[13] +% 0xCC);
            rt.r[5] +%= rt.r[12];
            continue :blk 53;
        },
        52 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        53 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[7], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        54 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(rt.r[13] +% 0xA4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 55;
            }
            continue :blk 56;
        },
        55 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = abi.read32(0x0801AB38);
            rt.r[2] = abi.read32(0x0801AB3C);
            continue :blk 57;
        },
        56 => {
            abi.fetches(4);
            rt.r[1] = abi.read32(0x0801AA70);
            abi.setRegNz(&rt.r[3], 0xF);
            continue :blk 58;
        },
        57 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 59;
        },
        58 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[1] +% 0x10);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 60;
        },
        59 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.r[10];
            abi.write8(rt.r[0] +% 0x6, @truncate(rt.r[1]));
            rt.r[0] = ~rt.r[1]; rt.updateNz(rt.r[0]);
            rt.r[1] = rt.r[10];
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[13] +% 0xC0);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coPortraitStepClusterAbi, 0x0801AAD3)) return;
            continue :blk 61;
        },
        60 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x0801AA64);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        61 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[1] = rt.r[10];
            if (!abi.call(co.coFlashSectorEraseAbi, 0x0801AADB)) return;
            continue :blk 64;
        },
        62 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0801AA68);
            rt.r[2] = abi.read32(0x0801AA74);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0xFF);
            continue :blk 65;
        },
        63 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = abi.read32(0x0801AB30);
            rt.r[2] = abi.read32(0x0801AB34);
            continue :blk 66;
        },
        64 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        65 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC4);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 70;
            }
            continue :blk 69;
        },
        66 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 66;
            }
            continue :blk 55;
        },
        67 => {
            abi.fetches(43);
            rt.r[2] = abi.read32(0x0801AB40);
            rt.r[2] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.setRegNz(&rt.r[1], 0xFB);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0xB0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] +%= rt.r[9];
            rt.r[2] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[2] +% 0xC);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[13] +% 0xB0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[1] +%= rt.r[9];
            rt.r[0] = abi.read32(0x0801AB38);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(rt.r[13] +% 0xBC);
            rt.r[0] = abi.read32(0x0801AB44);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0xAC, rt.r[1]);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC4);
            rt.r[1] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[13] +% 0xC8);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x4, true);
            abi.write32(rt.r[13] +% 0xC8, rt.r[2]);
            rt.r[4] = abi.read32(rt.r[13] +% 0xCC);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x4, true);
            abi.write32(rt.r[13] +% 0xCC, rt.r[4]);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 71;
        },
        68 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[13] +% 0xB0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[13] +% 0xB0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[1] +%= rt.r[9];
            rt.r[0] = abi.read32(0x0801AB9C);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[13] +% 0xAC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0xAC, rt.r[0]);
            continue :blk 71;
        },
        69 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], rt.r[9], true);
            if (rt.CPU_Z) {
                continue :blk 70;
            }
            continue :blk 72;
        },
        70 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(0x0801AA8C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            continue :blk 73;
        },
        71 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 74;
        },
        72 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            continue :blk 73;
        },
        73 => {
            abi.fetches(7);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 65;
            }
            continue :blk 75;
        },
        74 => {
            abi.fetches(3);
            continue :blk 24;
        },
        75 => {
            abi.fetches(3);
            continue :blk 55;
        },
        else => unreachable,
    }
}

pub fn stateCheckNoCombatAnimActiveAbi() callconv(.c) void {
    if (!abi.enter(0x0801820C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            if (!abi.call(battle.combat_flow.isNoCombatAnimationProcActive, 0x08018217)) return;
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
            abi.setRegNz(&rt.r[0], 0x0);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        3 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0801823C);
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
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn stateScriptPoolLookupAAbi() callconv(.c) void {
    if (!abi.enter(0x0801833C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x08018358);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn stateScriptPoolLookupBAbi() callconv(.c) void {
    if (!abi.enter(0x0801836C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = abi.read32(0x08018388);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn stateInvokeR0AndStepCounterAbi() callconv(.c) void {
    if (!abi.enter(0x08018CC8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            abi.pushLr();
            rt.r[2] = abi.read32(0x08018CF8);
            rt.r[0] = abi.read32(0x08018CFC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08018D00);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(math.callViaR0, 0x08018CEB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(stateIncrTurnSubCounterAAbi, 0x08018CF5)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateInvokeR4WithModeAbi() callconv(.c) void {
    if (!abi.enter(0x08018D2C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08018D54);
            rt.r[1] = abi.read32(0x08018D58);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            if (!abi.call(stateWinOverlayFlagSetCAbi, 0x08018D45)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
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
            if (!legacy_clusters.callViaR4Call(0x08018D4D)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn stateInvokeCallbackR0Abi() callconv(.c) void {
    if (!abi.enter(0x08018D5C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.r[2] = abi.read32(0x08018D7C);
            rt.r[1] = abi.read32(0x08018D80);
            rt.r[3] = abi.read8(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x14, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(math.callViaR0, 0x08018D79)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateInvokeR4HelperAbi() callconv(.c) void {
    if (!abi.enter(0x08018F94)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x20);
            abi.setRegNz(&rt.r[0], rt.r[3] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(rt.r[0] +% 0xC);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!legacy_clusters.callViaR4Call(0x08018FBF)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateRefreshProcScriptHandleAbi() callconv(.c) void {
    if (!abi.enter(0x0801926C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08019284);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0801927F)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateReadLinkFxPanelStateAbi() callconv(.c) void {
    if (!abi.enter(0x08019A1C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08019A64);
            if (!abi.call(link_mod.linkFxPanelStateReadAbi, 0x08019A25)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(28);
            rt.r[1] = abi.read32(0x08019A68);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(rt.r[3] +% 0x20);
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x48, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4A, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x3, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn stateReleaseAnimatorSlotWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08019FA8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            abi.pushLr();
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x08019FC8);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x38);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(stateReleaseAnimatorSlotCoreAbi, 0x08019FD3)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(proc.procSlotReleaseAbi, 0x08019FC7)) return;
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

pub fn stateUpdatePrimaryOamTransformAbi() callconv(.c) void {
    if (!abi.enter(0x0801A06C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x0801A0A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(3);
            rt.r[5] = abi.read32(0x0801A0A4);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(stateUpdateOamSpriteTransformAbi, 0x0801A08F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x0801A0A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateAnimatorPosQueryAbi() callconv(.c) void {
    if (!abi.enter(0x0801A124)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = abi.read32(0x0801A158);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[3] +% 0x14);
            rt.r[0] = abi.read32(rt.r[3] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[3] +% 0x18);
            rt.r[0] = abi.read32(rt.r[3] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn stateStepAnimatorSlotCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0801A15C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x4C);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = abi.read32(0x0801A180);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x14);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x18);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

pub fn stateEnqueueAnimOamWrapAbi() callconv(.c) void {
    if (!abi.enter(0x0801A660)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x0801A694);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(3);
            rt.r[5] = abi.read32(0x0801A698);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(stateEnqueueLayeredAnimOamAbi, 0x0801A683)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x0801A694);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateIdentifyFlashChipAbi() callconv(.c) void {
    if (!abi.enter(0x0801AFC8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x0801AFDC);
            if (!abi.call(save_flash.identifyFlashChip, 0x0801AFD1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn stateForwardMenuLookupAbi() callconv(.c) void {
    if (!abi.enter(0x08018098)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[2] = abi.read32(0x080180B4);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read32(rt.r[0] +% 0x4);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(menu.setup.menuGuardInsertOrUpdateAbi, 0x080180C3)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x080180E8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x8, true);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateLoadScriptResourceAbi() callconv(.c) void {
    if (!abi.enter(0x08018184)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(0x080181CC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            rt.r[2] = abi.read32(0x080181D4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080181D0);
            if (!abi.call(stateLookupTextResourceAbi, 0x0801819B)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.r[3] = abi.read32(0x080181D4);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[0] +% 0x14, rt.r[1]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateResolveAssetStringAbi() callconv(.c) void {
    if (!abi.enter(0x080183C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = abi.read32(0x080183E4);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(stateScriptPoolHelperAbi, 0x080183E1)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn stateLookupTextResourceAbi() callconv(.c) void {
    if (!abi.enter(0x08018400)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            if (!abi.call(stateClearScriptGlobalWordAbi, 0x08018409)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(stateScriptPoolLookupBAbi, 0x0801840F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        4 => {
            abi.fetches(20);
            rt.r[3] = abi.read32(0x08018440);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[5]);
            abi.write16(rt.r[0] +% 0xC, @truncate(rt.r[4]));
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

pub fn stateInvokeCallbackR1Abi() callconv(.c) void {
    if (!abi.enter(0x0801844C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[4] = abi.read32(0x080184B0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[6] = abi.read32(0x080184B4);
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(math.callViaR1, 0x080184A5)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateDispatchMenuPromptAbi() callconv(.c) void {
    if (!abi.enter(0x080184B8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x08018524);
            rt.r[0] = abi.read32(0x08018528);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!abi.call(menu.setup.menuGuardLookupByteAbi, 0x080184D9)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(24);
            rt.r[0] = abi.read32(0x0801852C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = ~rt.r[0]; rt.updateNz(rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[2]));
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[6], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateCheckOverlayAndScriptLoadAbi() callconv(.c) void {
    if (!abi.enter(0x080185C8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[5] = abi.read32(0x0801860C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x9);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(4);
            if (!abi.call(proc.winPanelOverlayCheckAbi, 0x080185DF)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x28);
            if (!abi.call(cutscene.cutsceneScriptBufferLoadAbi, 0x080185FD)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08018610);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            if (!abi.call(math.callViaR0, 0x08018603)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[4] +% 0x8, rt.r[0]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateCloseOverlayPlaySfxLoadAbi() callconv(.c) void {
    if (!abi.enter(0x080186AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x080186F4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x12);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x080186D0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(ui.legacy_wrap_2.func_0801862C, 0x080186ED)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0801872C);
            rt.r[0] = abi.read16(rt.r[4] +% 0x1E);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x28);
            if (!abi.call(cutscene.cutsceneScriptBufferLoadAbi, 0x08018711)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x080186F3)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x2C);
            if (!abi.call(math.callViaR0, 0x08018717)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            continue :blk 8;
        },
        13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08018730);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x0801871F)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08018725)) return;
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn stateSpawnMapEntityHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08018734)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            continue :blk 3;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_C) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateCheckArmyVictoryAndAdvanceAbi() callconv(.c) void {
    if (!abi.enter(0x08018D84)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[5], 0x68);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[6], rt.r[6] *% rt.r[5]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08018DDC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x26, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x26, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.records.isArmyAlive, 0x08018DB5)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(battle.combat_flow.finishBattleAndAdvancePhase, 0x08018DD1)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(battle.combat_flow.markArmyDefeated, 0x08018DC3)) return;
            continue :blk 3;
        },
        7 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08018DE0);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn stateAllocProcAndTransitionAbi() callconv(.c) void {
    if (!abi.enter(0x0801912C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            if (!abi.call(statePlaySfxAndForwardAbi, 0x08019135)) return;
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
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08019164);
            if (!proc.allocProcSlotCall(0x08019147)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(stateKillProcPlaySfxAndLockAbi, 0x08019141)) return;
            continue :blk 2;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x44);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x22, @truncate(rt.r[1]));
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

pub fn stateCursorBracketCountQueryAbi() callconv(.c) void {
    if (!abi.enter(0x08019288)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(3);
            rt.r[5] = abi.read32(0x080192B0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn stateWindowLayoutSetupHelperAbi() callconv(.c) void {
    if (!abi.enter(0x08019640)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            rt.r[3] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[2] +% 0x3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x5);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 5;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.write8(rt.r[2] +% 0x3, @truncate(rt.r[0]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn stateCopyWindowRowDataAAbi() callconv(.c) void {
    if (!abi.enter(0x08019678)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[1] = abi.read32(0x080196C8);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x0801968D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080196CC);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080196D0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[13];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn stateCopyWindowRowDataCAbi() callconv(.c) void {
    if (!abi.enter(0x0801977C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.r[1] = abi.read32(0x080197CC);
            rt.r[0] = rt.r[13];
            abi.setRegNz(&rt.r[2], 0x4);
            if (!abi.call(crt.cMemcpy, 0x08019791)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(0x080197D0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080197D4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[13];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn stateUploadMapBgPaletteSlotAbi() callconv(.c) void {
    if (!abi.enter(0x0801990C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            rt.r[5] = abi.read32(0x08019964);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08019968);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08019947)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08019924);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x08019923)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x0801996C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xB8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyPaletteCall(0x0801995F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn stateOpenDefaultFramedWindowAbi() callconv(.c) void {
    if (!abi.enter(0x08019A6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x4;
            rt.r[1] = abi.read32(0x08019AB0);
            rt.r[4] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read32(0x08019AB4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(25);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x8, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[4]);
            rt.r[0] = abi.read32(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x1);
            rt.r[2] = rt.sext8(abi.read8(rt.r[4] +% rt.r[2]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], 0x3);
            rt.r[3] = rt.sext8(abi.read8(rt.r[4] +% rt.r[3]));
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[4] = abi.read8(rt.r[4] +% 0x2);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            if (!abi.call(stateBuildWindowMenuPanelBAbi, 0x08019AA9)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateEnqueueOamDepthOrSimpleAbi() callconv(.c) void {
    if (!abi.enter(0x08019ABC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[13] -%= 0xC;
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[6] = abi.read32(rt.r[13] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[13] +% 0x2C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            rt.r[1] = abi.read32(rt.r[13] +% 0x28);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.oamEnqueueEntryBlendDepthAbi, 0x08019AFD)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[13] +% 0x20);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.oamEnqueueEntrySimpleAbi, 0x08019AE3)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[13] +%= 0xC;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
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

pub fn stateAllocOamQueueAndInitAbi() callconv(.c) void {
    if (!abi.enter(0x08019F18)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            rt.r[1] = abi.read32(rt.r[13] +% 0x18);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[4] = abi.read32(0x08019F48);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            if (!abi.call(stateAllocOamQueueEntrySlotAbi, 0x08019F47)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        7 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn stateReleaseAnimatorSlotCoreAbi() callconv(.c) void {
    if (!abi.enter(0x08019FD8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x0801A014);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[6], 0x4C);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.r[5] = rt.r[12];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(0x0801A018);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x1, true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[2], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.write32(rt.r[4] +% 0x0, rt.r[3]);
            continue :blk 1;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateStepAnimAndTransformAbi() callconv(.c) void {
    if (!abi.enter(0x0801A0A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x0801A0E4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(3);
            rt.r[5] = abi.read32(0x0801A0E8);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(stateUpdateOamSpriteTransformAbi, 0x0801A0CB)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x0801A0E4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            if (!abi.call(stateStepTrigAnimatorOamAbi, 0x0801A0D3)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn stateBindAnimatorPaletteAttrAbi() callconv(.c) void {
    if (!abi.enter(0x0801A218)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[3] = abi.read32(0x0801A238);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn stateSpawnEntitySlotAnimAAbi() callconv(.c) void {
    if (!abi.enter(0x0801A33C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0801A370);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[4], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] << 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[5], 16));
            if (!abi.call(stateSpawnEntitySlotAnimBAbi, 0x0801A36B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x28, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn stateSpawnEntitySlotAnimBAbi() callconv(.c) void {
    if (!abi.enter(0x0801A38C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(63);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x4C);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.r[0] = abi.read32(0x0801A414);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[12] = rt.r[4];
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = rt.r[12];
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.write32(rt.r[0] +% 0x10, rt.r[4]);
            abi.write32(rt.r[0] +% 0xC, rt.r[4]);
            abi.write32(rt.r[0] +% 0x18, rt.r[4]);
            abi.write32(rt.r[0] +% 0x14, rt.r[4]);
            abi.write16(rt.r[0] +% 0x1C, @truncate(rt.r[4]));
            abi.write32(rt.r[0] +% 0x48, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 14));
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[2] +% 0x20, rt.r[0]);
            abi.write8(rt.r[2] +% 0x1E, @truncate(rt.r[3]));
            abi.write16(rt.r[2] +% 0x26, @truncate(rt.r[4]));
            abi.write32(rt.r[2] +% 0x2C, rt.r[4]);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[4]));
            rt.r[1] = abi.read32(0x0801A418);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[1] = abi.read16(rt.r[2] +% 0x38);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write16(rt.r[2] +% 0x38, @truncate(rt.r[1]));
            rt.r[2] = abi.read16(rt.r[2] +% 0x3A);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            rt.r[1] = rt.r[12];
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[1] +% 0x3C, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x3E, @truncate(rt.r[0]));
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x18, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            abi.write32(rt.r[1] +% 0x44, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = rt.r[12];
            abi.write32(rt.r[2] +% 0x30, rt.r[0]);
            abi.write32(rt.r[2] +% 0x34, rt.r[1]);
            rt.r[1] = abi.read32(0x0801A41C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn stateStepTrigAndEnqueueOamAbi() callconv(.c) void {
    if (!abi.enter(0x0801A61C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(0x0801A658);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(3);
            rt.r[5] = abi.read32(0x0801A65C);
            continue :blk 3;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(stateEnqueueLayeredAnimOamAbi, 0x0801A63F)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(0x0801A658);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            if (!abi.call(stateStepTrigAnimatorOamAbi, 0x0801A647)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn stateOamQueueAnchorPushAbi() callconv(.c) void {
    if (!abi.enter(0x0801A6F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0801A70C);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[5] +% rt.r[7]));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(0x0801A734);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[1] +% 0x0, rt.r[2]);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0xC, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[7] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(5);
            abi.write32(rt.r[1] +% 0x4, rt.r[2]);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.write32(rt.r[4] +% 0x4, rt.r[1]);
            abi.write32(rt.r[1] +% 0x4, rt.r[2]);
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 3;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x4);
            abi.write32(rt.r[5] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn stateSaveFlashInvokeR1Abi() callconv(.c) void {
    if (!abi.enter(0x0801ABC0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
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
            rt.r[1] = abi.read32(0x0801AC08);
            rt.r[0] = abi.read32(0x0801AC0C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(math.callViaR1, 0x0801ABD7)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0xFF);
            rt.r[3] = abi.read32(0x0801AC10);
            abi.setRegNz(&rt.r[2], 0xF);
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.r[0] = abi.read8(rt.r[3] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[3] +% 0x10, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801AC0C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(stateSaveFlashEraseAndSyncAbi, 0x0801AC05)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn stateSaveSlotReadPayloadCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0801AD38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(co.coSaveSlotReadPayloadAbi, 0x0801AD49)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[1] = abi.read32(0x0801AD54);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        5 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(0x0801AD78);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x20, true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x10);
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 1;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn stateFlashSectorWriteVerifyAAbi() callconv(.c) void {
    if (!abi.enter(0x0801AFEC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x0801B034);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801B038);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(co.coFlashTimerInitAbi, 0x0801AFFF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[7] = abi.read32(0x0801B03C);
            rt.r[0] = abi.read32(0x0801B040);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[0], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            if (!abi.call(co.coFlashBankSelectAbi, 0x0801B015)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(co.coFlashSectorEraseAbi, 0x0801B01D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(co.coSaveSlotVerifyHeaderAbi, 0x0801B025)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801B06C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 11;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFA);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn stateFlashSectorWriteVerifyBAbi() callconv(.c) void {
    if (!abi.enter(0x0801AFFE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[7] = abi.read32(0x0801B03C);
            rt.r[0] = abi.read32(0x0801B040);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[0], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 5);
            if (!abi.call(co.coFlashBankSelectAbi, 0x0801B015)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(co.coFlashSectorEraseAbi, 0x0801B01D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(co.coSaveSlotVerifyHeaderAbi, 0x0801B025)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801B06C);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 10;
        },
        8 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x4);
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFA);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}




fn runSaveRecordTailBody() void {
    abi.fetches(5);
    legacy_clusters.popRegsSeq(&.{ 4, 5 });
    legacy_clusters.popReturnTo(0);
}

fn runSaveRecordLoadBody() void {
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0x0);
    if (!abi.call(co.coSaveRecordLoadPrimaryAbi, 0x0801A78B)) return;
    runSaveRecordTailBody();
}

