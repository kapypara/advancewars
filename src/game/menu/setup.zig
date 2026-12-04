//! Title screen, menus, sound cues, and pre-battle UI initialization.

const std = @import("std");
const rt = @import("runtime");
const legacy_clusters = @import("../legacy_clusters.zig");
const link = @import("../link.zig");
const ai = @import("../ai.zig");
const save_flash = @import("../save_flash.zig");
const math = @import("../math.zig");
const crt = @import("../crt.zig");
const dispatch = @import("../dispatch.zig");
const sprite_anim = @import("../sprite_anim.zig");
const turn = @import("../turn.zig");
const abi = @import("../abi.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const co = @import("../co.zig");
const dma = @import("../dma.zig");
const hw = @import("../hw.zig");
const map = @import("../map.zig");
const mem = @import("../mem.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const state = @import("../state.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

/// Typed cross-module bridge refreshing a BG tile cell (`func_0800E738`).
pub inline fn refreshTileCellCall(comptime ret_addr: u32) bool {
    return abi.call(menuTileTableWriteStepAbi, ret_addr);
}

/// [Phase 4 API — uncalled while func_08018B68 preserves exact loop fetches/flags]
/// Look up `key` in an `0xFF`-terminated array of 8-byte menu guard entries.
pub fn lookupGuardTable(entries: []const [8]u8, key: u8, fallback: u8) u8 {
    for (entries) |entry| {
        if (entry[0] == 0xFF) break;
        if (entry[1] == key) return entry[0];
    }
    return fallback;
}

const system = @import("system.zig");

/// Look up guard byte for `u8(r0)` in `menu_guard` (`0x0300_4280`), defaulting to `[menu_selection]` (`0x08018B68`).
pub fn menuGuardLookupByteAbi() callconv(.c) void {
    if (!abi.enter(0x08018B68)) return;
    abi.fetches(11);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);

    const key: u8 = @truncate(rt.r[0]);
    rt.r[4] = key;
    rt.r[2] = 0;
    rt.r[3] = types.addr.menu_guard;
    const first = mem.readU8(types.addr.menu_guard);
    rt.r[1] = first;

    var result_addr: u32 = types.addr.menu_selection;
    if (first == 0xFF) {
        rt.cpuSub(null, first, 0xFF, true);
        abi.fetches(3);
    } else {
        abi.fetches(3);
        rt.r[1] = types.addr.menu_guard;
        var idx: u8 = 0;
        while (true) {
            abi.fetches(7);
            const entry_addr = types.addr.menu_guard +% (@as(u32, idx) << 3);
            const entry_key = mem.readU8(entry_addr +% 1);
            rt.r[0] = entry_addr;
            rt.r[5] = entry_key;
            if (entry_key == key) {
                rt.cpuSub(null, entry_key, key, true);
                result_addr = entry_addr;
                break;
            }
            abi.fetches(10);
            idx +%= 1;
            rt.r[2] = idx;
            const next_addr = types.addr.menu_guard +% (@as(u32, idx) << 3);
            const next_sentinel = mem.readU8(next_addr);
            rt.r[0] = next_sentinel;
            if (next_sentinel == 0xFF) {
                rt.cpuSub(null, next_sentinel, 0xFF, true);
                abi.fetches(3);
                result_addr = types.addr.menu_selection;
                break;
            }
        }
    }

    abi.fetches(6);
    rt.r[0] = mem.readU8(result_addr);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    popReturnValue();
}

/// Insert or update `(val=u8(r0), key=u8(r1), cb=r2)` in the `0xFF`-terminated `menu_guard` table (`0x08018AC0`).
pub fn menuGuardInsertOrUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x08018AC0)) return;
    abi.fetches(14);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);

    const val: u8 = @truncate(rt.r[0]);
    const key: u8 = @truncate(rt.r[1]);
    const cb: u32 = rt.r[2];
    const base = types.addr.menu_guard;
    rt.r[7] = cb;
    rt.r[6] = val;
    rt.r[4] = key;
    rt.r[5] = base;

    var idx: u32 = 0;
    var entry_addr: u32 = base;
    const first = mem.readU8(base);
    rt.r[0] = base;
    rt.r[1] = first;
    rt.r[2] = 0;
    rt.cpuSub(null, first, 0xFF, true);

    var append_sentinel = (first == 0xFF);
    if (!append_sentinel) {
        abi.fetches(5);
        const k0 = mem.readU8(base +% 1);
        rt.r[0] = k0;
        rt.cpuSub(null, k0, key, true);
        if (k0 == key) {
            abi.fetches(8);
            rt.r[1] = first;
        } else {
            abi.fetches(3);
            while (true) {
                abi.fetches(7);
                entry_addr +%= 8;
                idx +%= 1;
                const s = mem.readU8(entry_addr);
                rt.r[1] = entry_addr;
                rt.r[2] = idx;
                rt.r[0] = s;
                rt.cpuSub(null, s, 0xFF, true);
                if (s == 0xFF) {
                    append_sentinel = true;
                    break;
                }
                abi.fetches(5);
                const k = mem.readU8(entry_addr +% 1);
                rt.r[0] = k;
                rt.cpuSub(null, k, key, true);
                if (k == key) {
                    abi.fetches(8);
                    rt.r[1] = s;
                    break;
                }
            }
        }
    }

    if (append_sentinel) {
        abi.fetches(8);
        mem.writeU8(base +% ((idx +% 1) << 3), 0xFF);
        rt.r[1] = 0xFF;
    }

    abi.fetches(10);
    const slot_off = idx << 3;
    const dst = base +% slot_off;
    mem.writeU8(dst, val);
    mem.writeU8(dst +% 1, key);
    mem.writeU32(dst +% 4, cb);
    rt.r[0] = dst +% 4;
    rt.r[2] = idx;
    rt.r[3] = slot_off;
    rt.cpuSub(null, idx, 0xE, true);

    if (idx > 0xE) {
        while (true) {
            abi.fetches(3);
        }
    }

    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Batch-register `0xFF`-terminated key list `[r1]` in `menu_guard` with guard value `u8(r0)` (`0x08018B28`).
pub fn menuGuardBatchRegisterAbi() callconv(.c) void {
    if (!abi.enter(0x08018B28)) return;
    abi.fetches(11);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);

    rt.r[4] = rt.r[1];
    rt.r[5] = @as(u8, @truncate(rt.r[0]));
    rt.r[2] = types.addr.menu_guard;
    var idx: u8 = 0;
    const first = mem.readU8(types.addr.menu_guard);
    rt.r[1] = 0;
    rt.r[0] = first;
    rt.cpuSub(null, first, 0xFF, true);
    if (first != 0xFF) {
        while (true) {
            abi.fetches(10);
            idx +%= 1;
            rt.r[1] = idx;
            const s = mem.readU8(types.addr.menu_guard +% (@as(u32, idx) << 3));
            rt.r[0] = s;
            rt.cpuSub(null, s, 0xFF, true);
            if (s == 0xFF) break;
        }
        abi.fetches(3);
    }

    while (true) {
        abi.fetches(5);
        const k = mem.readU8(rt.r[4]);
        rt.r[0] = k;
        rt.cpuSub(null, k, 0xFF, true);
        if (k == 0xFF) break;
        abi.fetches(8);
        rt.r[4] +%= 1;
        rt.r[1] = k;
        rt.r[0] = rt.r[5];
        abi.setRegNz(&rt.r[2], 0);
        if (!abi.call(menuGuardInsertOrUpdateAbi, 0x08018B5D)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}

/// Decrement menu countdown `[r0 + 0x44]`, end active proc on underflow, and refresh every 8 ticks (`0x08074B8C`).
pub fn menuCountdownTickAndClearAbi() callconv(.c) void {
    if (!abi.enter(0x08074B8C)) return;
    abi.fetches(11);
    abi.pushLr();
    abi.pushReg(4);

    const timer_addr = rt.r[0] +% 0x44;
    rt.r[4] = timer_addr;
    const next: u16 = mem.readU16(timer_addr) -% 1;
    mem.writeU16(timer_addr, next);
    const shifted: u32 = @as(u32, next) << 16;
    rt.r[0] = shifted;
    rt.cpuSub(null, shifted, 0, true);
    if (@as(i16, @bitCast(next)) < 0) {
        abi.fetches(6);
        rt.r[0] = mem.readU8(types.addr.active_proc_idx);
        if (!proc.clearProcSlotCall(0x08074BA7)) return;
    }

    abi.fetches(7);
    const cur_timer = mem.readU16(rt.r[4]);
    rt.r[4] = cur_timer;
    const masked: u32 = cur_timer & 7;
    abi.setRegNz(&rt.r[0], masked);
    rt.cpuSub(null, masked, 0, true);
    if (masked == 0) {
        abi.fetches(4);
        if (!abi.call(proc.shadowPaletteFlushAllAbi, 0x08074BB5)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturn();
}

pub fn popReturnValue() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

pub fn spawnProcZero(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnChildAbi, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn callVoidFn(comptime target: fn () callconv(.c) void, comptime ret_addr: u32) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(target, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn callSingleU32(
    comptime target: fn () callconv(.c) void,
    comptime arg0: u32,
    comptime fetches_before: u32,
    comptime ret_addr: u32,
    comptime returns_val: bool,
) void {
    abi.fetches(fetches_before);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], arg0);
    if (!abi.call(target, ret_addr)) return;
    abi.fetches(4);
    if (returns_val) popReturnValue() else abi.popReturn();
}

pub fn callRomPtr18400(comptime ptr_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(ptr_ref);
    if (!abi.call(state.init.stateLookupTextResourceAbi, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn clearSubstate2AndSpawnProc(
    comptime substate_ref: u32,
    comptime proc_ref: u32,
    comptime ret_addr: u32,
) void {
    abi.fetches(11);
    abi.pushLr();
    const state_ptr = abi.read32(abi.read32(substate_ref));
    abi.write16(state_ptr +% 2, 0);
    rt.r[0] = abi.read32(proc_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnChildAbi, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn spawnMenuProc31E0Set1E(
    comptime def_ref: u32,
    comptime proc_pool_ref: u32,
    comptime win_ctrl_ref: ?u32,
    comptime ret_addr: u32,
) void {
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0] & 0xFFFF;
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnRootAbi, ret_addr)) return;

    abi.fetches(if (win_ctrl_ref != null) 20 else 13);
    const slot_off = @as(u32, @bitCast(abi.signExtend8(@truncate(rt.r[0])))) * 96;
    const proc_addr = abi.read32(proc_pool_ref) +% slot_off;
    abi.write16(proc_addr +% 0x1E, @truncate(rt.r[4]));
    if (win_ctrl_ref) |win_ref| {
        const reg_addr = abi.read32(win_ref);
        abi.write8(reg_addr, @truncate((abi.read8(reg_addr) & 0x3F) | 0x80));
    }

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

pub fn spawnMenuProc320CSet1E(comptime def_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0] & 0xFFFF;
    rt.r[0] = abi.read32(def_ref);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnChildAbi, ret_addr)) return;

    abi.fetches(6);
    abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[4]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Decode a packed 5-bit value at `base + table_off + row_offsets[row] + col`.
pub fn calcPackedEntryAddr(base: u32, row_table_off: u32, data_off: u32, row_offset: u16, col: u32) u32 {
    _ = row_table_off;
    return base +% data_off +% row_offset +% col;
}

/// Enter top-level game mode `1` via `0x080001FC` (`0x08004588`).
pub fn menuEnterGameMode1Abi() callconv(.c) void {
    if (!abi.enter(0x08004588)) return;
    callSingleU32(crt.setMainLoopMode, 1, 6, 0x08004591, false);
}

/// Enter top-level game mode `4` via `0x080001FC` (`0x08004644`).
pub fn menuEnterGameMode4Abi() callconv(.c) void {
    if (!abi.enter(0x08004644)) return;
    callSingleU32(crt.setMainLoopMode, 4, 6, 0x0800464D, false);
}

/// Run title/boot transition `0x08002DEC` (`0x080046D4`).
pub fn menuRunTitleBootTransitionAbi() callconv(.c) void {
    if (!abi.enter(0x080046D4)) return;
    callVoidFn(system.menuTitleBootTransitionAbi, 0x080046DB);
}

/// Play/switch menu BGM/state track `7` via `0x0800473C` (`0x0800476C`).
pub fn menuPlayBgmTrack7Abi() callconv(.c) void {
    if (!abi.enter(0x0800476C)) return;
    callSingleU32(menuSwitchBgmTrackCoreAbi, 7, 6, 0x08004775, false);
}

/// Play/switch menu BGM/state track `1` via `0x0800473C` (`0x08004778`).
pub fn menuPlayBgmTrack1Abi() callconv(.c) void {
    if (!abi.enter(0x08004778)) return;
    callSingleU32(menuSwitchBgmTrackCoreAbi, 1, 6, 0x08004781, false);
}

/// Play/switch menu BGM/state track `3` via `0x0800473C` (`0x08004784`).
pub fn menuPlayBgmTrack3Abi() callconv(.c) void {
    if (!abi.enter(0x08004784)) return;
    callSingleU32(menuSwitchBgmTrackCoreAbi, 3, 6, 0x0800478D, false);
}

/// Play/switch menu BGM/state track `4` via `0x0800473C` (`0x08004790`).
pub fn menuPlayBgmTrack4Abi() callconv(.c) void {
    if (!abi.enter(0x08004790)) return;
    callSingleU32(menuSwitchBgmTrackCoreAbi, 4, 6, 0x08004799, false);
}

/// Stop/reset menu BGM/state track (`-1`) via `0x0800473C` (`0x0800479C`).
pub fn menuStopBgmTrackAbi() callconv(.c) void {
    if (!abi.enter(0x0800479C)) return;
    callSingleU32(menuSwitchBgmTrackCoreAbi, @bitCast(@as(i32, -1)), 7, 0x080047A7, false);
}

/// Load/resolve menu resource `0x08004844` via `0x08018400` (`0x08004838`).
pub fn menuLoadResourceSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x08004838)) return;
    callRomPtr18400(0x08004844, 0x08004841);
}

/// Load/resolve menu resource `0x08004854` via `0x08018400` (`0x08004848`).
pub fn menuLoadResourceSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x08004848)) return;
    callRomPtr18400(0x08004854, 0x08004851);
}

/// Load/resolve menu resource `0x08004864` via `0x08018400` (`0x08004858`).
pub fn menuLoadResourceSlotCAbi() callconv(.c) void {
    if (!abi.enter(0x08004858)) return;
    callRomPtr18400(0x08004864, 0x08004861);
}

/// Load/resolve menu resource `0x08004874` via `0x08018400` (`0x08004868`).
pub fn menuLoadResourceSlotDAbi() callconv(.c) void {
    if (!abi.enter(0x08004868)) return;
    callRomPtr18400(0x08004874, 0x08004871);
}

/// Load/resolve menu resource `0x08004884` via `0x08018400` (`0x08004878`).
pub fn menuLoadResourceSlotEAbi() callconv(.c) void {
    if (!abi.enter(0x08004878)) return;
    callRomPtr18400(0x08004884, 0x08004881);
}

/// Enqueue menu dialog `0x08004B7C` with mode `0` via `0x08004B8C` (`0x08004B6C`).
pub fn menuEnqueueDialogMode0Abi() callconv(.c) void {
    if (!abi.enter(0x08004B6C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[2] = abi.read32(0x08004B7C);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(menuEnqueueDialogCoreAbi, 0x08004B77)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Enqueue menu dialog with explicit mode `2` via `0x08004B8C` (`0x08004B80`).
pub fn menuEnqueueDialogMode2Abi() callconv(.c) void {
    if (!abi.enter(0x08004B80)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[3], 2);
    if (!abi.call(menuEnqueueDialogCoreAbi, 0x08004B89)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Poll menu input / frame sync helper `0x0807A830` (`0x08004BE8`).
pub fn menuPollInputFrameSyncAbi() callconv(.c) void {
    if (!abi.enter(0x08004BE8)) return;
    callVoidFn(crt.cStrcpy, 0x08004BEF);
}

/// Play menu sound effect `0x85` via `0x0803D880` (`0x08004F8C`).
pub fn menuPlaySfx85Abi() callconv(.c) void {
    if (!abi.enter(0x08004F8C)) return;
    callSingleU32(sound.playSignedSfxAbi, 0x85, 6, 0x08004F95, false);
}

/// Play menu sound effect `0x86` via `0x0803D880` (`0x08004F98`).
pub fn menuPlaySfx86Abi() callconv(.c) void {
    if (!abi.enter(0x08004F98)) return;
    callSingleU32(sound.playSignedSfxAbi, 0x86, 6, 0x08004FA1, false);
}

/// Check save/campaign slot `0` via `0x080051C0` (`0x08005284`).
pub fn menuSaveSlotCheck0Abi() callconv(.c) void {
    if (!abi.enter(0x08005284)) return;
    callSingleU32(menuSaveSlotCheckCoreAbi, 0, 6, 0x0800528D, true);
}

/// Check save/campaign slot `1` via `0x080051C0` (`0x08005290`).
pub fn menuSaveSlotCheck1Abi() callconv(.c) void {
    if (!abi.enter(0x08005290)) return;
    callSingleU32(menuSaveSlotCheckCoreAbi, 1, 6, 0x08005299, true);
}

/// Check save/campaign slot `2` via `0x080051C0` (`0x0800529C`).
pub fn menuSaveSlotCheck2Abi() callconv(.c) void {
    if (!abi.enter(0x0800529C)) return;
    callSingleU32(menuSaveSlotCheckCoreAbi, 2, 6, 0x080052A5, true);
}

/// Clear menu substate `+2` (`0x080052C0`) and spawn proc `0x080052C4` (`0x080052A8`).
pub fn menuClearSubstateSpawnAAbi() callconv(.c) void {
    if (!abi.enter(0x080052A8)) return;
    clearSubstate2AndSpawnProc(0x080052C0, 0x080052C4, 0x080052BB);
}

/// Clear menu substate `+2` (`0x080052F8`) and spawn proc `0x080052FC` (`0x080052E0`).
pub fn menuClearSubstateSpawnBAbi() callconv(.c) void {
    if (!abi.enter(0x080052E0)) return;
    clearSubstate2AndSpawnProc(0x080052F8, 0x080052FC, 0x080052F3);
}

/// Spawn proc `0x08007858` and record slot handle at `[state+0x6B]` (`0x08007840`).
pub fn menuSpawnSlotRecordHandleAbi() callconv(.c) void {
    if (!abi.enter(0x08007840)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08007858);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.procSpawnRootAbi, 0x0800784B)) return;
    abi.fetches(8);
    const dst = abi.read32(abi.read32(0x0800785C)) +% 0x6B;
    abi.write8(dst, @truncate(rt.r[0]));
    abi.popReturn();
}

/// Resolve 5-bit tile/menu byte `(col=r0, row=r1)` and dispatch via `0x0800C2C8` (`0x0800C314`).
pub fn menuResolveTileByteDispatchAbi() callconv(.c) void {
    if (!abi.enter(0x0800C314)) return;
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const base = abi.read32(abi.read32(0x0800C33C));
    const row_tbl_off = abi.read32(0x0800C340);
    const data_off = abi.read32(0x0800C344);
    const row_off = abi.read16(base +% row_tbl_off +% (rt.r[1] << 1));
    const byte_addr = calcPackedEntryAddr(base, row_tbl_off, data_off, row_off, rt.r[0]);
    abi.setRegNz(&rt.r[0], abi.read8(byte_addr) & 0x1F);
    if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x0800C337)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnValue();
}

/// Reset script/menu buffer via `0x0807A8A0` and cache `r0` at `0x0800F0B8` (`0x0800F098`).
pub fn menuResetScriptBufferCacheAbi() callconv(.c) void {
    if (!abi.enter(0x0800F098)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x0800F0B0);
    rt.r[1] = abi.read32(0x0800F0B4);
    abi.setRegNz(&rt.r[2], 0x3D);
    if (!abi.call(crt.cMemcpy, 0x0800F0A7)) return;

    abi.fetches(7);
    abi.write32(abi.read32(0x0800F0B8), rt.r[4]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down audio/interrupt state via `0x08010B44` and clear `arg->+8` (`0x0800F628`).
pub fn menuTeardownAudioIrqClearAbi() callconv(.c) void {
    if (!abi.enter(0x0800F628)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    if (!abi.call(hw.disableDisplayVBlankIrqAltAbi, 0x0800F631)) return;

    abi.fetches(7);
    abi.write32(rt.r[4] +% 8, 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn `0x0800F664` indexed proc storing `u16(r0)` at `+0x1E` (`0x0800F63C`).
pub fn menuSpawnIndexedProcAAbi() callconv(.c) void {
    if (!abi.enter(0x0800F63C)) return;
    spawnMenuProc31E0Set1E(0x0800F664, 0x0800F668, null, 0x0800F64D);
}

/// Spawn `0x0800F694` indexed proc storing `u16(r0)` at `+0x1E` (`0x0800F66C`).
pub fn menuSpawnIndexedProcBAbi() callconv(.c) void {
    if (!abi.enter(0x0800F66C)) return;
    spawnMenuProc31E0Set1E(0x0800F694, 0x0800F698, null, 0x0800F67D);
}

/// Spawn `0x0800F6D0` indexed proc storing `u16(r0)` at `+0x1E` and setting bit `0x80` (`0x0800F69C`).
pub fn menuSpawnIndexedProcBit80AAbi() callconv(.c) void {
    if (!abi.enter(0x0800F69C)) return;
    spawnMenuProc31E0Set1E(0x0800F6D0, 0x0800F6D4, 0x0800F6D8, 0x0800F6AD);
}

/// Spawn `0x0800F710` indexed proc storing `u16(r0)` at `+0x1E` and setting bit `0x80` (`0x0800F6DC`).
pub fn menuSpawnIndexedProcBit80BAbi() callconv(.c) void {
    if (!abi.enter(0x0800F6DC)) return;
    spawnMenuProc31E0Set1E(0x0800F710, 0x0800F714, 0x0800F718, 0x0800F6ED);
}

/// Spawn `0x0800F734` proc storing `u16(r0)` at `+0x1E` (`0x0800F71C`).
pub fn menuSpawnParamProcAAbi() callconv(.c) void {
    if (!abi.enter(0x0800F71C)) return;
    spawnMenuProc320CSet1E(0x0800F734, 0x0800F72D);
}

/// Spawn `0x0800F750` proc storing `u16(r0)` at `+0x1E` (`0x0800F738`).
pub fn menuSpawnParamProcBAbi() callconv(.c) void {
    if (!abi.enter(0x0800F738)) return;
    spawnMenuProc320CSet1E(0x0800F750, 0x0800F749);
}

pub fn menuPlaySfxConfirmAbi() callconv(.c) void {
    if (!abi.enter(0x08004594)) return;
    abi.fetches(6);
    abi.pushLr();
    if (!sound.playSfxCall(0x66, 0x0800459D)) return;
    system.finishWithMenu01FC(0x080045A3);
}

pub fn menuRefreshScriptHandleAbi() callconv(.c) void {
    if (!abi.enter(0x080045AC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x080045B3)) return;
    system.finishWithMenu01FC(0x080045B9);
}

pub fn menuNoopStubAbi() callconv(.c) void {
    if (!abi.enter(0x080045BC)) return;
    system.callMenu19608Then45CC(0x080045C3, 0x080045C7);
}

pub fn menuOpenPromptAndPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x080045CC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.init.stateOpenDefaultFramedWindowAbi, 0x080045D3)) return;
    abi.fetches(5);
    if (!sound.playSfxCall(0x66, 0x080045D9)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(abi.read32(0x080045E8));
    abi.setRegNz(&rt.r[1], 3);
    abi.write16(rt.r[0] +% 4, 3);
    if (!abi.call(menuInitPromptWorkspaceAbi, 0x080045E5)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn menuFlushPaletteAndUiAbi() callconv(.c) void {
    if (!abi.enter(0x08004608)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x0800460F)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(abi.read32(0x08004620)) +% 0x9C;
    abi.setRegNz(&rt.r[1], 8);
    if (!abi.call(ui.legacy_wrap_2.func_08048AE8, 0x0800461B)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn menuSwitchBgmAndModeAbi() callconv(.c) void {
    if (!abi.enter(0x08004624)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0xD8);
    if (!abi.call(sound.switchBgmAndSyncVolume, 0x0800462D)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(crt.setMainLoopMode, 0x08004633)) return;
    abi.fetches(9);
    rt.r[0] = abi.read32(abi.read32(0x08004640)) +% 0xAE;
    abi.setRegNz(&rt.r[1], 0);
    abi.write8(rt.r[0], 0);
    abi.popReturn();
}

pub fn menuSpawnProcAndRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08004650)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08004657)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x08004664);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x0800465F)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn menuPanelStateClearAbi() callconv(.c) void {
    if (!abi.enter(0x0800472C)) return;
    system.callMenu19608Then45CC(0x08004733, 0x08004737);
}

pub fn menuStateFlagSetAAbi() callconv(.c) void {
    if (!abi.enter(0x080047AC)) return;
    system.callMenu19608Spawn02E4(0x080047C4, 0x080047B3, 0x080047BB, 0x080047BF);
}

pub fn menuStateFlagSetBAbi() callconv(.c) void {
    if (!abi.enter(0x080047C8)) return;
    system.callMenu19608Spawn02E4(0x080047E0, 0x080047CF, 0x080047D7, 0x080047DB);
}

pub fn menuStateFlagSetCAbi() callconv(.c) void {
    if (!abi.enter(0x080047E4)) return;
    system.callMenu19608Spawn02E4(0x080047FC, 0x080047EB, 0x080047F3, 0x080047F7);
}

pub fn menuStateFlagSetDAbi() callconv(.c) void {
    if (!abi.enter(0x08004800)) return;
    system.callMenu19608Spawn02E4(0x08004818, 0x08004807, 0x0800480F, 0x08004813);
}

pub fn menuStateFlagSetEAbi() callconv(.c) void {
    if (!abi.enter(0x0800481C)) return;
    system.callMenu19608Spawn02E4(0x08004834, 0x08004823, 0x0800482B, 0x0800482F);
}

pub fn menuEnqueueIconDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08004930)) return;
    abi.fetches(5);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    if (!abi.call(system.menuDmaThreeIconBlocksAbi, 0x08004937)) return;

    abi.fetches(11);
    rt.r[4] = abi.read32(0x08004960);
    abi.write16(abi.read32(rt.r[4]) +% 2, 2);
    rt.r[0] = abi.read32(0x08004964);
    rt.r[1] = abi.read32(0x08004968);
    abi.setRegNz(&rt.r[2], 0x80);
    if (!dma.enqueueOrCopyAbiCall(0x08004949)) return;

    abi.fetches(13);
    rt.r[1] = abi.read32(rt.r[4]);
    abi.write16(rt.r[1] +% 0x46, 0x15);
    rt.r[1] +%= 0x48;
    abi.setRegNz(&rt.r[0], 0x18);
    abi.write16(rt.r[1], 0x18);
    rt.r[2] = abi.read32(rt.r[4]) +% 0x46;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

pub fn menuResolveTextAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x08004B08)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(system.menuCursorFlagsSetAbi, 0x08004B0F)) return;
    abi.fetches(4);
    if (!abi.call(system.menuResourceResolveStubAbi, 0x08004B13)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08004B1C);
    if (!abi.call(state.init.stateLookupTextResourceAbi, 0x08004B19)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn menuSpawnOverlayAndRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08004F0C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08004F13)) return;
    abi.fetches(6);
    rt.r[0] = abi.read32(0x08004F2C);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x08004F1B)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(abi.read32(0x08004F30));
    abi.setRegNz(&rt.r[1], 7);
    abi.write16(rt.r[0] +% 2, 7);
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x08004F27)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn menuOpenPromptWithUnitAbi() callconv(.c) void {
    if (!abi.enter(0x080052C8)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 0x70);
    if (!unit.records.lookupUnitRecordCall(0x080052D1)) return;
    abi.fetches(4);
    if (!abi.call(state.init.stateOpenDefaultFramedWindowAbi, 0x080052D5)) return;
    abi.fetches(5);
    if (!sound.playSfxCall(0x66, 0x080052DB)) return;
    abi.fetches(4);
    abi.popReturn();
}

pub fn menuTileTableWriteStepAbi() callconv(.c) void {
    if (!abi.enter(0x0800E738)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[13] -%= 8;
    abi.write32(rt.r[13], rt.r[4]);
    abi.write32(rt.r[13] +% 4, rt.r[5]);
    rt.r[4] = rt.r[0];
    rt.r[5] = rt.r[1];
    if (!map.terrain.writeTileGridCall(0x0800E743)) return;
    abi.fetches(6);
    rt.r[0] = rt.r[4];
    rt.r[1] = rt.r[5];
    if (!abi.call(system.menuTileTableLookupDispatchAbi, 0x0800E74B)) return;
    abi.fetches(7);
    rt.r[2] = rt.r[0];
    rt.r[0] = rt.r[4];
    rt.r[1] = rt.r[5];
    if (!map.terrain.writeTileGridCall(0x0800E755)) return;
    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[5] = abi.read32(rt.r[13] +% 4);
    rt.r[13] +%= 8;
    abi.popReturn();
}

/// Tear down tactical submenus and reload main menu icon palettes via `0x08002AF0` (`0x080045EC`).
pub fn menuTeardownAndReloadPalAbi() callconv(.c) void {
    if (!abi.enter(0x080045EC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(map.overlay.mapInitBattleGraphicsAndCursorAbi, 0x080045F3)) return;
    abi.fetches(4);
    if (!abi.call(campaign.scoring.campaignWorldBgLayersInitAbi, 0x080045F7)) return;
    abi.fetches(4);
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x080045FB)) return;
    abi.fetches(4);
    if (!abi.call(map.overlay.mapReloadPalettesAndRefreshViewAbi, 0x080045FF)) return;
    abi.fetches(4);
    if (!abi.call(system.menuUploadFactionUiPalettesAbi, 0x08004603)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Open menu panel `6` (`0x080001FC`), spawn `[0x0800471C]`, DMA `[0x08004720]`, and init `[0x08004728]` coords `(0x57, 0x10)` (`0x080046E0`).
pub fn menuOpenPanel6AndDmaAbi() callconv(.c) void {
    if (!abi.enter(0x080046E0)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.init.stateReadLinkFxPanelStateAbi, 0x080046E7)) return;
    abi.fetches(4);
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x080046EB)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 6);
    if (!abi.call(crt.setMainLoopMode, 0x080046F1)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0800471C);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x080046F9)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08004720);
    rt.r[1] = abi.read32(0x08004724);
    abi.setRegNz(&rt.r[2], 0x100);
    if (!dma.enqueueOrCopyAbiCall(0x08004705)) return;

    abi.fetches(13);
    const st = abi.read32(abi.read32(0x08004728));
    abi.write16(st +% 0x46, 0x57);
    abi.write16(st +% 0x48, 0x10);
    abi.popReturn();
}

/// Reset field UI, dispatch `0x080039F8(r0)` -> `0x08002B50` -> `0x08021DF8`, and set bit `0x1000` in `*[0x08004768]` (`0x0800473C`).
pub fn menuSwitchBgmTrackCoreAbi() callconv(.c) void {
    if (!abi.enter(0x0800473C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const arg0 = rt.r[0];
    rt.r[4] = arg0;
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08004745)) return;

    abi.fetches(5);
    abi.copyRegFlags(&rt.r[0], arg0);
    if (!abi.call(system.menuGenerateMapLayoutPassAbi, 0x0800474B)) return;

    abi.fetches(4);
    if (!abi.call(system.menuEnqueueUiTilesetDmaAbi, 0x0800474F)) return;
    abi.fetches(4);
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x08004753)) return;

    abi.fetches(13);
    const st = abi.read32(abi.read32(0x08004768));
    abi.write16(st, abi.read16(st) | 0x1000);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Enter map/field setup: `0x08019A1C`, `0x08019608`, `0x08021DF8`, `0x080195E8([0x08004990], 2, 3, 0)`, `0x08004930` (`0x0800496C`).
pub fn menuEnterMapFieldSetupAbi() callconv(.c) void {
    if (!abi.enter(0x0800496C)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.init.stateReadLinkFxPanelStateAbi, 0x08004973)) return;
    abi.fetches(4);
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08004977)) return;
    abi.fetches(4);
    if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x0800497B)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08004990);
    abi.setRegNz(&rt.r[1], 2);
    abi.setRegNz(&rt.r[2], 3);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(ui.screens.uiWidgetDraw4ArgZeroAbi, 0x08004987)) return;

    abi.fetches(4);
    if (!abi.call(menuEnqueueIconDmaAbi, 0x0800498B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Initialize menu prompt workspace `[0x080049E0]`, DMA UI tiles, reset palette `0x70`, and sync `0x0802055C` (`0x08004994`).
pub fn menuInitPromptWorkspaceAbi() callconv(.c) void {
    if (!abi.enter(0x08004994)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const ctx_ptr = abi.read32(0x080049E0);
    rt.r[4] = ctx_ptr;
    const ctx0 = abi.read32(ctx_ptr);
    abi.write8(ctx0 +% 6, 0);
    abi.write16(ctx0 +% 2, 1);
    if (!abi.call(system.menuUploadBackdropAndTilesAbi, 0x080049A9)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x080049E4);
    rt.r[1] = abi.read32(0x080049E8);
    abi.setRegNz(&rt.r[2], 0x80);
    if (!dma.enqueueOrCopyAbiCall(0x080049B3)) return;

    abi.fetches(13);
    const ctx1 = abi.read32(ctx_ptr);
    abi.write16(ctx1 +% 0x46, 0x15);
    abi.write16(ctx1 +% 0x48, 0x10);
    abi.setRegNz(&rt.r[0], 0x70);
    if (!unit.records.lookupUnitRecordCall(0x080049C9)) return;

    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 0x10);
    abi.setRegNz(&rt.r[1], 0x10);
    if (!abi.call(map.terrain.setMapCursorPixel, 0x080049D1)) return;

    abi.fetches(4);
    if (!abi.call(system.menuCursorFlagsSetAbi, 0x080049D5)) return;
    abi.fetches(4);
    if (!abi.call(system.menuInitPromptCoordsAbi, 0x080049D9)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Fill dual `(0, 0xE, 0x1E)` tilemap boxes (`0x14` tall) via `0x08010C70` and flush BG `0x08011804`/`0x08011824` (`0x08004F44`).
pub fn menuFillDualTilemapBoxesAbi() callconv(.c) void {
    if (!abi.enter(0x08004F44)) return;
    abi.fetches(15);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    rt.r[4] = 0x14;
    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 4, 0x174);
    rt.r[0] = abi.read32(0x08004F80);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0xE);
    abi.setRegNz(&rt.r[3], 0x1E);
    if (!hw.fillTileRectCall(0x08004F5F)) return;

    abi.fetches(11);
    abi.write32(rt.r[13], 0x14);
    abi.write32(rt.r[13] +% 4, abi.read32(0x08004F88));
    rt.r[0] = abi.read32(0x08004F84);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0xE);
    abi.setRegNz(&rt.r[3], 0x1E);
    if (!hw.fillTileRectCall(0x08004F71)) return;

    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x08004F75)) return;
    abi.fetches(4);
    if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08004F79)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// DMA 6 menu graphic/tile blocks `[0x08005764..0x08005790]` via `0x0800FFA8` (`0x08005720`).
pub fn menuDmaSixGraphicBlocksAbi() callconv(.c) void {
    if (!abi.enter(0x08005720)) return;
    abi.fetches(8);
    abi.pushLr();
    const xfers = [_]struct { src: u32, dst: u32, len: u32, ret: u32 }{
        .{ .src = 0x08005764, .dst = 0x08005768, .len = 0x80, .ret = 0x0800572D },
        .{ .src = 0x0800576C, .dst = 0x08005770, .len = 0x80, .ret = 0x08005737 },
        .{ .src = 0x08005774, .dst = 0x08005778, .len = 0x80, .ret = 0x08005741 },
        .{ .src = 0x0800577C, .dst = 0x08005780, .len = 0x80, .ret = 0x0800574B },
        .{ .src = 0x08005784, .dst = 0x08005788, .len = 0x100, .ret = 0x08005757 },
        .{ .src = 0x0800578C, .dst = 0x08005790, .len = 0x40, .ret = 0x08005761 },
    };
    inline for (xfers, 0..) |x, idx| {
        if (idx > 0) abi.fetches(if (x.len >= 0x100) 8 else 7);
        rt.r[0] = abi.read32(x.src);
        rt.r[1] = abi.read32(x.dst);
        abi.setRegNz(&rt.r[2], x.len);
        if (!abi.call(dma.enqueueOrCopyVblank, x.ret)) return;
    }

    abi.fetches(4);
    abi.popReturn();
}

/// Open submenu `8`, DMA `[0x08005B3C]`, set `[0x08005B44]` coords `(0x15, 0x10)`, spawn `[0x08005B48]`, close `8` (`0x08005AFC`).
pub fn menuOpenSubmenu8AndDmaAbi() callconv(.c) void {
    if (!abi.enter(0x08005AFC)) return;
    abi.fetches(6);
    abi.pushLr();
    abi.setRegNz(&rt.r[0], 8);
    if (!abi.call(crt.setMainLoopMode, 0x08005B05)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x08005B3C);
    rt.r[1] = abi.read32(0x08005B40);
    abi.setRegNz(&rt.r[2], 0x80);
    if (!dma.enqueueOrCopyAbiCall(0x08005B0F)) return;

    abi.fetches(13);
    const st = abi.read32(abi.read32(0x08005B44));
    abi.write16(st +% 0x46, 0x15);
    abi.write16(st +% 0x48, 0x10);
    if (!abi.call(state.init.stateReadLinkFxPanelStateAbi, 0x08005B25)) return;

    abi.fetches(4);
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08005B29)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08005B48);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x08005B31)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 8);
    if (!abi.call(crt.setMainLoopMode, 0x08005B37)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Cache 4 mode/faction values `0x080238D0(1..4)` into `*[0x080085A0] + 0x13..0x16` (`0x0800856C`).
pub fn menuCacheModeFactionValuesAbi() callconv(.c) void {
    if (!abi.enter(0x0800856C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const dst_ptr = abi.read32(0x080085A0);
    rt.r[4] = dst_ptr;

    const rets = [_]u32{ 0x08008575, 0x08008581, 0x0800858B, 0x08008595 };
    inline for (rets, 0..) |ret_addr, i| {
        if (i == 0) {
            abi.setRegNz(&rt.r[0], 1);
        } else {
            abi.fetches(if (i == 1) 8 else 7);
            abi.write8(abi.read32(dst_ptr) +% 0x12 +% @as(u32, @intCast(i)), @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], @intCast(i + 1));
        }
        if (!abi.call(unit.records.countArmyUnits, ret_addr)) return;
    }

    abi.fetches(7);
    abi.write8(abi.read32(dst_ptr) +% 0x16, @truncate(rt.r[0]));
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Accumulate 4 icon tile metrics `0x0800C1BC(0x28, 0x68, 0x48, 0x88)` onto stack scratch and return total (`0x0800C17C`).
pub fn menuAccumulateIconMetricsAbi() callconv(.c) void {
    if (!abi.enter(0x0800C17C)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const out_ptr = rt.r[13] +% 4;
    rt.r[5] = out_ptr;
    const cmds = [_]struct { arg: u32, ret: u32 }{
        .{ .arg = 0x28, .ret = 0x0800C18D },
        .{ .arg = 0x68, .ret = 0x0800C199 },
        .{ .arg = 0x48, .ret = 0x0800C1A5 },
        .{ .arg = 0x88, .ret = 0x0800C1B1 },
    };
    var acc: u32 = 0;
    inline for (cmds, 0..) |c, idx| {
        if (idx > 0) {
            abi.fetches(8);
            acc = if (idx == 1) rt.r[0] else acc +% rt.r[0];
        }
        abi.setRegNz(&rt.r[0], c.arg);
        rt.r[1] = rt.r[13];
        rt.r[2] = out_ptr;
        if (!abi.call(map.render.mapMinimapRowComputeAbi, c.ret)) return;
    }

    abi.fetches(8);
    acc +%= rt.r[0];
    abi.copyRegFlags(&rt.r[0], acc);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnValue();
}

/// Initialize battle/screen state and set cursor limits to `(0x15, 0x10)` (`0x08004888`).
pub fn menuInitBattleScreenLimitsAbi() callconv(.c) void {
    if (!abi.enter(0x08004888)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.init.stateReadLinkFxPanelStateAbi, 0x0800488F)) return;
    abi.fetches(4);
    if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08004893)) return;
    abi.fetches(5);
    rt.r[0] = 0x70;
    if (!unit.records.lookupUnitRecordCall(0x08004899)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x080048D0);
    rt.r[1] = 2;
    rt.r[2] = 2;
    rt.r[3] = 0;
    if (!abi.call(ui.screens.uiWidgetDraw4ArgZeroAbi, 0x080048A5)) return;
    abi.fetches(5);
    rt.r[0] = 7;
    if (!abi.call(crt.setMainLoopMode, 0x080048AB)) return;
    abi.fetches(7);
    rt.r[0] = abi.read32(0x080048D4);
    rt.r[1] = abi.read32(0x080048D8);
    rt.r[2] = 0x80;
    if (!dma.enqueueOrCopyAbiCall(0x080048B5)) return;
    abi.fetches(4);
    if (!abi.call(system.menuUploadFactionUiPalettesAbi, 0x080048B9)) return;

    abi.fetches(13);
    const ui_state = abi.read32(abi.read32(0x080048DC));
    abi.write16(ui_state +% 0x46, 0x15);
    abi.write16(ui_state +% 0x48, 0x10);
    abi.popReturn();
}

/// Tear down campaign/menu substate, load backup state, and clear active bitflags (`0x08004C38`).
pub fn menuTeardownSubstateAndFlagsAbi() callconv(.c) void {
    if (!abi.enter(0x08004C38)) return;
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(0x08004C80);
    rt.r[0] = abi.read8(abi.read32(rt.r[4]) +% 0x10);
    rt.r[5] = abi.read32(0x08004C84);
    rt.r[1] = rt.r[5];
    if (!abi.call(campaign.scoring.campaignWarRoomCoTurnCardApplyAbi, 0x08004C49)) return;

    abi.fetches(4);
    if (!abi.call(map.render.mapMinimapColorLookupAbi, 0x08004C4D)) return;

    abi.fetches(6);
    rt.r[1] = rt.r[0];
    rt.r[0] = 1;
    if (!abi.call(map.render.mapMinimapRenderVariantAAbi, 0x08004C55)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(rt.r[4]) +% 0x9C;
    rt.r[1] = rt.r[5];
    if (!abi.call(menuPollInputFrameSyncAbi, 0x08004C5F)) return;

    abi.fetches(4);
    if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x08004C63)) return;
    abi.fetches(4);
    if (!abi.call(map.render.mapMinimapColStepAbi, 0x08004C67)) return;
    abi.fetches(4);
    if (!abi.call(map.render.mapMinimapStateInitAbi, 0x08004C6B)) return;

    abi.fetches(12);
    abi.write8(abi.read32(rt.r[4]) +% 0x12, @truncate(rt.r[0]));
    const ctx = abi.read32(rt.r[4]);
    abi.write16(ctx, @truncate(abi.read32(0x08004C88) & abi.read16(ctx)));

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

const MenuTextStrip = struct {
    x: u32,
    y: u32,
    pool: u32,
    ret: u32,
};

pub fn drawMenuTextStrips(base_addr: u32, comptime strips: []const MenuTextStrip) bool {
    inline for (strips) |s| {
        abi.fetches(10);
        abi.write32(rt.r[13] +% 0x0, 0x4000);
        abi.write32(rt.r[13] +% 0x4, 0);
        rt.r[0] = s.x;
        rt.r[1] = s.y;
        rt.r[2] = base_addr;
        rt.r[3] = abi.read32(s.pool);
        if (!abi.call(proc.winPanelDrawAndInitAbi, s.ret)) return false;
    }
    return true;
}

/// Draw 6 option header strips across top rows via `0x08010C70` + `0x08012A68` (`0x08005794`).
pub fn menuDrawSixHeaderStripsAbi() callconv(.c) void {
    if (!abi.enter(0x08005794)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const base_addr = abi.read32(0x08005824);
    abi.write32(rt.r[13] +% 0x0, 0x14);
    abi.write32(rt.r[13] +% 0x4, 0x174);
    rt.r[0] = base_addr;
    rt.r[1] = 0;
    rt.r[2] = 0;
    rt.r[3] = 0x1E;
    if (!hw.fillTileRectCall(0x080057B1)) return;

    abi.fetches(3);
    if (!drawMenuTextStrips(base_addr, &.{
        .{ .x = 3, .y = 3, .pool = 0x08005828, .ret = 0x080057C7 },
        .{ .x = 4, .y = 5, .pool = 0x0800582C, .ret = 0x080057D7 },
        .{ .x = 4, .y = 7, .pool = 0x08005830, .ret = 0x080057E7 },
        .{ .x = 3, .y = 9, .pool = 0x08005834, .ret = 0x080057F7 },
        .{ .x = 4, .y = 11, .pool = 0x08005838, .ret = 0x08005807 },
        .{ .x = 4, .y = 13, .pool = 0x0800583C, .ret = 0x08005817 },
    })) return;

    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x0800581B)) return;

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

/// Draw 5 value strips into BG tilemap and refresh overlay via `0x08005720` (`0x08005840`).
pub fn menuDrawFiveValueStripsAbi() callconv(.c) void {
    if (!abi.enter(0x08005840)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const base_addr = abi.read32(0x080058AC);
    if (!drawMenuTextStrips(base_addr, &.{
        .{ .x = 8, .y = 4, .pool = 0x080058B0, .ret = 0x0800585D },
        .{ .x = 8, .y = 6, .pool = 0x080058B4, .ret = 0x0800586D },
        .{ .x = 8, .y = 8, .pool = 0x080058B8, .ret = 0x0800587D },
        .{ .x = 8, .y = 10, .pool = 0x080058BC, .ret = 0x0800588D },
        .{ .x = 8, .y = 12, .pool = 0x080058C0, .ret = 0x0800589D },
    })) return;

    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x080058A1)) return;
    abi.fetches(4);
    if (!abi.call(menuDmaSixGraphicBlocksAbi, 0x080058A5)) return;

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

/// Initialize credits roll screen layout, palette uploads, and scroll metrics (`0x0806EC18`).
pub fn menuSetupCreditsRollScreenAbi() callconv(.c) void {
    if (!abi.enter(0x0806EC18)) return;
    system.initCreditsOrEndingScreen(false);
}

/// Initialize campaign ending/epilogue showcase screen (`0x08076AA4`).
pub fn menuSetupCampaignEpilogueAbi() callconv(.c) void {
    if (!abi.enter(0x08076AA4)) return;
    system.initCreditsOrEndingScreen(true);
}

const ModeMenuCfg = struct {
    pool_clear8: u32 = 0,
    pool_inc0: u32 = 0,
    pool_inc1: u32,
    pool_pal: u32 = 0,
    pool_lz0: u32 = 0,
    pool_lz1: u32 = 0,
    pool_tiles: u32 = 0,
    pool_disp_0: u32,
    pool_disp_1: u32,
    pool_map0: u32,
    pool_map1: u32,
    pool_dma_src: u32 = 0,
    pool_dma_dst: u32 = 0,
    pool_bg_chr: u32,
    pool_bg_map: u32,
    pool_bg_buf: u32,
    pool_bg_scr: u32,
    pool_sfx0: u32,
    pool_sfx1: u32,
    pool_sfx2: u32,
    pool_extra: u32,
    mode_arg: u32,
    extra_val: u16,
    final_tag: u16,
    state_pos_x: u32,
    state_pos_y: u32,
    ret_02ec: u32,
    ret_10d00: u32 = 0,
    ret_96e8: u32 = 0,
    ret_pre_tiles: u32 = 0,
    rets_clr: [7]u32,
    ret_68164: u32,
    ret_cd10: u32,
    ret_map: u32,
    ret_ffa8: u32 = 0,
    ret_tiles: u32,
    ret_ccac: u32,
    ret_sfx: [3]u32,
};

pub fn initModeMenuSubscreen(comptime cfg: ModeMenuCfg) void {
    abi.fetches(if (cfg.pool_clear8 != 0) @as(u32, 16) else 17);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 8;
    const ui_state = rt.r[0];

    if (cfg.pool_clear8 != 0) abi.write8(abi.read32(cfg.pool_clear8), 0);
    if (cfg.pool_inc0 != 0) {
        const p0 = abi.read32(cfg.pool_inc0);
        abi.write8(p0, abi.read8(p0) +% 1);
    }
    const inc_ptr = abi.read32(cfg.pool_inc1);
    const old_idx = abi.read8(inc_ptr);
    abi.write8(inc_ptr, old_idx +% 1);
    rt.r[0] = old_idx;
    rt.updateNz(old_idx);
    if (!abi.call(ui.text.textClearAiOverlayBufferAbi, cfg.ret_02ec)) return;

    abi.fetches(if (cfg.pool_clear8 != 0) @as(u32, 9) else 8);
    abi.write16(ui_state +% 0x42, @truncate(rt.r[0]));
    if (cfg.ret_10d00 != 0) {
        rt.r[0] = abi.read32(cfg.pool_pal);
        if (!abi.call(proc.fadeBgResetAndStartAbi, cfg.ret_10d00)) return;
        abi.fetches(6);
        rt.r[0] = abi.read32(cfg.pool_lz0);
        rt.r[1] = abi.read32(cfg.pool_lz1);
        if (!abi.call(bios.rlUnCompVramAbi, cfg.ret_96e8)) return;
        abi.fetches(8);
        rt.r[0] = abi.read32(cfg.pool_tiles);
        rt.r[1] = 0x80 << 2;
        rt.r[2] = 0xE0;
        rt.updateNz(0xE0);
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, cfg.ret_pre_tiles)) return;
        abi.fetches(4);
    }

    inline for ([_]fn () callconv(.c) void{
        proc.winBoxStyleInitAAbi, proc.winBoxStyleInitBAbi, proc.winBoxStyleInitCAbi,
        ai.actions.clearAiMapOverlayBuffer, proc.bg0OffsetShadowSetAbi, proc.bg1OffsetShadowSetAbi,
        proc.bg2OffsetShadowSetAbi, proc.bg3OffsetShadowSetAbi,
    }, 0..) |fn_ptr, i| {
        const ret = switch (i) {
            0 => cfg.rets_clr[0],
            1 => cfg.rets_clr[1],
            2 => cfg.rets_clr[2],
            3 => cfg.ret_68164,
            4 => cfg.rets_clr[3],
            5 => cfg.rets_clr[4],
            6 => cfg.rets_clr[5],
            else => cfg.rets_clr[6],
        };
        if (i > 0) abi.fetches(4);
        if (!abi.call(fn_ptr, ret)) return;
    }

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], cfg.mode_arg);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(co.coAssetLz77AndPaletteUploadAbi, cfg.ret_cd10)) return;

    abi.fetches(9);
    abi.write32(rt.r[13], 0);
    rt.r[0] = abi.read32(cfg.pool_map0);
    rt.r[1] = abi.read32(cfg.pool_map1);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], if (cfg.ret_10d00 != 0) 1 else 2);
    if (!abi.call(proc.fadeWindowRangeConfigAbi, cfg.ret_map)) return;

    if (cfg.ret_ffa8 != 0) {
        abi.fetches(8);
        rt.r[0] = abi.read32(cfg.pool_dma_src);
        rt.r[1] = abi.read32(cfg.pool_dma_dst);
        rt.r[2] = 0x80 << 4;
        rt.updateNz(rt.r[2]);
        if (!abi.call(dma.enqueueOrCopyVblank, cfg.ret_ffa8)) return;
    }

    abi.fetches(7);
    rt.r[0] = abi.read32(cfg.pool_bg_chr);
    abi.setRegNz(&rt.r[1], 0x20);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, cfg.ret_tiles)) return;

    abi.fetches(13);
    abi.write32(rt.r[13] +% 0, 0xC);
    abi.write32(rt.r[13] +% 4, 0x80 << 5);
    rt.r[0] = abi.read32(cfg.pool_bg_map);
    rt.r[1] = abi.read32(cfg.pool_bg_scr);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(link.linkFxIrqHookQueryAbi, cfg.ret_ccac)) return;

    inline for ([_]u32{ cfg.pool_sfx0, cfg.pool_sfx1, cfg.pool_sfx2 }, 0..) |sfx_pool, i| {
        abi.fetches(6);
        rt.r[0] = abi.read32(sfx_pool);
        abi.setRegNz(&rt.r[1], 0);
        if (!abi.call(proc.procSpawnChildAbi, cfg.ret_sfx[i])) return;
    }

    abi.fetches(if (cfg.ret_10d00 != 0) @as(u32, 13) else if (cfg.extra_val != 0) 15 else 14);
    abi.write16(rt.r[0] +% 0x1C, cfg.final_tag);
    if (cfg.extra_val != 0) {
        const extra_p = abi.read32(cfg.pool_extra);
        abi.write16(extra_p, cfg.extra_val);
        rt.r[1] = extra_p;
        rt.r[2] = cfg.final_tag;
    } else if (cfg.pool_extra != 0) {
        abi.write16(abi.read32(cfg.pool_extra), cfg.extra_val);
        if (cfg.ret_10d00 == 0) rt.r[1] = cfg.final_tag;
    }
    abi.write32(ui_state +% 0x34, cfg.state_pos_x);
    abi.write32(ui_state +% 0x38, cfg.state_pos_y);
    rt.r[0] = if (cfg.extra_val != 0) cfg.state_pos_x else cfg.state_pos_y;
    rt.r[13] +%= 8;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturn();
}

/// Initialize sub-mode menu variant A (`0x08070BEC`).
pub fn menuSetupSubModeScreenAAbi() callconv(.c) void {
    if (!abi.enter(0x08070BEC)) return;
    initModeMenuSubscreen(.{
        .pool_clear8 = 0x08070CBC,
        .pool_inc1 = 0x08070CC0,
        .pool_pal = 0x08070CC4,
        .pool_lz0 = 0x08070CC8,
        .pool_lz1 = 0x08070CCC,
        .pool_tiles = 0x08070CD0,
        .pool_disp_0 = 0,
        .pool_disp_1 = 0,
        .pool_map0 = 0x08070CD4,
        .pool_map1 = 0x08070CD8,
        .pool_dma_src = 0x08070CDC,
        .pool_dma_dst = 0x08070CE0,
        .pool_bg_chr = 0x08070CE4,
        .pool_bg_map = 0x08070CE8,
        .pool_bg_buf = 0,
        .pool_bg_scr = 0x08070CEC,
        .pool_sfx0 = 0x08070CF0,
        .pool_sfx1 = 0x08070CF4,
        .pool_sfx2 = 0x08070CF8,
        .pool_extra = 0x08070CFC,
        .mode_arg = 1,
        .extra_val = 0,
        .final_tag = 0,
        .state_pos_x = 0x18,
        .state_pos_y = 0xFFFF_FFFF,
        .ret_02ec = 0x08070C09,
        .ret_10d00 = 0x08070C17,
        .ret_96e8 = 0x08070C1F,
        .ret_pre_tiles = 0x08070C2B,
        .rets_clr = .{ 0x08070C2F, 0x08070C33, 0x08070C37, 0x08070C3F, 0x08070C43, 0x08070C47, 0x08070C4B },
        .ret_68164 = 0x08070C3B,
        .ret_cd10 = 0x08070C55,
        .ret_map = 0x08070C63,
        .ret_ffa8 = 0x08070C6F,
        .ret_tiles = 0x08070C79,
        .ret_ccac = 0x08070C8F,
        .ret_sfx = .{ 0x08070C97, 0x08070C9F, 0x08070CA7 },
    });
}

/// Initialize sub-mode menu variant B (`0x08070D00`).
pub fn menuSetupSubModeScreenBAbi() callconv(.c) void {
    if (!abi.enter(0x08070D00)) return;
    initModeMenuSubscreen(.{
        .pool_inc0 = 0x08070DB0,
        .pool_inc1 = 0x08070DB4,
        .pool_disp_0 = 0,
        .pool_disp_1 = 0,
        .pool_map0 = 0x08070DB8,
        .pool_map1 = 0x08070DBC,
        .pool_bg_chr = 0x08070DC0,
        .pool_bg_map = 0x08070DC4,
        .pool_bg_buf = 0,
        .pool_bg_scr = 0x08070DC8,
        .pool_sfx0 = 0x08070DCC,
        .pool_sfx1 = 0x08070DD0,
        .pool_sfx2 = 0x08070DD4,
        .pool_extra = 0x08070DD8,
        .mode_arg = 2,
        .extra_val = 0x70,
        .final_tag = 1,
        .state_pos_x = 0xFFFF_FFE8,
        .state_pos_y = 1,
        .ret_02ec = 0x08070D1F,
        .rets_clr = .{ 0x08070D2B, 0x08070D2F, 0x08070D33, 0x08070D3B, 0x08070D3F, 0x08070D43, 0x08070D47 },
        .ret_68164 = 0x08070D37,
        .ret_cd10 = 0x08070D51,
        .ret_map = 0x08070D5F,
        .ret_tiles = 0x08070D69,
        .ret_ccac = 0x08070D7F,
        .ret_sfx = .{ 0x08070D87, 0x08070D8F, 0x08070D97 },
    });
}

/// Initialize sub-mode menu variant C (`0x08070DDC`).
pub fn menuSetupSubModeScreenCAbi() callconv(.c) void {
    if (!abi.enter(0x08070DDC)) return;
    initModeMenuSubscreen(.{
        .pool_inc0 = 0x08070E8C,
        .pool_inc1 = 0x08070E90,
        .pool_disp_0 = 0,
        .pool_disp_1 = 0,
        .pool_map0 = 0x08070E94,
        .pool_map1 = 0x08070E98,
        .pool_bg_chr = 0x08070E9C,
        .pool_bg_map = 0x08070EA0,
        .pool_bg_buf = 0,
        .pool_bg_scr = 0x08070EA4,
        .pool_sfx0 = 0x08070EA8,
        .pool_sfx1 = 0x08070EAC,
        .pool_sfx2 = 0x08070EB0,
        .pool_extra = 0x08070EB4,
        .mode_arg = 4,
        .extra_val = 0,
        .final_tag = 2,
        .state_pos_x = 0x18,
        .state_pos_y = 0xFFFF_FFFF,
        .ret_02ec = 0x08070DFB,
        .rets_clr = .{ 0x08070E07, 0x08070E0B, 0x08070E0F, 0x08070E17, 0x08070E1B, 0x08070E1F, 0x08070E23 },
        .ret_68164 = 0x08070E13,
        .ret_cd10 = 0x08070E2D,
        .ret_map = 0x08070E3B,
        .ret_tiles = 0x08070E45,
        .ret_ccac = 0x08070E5B,
        .ret_sfx = .{ 0x08070E63, 0x08070E6B, 0x08070E73 },
    });
}

/// Initialize tri-layer scrolling BG showcase screen A (`0x08071B54`).
pub fn menuSetupTriLayerShowcaseAAbi() callconv(.c) void {
    if (!abi.enter(0x08071B54)) return;
    abi.fetches(13);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    rt.r[13] -%= 8;
    const ui_state = rt.r[0];

    const inc_ptr = abi.read32(0x08071CB0);
    const prev_cnt = abi.read8(inc_ptr);
    abi.write8(inc_ptr, prev_cnt +% 1);
    rt.r[0] = prev_cnt;
    rt.updateNz(prev_cnt);
    if (!abi.call(ui.text.textClearAiOverlayBufferAbi, 0x08071B6B)) return;

    abi.fetches(13);
    abi.write16(ui_state +% 0x42, @truncate(rt.r[0]));
    abi.write16(ui_state +% 0x44, 0);
    abi.write16(abi.read32(0x08071CB4), 0);
    rt.r[0] = abi.read32(0x08071CB8);
    if (!abi.call(proc.fadeBgResetAndStartAbi, 0x08071B81)) return;

    abi.fetches(7);
    rt.r[0] = 0x3C0;
    if (!abi.call(link.linkFxIrqHookStateSetAbi, 0x08071B8B)) return;
    abi.fetches(4);
    if (!abi.call(proc.fadeChannelInitAbi, 0x08071B8F)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08071B93)) return;

    abi.fetches(12);
    const map0 = abi.read32(0x08071CBC);
    abi.write32(rt.r[13] +% 0, 0x14);
    abi.write32(rt.r[13] +% 4, 0x3C0);
    rt.r[0] = map0;
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0x20);
    if (!hw.fillTileRectCall(0x08071BA7)) return;

    abi.fetches(4);
    if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x08071BAB)) return;

    abi.fetches(20);
    const disp_ptr = abi.read32(0x08071CC0);
    abi.write8(disp_ptr +% 1, (abi.read8(disp_ptr +% 1) & 0xF8) | 0x0A);

    const bg_cfg = [_]struct { a: u32, b: u32, c: u32, ret: u32 }{
        .{ .a = 1, .b = 0, .c = 0, .ret = 0x08071BCF },
        .{ .a = 2, .b = 0x140, .c = 1, .ret = 0x08071BDB },
        .{ .a = 4, .b = 0x280, .c = 2, .ret = 0x08071BE7 },
    };
    inline for (bg_cfg, 0..) |c, i| {
        if (i > 0) abi.fetches(8);
        rt.r[0] = c.a;
        rt.r[1] = c.b;
        rt.r[2] = c.c;
        rt.updateNz(c.c);
        if (!abi.call(co.coAssetLz77AndPaletteUploadAbi, c.ret)) return;
    }

    abi.fetches(10);
    const scr0 = abi.read32(0x08071CC4);
    const map_args = [_]struct { sp0: u32, r3: u32, ret: u32 }{
        .{ .sp0 = 0, .r3 = 0, .ret = 0x08071BF7 },
        .{ .sp0 = 0x8A << 5, .r3 = 7, .ret = 0x08071C09 },
        .{ .sp0 = 0x8A << 6, .r3 = 0xE, .ret = 0x08071C1B },
    };
    inline for (map_args, 0..) |m, i| {
        if (i > 0) abi.fetches(11);
        abi.write32(rt.r[13], m.sp0);
        rt.r[0] = map0;
        rt.r[1] = scr0;
        abi.setRegNz(&rt.r[2], 0);
        abi.setRegNz(&rt.r[3], m.r3);
        if (!abi.call(proc.fadeWindowRangeConfigAbi, m.ret)) return;
    }

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08071CC8);
    rt.r[1] = abi.read32(0x08071CCC);
    rt.r[2] = 0x80 << 4;
    rt.updateNz(rt.r[2]);
    if (!dma.enqueueOrCopyAbiCall(0x08071C27)) return;

    abi.fetches(8);
    const pal_src = abi.read32(0x08071CD0);
    inline for ([_]struct { off: u32, idx: u32, ret: u32 }{
        .{ .off = 0x00, .idx = 0x60, .ret = 0x08071C33 },
        .{ .off = 0x20, .idx = 0x80, .ret = 0x08071C3F },
        .{ .off = 0x60, .idx = 0xA0, .ret = 0x08071C4B },
    }, 0..) |p, i| {
        if (i > 0) abi.fetches(8);
        rt.r[0] = pal_src +% p.off;
        rt.r[1] = p.idx;
        abi.setRegNz(&rt.r[2], 0x20);
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, p.ret)) return;
    }

    abi.fetches(15);
    const chr = abi.read32(0x08071CD4);
    const lut = abi.read32(0x08071CD8);
    inline for ([_]struct { sz: u32, r3: u32, ret: u32 }{
        .{ .sz = 0xC0 << 6, .r3 = 0, .ret = 0x08071C65 },
        .{ .sz = 0x80 << 7, .r3 = 7, .ret = 0x08071C79 },
        .{ .sz = 0xA0 << 7, .r3 = 0xE, .ret = 0x08071C8D },
    }, 0..) |b, i| {
        if (i > 0) abi.fetches(12);
        abi.write32(rt.r[13] +% 0, 6);
        abi.write32(rt.r[13] +% 4, b.sz);
        rt.r[0] = chr;
        rt.r[1] = lut;
        abi.setRegNz(&rt.r[2], 0);
        abi.setRegNz(&rt.r[3], b.r3);
        if (!abi.call(link.linkFxIrqHookQueryAbi, b.ret)) return;
    }

    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x08071C91)) return;
    abi.fetches(4);
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08071C95)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0xA0);
    if (!abi.call(link.linkFxSpriteSlotWriteAbi, 0x08071C9B)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08071CDC);
    if (!abi.call(link.linkFxRegisterIrqHandlerAAbi, 0x08071CA1)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(ui.text.textClearWindowShadowsAbi, 0x08071CA7)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Initialize dual-BG panoramic showcase screen B (`0x0807217C`).
pub fn menuSetupDualBgShowcaseBAbi() callconv(.c) void {
    if (!abi.enter(0x0807217C)) return;
    abi.fetches(17);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 8;
    const ui_state = rt.r[0];

    const inc_ptr = abi.read32(0x08072398);
    const prev_cnt = abi.read8(inc_ptr);
    abi.write8(inc_ptr, prev_cnt +% 1);
    rt.r[0] = prev_cnt;
    rt.updateNz(prev_cnt);
    if (!abi.call(ui.text.textClearAiOverlayBufferAbi, 0x0807219B)) return;

    abi.fetches(19);
    abi.write16(ui_state +% 0x42, @truncate(rt.r[0]));
    const neg_ca: u32 = 0 -% @as(u32, 0xCA);
    abi.write16(abi.read32(0x0807239C), @truncate(neg_ca));
    abi.write16(ui_state +% 0x44, 0);

    const b0 = abi.read32(0x080723A0);
    const b1 = abi.read32(0x080723A4);
    const b2 = abi.read32(0x080723A8);
    const b3 = abi.read32(0x080723AC);

    rt.r[0] = b0;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.fadeParamShiftRight14Abi, 0x080721BD)) return;
    abi.fetches(8);
    rt.r[0] = b1;
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(proc.fadeParamShiftRight14Abi, 0x080721C9)) return;
    abi.fetches(10);
    rt.r[0] = b2;
    rt.r[1] = 0x80 << 8;
    if (!abi.call(proc.fadeParamShiftRight14Abi, 0x080721D9)) return;
    abi.fetches(7);
    rt.r[0] = b3;
    rt.r[1] = 0x80 << 8;
    if (!abi.call(proc.fadeParamShiftRight14Abi, 0x080721E3)) return;

    abi.fetches(7);
    rt.r[0] = b0;
    rt.r[1] = 0xE0 << 7;
    if (!abi.call(proc.fadeParamShiftRight11Abi, 0x080721ED)) return;
    abi.fetches(7);
    rt.r[0] = b1;
    rt.r[1] = 0xF0 << 8;
    if (!abi.call(proc.fadeParamShiftRight11Abi, 0x080721F7)) return;
    abi.fetches(7);
    rt.r[0] = b2;
    rt.r[1] = 0xF0 << 7;
    if (!abi.call(proc.fadeParamShiftRight11Abi, 0x08072201)) return;
    abi.fetches(7);
    rt.r[0] = b3;
    rt.r[1] = 0xF8 << 8;
    if (!abi.call(proc.fadeParamShiftRight11Abi, 0x0807220B)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x080723B0);
    rt.r[1] = abi.read32(0x080723B4);
    if (!abi.call(bios.rlUnCompVramAbi, 0x08072213)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x080723B8);
    rt.r[1] = 0x80 << 2;
    rt.r[2] = 0xE0;
    rt.updateNz(0xE0);
    if (!dma.copyPaletteCall(0x0807221F)) return;

    abi.fetches(7);
    rt.r[0] = 0x3C0;
    if (!abi.call(link.linkFxIrqHookStateSetAbi, 0x08072229)) return;
    abi.fetches(4);
    if (!abi.call(proc.fadeChannelInitAbi, 0x0807222D)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08072231)) return;

    abi.fetches(12);
    const map0 = abi.read32(0x080723BC);
    abi.write32(rt.r[13] +% 0, 0x14);
    abi.write32(rt.r[13] +% 4, 0x3C0);
    rt.r[0] = map0;
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0x20);
    if (!hw.fillTileRectCall(0x08072245)) return;

    abi.fetches(4);
    if (!abi.call(ai.actions.clearAiMapOverlayBuffer, 0x08072249)) return;

    abi.fetches(24);
    const disp_ptr = abi.read32(0x080723C0);
    abi.write8(disp_ptr +% 1, (abi.read8(disp_ptr +% 1) & 0xF8) | 0x0A);

    inline for ([_]struct { a: u32, b: u32, c: u32, ret: u32 }{
        .{ .a = 1, .b = 0, .c = 0, .ret = 0x08072275 },
        .{ .a = 4, .b = 0x280, .c = 2, .ret = 0x08072281 },
        .{ .a = 2, .b = 0x140, .c = 1, .ret = 0x0807228D },
    }, 0..) |c, i| {
        if (i > 0) abi.fetches(8);
        rt.r[0] = c.a;
        rt.r[1] = c.b;
        rt.r[2] = c.c;
        rt.updateNz(c.c);
        if (!abi.call(co.coAssetLz77AndPaletteUploadAbi, c.ret)) return;
    }

    abi.fetches(11);
    const scr0 = abi.read32(0x080723C4);
    inline for ([_]struct { sp0: u32, r3: u32, ret: u32 }{
        .{ .sp0 = 0, .r3 = 0, .ret = 0x0807229F },
        .{ .sp0 = 0x8A << 5, .r3 = 7, .ret = 0x080722B1 },
        .{ .sp0 = 0x8A << 6, .r3 = 0xE, .ret = 0x080722C3 },
    }, 0..) |m, i| {
        if (i > 0) abi.fetches(11);
        abi.write32(rt.r[13], m.sp0);
        rt.r[0] = map0;
        rt.r[1] = scr0;
        abi.setRegNz(&rt.r[2], 0);
        abi.setRegNz(&rt.r[3], m.r3);
        if (!abi.call(proc.fadeWindowRangeConfigAbi, m.ret)) return;
    }

    abi.fetches(8);
    rt.r[0] = abi.read32(0x080723C8);
    rt.r[1] = abi.read32(0x080723CC);
    rt.r[2] = 0x80 << 4;
    rt.updateNz(rt.r[2]);
    if (!dma.enqueueOrCopyAbiCall(0x080722CF)) return;

    abi.fetches(8);
    const pal_src = abi.read32(0x080723D0);
    inline for ([_]struct { off: u32, idx: u32, ret: u32 }{
        .{ .off = 0x00, .idx = 0x60, .ret = 0x080722DB },
        .{ .off = 0x20, .idx = 0x80, .ret = 0x080722E7 },
        .{ .off = 0x60, .idx = 0xA0, .ret = 0x080722F3 },
    }, 0..) |p, i| {
        if (i > 0) abi.fetches(8);
        rt.r[0] = pal_src +% p.off;
        rt.r[1] = p.idx;
        abi.setRegNz(&rt.r[2], 0x20);
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, p.ret)) return;
    }

    abi.fetches(15);
    const chr = abi.read32(0x080723D4);
    const lut = abi.read32(0x080723D8);
    inline for ([_]struct { sz: u32, r3: u32, ret: u32 }{
        .{ .sz = 0xC0 << 6, .r3 = 0, .ret = 0x0807230D },
        .{ .sz = 0x80 << 7, .r3 = 7, .ret = 0x08072321 },
        .{ .sz = 0xA0 << 7, .r3 = 0xE, .ret = 0x08072335 },
    }, 0..) |b, i| {
        if (i > 0) abi.fetches(12);
        abi.write32(rt.r[13] +% 0, 6);
        abi.write32(rt.r[13] +% 4, b.sz);
        rt.r[0] = chr;
        rt.r[1] = lut;
        abi.setRegNz(&rt.r[2], 0);
        abi.setRegNz(&rt.r[3], b.r3);
        if (!abi.call(link.linkFxIrqHookQueryAbi, b.ret)) return;
    }

    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x08072339)) return;
    abi.fetches(4);
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0807233D)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0xA0);
    if (!abi.call(link.linkFxSpriteSlotWriteAbi, 0x08072343)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080723DC);
    if (!abi.call(link.linkFxRegisterIrqHandlerAAbi, 0x08072349)) return;

    abi.fetches(41);
    abi.write8(disp_ptr +% 1, abi.read8(disp_ptr +% 1) | 0x20);
    const p_e0 = abi.read32(0x080723E0);
    abi.write8(p_e0, abi.read8(p_e0) & 0xE0);
    const p_e4 = abi.read32(0x080723E4);
    abi.write8(p_e4, abi.read8(p_e4) | 0x1F);

    rt.r[13] +%= 8;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Initialize showcase overlay screen C with BG blending and `0x08073C68` (`0x08073364`).
pub fn menuSetupBlendShowcaseCAbi() callconv(.c) void {
    if (!abi.enter(0x08073364)) return;
    abi.fetches(31);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 8;
    const ui_state = rt.r[0];

    const b1_ptr = abi.read32(0x080734F4);
    abi.write8(b1_ptr +% 1, abi.read8(b1_ptr +% 1) | 0x1F);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(link.linkFxRegisterIrqHandlerBAbi, 0x0807339F)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(link.linkFxRegisterIrqHandlerAAbi, 0x080733A5)) return;
    abi.fetches(4);
    if (!abi.call(proc.fadeChannelInitAbi, 0x080733A9)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0x40);
    if (!abi.call(link.linkFxIrqHookStateSetAbi, 0x080733AF)) return;
    abi.fetches(6);
    rt.r[0] = 0x88 << 3;
    rt.updateNz(rt.r[0]);
    if (!abi.call(link.linkFxIrqHookStateSetAbi, 0x080733B7)) return;

    inline for ([_]struct { pool: u32, ret: u32 }{
        .{ .pool = 0x080734F8, .ret = 0x080733CB },
        .{ .pool = 0x080734FC, .ret = 0x080733DB },
        .{ .pool = 0x08073500, .ret = 0x080733EB },
        .{ .pool = 0x08073504, .ret = 0x080733FB },
    }, 0..) |m, i| {
        abi.fetches(if (i == 0) @as(u32, 12) else 10);
        abi.write32(rt.r[13] +% 0, 0x14);
        abi.write32(rt.r[13] +% 4, 0x40);
        rt.r[0] = abi.read32(m.pool);
        abi.setRegNz(&rt.r[1], 0);
        abi.setRegNz(&rt.r[2], 0);
        abi.setRegNz(&rt.r[3], 0x20);
        if (!abi.call(hw.fillBgTilemapRectAbi, m.ret)) return;
    }

    inline for ([_]struct { f: fn () callconv(.c) void, r: u32 }{
        .{ .f = proc.bg0OffsetShadowSetAbi, .r = 0x080733FF },
        .{ .f = proc.bg1OffsetShadowSetAbi, .r = 0x08073403 },
        .{ .f = proc.bg2OffsetShadowSetAbi, .r = 0x08073407 },
        .{ .f = proc.bg3OffsetShadowSetAbi, .r = 0x0807340B },
    }) |c| {
        abi.fetches(4);
        if (!abi.call(c.f, c.r)) return;
    }

    abi.fetches(39);
    abi.write16(ui_state +% 0x44, 0);
    const p08 = abi.read32(0x08073508);
    abi.write8(p08, abi.read8(p08) & 0xFC);
    const p0c = abi.read32(0x0807350C);
    abi.write8(p0c, (abi.read8(p0c) & 0xFC) | 1);
    const p10 = abi.read32(0x08073510);
    abi.write8(p10, (abi.read8(p10) & 0xFC) | 2);
    const p14 = abi.read32(0x08073514);
    abi.write8(p14, abi.read8(p14) | 3);

    const inc_ptr = abi.read32(0x08073518);
    const old_idx = abi.read8(inc_ptr);
    abi.write8(inc_ptr, old_idx +% 1);
    rt.r[0] = old_idx;
    rt.updateNz(old_idx);
    if (!abi.call(ui.text.textClearAiOverlayBufferAbi, 0x08073455)) return;

    abi.fetches(13);
    abi.write16(ui_state +% 0x42, @truncate(rt.r[0]));
    const dst = abi.read32(0x0807351C);
    rt.r[0] = dst;
    rt.r[1] = 0xC0 << 19;
    rt.r[2] = 0x80 << 4;
    rt.updateNz(rt.r[2]);
    if (!dma.enqueueOrCopyAbiCall(0x0807346B)) return;

    abi.fetches(7);
    rt.r[0] = dst;
    rt.r[1] = abi.read32(0x08073520);
    rt.r[2] = 0x80 << 4;
    if (!dma.enqueueOrCopyAbiCall(0x08073475)) return;

    abi.fetches(10);
    const val = abi.read32(0x08073528);
    abi.write16(abi.read32(0x08073524), @truncate(val));
    abi.write16(abi.read32(0x0807352C), @truncate(val));
    if (!abi.call(hw.clearWindowShadows, 0x08073485)) return;

    abi.fetches(39);
    const p30 = abi.read32(0x08073530);
    abi.write8(p30 +% 0, (abi.read8(p30 +% 0) & 0x3F) | 0x9F);
    abi.write8(p30 +% 1, abi.read8(p30 +% 1) & 0xE0);
    abi.write16(abi.read32(0x08073534), 0x10);
    rt.r[0] = abi.read32(0x08073538);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x080734CF)) return;

    abi.fetches(13);
    const p3c = abi.read32(0x0807353C);
    abi.write8(p3c, abi.read8(p3c) | 0x20);
    const p40 = abi.read32(0x08073540);
    abi.write8(p40, abi.read8(p40) | 0x20);
    if (!abi.call(ui.legacy_wrap_2.func_08073C68, 0x080734E5)) return;

    abi.fetches(10);
    rt.r[13] +%= 8;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Initialize quad-BG battle/menu showcase with DMA transfer and window clip (`0x080749A0`).
pub fn menuSetupQuadBgShowcaseAbi() callconv(.c) void {
    if (!abi.enter(0x080749A0)) return;
    abi.fetches(19);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(10);
    abi.pushReg(9);
    abi.pushReg(8);
    rt.r[13] -%= 0xC;
    const ui_state = rt.r[0];

    abi.write32(rt.r[13] +% 8, 0);
    rt.r[0] = rt.r[13] +% 8;
    rt.r[1] = 0xC0 << 19;
    rt.r[2] = abi.read32(0x08074B24);
    rt.updateNz(rt.r[1]);
    if (!abi.call(bios.cpuFastSetAbi, 0x080749C3)) return;

    const bg0 = abi.read32(0x08074B28);
    const bg1 = abi.read32(0x08074B2C);
    const bg2 = abi.read32(0x08074B34);
    const bg3 = abi.read32(0x08074B3C);
    inline for ([_]struct { bg: u32, p: u32, f_const: u32, ret: u32 }{
        .{ .bg = bg0, .p = 0, .f_const = 0xC0 << 19, .ret = 0x080749CD },
        .{ .bg = bg1, .p = 0x08074B30, .f_const = 0, .ret = 0x080749D7 },
        .{ .bg = bg2, .p = 0x08074B38, .f_const = 0, .ret = 0x080749E1 },
        .{ .bg = bg3, .p = 0x08074B40, .f_const = 0, .ret = 0x080749EB },
    }) |b| {
        abi.fetches(7);
        rt.r[0] = b.bg;
        rt.r[1] = if (b.p == 0) b.f_const else abi.read32(b.p);
        if (!abi.call(proc.fadeParamShiftRight14Abi, b.ret)) return;
    }

    inline for ([_]struct { bg: u32, p: u32, ret: u32 }{
        .{ .bg = bg0, .p = 0x08074B44, .ret = 0x080749F3 },
        .{ .bg = bg1, .p = 0x08074B48, .ret = 0x080749FB },
        .{ .bg = bg2, .p = 0x08074B4C, .ret = 0x08074A03 },
        .{ .bg = bg3, .p = 0x08074B50, .ret = 0x08074A0B },
    }) |b| {
        abi.fetches(6);
        rt.r[0] = b.bg;
        rt.r[1] = abi.read32(b.p);
        if (!abi.call(proc.fadeParamShiftRight11Abi, b.ret)) return;
    }

    abi.fetches(18);
    const p54 = abi.read32(0x08074B54);
    abi.write8(p54 +% 1, (abi.read8(p54 +% 1) & 0xE0) | 0x01);
    if (!abi.call(proc.fadeChannelInitAbi, 0x08074A2B)) return;
    abi.fetches(4);
    if (!abi.call(hw.clearWindowShadows, 0x08074A2F)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08074B58);
    rt.r[1] = 0xB0 << 1;
    abi.setRegNz(&rt.r[2], 0x40);
    if (!dma.copyPaletteCall(0x08074A3B)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0xF);
    if (!abi.call(hw.uploadPaletteSlot32Abi, 0x08074A41)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08074B5C);
    rt.r[1] = 0xC0 << 19;
    rt.r[2] = 0xC0 << 4;
    rt.updateNz(rt.r[2]);
    if (!dma.enqueueOrCopyAbiCall(0x08074A4D)) return;

    abi.fetches(13);
    const map_base = abi.read32(0x08074B60);
    abi.write32(rt.r[13] +% 0, 0x20);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = map_base;
    abi.setRegNz(&rt.r[1], 0x10);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0x10);
    if (!hw.fillTileRectCall(0x08074A63)) return;

    abi.fetches(11);
    const map5 = abi.read32(0x08074B64);
    abi.write32(rt.r[13], 0);
    rt.r[0] = map_base;
    rt.r[1] = map5;
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x08074A75)) return;

    abi.fetches(10);
    abi.write32(rt.r[13], 0);
    rt.r[0] = map_base;
    rt.r[1] = map5;
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0x10);
    if (!hw.copyTileRectCall(0x08074A85)) return;

    abi.fetches(11);
    abi.write32(rt.r[13] +% 0, 0x20);
    abi.write32(rt.r[13] +% 4, 0);
    rt.r[0] = map_base;
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0x10);
    if (!hw.fillTileRectCall(0x08074A97)) return;

    abi.fetches(11);
    const m68 = abi.read32(0x08074B68);
    abi.write32(rt.r[13], abi.read32(0x08074B6C));
    rt.r[0] = map_base;
    rt.r[1] = m68;
    abi.setRegNz(&rt.r[2], 5);
    abi.setRegNz(&rt.r[3], 0x14);
    if (!hw.copyTileRectCall(0x08074AA9)) return;

    abi.fetches(10);
    abi.write32(rt.r[13], abi.read32(0x08074B70));
    rt.r[0] = map_base;
    rt.r[1] = m68;
    abi.setRegNz(&rt.r[2], 9);
    abi.setRegNz(&rt.r[3], 0x14);
    if (!hw.copyTileRectCall(0x08074AB9)) return;

    abi.fetches(10);
    const vram_dst = abi.read32(0x08074B74);
    rt.r[0] = map_base;
    rt.r[1] = vram_dst;
    rt.r[2] = 0x80 << 4;
    abi.setRegNz(&rt.r[3], 0);
    if (!abi.call(proc.fadeActiveMaskSetAbi, 0x08074AC9)) return;

    abi.fetches(11);
    abi.write16(ui_state +% 0x1C, 0);
    abi.write16(ui_state +% 0x44, 0x100);
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x08074ADB)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08074B78);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 1);
    abi.setRegNz(&rt.r[3], 1);
    if (!abi.call(proc.bgShadowStateClearAbi, 0x08074AE7)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08074B7C);
    abi.setRegNz(&rt.r[1], 7);
    abi.setRegNz(&rt.r[2], 1);
    abi.setRegNz(&rt.r[3], 1);
    if (!abi.call(proc.bgShadowStateClearAbi, 0x08074AF3)) return;

    abi.fetches(4);
    if (!abi.call(proc.shadowPaletteFlushAllAbi, 0x08074AF7)) return;

    abi.fetches(11);
    const dma_ptr = abi.read32(0x08074B80);
    abi.write32(dma_ptr +% 0, vram_dst);
    abi.write32(dma_ptr +% 4, abi.read32(0x08074B44));
    abi.write32(dma_ptr +% 8, abi.read32(0x08074B84));
    rt.r[0] = abi.read32(dma_ptr +% 8);
    if (!abi.call(hw.flushPaletteShadowToHwAbi, 0x08074B09)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08074B88);
    if (!abi.call(hw.setVBlankHookAbi, 0x08074B0F)) return;

    abi.fetches(4);
    if (!abi.call(ui.legacy_wrap_2.func_080754F4, 0x08074B13)) return;

    abi.fetches(10);
    rt.r[13] +%= 0xC;
    rt.r[8] = abi.popReg();
    rt.r[9] = abi.popReg();
    rt.r[10] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturn();
}

/// Allocate decompression staging screen buffer and reset layers (`0x08074CA8`).
pub fn menuAllocDecompStagingBufAbi() callconv(.c) void {
    if (!abi.enter(0x08074CA8)) return;
    abi.fetches(12);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    abi.pushReg(8);
    rt.r[13] -%= 4;
    const ui_state = rt.r[0];

    rt.r[0] = 0xA0 << 3;
    rt.updateNz(rt.r[0]);
    if (!abi.call(proc.winFrameTileApplyAbi, 0x08074CBD)) return;

    abi.fetches(7);
    const tmp = rt.r[0];
    rt.r[4] = tmp;
    rt.r[0] = abi.read32(0x08074D2C);
    rt.r[1] = tmp;
    if (!abi.call(bios.lz77UnCompWramAbi, 0x08074CC7)) return;

    abi.fetches(11);
    const map_base = abi.read32(0x08074D30);
    abi.write32(rt.r[13], 0);
    rt.r[0] = map_base;
    rt.r[1] = tmp;
    abi.setRegNz(&rt.r[2], 0);
    abi.setRegNz(&rt.r[3], 0);
    if (!hw.copyTileRectCall(0x08074CD9)) return;

    abi.fetches(7);
    rt.r[0] = map_base;
    rt.r[1] = abi.read32(0x08074D34);
    rt.r[2] = 0xA0 << 3;
    if (!dma.enqueueOrCopyAbiCall(0x08074CE3)) return;

    abi.fetches(5);
    rt.r[0] = tmp;
    if (!abi.call(proc.winFrameAttrApplyAbi, 0x08074CE9)) return;

    abi.fetches(15);
    const p38 = abi.read32(0x08074D38);
    abi.write8(p38 +% 1, abi.read8(p38 +% 1) & 0xF0);
    if (!abi.call(proc.fadeChannelInitAbi, 0x08074D03)) return;

    abi.fetches(4);
    if (!abi.call(hw.clearPaletteDirtyFlags, 0x08074D07)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x08074D3C);
    abi.setRegNz(&rt.r[1], 0);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x08074D11)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 1);
    if (!abi.call(proc.bgShadowRectCopyAbi, 0x08074D17)) return;

    abi.fetches(4);
    if (!abi.call(hw.fadePaletteChannels, 0x08074D1B)) return;

    abi.fetches(11);
    rt.r[0] = 0x80;
    rt.updateNz(0x80);
    abi.write16(ui_state +% 0x44, 0x80);
    rt.r[13] +%= 4;
    rt.r[8] = abi.popReg();
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}


test "lookupGuardTable matches key or returns fallback at 0xFF sentinel" {
    const entries = [_][8]u8{
        .{ 0x0A, 0x01, 0, 0, 0, 0, 0, 0 },
        .{ 0x0B, 0x04, 0, 0, 0, 0, 0, 0 },
        .{ 0xFF, 0x09, 0, 0, 0, 0, 0, 0 },
    };
    try std.testing.expectEqual(@as(u8, 0x0A), lookupGuardTable(&entries, 0x01, 0x77));
    try std.testing.expectEqual(@as(u8, 0x0B), lookupGuardTable(&entries, 0x04, 0x77));
    try std.testing.expectEqual(@as(u8, 0x77), lookupGuardTable(&entries, 0x09, 0x77));
    try std.testing.expectEqual(@as(u8, 0x77), lookupGuardTable(&entries, 0x02, 0x77));
}

test "calcPackedEntryAddr adds base, data offset, row offset, and column" {
    try std.testing.expectEqual(@as(u32, 0x0200_1023), calcPackedEntryAddr(0x0200_0000, 0x100, 0x1000, 0x20, 3));
}










pub fn menuVersusSlotQueryAbi() callconv(.c) void {
    if (!abi.enter(0x080075C4)) return;
    abi.fetches(7);
    rt.r[1] = abi.read32(0x080075D0);
    rt.r[1] = abi.read32(rt.r[1] +% 0x0);
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]); return;
}

pub fn menuBuildFieldSetupScreenAbi() callconv(.c) void {
    if (!abi.enter(0x080049EC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08004A24);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(menuInitPromptWorkspaceAbi, 0x08004A01)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08004A2C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08004A4C => continue :blk 6,
                0x08004A78 => continue :blk 7,
                0x08004AA4 => continue :blk 8,
                0x08004ACC => continue :blk 9,
                0x08004AF6 => continue :blk 4,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x08004A05)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08004A70);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08004A74);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x08004A69)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08004A9C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08004AA0);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x08004A95)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08004AC4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08004AC8);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x08004AC1)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08004AFC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[2] = abi.read32(0x08004B00);
            abi.setRegNz(&rt.r[4], 0xD0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08004AEB)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08004A28);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(map.overlay.mapPrepareTileWindowDefaultAbi, 0x08004A11)) return;
            continue :blk 1;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(system.menuDrawTitleDispatchAbi, 0x08004A6D)) return;
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(system.menuDrawTitleOamStripsAAbi, 0x08004A99)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(3);
            continue :blk 4;
        },
        14 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08004B04);
            abi.setRegNz(&rt.r[0], 0x1D);
            abi.setRegNz(&rt.r[1], 0x10);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08004AF7)) return;
            continue :blk 4;
        },
        15 => {
            abi.fetches(3);
            continue :blk 4;
        },
        16 => {
            abi.fetches(3);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn menuClearBoxAndDrawWarRoomAAbi() callconv(.c) void {
    if (!abi.enter(0x08004D4C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(map.render.mapMinimapRenderVariantAAbi, 0x08004D5D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[8] = rt.r[0];
            rt.r[6] = abi.read32(0x08004D98);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.r[5] = abi.read8(rt.r[4] +% 0x10);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x9C, true);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08004D6B)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignWarRoomSetupAndDispatchAbi, 0x08004D79)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = rt.r[8];
            if (!abi.call(map.render.mapMinimapRenderVariantAAbi, 0x08004D81)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x9);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(15);
            rt.r[6] = abi.read32(0x08004E24);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.setRegNz(&rt.r[3], 0x9);
            if (!hw.fillTileRectCall(0x08004DBD)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[3] = abi.read32(0x08004E28);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            rt.r[8] = rt.r[0];
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(proc.winPanelDrawAndInitAbi, 0x08004DD7)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            continue :blk 7;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0xB);
            continue :blk 7;
        },
        12 => {
            abi.fetches(13);
            rt.r[7] = abi.read32(0x08004E2C);
            rt.r[3] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x9C, true);
            rt.r[2] = rt.r[8];
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(proc.winPanelDrawAndInitAbi, 0x08004DED)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08004DF1)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08004E30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 16;
        },
        16 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read32(0x08004E34);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuClearBoxAndDrawWarRoomBAbi() callconv(.c) void {
    if (!abi.enter(0x08004E38)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[6] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 6 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(map.render.mapMinimapRenderVariantAAbi, 0x08004E49)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[8] = rt.r[0];
            rt.r[6] = abi.read32(0x08004E84);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.r[5] = abi.read8(rt.r[4] +% 0x10);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x9C, true);
            if (!abi.call(map.render.mapMinimapRenderWithUnitsAbi, 0x08004E57)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignWarRoomSetupAndDispatchAbi, 0x08004E65)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = rt.r[8];
            if (!abi.call(map.render.mapMinimapRenderVariantAAbi, 0x08004E6D)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x9);
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(15);
            rt.r[5] = abi.read32(0x08004EFC);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x5);
            abi.setRegNz(&rt.r[3], 0x9);
            if (!hw.fillTileRectCall(0x08004EA9)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.r[6] = abi.read32(0x08004F00);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x9C, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(proc.winPanelDrawAndInitAbi, 0x08004EC5)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            continue :blk 7;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0xB);
            continue :blk 7;
        },
        12 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08004EC9)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08004F04);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x9C, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 15;
        },
        15 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read32(0x08004F08);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuSaveSlotActionAAbi() callconv(.c) void {
    if (!abi.enter(0x08004FA4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x08004FF4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(0x08004FF8);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.r[1] = abi.read32(0x08004FFC);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08004FC1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08005040);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(menuPollInputFrameSyncAbi, 0x08005029)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08005054);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x0800504F)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08005000);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(menuPollInputFrameSyncAbi, 0x08004FDD)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08005010);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x0800500F)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08005044);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x0800503D)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08005004);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x08004FF1)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            continue :blk 9;
        },
        12 => {
            abi.fetches(3);
            continue :blk 9;
        },
        13 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn menuSaveSlotActionBAbi() callconv(.c) void {
    if (!abi.enter(0x08005058)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x080050A8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(0x080050AC);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.r[1] = abi.read32(0x080050B0);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08005077)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080050F4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(menuPollInputFrameSyncAbi, 0x080050DD)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08005108);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x08005103)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080050B4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(menuPollInputFrameSyncAbi, 0x08005093)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080050C4);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080050C3)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080050F8);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080050F1)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080050B8);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080050A7)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            continue :blk 9;
        },
        12 => {
            abi.fetches(3);
            continue :blk 9;
        },
        13 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn menuSaveSlotActionCAbi() callconv(.c) void {
    if (!abi.enter(0x0800510C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[4] = abi.read32(0x0800515C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(0x08005160);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            rt.r[1] = abi.read32(0x08005164);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x0800512B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x9C, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x080051A8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(menuPollInputFrameSyncAbi, 0x08005191)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080051BC);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080051B7)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08005168);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(menuPollInputFrameSyncAbi, 0x08005147)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08005178);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x08005177)) return;
            continue :blk 11;
        },
        8 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080051AC);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x080051A5)) return;
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        10 => {
            abi.fetches(12);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0800516C);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x0800515B)) return;
            continue :blk 13;
        },
        11 => {
            abi.fetches(3);
            continue :blk 9;
        },
        12 => {
            abi.fetches(3);
            continue :blk 9;
        },
        13 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn menuSaveSlotCheckCoreAbi() callconv(.c) void {
    if (!abi.enter(0x080051C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x080051E8);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x080051CF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08005260);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08005264);
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08005218);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            continue :blk 13;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        10 => {
            abi.fetches(4);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        13 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 22;
        },
        14 => {
            abi.fetches(3);
            continue :blk 22;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08005250);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08005254);
            continue :blk 10;
        },
        16 => {
            abi.fetches(3);
            continue :blk 22;
        },
        17 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0800527C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x08005280);
            continue :blk 10;
        },
        18 => {
            abi.fetches(3);
            continue :blk 22;
        },
        19 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08005204);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            continue :blk 13;
        },
        20 => {
            abi.fetches(3);
            continue :blk 22;
        },
        21 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0800522C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            continue :blk 13;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn menuOpenOptionsDialogAAbi() callconv(.c) void {
    if (!abi.enter(0x08005474)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08005494);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08005481)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuEnqueueDialogMode2Abi, 0x080054A3)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(menuEnqueueDialogMode0Abi, 0x08005491)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x080054C0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x080054AD)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(menuEnqueueDialogMode0Abi, 0x080054BD)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuEnqueueDialogMode2Abi, 0x080054CF)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x080054EC);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x080054D9)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!abi.call(menuEnqueueDialogMode0Abi, 0x080054E9)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuEnqueueDialogMode2Abi, 0x080054FB)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800551C);
            rt.r[1] = abi.read32(0x08005520);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x08005505)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x08005524);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x46, true);
            abi.setRegNz(&rt.r[0], 0x15);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuOpenOptionsDialogBAbi() callconv(.c) void {
    if (!abi.enter(0x080055AC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[13] -%= 0x8;
            rt.r[4] = abi.read32(0x080055CC);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x080055BB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuEnqueueDialogMode2Abi, 0x080055DB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(menuEnqueueDialogMode0Abi, 0x080055CB)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x080055F8);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x080055E5)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            continue :blk 4;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(menuEnqueueDialogMode0Abi, 0x080055F5)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuEnqueueDialogMode2Abi, 0x08005607)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08005624);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08005611)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x2);
            if (!abi.call(menuEnqueueDialogMode0Abi, 0x08005621)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[1], 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(menuEnqueueDialogMode2Abi, 0x08005633)) return;
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08005688);
            rt.r[1] = abi.read32(0x0800568C);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x0800563D)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(17);
            rt.r[4] = abi.read32(0x08005690);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x46, true);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[0], 0x15);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x48, true);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08005694);
            rt.r[1] = abi.read32(0x08005698);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x0800565B)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[2], 0xA);
            abi.setRegNz(&rt.r[3], 0x4);
            if (!abi.call(state.init.stateDrawFramedWindowBoxAAbi, 0x08005667)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x0800569C);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x9C, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!abi.call(proc.winPanelDrawAndInitAbi, 0x0800567D)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08005681)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawSubmenuItemAAbi() callconv(.c) void {
    if (!abi.enter(0x08005B70)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08005B8C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x6C, true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6E, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuSub(null, rt.r[4], 0xFF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 1);
            abi.setRegNz(&rt.r[0], 0x14);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6D, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6E, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6E, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 20));
            rt.r[0] = abi.read32(0x08005C20);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[1]);
            rt.r[2] = abi.read32(0x08005C24);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005C19)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6E, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xB0);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuSub(null, rt.r[4], 0xD0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(3);
            continue :blk 7;
        },
        11 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0xD0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn menuDrawSubmenuItemBAbi() callconv(.c) void {
    if (!abi.enter(0x08005C28)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08005C44);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x6C, true);
            rt.r[1] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x70, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xFC);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x14);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6D, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x70, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x70, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 20));
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            rt.r[2] = abi.read32(0x08005CE4);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            abi.setRegNz(&rt.r[0], 0x78);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005CDD)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x70, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x85);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read32(0x08005C70);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(3);
            continue :blk 7;
        },
        11 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x83);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },
        14 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn menuVersusBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08007054)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x080070A4);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[2], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[2], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[0], 0x5, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(0x080070F4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[3] +% 0x26, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2F, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[2], rt.r[0], 0x6, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(0x080070A8);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[3] +% 0x2C, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2E, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn menuVersusIndirectBranchAAbi() callconv(.c) void {
    if (!abi.enter(0x080074D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(0x08007530);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[3], 0x9);
            rt.r[0] = abi.read32(0x08007534);
            rt.r[5] = abi.read32(0x08007538);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x24, true);
            abi.setRegNz(&rt.r[6], rt.r[4] << 1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x9, true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], 0xD, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800753C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08007568 => continue :blk 6,
                0x08007576 => continue :blk 4,
                0x08007564 => continue :blk 5,
                0x08007570 => continue :blk 8,
                0x08007574 => continue :blk 9,
                0x0800756C => continue :blk 7,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        4 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080075B8);
            rt.r[0] = abi.read32(0x080075BC);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x24, true);
            rt.r[6] = abi.read32(0x080075C0);
            continue :blk 10;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x4);
            continue :blk 4;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x3);
            continue :blk 4;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x2);
            continue :blk 4;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 4;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 4;
        },
        10 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xA, true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x4, true);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuVersusIndirectBranchBAbi() callconv(.c) void {
    if (!abi.enter(0x080075D4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[2] = abi.read32(0x08007608);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x08007688);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[5], rt.r[0] << 6);
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x0800760C);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuSub(null, rt.r[1], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(8);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            continue :blk 13;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[5]);
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            continue :blk 3;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08007610);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800763C => continue :blk 15,
                0x0800764A => continue :blk 12,
                0x08007638 => continue :blk 14,
                0x08007644 => continue :blk 17,
                0x08007648 => continue :blk 18,
                0x08007640 => continue :blk 16,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        12 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08007668);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 12;
        },
        15 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 12;
        },
        16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 12;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x3);
            continue :blk 12;
        },
        18 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 12;
        },
        19 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn menuVersusDrawIconAAbi() callconv(.c) void {
    if (!abi.enter(0x08007720)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x0800773C);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x6C, true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6E, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xF4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x080077E0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0xF0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            abi.setRegNz(&rt.r[0], 0x14);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6D, true);
            abi.setRegNz(&rt.r[1], 0x1E);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6E, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x95);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x97);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 13;
        },
        9 => {
            abi.fetches(3);
            continue :blk 13;
        },
        10 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6E, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0xE6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xEA);
            continue :blk 14;
        },
        11 => {
            abi.fetches(3);
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6D, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[2], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6E, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[1], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x70, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 20));
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            rt.r[2] = abi.read32(0x08007838);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08007825)) return;
            continue :blk 16;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6C, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 13;
        },
        16 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[4]);
            rt.r[2] = abi.read32(0x0800783C);
            abi.setRegNz(&rt.r[0], 0x86);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08007833)) return;
            continue :blk 19;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        18 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6E, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x9C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(0x0800778C);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        20 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x9A);
            abi.setRegNz(&rt.r[5], rt.r[5] << 4);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn menuTileGridAttrWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08007940)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x08007981)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x08007989)) return;
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x08007959)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x08007961)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[6] = abi.read32(0x080079D4);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080079D4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x0800799D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x08007975)) return;
            continue :blk 1;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        14 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x080079B5)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x080079BD)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x080079CF)) return;
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn menuTileGridOverlayRenderAbi() callconv(.c) void {
    if (!abi.enter(0x080079D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!abi.call(system.menuTileGridDispatchCoreAbi, 0x080079E5)) return;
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuResolveTileByteDispatchAbi, 0x080079F1)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapMinimapDispatchLoopAbi, 0x080079FD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapGridRowScanPrimaryAbi, 0x08007A05)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapGridBoundsCheckAbi, 0x08007A11)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x13);
            if (!abi.call(system.menuTileGridDispatchCoreAbi, 0x08007A35)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x08007A1F)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(menuTileGridFullRefreshAbi, 0x08007A2B)) return;
            continue :blk 9;
        },
        14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x08007A43)) return;
            continue :blk 17;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapRenderTileModePrimaryAbi, 0x08007A57)) return;
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            continue :blk 9;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x08007A4D)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        19 => {
            abi.fetches(3);
            continue :blk 2;
        },
        20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x08007A65)) return;
            continue :blk 22;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x08007A79)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridAttrStepAbi, 0x08007A6D)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridAttrWrapAbi, 0x08007A81)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(3);
            continue :blk 2;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapGridFullLayerRefreshAbi, 0x08007A89)) return;
            continue :blk 26;
        },
        26 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapTileLayerPassAAbi, 0x08007A91)) return;
            continue :blk 27;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridCommitWriteAbi, 0x08007A99)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(hw.renderMapTerrainOverlayAbi, 0x08007AA1)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn menuTileGridWindowDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08007E10)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(system.menuTileGridDispatchCoreAbi, 0x08007E1D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(system.menuTileGridDispatchCoreAbi, 0x08007E77)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08007EDC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x08007EE0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x08007EE4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x43, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3);
            if (!abi.call(system.menuTileGridDispatchCoreAbi, 0x08007E4D)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapTileOverlayWriteAndDispatchAbi, 0x08007E83)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x5);
            if (!abi.call(system.menuTileGridDispatchCoreAbi, 0x08007E8D)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(system.menuTileTableLookupDispatchAbi, 0x08007E63)) return;
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007E6D)) return;
            continue :blk 2;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.writeTileGridCall(0x08007E5B)) return;
            continue :blk 9;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(hw.drawBgTileWindowAbi, 0x08007E99)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0xD);
            if (!abi.call(system.menuTileGridDispatchCoreAbi, 0x08007EBF)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007EA3)) return;
            continue :blk 18;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(system.menuTileTableLookupDispatchAbi, 0x08007EAB)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.render.mapTileAttrEvalPrimaryAbi, 0x08007ECB)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        21 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007EB5)) return;
            continue :blk 15;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridOverlayRenderAbi, 0x08007EDB)) return;
            continue :blk 25;
        },
        24 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007EF1)) return;
            continue :blk 20;
        },
        25 => {
            abi.fetches(3);
            continue :blk 20;
        },
        else => unreachable,
    }
}

pub fn menuBuildOptionsScreenAbi() callconv(.c) void {
    if (!abi.enter(0x080058C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[4] = abi.read32(0x08005924);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005934);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[2] +% 0x6, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08005928);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0800592C);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[2], 0x1A);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!abi.call(state.init.stateDrawFramedWindowBoxAAbi, 0x080058F1)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x5A);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x080058F7)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        7 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005998);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08005930);
            if (!abi.call(sprite_anim.spriteOamQueueAllocAbi, 0x080058FD)) return;
            continue :blk 1;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        11 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0800599C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080059A0);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08005987)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08005AA0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x5A, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(3);
            continue :blk 12;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x08005949)) return;
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!unit.records.lookupUnitRecordCall(0x080059AB)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0800598B)) return;
            continue :blk 24;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005A9C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x46, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x48, true);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 3);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x08005AF8);
            abi.setRegNz(&rt.r[3], 0xD0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            if (!hw.drawDispatchCall(0x08005AEF)) return;
            continue :blk 27;
        },
        20 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(menuDrawSixHeaderStripsAbi, 0x08005955)) return;
            continue :blk 28;
        },
        21 => {
            abi.fetches(3);
            continue :blk 12;
        },
        22 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005A9C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        23 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(menuDrawFiveValueStripsAbi, 0x080059B7)) return;
            continue :blk 31;
        },
        24 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSubmenuProcAbi, 0x0800598F)) return;
            continue :blk 32;
        },
        25 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08005ABC);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 26;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSubmenuProcAbi, 0x08005A63)) return;
            continue :blk 33;
        },
        27 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(menuSpawnSubmenuRootProcAbi, 0x0800595B)) return;
            continue :blk 7;
        },
        29 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x08005AA0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08005AA4);
            abi.setRegNz(&rt.r[1], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x080059E9)) return;
            continue :blk 34;
        },
        30 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], 0x84);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AA8);
            abi.setRegNz(&rt.r[4], 0xD0);
            abi.setRegNz(&rt.r[4], rt.r[4] << 8);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A09)) return;
            continue :blk 35;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(menuSpawnSubmenuRootProcAbi, 0x080059BD)) return;
            continue :blk 22;
        },
        32 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x08005995)) return;
            continue :blk 36;
        },
        33 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08005AA4);
            abi.setRegNz(&rt.r[4], 0x14);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08005A79)) return;
            continue :blk 37;
        },
        34 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080059ED)) return;
            continue :blk 38;
        },
        35 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x86);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AAC);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A17)) return;
            continue :blk 39;
        },
        36 => {
            abi.fetches(3);
            continue :blk 12;
        },
        37 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08005AC0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[1] = abi.read32(0x08005AC4);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x1E);
            if (!hw.fillTileRectCall(0x08005A8B)) return;
            continue :blk 40;
        },
        38 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSubmenuProcAbi, 0x080059F1)) return;
            continue :blk 41;
        },
        39 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x88);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AB0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A25)) return;
            continue :blk 42;
        },
        40 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08005A8F)) return;
            continue :blk 43;
        },
        41 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x67, 0x080059F7)) return;
            continue :blk 30;
        },
        42 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x8A);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AB4);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A33)) return;
            continue :blk 44;
        },
        43 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08005A93)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x8C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[2] = abi.read32(0x08005AB8);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!hw.drawDispatchCall(0x08005A41)) return;
            continue :blk 12;
        },
        45 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08005AC8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x08005A9B)) return;
            continue :blk 46;
        },
        46 => {
            abi.fetches(3);
            continue :blk 27;
        },
        else => unreachable,
    }
}

pub fn menuVersusIndirectStepAbi() callconv(.c) void {
    if (!abi.enter(0x080070F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x18;
            rt.r[12] = rt.r[0];
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x88, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08007124);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0800734C => continue :blk 7,
                0x0800737E => { continue :blk 6; },
                0x08007356 => continue :blk 8,
                0x08007360 => continue :blk 9,
                0x0800736A => continue :blk 10,
                0x08007374 => continue :blk 11,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x080073AC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 12;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[10] = rt.r[1];
            continue :blk 5;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            continue :blk 5;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[7], 0x20);
            rt.r[10] = rt.r[7];
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            continue :blk 5;
        },
        9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x40);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[7], 0x2);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            continue :blk 5;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x60);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x3);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            continue :blk 5;
        },
        11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[7], 0x80);
            rt.r[10] = rt.r[7];
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            continue :blk 5;
        },
        12 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(0x080073B0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[7] = rt.r[12];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            continue :blk 16;
        },
        15 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0xA);
            abi.write32(rt.r[13] +% 0x8, rt.r[7]);
            continue :blk 18;
        },
        18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x9);
            abi.write32(rt.r[13] +% 0xC, rt.r[7]);
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(0x0800743C);
            rt.r[9] = rt.r[1];
            rt.r[7] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[7] << 2);
            rt.r[0] +%= rt.r[12];
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[8] = rt.r[0];
            rt.r[0] +%= rt.r[9];
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.r[0] +%= rt.r[8];
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            rt.r[1] = abi.read32(0x08007440);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            continue :blk 23;
        },
        22 => {
            abi.fetches(5);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        23 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08007444);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[6]));
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x82);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[2] +% 0x10, rt.r[0]);
            rt.r[7] = abi.read32(0x08007448);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(5);
            rt.r[7] = rt.r[10];
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 28;
        },
        25 => {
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
        26 => {
            abi.fetches(11);
            rt.r[7] = abi.read32(rt.r[13] +% 0x10);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.r[7] = abi.read32(rt.r[13] +% 0x14);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            abi.write32(rt.r[2] +% 0x14, rt.r[1]);
            continue :blk 29;
        },
        27 => {
            abi.fetches(13);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x14);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x0);
            abi.write32(rt.r[2] +% 0x14, rt.r[7]);
            continue :blk 29;
        },
        28 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            if (!abi.call(menuVersusIndirectBranchAAbi, 0x080074C5)) return;
            continue :blk 30;
        },
        29 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = rt.r[12];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x080074C9)) return;
            continue :blk 25;
        },
        31 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = rt.r[12];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[7] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            continue :blk 32;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0xD, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },
        35 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x12, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 38;
        },
        36 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x38, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0xE, true);
            continue :blk 37;
        },
        37 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuSub(null, rt.r[5], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        38 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x4C, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x13, true);
            continue :blk 37;
        },
        39 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[1], true);
            continue :blk 40;
        },
        40 => {
            abi.fetches(9);
            rt.r[7] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x4, true);
            abi.write32(rt.r[13] +% 0x14, rt.r[7]);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        else => unreachable,
    }
}

pub fn menuTileAttrEvalModeAAbi() callconv(.c) void {
    if (!abi.enter(0x08007B08)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B59)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B65)) return;
            continue :blk 8;
        },
        5 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B27)) return;
            continue :blk 9;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B31)) return;
            continue :blk 10;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 4;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[0] << 8);
            continue :blk 6;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B7F)) return;
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B49)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 12;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x08007BF0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08007BF4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        17 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 1;
        },
        18 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B9D)) return;
            continue :blk 22;
        },
        19 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007BA9)) return;
            continue :blk 23;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(map.render.mapTileAttrEvalPrimaryAbi, 0x08007BE7)) return;
            continue :blk 24;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 19;
        },
        23 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            continue :blk 27;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 28;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 31;
        },
        28 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(map.render.mapRenderTileModePrimaryAbi, 0x08007C0F)) return;
            continue :blk 32;
        },
        30 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08007C38);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 28;
        },
        31 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007BC1)) return;
            continue :blk 33;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 34;
        },
        33 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 16;
        },
        34 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08007C20);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            continue :blk 28;
        },
        else => unreachable,
    }
}

pub fn menuTileAttrEvalModeBAbi() callconv(.c) void {
    if (!abi.enter(0x08007B1E)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B27)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[0] << 8);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B31)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B49)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 5;
        },
        7 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B59)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B65)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 8;
        },
        10 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B7F)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 12;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x08007BF0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08007BF4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007B9D)) return;
            continue :blk 20;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007BA9)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(map.render.mapTileAttrEvalPrimaryAbi, 0x08007BE7)) return;
            continue :blk 22;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        20 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 17;
        },
        21 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            continue :blk 25;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 26;
        },
        23 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(map.render.mapRenderTileModePrimaryAbi, 0x08007C0F)) return;
            continue :blk 30;
        },
        28 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08007C38);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 26;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007BC1)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 15;
        },
        32 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08007C20);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            continue :blk 26;
        },
        else => unreachable,
    }
}

pub fn menuTileGridCommitWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08007CC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007D4B)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08007E0C);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007CE3)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007CFF)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007D57)) return;
            continue :blk 12;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007D77)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007CEF)) return;
            continue :blk 16;
        },
        11 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007D0B)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(menuTileGridWindowDrawAbi, 0x08007D5F)) return;
            continue :blk 4;
        },
        13 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007D83)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridWindowDrawAbi, 0x08007CF7)) return;
            continue :blk 6;
        },
        17 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridWindowDrawAbi, 0x08007D13)) return;
            continue :blk 21;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(menuTileGridWindowDrawAbi, 0x08007D8B)) return;
            continue :blk 9;
        },
        19 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007DA7)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007DC3)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08007E0C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007DB3)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007DCF)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007D29)) return;
            continue :blk 27;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridWindowDrawAbi, 0x08007DBB)) return;
            continue :blk 20;
        },
        26 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridWindowDrawAbi, 0x08007DD7)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007D35)) return;
            continue :blk 29;
        },
        28 => {
            abi.fetches(8);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridWindowDrawAbi, 0x08007D3D)) return;
            continue :blk 1;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007DED)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007DF9)) return;
            continue :blk 32;
        },
        32 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridWindowDrawAbi, 0x08007E01)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn menuTileGridAttrQueryAbi() callconv(.c) void {
    if (!abi.enter(0x08007EF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 7 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007FBB)) return;
            continue :blk 7;
        },
        4 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080080D4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007F17)) return;
            continue :blk 10;
        },
        6 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007F47)) return;
            continue :blk 11;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 12;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007FF9)) return;
            continue :blk 13;
        },
        9 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080080D4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        12 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x080080D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menuTileGridFullRefreshAbi, 0x08007FE3)) return;
            continue :blk 4;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        15 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        16 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x080080D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridFullRefreshAbi, 0x08007F3F)) return;
            continue :blk 6;
        },
        17 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x080080D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridFullRefreshAbi, 0x08007F6D)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(9);
            rt.r[3] = abi.read32(0x080080D4);
            rt.r[8] = rt.r[3];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 22;
        },
        19 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menuTileGridFullRefreshAbi, 0x0800801F)) return;
            continue :blk 9;
        },
        20 => {
            abi.fetches(7);
            rt.cpuSub(&rt.r[6], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x0800803B)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08008069)) return;
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[7], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x08007F85)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 29;
        },
        26 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridFullRefreshAbi, 0x08008061)) return;
            continue :blk 21;
        },
        27 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x080080D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridFullRefreshAbi, 0x0800808F)) return;
            continue :blk 28;
        },
        28 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x080080D4);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 30;
        },
        29 => {
            abi.fetches(20);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridFullRefreshAbi, 0x08007FAD)) return;
            continue :blk 1;
        },
        30 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.queryTileAttrCall(0x080080A5)) return;
            continue :blk 31;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 32;
        },
        32 => {
            abi.fetches(19);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080080D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x080080DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileGridFullRefreshAbi, 0x080080CB)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

pub fn menuSetupVersusScreenAAbi() callconv(.c) void {
    if (!abi.enter(0x08005D44)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[4] = abi.read32(0x08005D94);
            rt.r[3] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005E14);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x7);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(26);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[5] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[3] +% 0x6, @truncate(rt.r[2]));
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x54, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[2] +% 0x3A, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08005D98);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x08005D9C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x7);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xA);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x9);
            rt.r[10] = rt.r[1];
            continue :blk 7;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[9] = rt.r[2];
            abi.setRegNz(&rt.r[3], 0x7);
            rt.r[10] = rt.r[3];
            continue :blk 7;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x08005E38);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(menuVersusIndirectBranchBAbi, 0x08005DAF)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[8] = rt.r[5];
            abi.setRegNz(&rt.r[0], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[1] = rt.r[10];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        11 => {
            abi.fetches(4);
            if (!abi.call(system.menuUploadFactionUiPalettesAbi, 0x08005DB3)) return;
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        14 => {
            abi.fetches(3);
            continue :blk 21;
        },
        15 => {
            abi.fetches(3);
            rt.r[6] = rt.r[10];
            continue :blk 22;
        },
        16 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0xF0);
            abi.setRegNz(&rt.r[2], 0xA0);
            abi.setRegNz(&rt.r[3], 0xA0);
            if (!abi.call(system.menuConfigBlendOffsetsAbi, 0x08005DBF)) return;
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        18 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x40);
            rt.r[5] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            if (!abi.call(menuVersusIndirectStepAbi, 0x08005E63)) return;
            continue :blk 26;
        },
        19 => {
            abi.fetches(3);
            continue :blk 27;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x33, true);
            if (!rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        21 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080061BC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x34, true);
            if (rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        22 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08005F34);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x10);
            rt.r[2] = abi.read32(0x08005F38);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[4] +% 0x10, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuSub(null, rt.r[0], 0x6F, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        23 => {
            abi.fetches(25);
            rt.r[2] = abi.read32(0x08005E04);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[4]);
            abi.setRegNz(&rt.r[3], 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[5] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08005E08);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08005E0C);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08005E10);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        24 => {
            abi.fetches(3);
            continue :blk 21;
        },
        25 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x08005ED0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x77, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        26 => {
            abi.fetches(4);
            if (!abi.call(system.menuCursorFlagsSetAbi, 0x08005E67)) return;
            continue :blk 36;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(menuSetupVersusTailStateAbi, 0x08005F8D)) return;
            continue :blk 37;
        },
        28 => {
            abi.fetches(3);
            continue :blk 38;
        },
        29 => {
            abi.fetches(3);
            continue :blk 21;
        },
        30 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x35, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        31 => {
            abi.fetches(4);
            if (!abi.call(menuSetupVersusTailStateAbi, 0x080061C5)) return;
            continue :blk 41;
        },
        32 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.write32(rt.r[4] +% 0x10, rt.r[0]);
            continue :blk 33;
        },
        33 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.r[2] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 8));
            rt.cpuSub(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        34 => {
            abi.fetches(3);
            continue :blk 21;
        },
        35 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x78);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(menuSetupVersusTailStateAbi, 0x08005E93)) return;
            continue :blk 44;
        },
        36 => {
            abi.fetches(4);
            if (!abi.call(system.menuInitPromptCoordsAbi, 0x08005E6B)) return;
            continue :blk 45;
        },
        37 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[1], rt.r[0] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(0x08005FF4);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read32(0x08005FF8);
            rt.r[1] = abi.read32(0x08005FFC);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        38 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08006000);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        39 => {
            abi.fetches(3);
            continue :blk 50;
        },
        40 => {
            abi.fetches(3);
            continue :blk 51;
        },
        41 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[5] = abi.read32(0x0800627C);
            rt.r[8] = rt.r[5];
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[5], true);
            rt.r[5] = abi.read32(0x08006280);
            rt.r[0] = abi.read32(0x08006284);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 53;
            }
            continue :blk 52;
        },
        42 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            rt.r[1] = abi.read32(0x08005F3C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[4] +% 0x14, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 55;
            }
            continue :blk 54;
        },
        43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 57;
            }
            continue :blk 56;
        },
        44 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08005ED4);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.r[3] = rt.r[10];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        45 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08005E71)) return;
            continue :blk 60;
        },
        46 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            continue :blk 47;
        },
        47 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x33);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 61;
        },
        48 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08005FFC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x50);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        49 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        50 => {
            abi.fetches(4);
            if (!abi.call(menuSetupVersusTailStateAbi, 0x080062B9)) return;
            continue :blk 66;
        },
        51 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x080063D0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x36, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        52 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            continue :blk 53;
        },
        53 => {
            abi.fetches(17);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.write32(rt.r[4] +% 0x10, rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[9], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 70;
            }
            continue :blk 69;
        },
        54 => {
            abi.fetches(3);
            continue :blk 71;
        },
        55 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 73;
            }
            continue :blk 72;
        },
        56 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write32(rt.r[4] +% 0x14, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 55;
            }
            continue :blk 71;
        },
        57 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[8] +%= rt.r[3];
            rt.cpuSub(null, rt.r[8], rt.r[10], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 55;
            }
            continue :blk 74;
        },
        58 => {
            abi.fetches(3);
            continue :blk 21;
        },
        59 => {
            abi.fetches(7);
            rt.r[3] = abi.read32(0x08005ED8);
            abi.setRegNz(&rt.r[2], 0x9);
            abi.setRegNz(&rt.r[1], 0x31);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[6] = rt.r[10];
            continue :blk 75;
        },
        60 => {
            abi.fetches(4);
            if (!abi.call(menuVersusBoundsCheckAbi, 0x08005E75)) return;
            continue :blk 76;
        },
        61 => {
            abi.fetches(4);
            if (!abi.call(system.menuUploadFactionUiPalettesAbi, 0x08005FD3)) return;
            continue :blk 38;
        },
        62 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0x5A);
            continue :blk 63;
        },
        63 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[2]));
            continue :blk 21;
        },
        64 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08006020);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 78;
            }
            continue :blk 77;
        },
        65 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        66 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[6] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x080062E8);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(0x080062EC);
            rt.r[5] = abi.read32(0x080062F0);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        67 => {
            abi.fetches(3);
            continue :blk 83;
        },
        68 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x37, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        69 => {
            abi.fetches(5);
            rt.r[7] = abi.read32(0x08006288);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.r[8];
            continue :blk 86;
        },
        70 => {
            abi.fetches(10);
            rt.r[5] = abi.read32(0x08006284);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x36);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 88;
            }
            continue :blk 87;
        },
        71 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[1] << 8);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            continue :blk 55;
        },
        72 => {
            abi.fetches(4);
            rt.r[0] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[0], true);
            continue :blk 73;
        },
        73 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 89;
        },
        74 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08005F84);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x32);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 55;
        },
        75 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 91;
            }
            continue :blk 90;
        },
        76 => {
            abi.fetches(3);
            continue :blk 21;
        },
        77 => {
            abi.fetches(3);
            continue :blk 21;
        },
        78 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x5A);
            continue :blk 92;
        },
        79 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08006040);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read8(rt.r[1] +% 0x7);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 94;
            }
            continue :blk 93;
        },
        80 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 96;
            }
            continue :blk 95;
        },
        81 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x18, true);
            continue :blk 97;
        },
        82 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x21, true);
            continue :blk 97;
        },
        83 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08006668);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x46, true);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 99;
            }
            continue :blk 98;
        },
        84 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_Z) {
                continue :blk 101;
            }
            continue :blk 100;
        },
        85 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[2], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[3] = rt.r[9];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 103;
            }
            continue :blk 102;
        },
        86 => {
            abi.fetches(25);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(0x08006284);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[1] = abi.read16(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x14, rt.r[3]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 105;
            }
            continue :blk 104;
        },
        87 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 107;
            }
            continue :blk 106;
        },
        88 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080062B0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 109;
            }
            continue :blk 108;
        },
        89 => {
            abi.fetches(3);
            continue :blk 21;
        },
        90 => {
            abi.fetches(4);
            rt.r[4] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[4], true);
            continue :blk 91;
        },
        91 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 75;
            }
            continue :blk 110;
        },
        92 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 21;
        },
        93 => {
            abi.fetches(3);
            continue :blk 21;
        },
        94 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x50);
            continue :blk 92;
        },
        95 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08006074);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x34);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 112;
            }
            continue :blk 111;
        },
        96 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 114;
            }
            continue :blk 113;
        },
        97 => {
            abi.fetches(6);
            abi.write16(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            continue :blk 115;
        },
        98 => {
            abi.fetches(3);
            continue :blk 116;
        },
        99 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800666C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080066C8 => continue :blk 117,
                0x0800688A => continue :blk 116,
                0x080066E4 => continue :blk 118,
                0x08006710 => continue :blk 119,
                0x080067B4 => continue :blk 120,
                0x080067F4 => continue :blk 121,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        100 => {
            abi.fetches(3);
            continue :blk 122;
        },
        101 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x41, true);
            if (!rt.CPU_Z) {
                continue :blk 124;
            }
            continue :blk 123;
        },
        102 => {
            abi.fetches(3);
            continue :blk 83;
        },
        103 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08006428);
            rt.r[6] = rt.r[9];
            continue :blk 125;
        },
        104 => {
            abi.fetches(4);
            rt.r[4] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[4], true);
            continue :blk 105;
        },
        105 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 86;
            }
            continue :blk 70;
        },
        106 => {
            abi.fetches(3);
            continue :blk 51;
        },
        107 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xE, true);
            continue :blk 126;
        },
        108 => {
            abi.fetches(3);
            continue :blk 51;
        },
        109 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x13, true);
            continue :blk 126;
        },
        110 => {
            abi.fetches(3);
            continue :blk 21;
        },
        111 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[5], 0xD, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 128;
            }
            continue :blk 127;
        },
        112 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[5], 0x12, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 128;
            }
            continue :blk 129;
        },
        113 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080060EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x35);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 131;
            }
            continue :blk 130;
        },
        114 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08006148);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 133;
            }
            continue :blk 132;
        },
        115 => {
            abi.fetches(13);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.write32(rt.r[4] +% 0x10, rt.r[0]);
            rt.r[1] = abi.read32(0x08006384);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[9], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 135;
            }
            continue :blk 134;
        },
        116 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x080068A0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if (rt.CPU_Z) {
                continue :blk 137;
            }
            continue :blk 136;
        },
        117 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080066E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x6A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 139;
            }
            continue :blk 138;
        },
        118 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x080066E9)) return;
            continue :blk 140;
        },
        119 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080067AC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[7], rt.r[7], 0x40, true);
            rt.cpuSub(null, rt.r[7], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 142;
            }
            continue :blk 141;
        },
        120 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x080067B9)) return;
            continue :blk 143;
        },
        121 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080068A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[7], rt.r[7], 0x40, true);
            rt.cpuSub(null, rt.r[7], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 145;
            }
            continue :blk 144;
        },
        122 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x65);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 147;
            }
            continue :blk 146;
        },
        123 => {
            abi.fetches(3);
            continue :blk 148;
        },
        124 => {
            abi.fetches(3);
            continue :blk 83;
        },
        125 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800642C);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuSub(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 150;
            }
            continue :blk 149;
        },
        126 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 51;
        },
        127 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[5], rt.r[5], 0xE, true);
            continue :blk 128;
        },
        128 => {
            abi.fetches(4);
            if (!abi.call(menuSetupVersusTailStateAbi, 0x0800608F)) return;
            continue :blk 151;
        },
        129 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[5], 0x13, true);
            continue :blk 128;
        },
        130 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[5], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 153;
            }
            continue :blk 152;
        },
        131 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[5], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 153;
            }
            continue :blk 154;
        },
        132 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[5]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            continue :blk 155;
        },
        133 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x3, true);
            continue :blk 155;
        },
        134 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x08006388);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[3] = abi.read32(0x0800638C);
            continue :blk 156;
        },
        135 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(0x08006384);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x37);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 158;
            }
            continue :blk 157;
        },
        136 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 160;
            }
            continue :blk 159;
        },
        137 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 162;
            }
            continue :blk 161;
        },
        138 => {
            abi.fetches(3);
            continue :blk 116;
        },
        139 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(crt.setMainLoopMode, 0x080066DF)) return;
            continue :blk 163;
        },
        140 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08006708);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x30);
            rt.r[1] = abi.read32(0x0800670C);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 164;
        },
        141 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x10);
            continue :blk 142;
        },
        142 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0800672B)) return;
            continue :blk 165;
        },
        143 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080067EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x30);
            rt.r[1] = abi.read32(0x080067F0);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 166;
        },
        144 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x10);
            continue :blk 145;
        },
        145 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0800680F)) return;
            continue :blk 167;
        },
        146 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x66);
            continue :blk 147;
        },
        147 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(sound.playSignedSfxAbi, 0x080064DB)) return;
            continue :blk 168;
        },
        148 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080065A0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9F, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 170;
            }
            continue :blk 169;
        },
        149 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            rt.r[0] = abi.read32(0x08006430);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 2));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.write32(rt.r[4] +% 0x14, rt.r[1]);
            rt.r[0] = abi.read32(0x08006434);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 172;
            }
            continue :blk 171;
        },
        150 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 174;
            }
            continue :blk 173;
        },
        151 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080060B8);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x080060BC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            if (!sound.playSfxCall(0x64, 0x080060B5)) return;
            continue :blk 175;
        },
        152 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xE, true);
            continue :blk 153;
        },
        153 => {
            abi.fetches(4);
            if (!abi.call(menuSetupVersusTailStateAbi, 0x08006107)) return;
            continue :blk 176;
        },
        154 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x13, true);
            continue :blk 153;
        },
        155 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x0800616C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[0] +% 0x4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 178;
            }
            continue :blk 177;
        },
        156 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            rt.r[1] = abi.read32(0x08006384);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] +%= rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x14, rt.r[7]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 180;
            }
            continue :blk 179;
        },
        157 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 51;
            }
            continue :blk 181;
        },
        158 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x080063D0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 51;
            }
            continue :blk 182;
        },
        159 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if (rt.CPU_Z) {
                continue :blk 184;
            }
            continue :blk 183;
        },
        160 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x66, true);
            if (rt.CPU_Z) {
                continue :blk 186;
            }
            continue :blk 185;
        },
        161 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 162;
        },
        162 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08006990);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 188;
            }
            continue :blk 187;
        },
        163 => {
            abi.fetches(3);
            continue :blk 116;
        },
        164 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 164;
            }
            continue :blk 189;
        },
        165 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 191;
            }
            continue :blk 190;
        },
        166 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 166;
            }
            continue :blk 192;
        },
        167 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 194;
            }
            continue :blk 193;
        },
        168 => {
            abi.fetches(5);
            rt.r[5] = rt.r[9];
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 196;
            }
            continue :blk 195;
        },
        169 => {
            abi.fetches(3);
            continue :blk 83;
        },
        170 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x08006594);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(system.menuCursorFlagsClearAbi, 0x08006539)) return;
            continue :blk 197;
        },
        171 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x14, rt.r[0]);
            continue :blk 172;
        },
        172 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0xC, rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 199;
            }
            continue :blk 198;
        },
        173 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[1], 2));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write32(rt.r[4] +% 0x14, rt.r[0]);
            rt.r[1] = abi.read32(0x08006470);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 201;
            }
            continue :blk 200;
        },
        174 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[8] +%= rt.r[4];
            rt.cpuSub(null, rt.r[8], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 199;
            }
            continue :blk 202;
        },
        175 => {
            abi.fetches(3);
            continue :blk 114;
        },
        176 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08006140);
            abi.setRegNz(&rt.r[1], rt.r[6] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(0x08006144);
            abi.setRegNz(&rt.r[0], rt.r[5] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            if (!sound.playSfxCall(0x64, 0x0800612D)) return;
            continue :blk 114;
        },
        177 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08006170);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x28);
            continue :blk 92;
        },
        178 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 204;
            }
            continue :blk 203;
        },
        179 => {
            abi.fetches(4);
            rt.r[2] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[2], true);
            continue :blk 180;
        },
        180 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 156;
            }
            continue :blk 135;
        },
        181 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            continue :blk 126;
        },
        182 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x13, true);
            continue :blk 126;
        },
        183 => {
            abi.fetches(3);
            continue :blk 162;
        },
        184 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x7);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 206;
            }
            continue :blk 205;
        },
        185 => {
            abi.fetches(3);
            continue :blk 162;
        },
        186 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08006913)) return;
            continue :blk 207;
        },
        187 => {
            abi.fetches(3);
            continue :blk 208;
        },
        188 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08006998);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080069C0 => continue :blk 209,
                0x0800700E => continue :blk 208,
                0x08006B98 => continue :blk 210,
                0x08006C74 => continue :blk 211,
                0x08006D04 => continue :blk 212,
                0x08006E98 => continue :blk 213,
                0x08006F36 => continue :blk 214,
                0x08006FE0 => continue :blk 215,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        189 => {
            abi.fetches(3);
            continue :blk 192;
        },
        190 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 191;
        },
        191 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0800673D)) return;
            continue :blk 216;
        },
        192 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080067EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 116;
        },
        193 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 194;
        },
        194 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006821)) return;
            continue :blk 217;
        },
        195 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08006590);
            rt.r[6] = rt.r[9];
            continue :blk 218;
        },
        196 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(0x08006594);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(0x08006598);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(menuReleaseSlotHandleAbi, 0x08006507)) return;
            continue :blk 219;
        },
        197 => {
            abi.fetches(4);
            if (!abi.call(system.menuSetDisplayBit8AndPalAbi, 0x0800653D)) return;
            continue :blk 220;
        },
        198 => {
            abi.fetches(3);
            continue :blk 221;
        },
        199 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 223;
            }
            continue :blk 222;
        },
        200 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.write32(rt.r[4] +% 0x14, rt.r[0]);
            continue :blk 201;
        },
        201 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0xC, rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 199;
            }
            continue :blk 221;
        },
        202 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x36, true);
            if (!rt.CPU_Z) {
                continue :blk 225;
            }
            continue :blk 224;
        },
        203 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08006188);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0800618C);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            continue :blk 226;
        },
        204 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 227;
        },
        205 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            continue :blk 228;
        },
        206 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 228;
        },
        207 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x7);
            rt.r[2] = rt.sext8(abi.read8(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 230;
            }
            continue :blk 229;
        },
        208 => {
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
        209 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x080069F4);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 232;
            }
            continue :blk 231;
        },
        210 => {
            abi.fetches(20);
            rt.r[3] = abi.read32(0x08006BEC);
            rt.r[5] = abi.read32(0x08006BF0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 234;
            }
            continue :blk 233;
        },
        211 => {
            abi.fetches(21);
            rt.r[3] = abi.read32(0x08006CCC);
            rt.r[0] = abi.read32(0x08006CD0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[2] = abi.read32(0x08006CD0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 236;
            }
            continue :blk 235;
        },
        212 => {
            abi.fetches(22);
            rt.r[3] = abi.read32(0x08006D78);
            rt.r[5] = abi.read32(0x08006D7C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 238;
            }
            continue :blk 237;
        },
        213 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08006EE8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 240;
            }
            continue :blk 239;
        },
        214 => {
            abi.fetches(23);
            rt.r[5] = abi.read32(0x08006FD8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08006FDC);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 242;
            }
            continue :blk 241;
        },
        215 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(0x08007020);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0xC);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 208;
            }
            continue :blk 243;
        },
        216 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006749)) return;
            continue :blk 244;
        },
        217 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x0800682D)) return;
            continue :blk 245;
        },
        218 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 218;
            }
            continue :blk 196;
        },
        219 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write32(rt.r[1] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x41);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0800659C);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 148;
        },
        220 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 247;
            }
            continue :blk 246;
        },
        221 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            continue :blk 199;
        },
        222 => {
            abi.fetches(4);
            rt.r[4] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[4], true);
            continue :blk 223;
        },
        223 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 125;
            }
            continue :blk 248;
        },
        224 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 225;
            }
            continue :blk 249;
        },
        225 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x37, true);
            if (!rt.CPU_Z) {
                continue :blk 251;
            }
            continue :blk 250;
        },
        226 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x3C);
            continue :blk 92;
        },
        227 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080061BC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            continue :blk 226;
        },
        228 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(menuVersusIndirectBranchBAbi, 0x080068CD)) return;
            continue :blk 252;
        },
        229 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            continue :blk 253;
        },
        230 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 253;
        },
        231 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 255;
            }
            continue :blk 254;
        },
        232 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 257;
            }
            continue :blk 256;
        },
        233 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 259;
            }
            continue :blk 258;
        },
        234 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 261;
            }
            continue :blk 260;
        },
        235 => {
            abi.fetches(3);
            continue :blk 208;
        },
        236 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 263;
            }
            continue :blk 262;
        },
        237 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            continue :blk 238;
        },
        238 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 265;
            }
            continue :blk 264;
        },
        239 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[7] = abi.read32(0x08006EEC);
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[7], true);
            continue :blk 266;
        },
        240 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.r[4] = abi.read32(0x08006FD4);
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            continue :blk 267;
        },
        241 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            continue :blk 242;
        },
        242 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08006FD8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 268;
        },
        243 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x71);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08007024);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 269;
        },
        244 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006753)) return;
            continue :blk 270;
        },
        245 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006837)) return;
            continue :blk 271;
        },
        246 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 273;
            }
            continue :blk 272;
        },
        247 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 275;
            }
            continue :blk 274;
        },
        248 => {
            abi.fetches(3);
            continue :blk 83;
        },
        249 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[3]));
            continue :blk 225;
        },
        250 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 251;
            }
            continue :blk 276;
        },
        251 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x32);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 199;
        },
        252 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x080068F4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            if (!abi.call(menuVersusIndirectStepAbi, 0x080068DF)) return;
            continue :blk 277;
        },
        253 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(menuVersusIndirectBranchBAbi, 0x08006937)) return;
            continue :blk 278;
        },
        254 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x6, true);
            continue :blk 255;
        },
        255 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080069F8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x080069E9)) return;
            continue :blk 279;
        },
        256 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x5, true);
            continue :blk 257;
        },
        257 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08006A9C);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 281;
            }
            continue :blk 280;
        },
        258 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006BF4);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 282;
        },
        259 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x40);
            rt.r[1] = abi.read32(0x08006C14);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 283;
        },
        260 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006C44);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 284;
        },
        261 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x41);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08006C6C);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 285;
        },
        262 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006CD4);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 286;
        },
        263 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x41);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08006CFC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 287;
        },
        264 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(0x08006D7C);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 289;
            }
            continue :blk 288;
        },
        265 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08006E3C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 291;
            }
            continue :blk 290;
        },
        266 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006EC1)) return;
            continue :blk 292;
        },
        267 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 294;
            }
            continue :blk 293;
        },
        268 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006F7B)) return;
            continue :blk 295;
        },
        269 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 269;
            }
            continue :blk 296;
        },
        270 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 298;
            }
            continue :blk 297;
        },
        271 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 300;
            }
            continue :blk 299;
        },
        272 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2C);
            abi.write16(rt.r[3] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            continue :blk 301;
        },
        273 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 303;
            }
            continue :blk 302;
        },
        274 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 305;
            }
            continue :blk 304;
        },
        275 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 307;
            }
            continue :blk 306;
        },
        276 => {
            abi.fetches(4);
            rt.r[3] = rt.r[10];
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[3]));
            continue :blk 251;
        },
        277 => {
            abi.fetches(4);
            if (!abi.call(menuVersusBoundsCheckAbi, 0x080068E3)) return;
            continue :blk 308;
        },
        278 => {
            abi.fetches(4);
            if (!abi.call(menuSetupVersusTailStateAbi, 0x0800693B)) return;
            continue :blk 309;
        },
        279 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 311;
            }
            continue :blk 310;
        },
        280 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x33);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            continue :blk 208;
        },
        281 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[0] = abi.read32(0x08006AC8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 313;
            }
            continue :blk 312;
        },
        282 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006BD5)) return;
            continue :blk 314;
        },
        283 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 316;
            }
            continue :blk 315;
        },
        284 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006C2B)) return;
            continue :blk 317;
        },
        285 => {
            abi.fetches(5);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[4], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 319;
            }
            continue :blk 318;
        },
        286 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006CB5)) return;
            continue :blk 320;
        },
        287 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 322;
            }
            continue :blk 321;
        },
        288 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 324;
            }
            continue :blk 323;
        },
        289 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(menuVersusSlotQueryAbi, 0x08006D93)) return;
            continue :blk 325;
        },
        290 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[4] = abi.read32(0x08006E40);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[4], true);
            continue :blk 326;
        },
        291 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[4] = abi.read32(0x08006E90);
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            continue :blk 327;
        },
        292 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 329;
            }
            continue :blk 328;
        },
        293 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x41);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 294;
            }
            continue :blk 330;
        },
        294 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 332;
            }
            continue :blk 331;
        },
        295 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006F85)) return;
            continue :blk 333;
        },
        296 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08007020);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 334;
        },
        297 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 298;
        },
        298 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006765)) return;
            continue :blk 335;
        },
        299 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 300;
        },
        300 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006849)) return;
            continue :blk 336;
        },
        301 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 273;
        },
        302 => {
            abi.fetches(15);
            rt.r[0] = abi.read16(rt.r[2] +% 0x26);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 337;
        },
        303 => {
            abi.fetches(4);
            if (!abi.call(system.menuEnqueueUiTilesetDmaAbi, 0x0800664D)) return;
            continue :blk 83;
        },
        304 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x6, true);
            continue :blk 305;
        },
        305 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x080065E8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[3] +% 0x2A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 303;
            }
            continue :blk 338;
        },
        306 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x5, true);
            continue :blk 307;
        },
        307 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08006664);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 340;
            }
            continue :blk 339;
        },
        308 => {
            abi.fetches(4);
            if (!abi.call(system.menuUploadFactionUiPalettesAbi, 0x080068E7)) return;
            continue :blk 341;
        },
        309 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08006990);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.r[0] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 162;
            }
            continue :blk 342;
        },
        310 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x080069F4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 334;
        },
        311 => {
            abi.fetches(14);
            rt.r[3] = abi.read32(0x08006A24);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[0] = abi.read32(0x08006A28);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 344;
            }
            continue :blk 343;
        },
        312 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 346;
            }
            continue :blk 345;
        },
        313 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 348;
            }
            continue :blk 347;
        },
        314 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 350;
            }
            continue :blk 349;
        },
        315 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 316;
        },
        316 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 283;
            }
            continue :blk 351;
        },
        317 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 353;
            }
            continue :blk 352;
        },
        318 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 319;
        },
        319 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 285;
            }
            continue :blk 354;
        },
        320 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 356;
            }
            continue :blk 355;
        },
        321 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 322;
        },
        322 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 287;
            }
            continue :blk 357;
        },
        323 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x6, true);
            continue :blk 324;
        },
        324 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08006D80);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            if (!abi.call(menuVersusIndirectBranchAAbi, 0x08006D73)) return;
            continue :blk 358;
        },
        325 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x08006D97)) return;
            continue :blk 359;
        },
        326 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006E15)) return;
            continue :blk 360;
        },
        327 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 362;
            }
            continue :blk 361;
        },
        328 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 329;
        },
        329 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 364;
            }
            continue :blk 363;
        },
        330 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            continue :blk 294;
        },
        331 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 332;
        },
        332 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 267;
            }
            continue :blk 214;
        },
        333 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006F8F)) return;
            continue :blk 365;
        },
        334 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x33);
            continue :blk 366;
        },
        335 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x0800676F)) return;
            continue :blk 367;
        },
        336 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006853)) return;
            continue :blk 368;
        },
        337 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 303;
        },
        338 => {
            abi.fetches(15);
            rt.r[0] = abi.read16(rt.r[3] +% 0x26);
            abi.write16(rt.r[3] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 337;
        },
        339 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x3F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            continue :blk 340;
        },
        340 => {
            abi.fetches(10);
            abi.write16(rt.r[3] +% 0x24, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(0x08006668);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 303;
            }
            continue :blk 369;
        },
        341 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            continue :blk 162;
        },
        342 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08006994);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], 0x31);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[6] = rt.r[9];
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 370;
        },
        343 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 372;
            }
            continue :blk 371;
        },
        344 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 374;
            }
            continue :blk 373;
        },
        345 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 346;
        },
        346 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006AC5)) return;
            continue :blk 375;
        },
        347 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 377;
            }
            continue :blk 376;
        },
        348 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08006B8C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[4] = abi.read32(0x08006B90);
            abi.setRegNz(&rt.r[2], 0x10);
            rt.r[1] = abi.read32(0x08006B94);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 378;
        },
        349 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 350;
        },
        350 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 282;
            }
            continue :blk 379;
        },
        351 => {
            abi.fetches(3);
            continue :blk 354;
        },
        352 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 353;
        },
        353 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 284;
            }
            continue :blk 380;
        },
        354 => {
            abi.fetches(5);
            rt.r[5] = abi.read32(0x08006C70);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            continue :blk 268;
        },
        355 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 356;
        },
        356 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 286;
            }
            continue :blk 381;
        },
        357 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(0x08006D00);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 268;
        },
        358 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x08006D77)) return;
            continue :blk 382;
        },
        359 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 265;
            }
            continue :blk 383;
        },
        360 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 385;
            }
            continue :blk 384;
        },
        361 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x41);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 362;
            }
            continue :blk 386;
        },
        362 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 388;
            }
            continue :blk 387;
        },
        363 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 364;
        },
        364 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 266;
            }
            continue :blk 389;
        },
        365 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 391;
            }
            continue :blk 390;
        },
        366 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 208;
        },
        367 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006781)) return;
            continue :blk 392;
        },
        368 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006865)) return;
            continue :blk 393;
        },
        369 => {
            abi.fetches(14);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2C);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            continue :blk 337;
        },
        370 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 395;
            }
            continue :blk 394;
        },
        371 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 372;
        },
        372 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006A23)) return;
            continue :blk 396;
        },
        373 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 398;
            }
            continue :blk 397;
        },
        374 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08006A6C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[4] = abi.read32(0x08006A70);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 399;
        },
        375 => {
            abi.fetches(3);
            continue :blk 348;
        },
        376 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 377;
        },
        377 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006AE3)) return;
            continue :blk 348;
        },
        378 => {
            abi.fetches(5);
            rt.r[5] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[5], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 401;
            }
            continue :blk 400;
        },
        379 => {
            abi.fetches(3);
            continue :blk 354;
        },
        380 => {
            abi.fetches(3);
            continue :blk 354;
        },
        381 => {
            abi.fetches(3);
            continue :blk 357;
        },
        382 => {
            abi.fetches(3);
            continue :blk 359;
        },
        383 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08006DC8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 403;
            }
            continue :blk 402;
        },
        384 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 385;
        },
        385 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 405;
            }
            continue :blk 404;
        },
        386 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            continue :blk 362;
        },
        387 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 388;
        },
        388 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 327;
            }
            continue :blk 406;
        },
        389 => {
            abi.fetches(3);
            continue :blk 214;
        },
        390 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 391;
        },
        391 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006FA3)) return;
            continue :blk 407;
        },
        392 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x10, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 409;
            }
            continue :blk 408;
        },
        393 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 116;
            }
            continue :blk 410;
        },
        394 => {
            abi.fetches(4);
            rt.r[4] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[4], true);
            continue :blk 395;
        },
        395 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 370;
            }
            continue :blk 162;
        },
        396 => {
            abi.fetches(3);
            continue :blk 374;
        },
        397 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 398;
        },
        398 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006A43)) return;
            continue :blk 374;
        },
        399 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006A55)) return;
            continue :blk 411;
        },
        400 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 401;
        },
        401 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 378;
            }
            continue :blk 412;
        },
        402 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006DCC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 413;
        },
        403 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x40);
            rt.r[1] = abi.read32(0x08006DEC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 414;
        },
        404 => {
            abi.fetches(4);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 405;
        },
        405 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 326;
            }
            continue :blk 415;
        },
        406 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08006E94);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 268;
        },
        407 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006FAD)) return;
            continue :blk 416;
        },
        408 => {
            abi.fetches(3);
            continue :blk 116;
        },
        409 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x080067B0);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 417;
        },
        410 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x080068A4);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 418;
        },
        411 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 420;
            }
            continue :blk 419;
        },
        412 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(0x08006B8C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(0x08006B8C);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x33, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006B31)) return;
            continue :blk 421;
        },
        413 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006DB3)) return;
            continue :blk 422;
        },
        414 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 424;
            }
            continue :blk 423;
        },
        415 => {
            abi.fetches(3);
            continue :blk 406;
        },
        416 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006FB7)) return;
            continue :blk 425;
        },
        417 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 417;
            }
            continue :blk 426;
        },
        418 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 418;
            }
            continue :blk 427;
        },
        419 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 420;
        },
        420 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 399;
            }
            continue :blk 428;
        },
        421 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 430;
            }
            continue :blk 429;
        },
        422 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 432;
            }
            continue :blk 431;
        },
        423 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 424;
        },
        424 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 414;
            }
            continue :blk 433;
        },
        425 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 435;
            }
            continue :blk 434;
        },
        426 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080067AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[2]));
            continue :blk 116;
        },
        427 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080068A0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 116;
        },
        428 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006A74);
            continue :blk 412;
        },
        429 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 430;
        },
        430 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006B43)) return;
            continue :blk 436;
        },
        431 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 432;
        },
        432 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 413;
            }
            continue :blk 437;
        },
        433 => {
            abi.fetches(3);
            continue :blk 406;
        },
        434 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 435;
        },
        435 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006FD1)) return;
            continue :blk 438;
        },
        436 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 440;
            }
            continue :blk 439;
        },
        437 => {
            abi.fetches(3);
            continue :blk 406;
        },
        438 => {
            abi.fetches(3);
            continue :blk 208;
        },
        439 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 440;
        },
        440 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006B57)) return;
            continue :blk 441;
        },
        441 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 443;
            }
            continue :blk 442;
        },
        442 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 443;
        },
        443 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006B69)) return;
            continue :blk 444;
        },
        444 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 446;
            }
            continue :blk 445;
        },
        445 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 446;
        },
        446 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006B83)) return;
            continue :blk 447;
        },
        447 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08006B8C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2A);
            continue :blk 366;
        },
        else => unreachable,
    }
}

pub fn menuSetupVersusScreenBAbi() callconv(.c) void {
    if (!abi.enter(0x08006300)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            abi.write32(rt.r[4] +% 0x10, rt.r[0]);
            rt.r[1] = abi.read32(0x08006384);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[9], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[3] = abi.read32(0x08006388);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[3] = abi.read32(0x0800638C);
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(0x08006384);
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x37);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            rt.r[1] = abi.read32(0x08006384);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x7);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[2] +%= rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[1] = abi.read16(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.write32(rt.r[4] +% 0x14, rt.r[7]);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x36, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read32(0x080063D0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x38, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        6 => {
            abi.fetches(4);
            rt.r[2] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[2], true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            continue :blk 11;
        },
        9 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x080063D0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x36, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x13, true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        12 => {
            abi.fetches(3);
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x37, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08006668);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x46, true);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3C, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        16 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[2], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.r[3] = rt.r[9];
            rt.cpuSub(null, rt.r[3], 0x0, true);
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
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800666C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080066C8 => continue :blk 24,
                0x0800688A => continue :blk 23,
                0x080066E4 => continue :blk 25,
                0x08006710 => continue :blk 26,
                0x080067B4 => continue :blk 27,
                0x080067F4 => continue :blk 28,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        19 => {
            abi.fetches(3);
            continue :blk 29;
        },
        20 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x41, true);
            if (!rt.CPU_Z) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        21 => {
            abi.fetches(3);
            continue :blk 14;
        },
        22 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08006428);
            rt.r[6] = rt.r[9];
            continue :blk 32;
        },
        23 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x080068A0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        24 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080066E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x6A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x080066E9)) return;
            continue :blk 37;
        },
        26 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080067AC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[7], rt.r[7], 0x40, true);
            rt.cpuSub(null, rt.r[7], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        27 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x080067B9)) return;
            continue :blk 40;
        },
        28 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080068A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[7], rt.r[7], 0x40, true);
            rt.cpuSub(null, rt.r[7], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        29 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x65);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        30 => {
            abi.fetches(3);
            continue :blk 45;
        },
        31 => {
            abi.fetches(3);
            continue :blk 14;
        },
        32 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800642C);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = rt.sext16(abi.read16(rt.r[4] +% rt.r[0]));
            rt.r[0] = abi.read32(rt.r[4] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.cpuSub(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 47;
            }
            continue :blk 46;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        34 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        35 => {
            abi.fetches(3);
            continue :blk 23;
        },
        36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(crt.setMainLoopMode, 0x080066DF)) return;
            continue :blk 52;
        },
        37 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08006708);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x30);
            rt.r[1] = abi.read32(0x0800670C);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 53;
        },
        38 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x10);
            continue :blk 39;
        },
        39 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0800672B)) return;
            continue :blk 54;
        },
        40 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080067EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x30);
            rt.r[1] = abi.read32(0x080067F0);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 55;
        },
        41 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x10);
            continue :blk 42;
        },
        42 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0800680F)) return;
            continue :blk 56;
        },
        43 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x66);
            continue :blk 44;
        },
        44 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(sound.playSignedSfxAbi, 0x080064DB)) return;
            continue :blk 57;
        },
        45 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080065A0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x9F, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 59;
            }
            continue :blk 58;
        },
        46 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0x14);
            rt.r[0] = abi.read32(0x08006430);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 2));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            abi.write32(rt.r[4] +% 0x14, rt.r[1]);
            rt.r[0] = abi.read32(0x08006434);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 61;
            }
            continue :blk 60;
        },
        47 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 63;
            }
            continue :blk 62;
        },
        48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if (rt.CPU_Z) {
                continue :blk 65;
            }
            continue :blk 64;
        },
        49 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x66, true);
            if (rt.CPU_Z) {
                continue :blk 67;
            }
            continue :blk 66;
        },
        50 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 51;
        },
        51 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08006990);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 69;
            }
            continue :blk 68;
        },
        52 => {
            abi.fetches(3);
            continue :blk 23;
        },
        53 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 53;
            }
            continue :blk 70;
        },
        54 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 72;
            }
            continue :blk 71;
        },
        55 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 55;
            }
            continue :blk 73;
        },
        56 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 75;
            }
            continue :blk 74;
        },
        57 => {
            abi.fetches(5);
            rt.r[5] = rt.r[9];
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 77;
            }
            continue :blk 76;
        },
        58 => {
            abi.fetches(3);
            continue :blk 14;
        },
        59 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0xA0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[6] = abi.read32(0x08006594);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x46);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(system.menuCursorFlagsClearAbi, 0x08006539)) return;
            continue :blk 78;
        },
        60 => {
            abi.fetches(3);
            abi.write32(rt.r[4] +% 0x14, rt.r[0]);
            continue :blk 61;
        },
        61 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0xC, rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 80;
            }
            continue :blk 79;
        },
        62 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[1], 2));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.write32(rt.r[4] +% 0x14, rt.r[0]);
            rt.r[1] = abi.read32(0x08006470);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 82;
            }
            continue :blk 81;
        },
        63 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[8] +%= rt.r[4];
            rt.cpuSub(null, rt.r[8], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 80;
            }
            continue :blk 83;
        },
        64 => {
            abi.fetches(3);
            continue :blk 51;
        },
        65 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x7);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        66 => {
            abi.fetches(3);
            continue :blk 51;
        },
        67 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08006913)) return;
            continue :blk 86;
        },
        68 => {
            abi.fetches(3);
            continue :blk 87;
        },
        69 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08006998);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080069C0 => continue :blk 88,
                0x0800700E => continue :blk 87,
                0x08006B98 => continue :blk 89,
                0x08006C74 => continue :blk 90,
                0x08006D04 => continue :blk 91,
                0x08006E98 => continue :blk 92,
                0x08006F36 => continue :blk 93,
                0x08006FE0 => continue :blk 94,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        70 => {
            abi.fetches(3);
            continue :blk 73;
        },
        71 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 72;
        },
        72 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0800673D)) return;
            continue :blk 95;
        },
        73 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080067EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 23;
        },
        74 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 75;
        },
        75 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006821)) return;
            continue :blk 96;
        },
        76 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x2);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08006590);
            rt.r[6] = rt.r[9];
            continue :blk 97;
        },
        77 => {
            abi.fetches(10);
            rt.r[4] = abi.read32(0x08006594);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read32(0x08006598);
            rt.r[2] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(menuReleaseSlotHandleAbi, 0x08006507)) return;
            continue :blk 98;
        },
        78 => {
            abi.fetches(4);
            if (!abi.call(system.menuSetDisplayBit8AndPalAbi, 0x0800653D)) return;
            continue :blk 99;
        },
        79 => {
            abi.fetches(3);
            continue :blk 100;
        },
        80 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 102;
            }
            continue :blk 101;
        },
        81 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x90);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            abi.write32(rt.r[4] +% 0x14, rt.r[0]);
            continue :blk 82;
        },
        82 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0xC);
            rt.r[0] = abi.read32(rt.r[4] +% 0x14);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0xC, rt.r[1]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 8));
            abi.setRegNz(&rt.r[3], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[3]));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 80;
            }
            continue :blk 100;
        },
        83 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x36, true);
            if (!rt.CPU_Z) {
                continue :blk 104;
            }
            continue :blk 103;
        },
        84 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            continue :blk 105;
        },
        85 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 105;
        },
        86 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x7);
            rt.r[2] = rt.sext8(abi.read8(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 107;
            }
            continue :blk 106;
        },
        87 => {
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
        88 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x080069F4);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 109;
            }
            continue :blk 108;
        },
        89 => {
            abi.fetches(20);
            rt.r[3] = abi.read32(0x08006BEC);
            rt.r[5] = abi.read32(0x08006BF0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 111;
            }
            continue :blk 110;
        },
        90 => {
            abi.fetches(21);
            rt.r[3] = abi.read32(0x08006CCC);
            rt.r[0] = abi.read32(0x08006CD0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[2] = abi.read32(0x08006CD0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 113;
            }
            continue :blk 112;
        },
        91 => {
            abi.fetches(22);
            rt.r[3] = abi.read32(0x08006D78);
            rt.r[5] = abi.read32(0x08006D7C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 115;
            }
            continue :blk 114;
        },
        92 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08006EE8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 117;
            }
            continue :blk 116;
        },
        93 => {
            abi.fetches(23);
            rt.r[5] = abi.read32(0x08006FD8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08006FDC);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 119;
            }
            continue :blk 118;
        },
        94 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(0x08007020);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0xC);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 87;
            }
            continue :blk 120;
        },
        95 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006749)) return;
            continue :blk 121;
        },
        96 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x0800682D)) return;
            continue :blk 122;
        },
        97 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 97;
            }
            continue :blk 77;
        },
        98 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1E);
            abi.write32(rt.r[1] +% 0xC, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x41);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0800659C);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 45;
        },
        99 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x20);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 124;
            }
            continue :blk 123;
        },
        100 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[4] +% 0xC, rt.r[0]);
            continue :blk 80;
        },
        101 => {
            abi.fetches(4);
            rt.r[4] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[4], true);
            continue :blk 102;
        },
        102 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 125;
        },
        103 => {
            abi.fetches(10);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3A);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.cpuSub(null, rt.r[0], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 104;
            }
            continue :blk 126;
        },
        104 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x37, true);
            if (!rt.CPU_Z) {
                continue :blk 128;
            }
            continue :blk 127;
        },
        105 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(menuVersusIndirectBranchBAbi, 0x080068CD)) return;
            continue :blk 129;
        },
        106 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            continue :blk 130;
        },
        107 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 130;
        },
        108 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 132;
            }
            continue :blk 131;
        },
        109 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 134;
            }
            continue :blk 133;
        },
        110 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 136;
            }
            continue :blk 135;
        },
        111 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 138;
            }
            continue :blk 137;
        },
        112 => {
            abi.fetches(3);
            continue :blk 87;
        },
        113 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 140;
            }
            continue :blk 139;
        },
        114 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            continue :blk 115;
        },
        115 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 142;
            }
            continue :blk 141;
        },
        116 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[7] = abi.read32(0x08006EEC);
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[7], true);
            continue :blk 143;
        },
        117 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.r[4] = abi.read32(0x08006FD4);
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            continue :blk 144;
        },
        118 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            continue :blk 119;
        },
        119 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08006FD8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 145;
        },
        120 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x71);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08007024);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 146;
        },
        121 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006753)) return;
            continue :blk 147;
        },
        122 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006837)) return;
            continue :blk 148;
        },
        123 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 150;
            }
            continue :blk 149;
        },
        124 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 152;
            }
            continue :blk 151;
        },
        125 => {
            abi.fetches(3);
            continue :blk 14;
        },
        126 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[3]));
            continue :blk 104;
        },
        127 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[1] +% 0x3A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 128;
            }
            continue :blk 153;
        },
        128 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x32);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 80;
        },
        129 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x080068F4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            if (!abi.call(menuVersusIndirectStepAbi, 0x080068DF)) return;
            continue :blk 154;
        },
        130 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(menuVersusIndirectBranchBAbi, 0x08006937)) return;
            continue :blk 155;
        },
        131 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x6, true);
            continue :blk 132;
        },
        132 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080069F8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x080069E9)) return;
            continue :blk 156;
        },
        133 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x5, true);
            continue :blk 134;
        },
        134 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08006A9C);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 158;
            }
            continue :blk 157;
        },
        135 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006BF4);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 159;
        },
        136 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x40);
            rt.r[1] = abi.read32(0x08006C14);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 160;
        },
        137 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006C44);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 161;
        },
        138 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x41);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08006C6C);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 162;
        },
        139 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006CD4);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 163;
        },
        140 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x41);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08006CFC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 164;
        },
        141 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(0x08006D7C);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 166;
            }
            continue :blk 165;
        },
        142 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08006E3C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 168;
            }
            continue :blk 167;
        },
        143 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006EC1)) return;
            continue :blk 169;
        },
        144 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 171;
            }
            continue :blk 170;
        },
        145 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006F7B)) return;
            continue :blk 172;
        },
        146 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 146;
            }
            continue :blk 173;
        },
        147 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 175;
            }
            continue :blk 174;
        },
        148 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 177;
            }
            continue :blk 176;
        },
        149 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[3] +% 0x2C);
            abi.write16(rt.r[3] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            continue :blk 178;
        },
        150 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 180;
            }
            continue :blk 179;
        },
        151 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 182;
            }
            continue :blk 181;
        },
        152 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 184;
            }
            continue :blk 183;
        },
        153 => {
            abi.fetches(4);
            rt.r[3] = rt.r[10];
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[3]));
            continue :blk 128;
        },
        154 => {
            abi.fetches(4);
            if (!abi.call(menuVersusBoundsCheckAbi, 0x080068E3)) return;
            continue :blk 185;
        },
        155 => {
            abi.fetches(4);
            if (!abi.call(menuSetupVersusTailStateAbi, 0x0800693B)) return;
            continue :blk 186;
        },
        156 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 188;
            }
            continue :blk 187;
        },
        157 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x33);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            continue :blk 87;
        },
        158 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[0] = abi.read32(0x08006AC8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 190;
            }
            continue :blk 189;
        },
        159 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006BD5)) return;
            continue :blk 191;
        },
        160 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 193;
            }
            continue :blk 192;
        },
        161 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006C2B)) return;
            continue :blk 194;
        },
        162 => {
            abi.fetches(5);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[4], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 196;
            }
            continue :blk 195;
        },
        163 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006CB5)) return;
            continue :blk 197;
        },
        164 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 199;
            }
            continue :blk 198;
        },
        165 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 201;
            }
            continue :blk 200;
        },
        166 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(menuVersusSlotQueryAbi, 0x08006D93)) return;
            continue :blk 202;
        },
        167 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[4] = abi.read32(0x08006E40);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[4], true);
            continue :blk 203;
        },
        168 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[4] = abi.read32(0x08006E90);
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            continue :blk 204;
        },
        169 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 206;
            }
            continue :blk 205;
        },
        170 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x41);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 171;
            }
            continue :blk 207;
        },
        171 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 209;
            }
            continue :blk 208;
        },
        172 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006F85)) return;
            continue :blk 210;
        },
        173 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08007020);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 211;
        },
        174 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 175;
        },
        175 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006765)) return;
            continue :blk 212;
        },
        176 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 177;
        },
        177 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006849)) return;
            continue :blk 213;
        },
        178 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 150;
        },
        179 => {
            abi.fetches(15);
            rt.r[0] = abi.read16(rt.r[2] +% 0x26);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 214;
        },
        180 => {
            abi.fetches(4);
            if (!abi.call(system.menuEnqueueUiTilesetDmaAbi, 0x0800664D)) return;
            continue :blk 14;
        },
        181 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x6, true);
            continue :blk 182;
        },
        182 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x080065E8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[3] +% 0x2A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 180;
            }
            continue :blk 215;
        },
        183 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x5, true);
            continue :blk 184;
        },
        184 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x08006664);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 217;
            }
            continue :blk 216;
        },
        185 => {
            abi.fetches(4);
            if (!abi.call(system.menuUploadFactionUiPalettesAbi, 0x080068E7)) return;
            continue :blk 218;
        },
        186 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08006990);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.r[0] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 51;
            }
            continue :blk 219;
        },
        187 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x080069F4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 211;
        },
        188 => {
            abi.fetches(14);
            rt.r[3] = abi.read32(0x08006A24);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[0] = abi.read32(0x08006A28);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 221;
            }
            continue :blk 220;
        },
        189 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 223;
            }
            continue :blk 222;
        },
        190 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 225;
            }
            continue :blk 224;
        },
        191 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 227;
            }
            continue :blk 226;
        },
        192 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 193;
        },
        193 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 160;
            }
            continue :blk 228;
        },
        194 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 230;
            }
            continue :blk 229;
        },
        195 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 196;
        },
        196 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 162;
            }
            continue :blk 231;
        },
        197 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 233;
            }
            continue :blk 232;
        },
        198 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 199;
        },
        199 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 164;
            }
            continue :blk 234;
        },
        200 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x6, true);
            continue :blk 201;
        },
        201 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08006D80);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            if (!abi.call(menuVersusIndirectBranchAAbi, 0x08006D73)) return;
            continue :blk 235;
        },
        202 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x08006D97)) return;
            continue :blk 236;
        },
        203 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006E15)) return;
            continue :blk 237;
        },
        204 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 239;
            }
            continue :blk 238;
        },
        205 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 206;
        },
        206 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 241;
            }
            continue :blk 240;
        },
        207 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            continue :blk 171;
        },
        208 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 209;
        },
        209 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 144;
            }
            continue :blk 93;
        },
        210 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006F8F)) return;
            continue :blk 242;
        },
        211 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x33);
            continue :blk 243;
        },
        212 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x0800676F)) return;
            continue :blk 244;
        },
        213 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006853)) return;
            continue :blk 245;
        },
        214 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 180;
        },
        215 => {
            abi.fetches(15);
            rt.r[0] = abi.read16(rt.r[3] +% 0x26);
            abi.write16(rt.r[3] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 214;
        },
        216 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x3F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 6);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            continue :blk 217;
        },
        217 => {
            abi.fetches(10);
            abi.write16(rt.r[3] +% 0x24, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(0x08006668);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 180;
            }
            continue :blk 246;
        },
        218 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            continue :blk 51;
        },
        219 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08006994);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], 0x31);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[6] = rt.r[9];
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 247;
        },
        220 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 249;
            }
            continue :blk 248;
        },
        221 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 251;
            }
            continue :blk 250;
        },
        222 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 223;
        },
        223 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006AC5)) return;
            continue :blk 252;
        },
        224 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 254;
            }
            continue :blk 253;
        },
        225 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08006B8C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[4] = abi.read32(0x08006B90);
            abi.setRegNz(&rt.r[2], 0x10);
            rt.r[1] = abi.read32(0x08006B94);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 255;
        },
        226 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 227;
        },
        227 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 159;
            }
            continue :blk 256;
        },
        228 => {
            abi.fetches(3);
            continue :blk 231;
        },
        229 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 230;
        },
        230 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 161;
            }
            continue :blk 257;
        },
        231 => {
            abi.fetches(5);
            rt.r[5] = abi.read32(0x08006C70);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            continue :blk 145;
        },
        232 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 233;
        },
        233 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 163;
            }
            continue :blk 258;
        },
        234 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(0x08006D00);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 145;
        },
        235 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x08006D77)) return;
            continue :blk 259;
        },
        236 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 142;
            }
            continue :blk 260;
        },
        237 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 262;
            }
            continue :blk 261;
        },
        238 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x41);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 239;
            }
            continue :blk 263;
        },
        239 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 265;
            }
            continue :blk 264;
        },
        240 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 241;
        },
        241 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 143;
            }
            continue :blk 266;
        },
        242 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 268;
            }
            continue :blk 267;
        },
        243 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 87;
        },
        244 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006781)) return;
            continue :blk 269;
        },
        245 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006865)) return;
            continue :blk 270;
        },
        246 => {
            abi.fetches(14);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2C);
            abi.write16(rt.r[2] +% 0x2A, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x37, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x30, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            continue :blk 214;
        },
        247 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 272;
            }
            continue :blk 271;
        },
        248 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 249;
        },
        249 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006A23)) return;
            continue :blk 273;
        },
        250 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 275;
            }
            continue :blk 274;
        },
        251 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08006A6C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[4] = abi.read32(0x08006A70);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 276;
        },
        252 => {
            abi.fetches(3);
            continue :blk 225;
        },
        253 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 254;
        },
        254 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006AE3)) return;
            continue :blk 225;
        },
        255 => {
            abi.fetches(5);
            rt.r[5] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[5], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 278;
            }
            continue :blk 277;
        },
        256 => {
            abi.fetches(3);
            continue :blk 231;
        },
        257 => {
            abi.fetches(3);
            continue :blk 231;
        },
        258 => {
            abi.fetches(3);
            continue :blk 234;
        },
        259 => {
            abi.fetches(3);
            continue :blk 236;
        },
        260 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08006DC8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 280;
            }
            continue :blk 279;
        },
        261 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 262;
        },
        262 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 282;
            }
            continue :blk 281;
        },
        263 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            continue :blk 239;
        },
        264 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 265;
        },
        265 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 204;
            }
            continue :blk 283;
        },
        266 => {
            abi.fetches(3);
            continue :blk 93;
        },
        267 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 268;
        },
        268 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006FA3)) return;
            continue :blk 284;
        },
        269 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x10, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 286;
            }
            continue :blk 285;
        },
        270 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 287;
        },
        271 => {
            abi.fetches(4);
            rt.r[4] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[4], true);
            continue :blk 272;
        },
        272 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 247;
            }
            continue :blk 51;
        },
        273 => {
            abi.fetches(3);
            continue :blk 251;
        },
        274 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 275;
        },
        275 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006A43)) return;
            continue :blk 251;
        },
        276 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006A55)) return;
            continue :blk 288;
        },
        277 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 278;
        },
        278 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 255;
            }
            continue :blk 289;
        },
        279 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006DCC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 290;
        },
        280 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x40);
            rt.r[1] = abi.read32(0x08006DEC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 291;
        },
        281 => {
            abi.fetches(4);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 282;
        },
        282 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 203;
            }
            continue :blk 292;
        },
        283 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08006E94);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 145;
        },
        284 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006FAD)) return;
            continue :blk 293;
        },
        285 => {
            abi.fetches(3);
            continue :blk 23;
        },
        286 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x080067B0);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 294;
        },
        287 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x080068A4);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 295;
        },
        288 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 297;
            }
            continue :blk 296;
        },
        289 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(0x08006B8C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(0x08006B8C);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x33, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006B31)) return;
            continue :blk 298;
        },
        290 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006DB3)) return;
            continue :blk 299;
        },
        291 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 301;
            }
            continue :blk 300;
        },
        292 => {
            abi.fetches(3);
            continue :blk 283;
        },
        293 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006FB7)) return;
            continue :blk 302;
        },
        294 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 294;
            }
            continue :blk 303;
        },
        295 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 295;
            }
            continue :blk 304;
        },
        296 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 297;
        },
        297 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 276;
            }
            continue :blk 305;
        },
        298 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 307;
            }
            continue :blk 306;
        },
        299 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 309;
            }
            continue :blk 308;
        },
        300 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 301;
        },
        301 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 291;
            }
            continue :blk 310;
        },
        302 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 312;
            }
            continue :blk 311;
        },
        303 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080067AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[2]));
            continue :blk 23;
        },
        304 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080068A0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 23;
        },
        305 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006A74);
            continue :blk 289;
        },
        306 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 307;
        },
        307 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006B43)) return;
            continue :blk 313;
        },
        308 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 309;
        },
        309 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 290;
            }
            continue :blk 314;
        },
        310 => {
            abi.fetches(3);
            continue :blk 283;
        },
        311 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 312;
        },
        312 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006FD1)) return;
            continue :blk 315;
        },
        313 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 317;
            }
            continue :blk 316;
        },
        314 => {
            abi.fetches(3);
            continue :blk 283;
        },
        315 => {
            abi.fetches(3);
            continue :blk 87;
        },
        316 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 317;
        },
        317 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006B57)) return;
            continue :blk 318;
        },
        318 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 320;
            }
            continue :blk 319;
        },
        319 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 320;
        },
        320 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006B69)) return;
            continue :blk 321;
        },
        321 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 323;
            }
            continue :blk 322;
        },
        322 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 323;
        },
        323 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006B83)) return;
            continue :blk 324;
        },
        324 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08006B8C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2A);
            continue :blk 243;
        },
        else => unreachable,
    }
}

pub fn menuSetupVersusScreenCAbi() callconv(.c) void {
    if (!abi.enter(0x08006564)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            rt.r[0] = abi.read16(rt.r[2] +% 0x26);
            abi.write16(rt.r[2] +% 0x24, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(system.menuEnqueueUiTilesetDmaAbi, 0x0800664D)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 3;
        },
        5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08006668);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x46, true);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0800666C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080066C8 => continue :blk 9,
                0x0800688A => continue :blk 8,
                0x080066E4 => continue :blk 10,
                0x08006710 => continue :blk 11,
                0x080067B4 => continue :blk 12,
                0x080067F4 => continue :blk 13,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        8 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(0x080068A0);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        9 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080066E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x50, true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x6A, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x080066E9)) return;
            continue :blk 18;
        },
        11 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080067AC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(&rt.r[7], rt.r[7], 0x40, true);
            rt.cpuSub(null, rt.r[7], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        12 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x080067B9)) return;
            continue :blk 21;
        },
        13 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080068A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuSub(&rt.r[7], rt.r[7], 0x40, true);
            rt.cpuSub(null, rt.r[7], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x65, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 25;
            }
            continue :blk 24;
        },
        15 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[2] +% 0xC);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        16 => {
            abi.fetches(3);
            continue :blk 8;
        },
        17 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(crt.setMainLoopMode, 0x080066DF)) return;
            continue :blk 28;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08006708);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x30);
            rt.r[1] = abi.read32(0x0800670C);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 29;
        },
        19 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x10);
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0800672B)) return;
            continue :blk 30;
        },
        21 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080067EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x3A, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x30);
            rt.r[1] = abi.read32(0x080067F0);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 31;
        },
        22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x10);
            continue :blk 23;
        },
        23 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x0800680F)) return;
            continue :blk 32;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x64, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x66, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        26 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            continue :blk 27;
        },
        27 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08006990);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        28 => {
            abi.fetches(3);
            continue :blk 8;
        },
        29 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 39;
        },
        30 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        31 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 42;
        },
        32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        33 => {
            abi.fetches(3);
            continue :blk 27;
        },
        34 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[3], 0x7);
            rt.r[3] = rt.sext8(abi.read8(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },
        35 => {
            abi.fetches(3);
            continue :blk 27;
        },
        36 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x65, 0x08006913)) return;
            continue :blk 47;
        },
        37 => {
            abi.fetches(3);
            continue :blk 48;
        },
        38 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08006998);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080069C0 => continue :blk 49,
                0x0800700E => continue :blk 48,
                0x08006B98 => continue :blk 50,
                0x08006C74 => continue :blk 51,
                0x08006D04 => continue :blk 52,
                0x08006E98 => continue :blk 53,
                0x08006F36 => continue :blk 54,
                0x08006FE0 => continue :blk 55,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        39 => {
            abi.fetches(3);
            continue :blk 42;
        },
        40 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 41;
        },
        41 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x0800673D)) return;
            continue :blk 56;
        },
        42 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080067EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 8;
        },
        43 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 44;
        },
        44 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006821)) return;
            continue :blk 57;
        },
        45 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            continue :blk 58;
        },
        46 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 58;
        },
        47 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x7);
            rt.r[2] = rt.sext8(abi.read8(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 60;
            }
            continue :blk 59;
        },
        48 => {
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
        49 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x080069F4);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 62;
            }
            continue :blk 61;
        },
        50 => {
            abi.fetches(20);
            rt.r[3] = abi.read32(0x08006BEC);
            rt.r[5] = abi.read32(0x08006BF0);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 64;
            }
            continue :blk 63;
        },
        51 => {
            abi.fetches(21);
            rt.r[3] = abi.read32(0x08006CCC);
            rt.r[0] = abi.read32(0x08006CD0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[2] = abi.read32(0x08006CD0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 66;
            }
            continue :blk 65;
        },
        52 => {
            abi.fetches(22);
            rt.r[3] = abi.read32(0x08006D78);
            rt.r[5] = abi.read32(0x08006D7C);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 68;
            }
            continue :blk 67;
        },
        53 => {
            abi.fetches(11);
            rt.r[2] = abi.read32(0x08006EE8);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 70;
            }
            continue :blk 69;
        },
        54 => {
            abi.fetches(23);
            rt.r[5] = abi.read32(0x08006FD8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08006FDC);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[7] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[7], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 72;
            }
            continue :blk 71;
        },
        55 => {
            abi.fetches(10);
            rt.r[3] = abi.read32(0x08007020);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0xC);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 73;
        },
        56 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006749)) return;
            continue :blk 74;
        },
        57 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x0800682D)) return;
            continue :blk 75;
        },
        58 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(menuVersusIndirectBranchBAbi, 0x080068CD)) return;
            continue :blk 76;
        },
        59 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            continue :blk 77;
        },
        60 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            continue :blk 77;
        },
        61 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 79;
            }
            continue :blk 78;
        },
        62 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x3, true);
            rt.cpuSub(null, rt.r[5], 0x7, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 81;
            }
            continue :blk 80;
        },
        63 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 83;
            }
            continue :blk 82;
        },
        64 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 85;
            }
            continue :blk 84;
        },
        65 => {
            abi.fetches(3);
            continue :blk 48;
        },
        66 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 87;
            }
            continue :blk 86;
        },
        67 => {
            abi.fetches(7);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            continue :blk 68;
        },
        68 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 89;
            }
            continue :blk 88;
        },
        69 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[7] = abi.read32(0x08006EEC);
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[7], true);
            continue :blk 90;
        },
        70 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[4]));
            rt.r[4] = abi.read32(0x08006FD4);
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            continue :blk 91;
        },
        71 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 1);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[2] +% 0xC, rt.r[0]);
            continue :blk 72;
        },
        72 => {
            abi.fetches(4);
            rt.r[2] = abi.read32(0x08006FD8);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 92;
        },
        73 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x71);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08007024);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 93;
        },
        74 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006753)) return;
            continue :blk 94;
        },
        75 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006837)) return;
            continue :blk 95;
        },
        76 => {
            abi.fetches(11);
            rt.r[4] = abi.read32(0x080068F4);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            if (!abi.call(menuVersusIndirectStepAbi, 0x080068DF)) return;
            continue :blk 96;
        },
        77 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[0] +% rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(menuVersusIndirectBranchBAbi, 0x08006937)) return;
            continue :blk 97;
        },
        78 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x6, true);
            continue :blk 79;
        },
        79 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x080069F8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x080069E9)) return;
            continue :blk 98;
        },
        80 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x5, true);
            continue :blk 81;
        },
        81 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08006A9C);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if (!rt.CPU_Z) {
                continue :blk 100;
            }
            continue :blk 99;
        },
        82 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006BF4);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 101;
        },
        83 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x40);
            rt.r[1] = abi.read32(0x08006C14);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 102;
        },
        84 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006C44);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 103;
        },
        85 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x41);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08006C6C);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 104;
        },
        86 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006CD4);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 105;
        },
        87 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x41);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x08006CFC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 106;
        },
        88 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(0x08006D7C);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 108;
            }
            continue :blk 107;
        },
        89 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08006E3C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 110;
            }
            continue :blk 109;
        },
        90 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006EC1)) return;
            continue :blk 111;
        },
        91 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 113;
            }
            continue :blk 112;
        },
        92 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x56, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006F7B)) return;
            continue :blk 114;
        },
        93 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 93;
            }
            continue :blk 115;
        },
        94 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 117;
            }
            continue :blk 116;
        },
        95 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 119;
            }
            continue :blk 118;
        },
        96 => {
            abi.fetches(4);
            if (!abi.call(menuVersusBoundsCheckAbi, 0x080068E3)) return;
            continue :blk 120;
        },
        97 => {
            abi.fetches(4);
            if (!abi.call(menuSetupVersusTailStateAbi, 0x0800693B)) return;
            continue :blk 121;
        },
        98 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 123;
            }
            continue :blk 122;
        },
        99 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x33);
            abi.write16(rt.r[3] +% 0x2, @truncate(rt.r[0]));
            continue :blk 48;
        },
        100 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2F, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[0] = abi.read32(0x08006AC8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 125;
            }
            continue :blk 124;
        },
        101 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006BD5)) return;
            continue :blk 126;
        },
        102 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 128;
            }
            continue :blk 127;
        },
        103 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006C2B)) return;
            continue :blk 129;
        },
        104 => {
            abi.fetches(5);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[4], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 131;
            }
            continue :blk 130;
        },
        105 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006CB5)) return;
            continue :blk 132;
        },
        106 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 134;
            }
            continue :blk 133;
        },
        107 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x4, true);
            rt.cpuSub(null, rt.r[5], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 136;
            }
            continue :blk 135;
        },
        108 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            if (!abi.call(menuVersusSlotQueryAbi, 0x08006D93)) return;
            continue :blk 137;
        },
        109 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.r[4] = abi.read32(0x08006E40);
            rt.r[8] = rt.r[4];
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[4], true);
            continue :blk 138;
        },
        110 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            rt.r[4] = abi.read32(0x08006E90);
            abi.setRegNz(&rt.r[6], 0x9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            continue :blk 139;
        },
        111 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 141;
            }
            continue :blk 140;
        },
        112 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x41);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 113;
            }
            continue :blk 142;
        },
        113 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 144;
            }
            continue :blk 143;
        },
        114 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006F85)) return;
            continue :blk 145;
        },
        115 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08007020);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 146;
        },
        116 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 117;
        },
        117 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006765)) return;
            continue :blk 147;
        },
        118 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 119;
        },
        119 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006849)) return;
            continue :blk 148;
        },
        120 => {
            abi.fetches(4);
            if (!abi.call(system.menuUploadFactionUiPalettesAbi, 0x080068E7)) return;
            continue :blk 149;
        },
        121 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08006990);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[3], 0x3A);
            rt.r[5] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            rt.r[0] = rt.r[9];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 150;
        },
        122 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(0x080069F4);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 146;
        },
        123 => {
            abi.fetches(14);
            rt.r[3] = abi.read32(0x08006A24);
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2E, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[4] = rt.sext8(abi.read8(rt.r[0] +% rt.r[4]));
            rt.r[0] = abi.read32(0x08006A28);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 152;
            }
            continue :blk 151;
        },
        124 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 154;
            }
            continue :blk 153;
        },
        125 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 156;
            }
            continue :blk 155;
        },
        126 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 158;
            }
            continue :blk 157;
        },
        127 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 128;
        },
        128 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 102;
            }
            continue :blk 159;
        },
        129 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 161;
            }
            continue :blk 160;
        },
        130 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 131;
        },
        131 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 104;
            }
            continue :blk 162;
        },
        132 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 164;
            }
            continue :blk 163;
        },
        133 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 134;
        },
        134 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 106;
            }
            continue :blk 165;
        },
        135 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[5], rt.r[0], 0x6, true);
            continue :blk 136;
        },
        136 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(0x08006D80);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 24));
            if (!abi.call(menuVersusIndirectBranchAAbi, 0x08006D73)) return;
            continue :blk 166;
        },
        137 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x08006D97)) return;
            continue :blk 167;
        },
        138 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006E15)) return;
            continue :blk 168;
        },
        139 => {
            abi.fetches(5);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[3], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 170;
            }
            continue :blk 169;
        },
        140 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 141;
        },
        141 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 172;
            }
            continue :blk 171;
        },
        142 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            continue :blk 113;
        },
        143 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 144;
        },
        144 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 91;
            }
            continue :blk 54;
        },
        145 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006F8F)) return;
            continue :blk 173;
        },
        146 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x33);
            continue :blk 174;
        },
        147 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x0800676F)) return;
            continue :blk 175;
        },
        148 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006853)) return;
            continue :blk 176;
        },
        149 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[0] +% 0xC, rt.r[1]);
            continue :blk 27;
        },
        150 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x08006994);
            abi.setRegNz(&rt.r[2], 0x1);
            abi.setRegNz(&rt.r[1], 0x31);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.r[6] = rt.r[9];
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 177;
        },
        151 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 179;
            }
            continue :blk 178;
        },
        152 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 181;
            }
            continue :blk 180;
        },
        153 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 154;
        },
        154 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006AC5)) return;
            continue :blk 182;
        },
        155 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 184;
            }
            continue :blk 183;
        },
        156 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x08006B8C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[4] = abi.read32(0x08006B90);
            abi.setRegNz(&rt.r[2], 0x10);
            rt.r[1] = abi.read32(0x08006B94);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 185;
        },
        157 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 158;
        },
        158 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 101;
            }
            continue :blk 186;
        },
        159 => {
            abi.fetches(3);
            continue :blk 162;
        },
        160 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 161;
        },
        161 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 103;
            }
            continue :blk 187;
        },
        162 => {
            abi.fetches(5);
            rt.r[5] = abi.read32(0x08006C70);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            continue :blk 92;
        },
        163 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 164;
        },
        164 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 105;
            }
            continue :blk 188;
        },
        165 => {
            abi.fetches(5);
            rt.r[4] = abi.read32(0x08006D00);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 92;
        },
        166 => {
            abi.fetches(4);
            if (!abi.call(menuReleaseSlotHandleAbi, 0x08006D77)) return;
            continue :blk 189;
        },
        167 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 89;
            }
            continue :blk 190;
        },
        168 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 192;
            }
            continue :blk 191;
        },
        169 => {
            abi.fetches(14);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x41);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x3F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 170;
            }
            continue :blk 193;
        },
        170 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 195;
            }
            continue :blk 194;
        },
        171 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 172;
        },
        172 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 90;
            }
            continue :blk 196;
        },
        173 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 198;
            }
            continue :blk 197;
        },
        174 => {
            abi.fetches(3);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 48;
        },
        175 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006781)) return;
            continue :blk 199;
        },
        176 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006865)) return;
            continue :blk 200;
        },
        177 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 202;
            }
            continue :blk 201;
        },
        178 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 179;
        },
        179 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006A23)) return;
            continue :blk 203;
        },
        180 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 205;
            }
            continue :blk 204;
        },
        181 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08006A6C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[4] = abi.read32(0x08006A70);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 206;
        },
        182 => {
            abi.fetches(3);
            continue :blk 156;
        },
        183 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 184;
        },
        184 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006AE3)) return;
            continue :blk 156;
        },
        185 => {
            abi.fetches(5);
            rt.r[5] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[5], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 208;
            }
            continue :blk 207;
        },
        186 => {
            abi.fetches(3);
            continue :blk 162;
        },
        187 => {
            abi.fetches(3);
            continue :blk 162;
        },
        188 => {
            abi.fetches(3);
            continue :blk 165;
        },
        189 => {
            abi.fetches(3);
            continue :blk 167;
        },
        190 => {
            abi.fetches(9);
            rt.r[5] = abi.read32(0x08006DC8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 210;
            }
            continue :blk 209;
        },
        191 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x41);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 192;
        },
        192 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[10], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 212;
            }
            continue :blk 211;
        },
        193 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write32(rt.r[2] +% 0x0, rt.r[1]);
            continue :blk 170;
        },
        194 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 195;
        },
        195 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 139;
            }
            continue :blk 213;
        },
        196 => {
            abi.fetches(3);
            continue :blk 54;
        },
        197 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 198;
        },
        198 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006FA3)) return;
            continue :blk 214;
        },
        199 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x10, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 216;
            }
            continue :blk 215;
        },
        200 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 217;
        },
        201 => {
            abi.fetches(4);
            rt.r[4] = rt.r[9];
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[4], true);
            continue :blk 202;
        },
        202 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 177;
            }
            continue :blk 27;
        },
        203 => {
            abi.fetches(3);
            continue :blk 181;
        },
        204 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 205;
        },
        205 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x64, 0x08006A43)) return;
            continue :blk 181;
        },
        206 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006A55)) return;
            continue :blk 218;
        },
        207 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 208;
        },
        208 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 185;
            }
            continue :blk 219;
        },
        209 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006DCC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 220;
        },
        210 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x40);
            rt.r[1] = abi.read32(0x08006DEC);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 221;
        },
        211 => {
            abi.fetches(4);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 212;
        },
        212 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 138;
            }
            continue :blk 222;
        },
        213 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08006E94);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 92;
        },
        214 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!math.divSigned32Call(0x08006FAD)) return;
            continue :blk 223;
        },
        215 => {
            abi.fetches(3);
            continue :blk 8;
        },
        216 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x080067B0);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 224;
        },
        217 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x32);
            rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
            rt.r[1] = abi.read32(0x080068A4);
            abi.setRegNz(&rt.r[6], 0x9);
            continue :blk 225;
        },
        218 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 227;
            }
            continue :blk 226;
        },
        219 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(0x08006B8C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x33, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[3] = abi.read32(0x08006B8C);
            rt.r[2] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x33, true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x1, true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 23));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x56, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006B31)) return;
            continue :blk 228;
        },
        220 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x4);
            if (!abi.call(map.render.mapMinimapIndirectCallAbi, 0x08006DB3)) return;
            continue :blk 229;
        },
        221 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 231;
            }
            continue :blk 230;
        },
        222 => {
            abi.fetches(3);
            continue :blk 213;
        },
        223 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006FB7)) return;
            continue :blk 232;
        },
        224 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 224;
            }
            continue :blk 233;
        },
        225 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 225;
            }
            continue :blk 234;
        },
        226 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 227;
        },
        227 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 206;
            }
            continue :blk 235;
        },
        228 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 237;
            }
            continue :blk 236;
        },
        229 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 239;
            }
            continue :blk 238;
        },
        230 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            continue :blk 231;
        },
        231 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 221;
            }
            continue :blk 240;
        },
        232 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 242;
            }
            continue :blk 241;
        },
        233 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080067AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[2]));
            continue :blk 8;
        },
        234 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080068A0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x64);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x7, @truncate(rt.r[0]));
            continue :blk 8;
        },
        235 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x08006A74);
            continue :blk 219;
        },
        236 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 237;
        },
        237 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006B43)) return;
            continue :blk 243;
        },
        238 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
            continue :blk 239;
        },
        239 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1C, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 220;
            }
            continue :blk 244;
        },
        240 => {
            abi.fetches(3);
            continue :blk 213;
        },
        241 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 242;
        },
        242 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006FD1)) return;
            continue :blk 245;
        },
        243 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 14));
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 247;
            }
            continue :blk 246;
        },
        244 => {
            abi.fetches(3);
            continue :blk 213;
        },
        245 => {
            abi.fetches(3);
            continue :blk 48;
        },
        246 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xFF, true);
            continue :blk 247;
        },
        247 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 8));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.sinDegCall(0x08006B57)) return;
            continue :blk 248;
        },
        248 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 250;
            }
            continue :blk 249;
        },
        249 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 250;
        },
        250 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 6));
            abi.setRegNz(&rt.r[0], 0x0);
            if (!math.cosDegCall(0x08006B69)) return;
            continue :blk 251;
        },
        251 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 253;
            }
            continue :blk 252;
        },
        252 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3F, true);
            continue :blk 253;
        },
        253 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 6));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!sprite_anim.stepSpriteAnimCall(0x08006B83)) return;
            continue :blk 254;
        },
        254 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(0x08006B8C);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2A);
            continue :blk 174;
        },
        else => unreachable,
    }
}

pub fn menuLookupTextAndModeAbi() callconv(.c) void {
    if (!abi.enter(0x080048F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x080048FF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x9);
            if (!abi.call(crt.setMainLoopMode, 0x08004905)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08004924);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[1] = abi.read32(0x08004928);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x0800491F)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x0800492C);
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuOpenOptionsDialogWrapAAbi() callconv(.c) void {
    if (!abi.enter(0x08005528)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            abi.pushLr();
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x08005540);
            rt.r[0] = abi.read32(0x08005544);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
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
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(ui.screens.uiWidgetDraw5ArgAbi, 0x08005559)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(menuOpenOptionsDialogAAbi, 0x0800555D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0800556C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuSpawnOptionsRootProcAbi() callconv(.c) void {
    if (!abi.enter(0x08005570)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x080055A4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(state.init.stateReadLinkFxPanelStateAbi, 0x08005595)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08005584);
            if (!abi.call(state.init.stateLookupTextResourceAbi, 0x08005581)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08005599)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080055A8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x080055A1)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuSpawnOptionsPanelProcAbi() callconv(.c) void {
    if (!abi.enter(0x080056F0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.cpuSub(null, rt.r[2], 0x2, true);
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
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08005718);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            if (!abi.call(state.init.stateReadLinkFxPanelStateAbi, 0x08005707)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x0800570B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0800571C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x08005713)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuSpawnSubmenuRootProcAbi() callconv(.c) void {
    if (!abi.enter(0x08005CE8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[1] = abi.read32(0x08005D08);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnRootAbi, 0x08005CFB)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.r[1] = abi.read32(0x08005D0C);
            continue :blk 1;
        },
        3 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08005D10);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6B, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuReleaseSubmenuProcAbi() callconv(.c) void {
    if (!abi.enter(0x08005D14)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08005D40);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x6B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(proc.procSlotReleaseAbi, 0x08005D31)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6B, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuSetupVersusTailStateAbi() callconv(.c) void {
    if (!abi.enter(0x08007028)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x08007050);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[1], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[4], 0x3A);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0xA);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x3C, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        else => unreachable,
    }
}

pub fn menuReleaseSlotHandleAbi() callconv(.c) void {
    if (!abi.enter(0x08007860)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x0800788C);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x6B, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[1] = rt.sext8(abi.read8(rt.r[2] +% rt.r[1]));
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
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(proc.procSlotReleaseAbi, 0x0800787D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6B, true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuTileWriteAndAttrAbi() callconv(.c) void {
    if (!abi.enter(0x08007AE8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x08007AF3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.terrain.setMapTerrainTile, 0x08007B03)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn menuResetTilesAndStatsAbi() callconv(.c) void {
    if (!abi.enter(0x08004668)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            if (!abi.call(system.menuDrawStatsDigitsPanelAbi, 0x08004671)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[4] = abi.read32(0x080046C0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x080046C4);
            abi.setRegNz(&rt.r[1], 0x11);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[1] = abi.read32(0x080046C8);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x9);
            abi.setRegNz(&rt.r[2], 0x2);
            abi.setRegNz(&rt.r[3], 0xB);
            if (!hw.fillTileRectCall(0x08004693)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(proc.bg2OffsetShadowSetAbi, 0x08004697)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(system.menuEnqueueBackdropDmaAbi, 0x0800469B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(system.menuEnqueueUiTilesetDmaAbi, 0x0800469F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080046CC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!proc.clearProcSlotCall(0x080046A7)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x080046D0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn menuDrawSaveSlotsBatchAbi() callconv(.c) void {
    if (!abi.enter(0x08004B20)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08004B3C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(menuDrawSaveSlotEntryCAbi, 0x08004B5D)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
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
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        7 => {
            abi.fetches(3);
            continue :blk 6;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(menuDrawSaveSlotEntryAAbi, 0x08004B51)) return;
            continue :blk 11;
        },
        9 => {
            abi.fetches(3);
            continue :blk 6;
        },
        10 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(menuDrawSaveSlotEntryDAbi, 0x08004B69)) return;
            continue :blk 6;
        },
        11 => {
            abi.fetches(3);
            continue :blk 6;
        },
        else => unreachable,
    }
}

pub fn menuEnqueueDialogCoreAbi() callconv(.c) void {
    if (!abi.enter(0x08004B8C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x8;
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[5], 0x7);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(19);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[6] = abi.read32(0x08004BE4);
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x3, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.r[5] >> 16);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x9);
            if (!hw.fillTileRectCall(0x08004BBD)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x5);
            continue :blk 1;
        },
        3 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[5], 16));
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 8);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            if (!sprite_anim.spawnSpriteAnimCall(0x08004BD7)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08004BDB)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuInitWorkspaceWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08004BF4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08004C2C);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08004C01)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08004C11)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08004C21)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn menuSpawnChildProcSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x08004C8C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[4] = abi.read32(0x08004CC4);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08004CAB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08004CC8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnChildAbi, 0x08004CB9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuSpawnChildProcSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x08004CCC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[4] = abi.read32(0x08004D04);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08004CEB)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08004D08);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnChildAbi, 0x08004CF9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuSpawnChildProcSlotCAbi() callconv(.c) void {
    if (!abi.enter(0x08004D0C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[4] = abi.read32(0x08004D44);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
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
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(proc.procScriptDispatchHandleAbi, 0x08004D2B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.write8(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08004D48);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(proc.procSpawnChildAbi, 0x08004D39)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn menuDrawSaveSlotEntryAAbi() callconv(.c) void {
    if (!abi.enter(0x08005300)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.pushLr();
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x08005334);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x0800530D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x08005319)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x08005341)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08005338);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x0800532F)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08005370);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x08005357)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08005333)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(campaign.scoring.campaignMapOverviewDrawBAbi, 0x08005361)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 11;
        },
        10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08005374);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08005378);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawSaveSlotEntryBAbi() callconv(.c) void {
    if (!abi.enter(0x08005302)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x08005334);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x0800530D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x08005319)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x08005341)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08005338);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x0800532F)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08005370);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x08005357)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08005333)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[2], 0x0);
            if (!abi.call(campaign.scoring.campaignMapOverviewDrawBAbi, 0x08005361)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08005374);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08005378);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawSaveSlotEntryCAbi() callconv(.c) void {
    if (!abi.enter(0x0800537C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x080053B0);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08005389)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x080053BD)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x08005395)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080053EC);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x080053D3)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080053B4);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x080053AB)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(campaign.scoring.campaignMapOverviewDrawBAbi, 0x080053DD)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080053AF)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080053F0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x080053F4);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuDrawSaveSlotEntryDAbi() callconv(.c) void {
    if (!abi.enter(0x080053F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[13] -%= 0x8;
            rt.r[1] = abi.read32(0x0800542C);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(campaign.scoring.campaignMapWorkspaceInitWrapAbi, 0x08005405)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x08005439)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            if (!abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, 0x08005411)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08005468);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x0800544F)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08005430);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0xE);
            abi.setRegNz(&rt.r[2], 0x4);
            abi.setRegNz(&rt.r[3], 0xF);
            if (!hw.fillTileRectCall(0x08005427)) return;
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0xE);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(campaign.scoring.campaignMapOverviewDrawBAbi, 0x08005459)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x0800542B)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0800546C);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08005470);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 10;
        },
        10 => {
            abi.fetches(5);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuOpenOptionsDialogWrapBAbi() callconv(.c) void {
    if (!abi.enter(0x080056A0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], 0x70);
            if (!unit.records.lookupUnitRecordCall(0x080056AB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(0x080056C0);
            rt.r[0] = abi.read32(0x080056C4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.setRegNz(&rt.r[2], 0x6);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(ui.screens.uiWidgetDraw5ArgAbi, 0x080056D9)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(menuOpenOptionsDialogBAbi, 0x080056DD)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080056EC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuVersusParamPrepAbi() callconv(.c) void {
    if (!abi.enter(0x080076A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080076D8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x3A);
            rt.r[2] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            abi.setRegNz(&rt.r[3], 0x7);
            rt.r[3] = rt.sext8(abi.read8(rt.r[0] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x3, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x4, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[1], rt.r[1], 0xA, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x080076F8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x4, @truncate(rt.r[4]));
            legacy_clusters.popRegsSeq(&.{ 4 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuVersusDrawIconBAbi() callconv(.c) void {
    if (!abi.enter(0x0800775A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[0], 0xA);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6E, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[5] = rt.sext16(abi.read16(rt.r[1] +% rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x9C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 3));
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(0x0800778C);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x9A);
            abi.setRegNz(&rt.r[5], rt.r[5] << 4);
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            continue :blk 5;
        },
        5 => {
            abi.fetches(22);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x6E, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[1], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x70, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 20));
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[4]);
            rt.r[2] = abi.read32(0x08007838);
            abi.setRegNz(&rt.r[0], 0x64);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08007825)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[5], rt.r[5] | rt.r[4]);
            rt.r[2] = abi.read32(0x0800783C);
            abi.setRegNz(&rt.r[0], 0x86);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!hw.drawDispatchCall(0x08007833)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuTileGridModeWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08007890)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            if (!abi.call(map.render.mapRenderTileModePrimaryAbi, 0x0800789B)) return;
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
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x080078D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[3] = abi.read32(0x080078D8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x080078DC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2A);
            if (!map.terrain.writeTileGridCall(0x080078C5)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x080078CF)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn menuTileGridAttrStepAbi() callconv(.c) void {
    if (!abi.enter(0x080078E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            if (!abi.call(menuTileAttrEvalModeAAbi, 0x080078EB)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2A);
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x0800791F)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08007934);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x08007938);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x0800793C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x7, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 2;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x2A, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x7);
            if (!map.terrain.readTileGridCall(0x0800792D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuTileWriteDirectAbi() callconv(.c) void {
    if (!abi.enter(0x08007AA8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            if (!abi.call(system.menuTileTableLookupDispatchAbi, 0x08007AB3)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007ABD)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08007AE4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(system.menuTileTableLookupDispatchAbi, 0x08007AD3)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007ADD)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn menuTileFogClearEvalAbi() callconv(.c) void {
    if (!abi.enter(0x08007BB6)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x08007BEC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[3] = abi.read32(0x08007BF0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read32(0x08007BF4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(map.terrain.isMapTileFogClear, 0x08007BC1)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(map.render.mapTileAttrEvalPrimaryAbi, 0x08007BE7)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], rt.r[6] | rt.r[0]);
            continue :blk 1;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1]; rt.recompReturn(rt.r[1]); return;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            if (!abi.call(map.render.mapRenderTileModePrimaryAbi, 0x08007C0F)) return;
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08007C38);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            continue :blk 9;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08007C20);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn menuTileGridFullRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08007C3C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007C49)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x2A, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[4], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(system.menuTileGridDispatchCoreAbi, 0x08007C5D)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menuTileWriteDirectAbi, 0x08007C7B)) return;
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
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(menuTileGridCommitWriteAbi, 0x08007C83)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.writeTileGridCall(0x08007C6B)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(map.render.mapTileLayerPassAAbi, 0x08007C73)) return;
            continue :blk 5;
        },
        10 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(map.render.mapGridFullLayerRefreshAbi, 0x08007C8B)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn menuTileGridWriteBatchAbi() callconv(.c) void {
    if (!abi.enter(0x08007C90)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            if (!map.terrain.writeTileGridCall(0x08007C9B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[6], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!abi.call(system.menuTileGridDispatchCoreAbi, 0x08007CA7)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(menuTileWriteDirectAbi, 0x08007CBD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1);
            if (!map.terrain.writeTileGridCall(0x08007CB5)) return;
            continue :blk 3;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

pub fn menuOpenOptionsDialogEntryAbi() callconv(.c) void {
    if (!abi.enter(0x080055A8)) return;
    abi.fetches(4);
    rt.updateNz(rt.r[1] << 14);
    abi.setRegNz(&rt.r[0], 0);
    menuOpenOptionsDialogBAbi();
}

