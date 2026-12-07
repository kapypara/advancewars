//! Title screen, menus, sound cues, and pre-battle UI initialization.

const std = @import("std");
const rt = @import("runtime");
const clusters = @import("../clusters.zig");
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
    if (!abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x0800C337)) return;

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
    if (!abi.call(ui.dialogs.uiDlgResultMenuStep12Abi, 0x0800461B)) return;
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

/// Tear down tactical submenus and reload main menu icon palettes via `0x08002AF0` (`0x080045EC`).
pub fn menuTeardownAndReloadPalAbi() callconv(.c) void {
    if (!abi.enter(0x080045EC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(map.overlay.mapInitBattleGraphicsAndCursorAbi, 0x080045F3)) return;
    abi.fetches(4);
    if (!abi.call(campaign.world_map.campaignWorldBgLayersInitAbi, 0x080045F7)) return;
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
    if (!abi.call(map.map_gen.menuGenerateMapLayoutPassAbi, 0x0800474B)) return;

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
        if (!abi.call(map.minimap.mapMinimapRowComputeAbi, c.ret)) return;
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
    if (!abi.call(map.minimap.mapMinimapColorLookupAbi, 0x08004C4D)) return;

    abi.fetches(6);
    rt.r[1] = rt.r[0];
    rt.r[0] = 1;
    if (!abi.call(map.minimap.mapMinimapRenderVariantAAbi, 0x08004C55)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(rt.r[4]) +% 0x9C;
    rt.r[1] = rt.r[5];
    if (!abi.call(menuPollInputFrameSyncAbi, 0x08004C5F)) return;

    abi.fetches(4);
    if (!abi.call(map.terrain.rebuildMapPropertyLists, 0x08004C63)) return;
    abi.fetches(4);
    if (!abi.call(map.minimap.mapMinimapColStepAbi, 0x08004C67)) return;
    abi.fetches(4);
    if (!abi.call(map.minimap.mapMinimapStateInitAbi, 0x08004C6B)) return;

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
    if (!abi.call(battle.fx.linkFxIrqHookQueryAbi, cfg.ret_ccac)) return;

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
    if (!abi.call(battle.fx.linkFxIrqHookStateSetAbi, 0x08071B8B)) return;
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
        if (!abi.call(battle.fx.linkFxIrqHookQueryAbi, b.ret)) return;
    }

    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x08071C91)) return;
    abi.fetches(4);
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x08071C95)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0xA0);
    if (!abi.call(battle.fx.linkFxSpriteSlotWriteAbi, 0x08071C9B)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08071CDC);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x08071CA1)) return;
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
    if (!abi.call(battle.fx.linkFxIrqHookStateSetAbi, 0x08072229)) return;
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
        if (!abi.call(battle.fx.linkFxIrqHookQueryAbi, b.ret)) return;
    }

    abi.fetches(4);
    if (!hw.markBgDirtyCall(0x08072339)) return;
    abi.fetches(4);
    if (!abi.call(proc.bg3OffsetShadowSetAbi, 0x0807233D)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0xA0);
    if (!abi.call(battle.fx.linkFxSpriteSlotWriteAbi, 0x08072343)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x080723DC);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x08072349)) return;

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
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerBAbi, 0x0807339F)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    if (!abi.call(battle.fx.linkFxRegisterIrqHandlerAAbi, 0x080733A5)) return;
    abi.fetches(4);
    if (!abi.call(proc.fadeChannelInitAbi, 0x080733A9)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0x40);
    if (!abi.call(battle.fx.linkFxIrqHookStateSetAbi, 0x080733AF)) return;
    abi.fetches(6);
    rt.r[0] = 0x88 << 3;
    rt.updateNz(rt.r[0]);
    if (!abi.call(battle.fx.linkFxIrqHookStateSetAbi, 0x080733B7)) return;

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
    if (!abi.call(ui.credits.uiDlgCreditsGalleryStep35Abi, 0x080734E5)) return;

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
    if (!abi.call(ui.dialogs.uiDlgBgTileSetup22Abi, 0x08074B13)) return;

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
    const saved_lr = rt.r[14];
    const st_ptr = abi.read32(0x08004A24);
    if (@as(i8, @bitCast(abi.read8(abi.read32(st_ptr) +% 0x6))) != 0) {
        _ = abi.call(menuInitPromptWorkspaceAbi, 0x08004A01);
        _ = abi.call(unit.overlay.unitMapOverlayRefreshAbi, 0x08004A05);
        rt.r[0] = abi.read32(0x08004A28);
        rt.r[1] = 0x2;
        rt.r[2] = 0x2;
        rt.r[3] = 0x0;
        _ = abi.call(map.overlay.mapPrepareTileWindowDefaultAbi, 0x08004A11);
    }

    const step = @as(u32, abi.read16(abi.read32(st_ptr) +% 0x2)) -% 0x1;
    switch (step) {
        0 => {
            const ws = abi.read32(abi.read32(0x08004A70));
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(ws +% 0x46)))));
            rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(ws +% 0x48)))));
            rt.r[2] = abi.read32(0x08004A74);
            rt.r[3] = 0xD000;
            _ = hw.drawDispatchCall(0x08004A69);
            _ = abi.call(system.menuDrawTitleDispatchAbi, 0x08004A6D);
        },
        1 => {
            const ws = abi.read32(abi.read32(0x08004A9C));
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(ws +% 0x46)))));
            rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(ws +% 0x48)))));
            rt.r[2] = abi.read32(0x08004AA0);
            rt.r[3] = 0xD000;
            _ = hw.drawDispatchCall(0x08004A95);
            _ = abi.call(system.menuDrawTitleOamStripsAAbi, 0x08004A99);
        },
        2 => {
            const ws = abi.read32(abi.read32(0x08004AC4));
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(ws +% 0x46)))));
            rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(ws +% 0x48)))));
            rt.r[2] = abi.read32(0x08004AC8);
            rt.r[3] = 0xD000;
            _ = hw.drawDispatchCall(0x08004AC1);
        },
        3 => {
            const ws = abi.read32(abi.read32(0x08004AFC));
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(ws +% 0x46)))));
            rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(ws +% 0x48)))));
            rt.r[2] = abi.read32(0x08004B00);
            rt.r[3] = 0xD000;
            _ = hw.drawDispatchCall(0x08004AEB);
            rt.r[0] = 0x1D;
            rt.r[1] = 0x10;
            rt.r[2] = abi.read32(0x08004B04);
            rt.r[3] = 0xD000;
            _ = hw.drawDispatchCall(0x08004AF7);
        },
        4 => {},
        5, 6 => {
            const target = abi.read32(abi.read32(0x08004A2C) +% (step << 2));
            dispatch.awre_cpu_bx(target | 1);
            return;
        },
        else => {},
    }
    rt.recompReturn(saved_lr);
}

fn clearBoxAndDrawWarRoom(
    comptime is_a: bool,
    st_lit: u32,
    panel_lit: u32,
    win_st_lit: u32,
    mask1_lit: u32,
    mask2_lit: u32,
    comptime ret_v0: u32,
    comptime ret_units: u32,
    comptime ret_war: u32,
    comptime ret_v1: u32,
    comptime ret_fill: u32,
    comptime ret_win1: u32,
    comptime ret_win2: u32,
    comptime ret_dirty: u32,
) void {
    rt.r[13] -%= 0x8;
    rt.r[0] = 0x0;
    rt.r[1] = 0x0;
    _ = abi.call(map.minimap.mapMinimapRenderVariantAAbi, ret_v0);
    const minimap_h = rt.r[0];

    const st_ptr = abi.read32(st_lit);
    const st = abi.read32(st_ptr);
    const slot_arg: u32 = abi.read8(st +% 0x10);
    const text_buf = st +% 0x9C;
    _ = abi.call(map.minimap.mapMinimapRenderWithUnitsAbi, ret_units);
    const sub_res: u32 = @as(u8, @truncate(rt.r[0]));

    rt.r[0] = slot_arg;
    rt.r[1] = text_buf;
    rt.r[2] = sub_res;
    _ = abi.call(campaign.scoring.campaignWarRoomSetupAndDispatchAbi, ret_war);

    rt.r[0] = 0x1;
    rt.r[1] = minimap_h;
    _ = abi.call(map.minimap.mapMinimapRenderVariantAAbi, ret_v1);

    const cur_slot: i8 = @bitCast(abi.read8(abi.read32(st_ptr) +% 0x10));
    const y: u16 = switch (cur_slot) {
        1 => 0x9,
        2 => 0xB,
        else => 0x7,
    };
    const panel = abi.read32(panel_lit);
    abi.write32(rt.r[13] +% 0x0, 0x2);
    abi.write32(rt.r[13] +% 0x4, 0x174);
    rt.r[0] = panel;
    rt.r[1] = 0x5;
    rt.r[2] = y;
    rt.r[3] = 0x9;
    _ = hw.fillTileRectCall(ret_fill);

    abi.write32(rt.r[13] +% 0x0, 0x8000);
    abi.write32(rt.r[13] +% 0x4, 0x0);
    if (is_a) {
        rt.r[0] = 0x3;
        rt.r[1] = y;
        rt.r[2] = panel;
        rt.r[3] = abi.read32(0x08004E28);
        _ = abi.call(proc.winPanelDrawAndInitAbi, ret_win1);

        abi.write32(rt.r[13] +% 0x0, 0x8000);
        abi.write32(rt.r[13] +% 0x4, 0x0);
    }
    const win_st_ptr = abi.read32(win_st_lit);
    rt.r[0] = 0x5;
    rt.r[1] = y;
    rt.r[2] = panel;
    rt.r[3] = abi.read32(win_st_ptr) +% 0x9C;
    _ = abi.call(proc.winPanelDrawAndInitAbi, ret_win2);

    _ = hw.markDisplayDirtyCall(ret_dirty);

    const win_st = abi.read32(win_st_ptr);
    const flags = abi.read16(win_st);
    if ((flags & 0x100) != 0) {
        abi.write16(win_st, @truncate(abi.read32(mask1_lit) & flags));
        abi.write8(win_st +% 0x9C, 0x0);
    }
    const win_st2 = abi.read32(win_st_ptr);
    abi.write16(win_st2, @truncate(abi.read32(mask2_lit) & abi.read16(win_st2)));
    rt.r[13] +%= 0x8;
}

pub fn menuClearBoxAndDrawWarRoomAAbi() callconv(.c) void {
    if (!abi.enter(0x08004D4C)) return;
    const saved_lr = rt.r[14];
    clearBoxAndDrawWarRoom(true, 0x08004D98, 0x08004E24, 0x08004E2C, 0x08004E30, 0x08004E34, 0x08004D5D, 0x08004D6B, 0x08004D79, 0x08004D81, 0x08004DBD, 0x08004DD7, 0x08004DED, 0x08004DF1);
    rt.recompReturn(saved_lr);
}

pub fn menuClearBoxAndDrawWarRoomBAbi() callconv(.c) void {
    if (!abi.enter(0x08004E38)) return;
    const saved_lr = rt.r[14];
    clearBoxAndDrawWarRoom(false, 0x08004E84, 0x08004EFC, 0x08004F00, 0x08004F04, 0x08004F08, 0x08004E49, 0x08004E57, 0x08004E65, 0x08004E6D, 0x08004EA9, 0x08004EC5, 0x08004EC5, 0x08004EC9);
    rt.recompReturn(saved_lr);
}

fn runSaveSlotAction(
    slot_idx: u8,
    st_lit: u32,
    mask_lit: u32,
    ws_lit: u32,
    ok_prompt_lit: u32,
    ok_done_lit: u32,
    ok_err_lit: u32,
    bad_prompt_lit: u32,
    bad_done_lit: u32,
    bad_err_lit: u32,
    comptime ret_init: u32,
    comptime ret_ok_poll: u32,
    comptime ret_ok_done: u32,
    comptime ret_ok_err: u32,
    comptime ret_bad_poll: u32,
    comptime ret_bad_done: u32,
    comptime ret_bad_err: u32,
) void {
    const st_ptr = abi.read32(st_lit);
    const st = abi.read32(st_ptr);
    abi.write16(st, @truncate(abi.read32(mask_lit) & abi.read16(st)));
    abi.write8(st +% 0x10, slot_idx);
    rt.r[0] = slot_idx;
    rt.r[1] = abi.read32(ws_lit);
    _ = abi.call(campaign.world_map.campaignMapWorkspaceInitWrapAbi, ret_init);

    const text_buf = abi.read32(st_ptr) +% 0x9C;
    const has_name = abi.read8(text_buf) == 0;
    if (@as(u8, @truncate(rt.r[0])) == 1) {
        if (has_name) {
            rt.r[0] = text_buf;
            rt.r[1] = abi.read32(ok_prompt_lit);
            _ = abi.call(menuPollInputFrameSyncAbi, ret_ok_poll);
            const cur_st = abi.read32(st_ptr);
            abi.write16(cur_st, abi.read16(cur_st) | 0x100);
            rt.r[0] = abi.read32(ok_done_lit);
            _ = abi.call(state.init.stateLookupTextResourceAbi, ret_ok_done);
        } else {
            rt.r[0] = abi.read32(ok_err_lit);
            _ = abi.call(state.init.stateLookupTextResourceAbi, ret_ok_err);
        }
    } else {
        if (has_name) {
            rt.r[0] = text_buf;
            rt.r[1] = abi.read32(bad_prompt_lit);
            _ = abi.call(menuPollInputFrameSyncAbi, ret_bad_poll);
            const cur_st = abi.read32(st_ptr);
            abi.write16(cur_st, abi.read16(cur_st) | 0x100);
            rt.r[0] = abi.read32(bad_done_lit);
            _ = abi.call(state.init.stateLookupTextResourceAbi, ret_bad_done);
        } else {
            rt.r[0] = abi.read32(bad_err_lit);
            _ = abi.call(state.init.stateLookupTextResourceAbi, ret_bad_err);
        }
    }
}

pub fn menuSaveSlotActionAAbi() callconv(.c) void {
    if (!abi.enter(0x08004FA4)) return;
    const saved_lr = rt.r[14];
    runSaveSlotAction(0, 0x08004FF4, 0x08004FF8, 0x08004FFC, 0x08005040, 0x08005044, 0x08005054, 0x08005000, 0x08005004, 0x08005010, 0x08004FC1, 0x08005029, 0x0800503D, 0x0800504F, 0x08004FDD, 0x08004FF1, 0x0800500F);
    rt.recompReturn(saved_lr);
}

pub fn menuSaveSlotActionBAbi() callconv(.c) void {
    if (!abi.enter(0x08005058)) return;
    const saved_lr = rt.r[14];
    runSaveSlotAction(1, 0x080050A8, 0x080050AC, 0x080050B0, 0x080050F4, 0x080050F8, 0x08005108, 0x080050B4, 0x080050B8, 0x080050C4, 0x08005077, 0x080050DD, 0x080050F1, 0x08005103, 0x08005093, 0x080050A7, 0x080050C3);
    rt.recompReturn(saved_lr);
}

pub fn menuSaveSlotActionCAbi() callconv(.c) void {
    if (!abi.enter(0x0800510C)) return;
    const saved_lr = rt.r[14];
    runSaveSlotAction(2, 0x0800515C, 0x08005160, 0x08005164, 0x080051A8, 0x080051AC, 0x080051BC, 0x08005168, 0x0800516C, 0x08005178, 0x0800512B, 0x08005191, 0x080051A5, 0x080051B7, 0x08005147, 0x0800515B, 0x08005177);
    rt.recompReturn(saved_lr);
}

pub fn menuSaveSlotCheckCoreAbi() callconv(.c) void {
    if (!abi.enter(0x080051C0)) return;
    const saved_lr = rt.r[14];
    const slot: i32 = @bitCast(rt.r[0]);
    rt.r[0] = @as(u8, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080051E8);
    _ = abi.call(campaign.world_map.campaignMapWorkspaceInitWrapAbi, 0x080051CF);

    if (@as(u8, @truncate(rt.r[0])) == 1) {
        switch (slot) {
            0 => {
                const st = abi.read32(abi.read32(0x08005204));
                abi.write16(st, abi.read16(st) | 0x200);
            },
            1 => {
                const st = abi.read32(abi.read32(0x08005218));
                abi.write16(st, abi.read16(st) | 0x400);
            },
            2 => {
                const st = abi.read32(abi.read32(0x0800522C));
                abi.write16(st, abi.read16(st) | 0x800);
            },
            else => {},
        }
    } else {
        switch (slot) {
            0 => {
                const st = abi.read32(abi.read32(0x08005250));
                abi.write16(st, @truncate(abi.read32(0x08005254) & abi.read16(st)));
            },
            1 => {
                const st = abi.read32(abi.read32(0x08005260));
                abi.write16(st, @truncate(abi.read32(0x08005264) & abi.read16(st)));
            },
            2 => {
                const st = abi.read32(abi.read32(0x0800527C));
                abi.write16(st, @truncate(abi.read32(0x08005280) & abi.read16(st)));
            },
            else => {},
        }
    }
    rt.r[0] = 0;
    rt.recompReturn(saved_lr);
}

pub fn menuOpenOptionsDialogAAbi() callconv(.c) void {
    if (!abi.enter(0x08005474)) return;
    const saved_lr = rt.r[14];
    const entries = .{
        .{ .ws = 0x08005494, .init = 0x08005481, .m0 = 0x08005491, .m2 = 0x080054A3 },
        .{ .ws = 0x080054C0, .init = 0x080054AD, .m0 = 0x080054BD, .m2 = 0x080054CF },
        .{ .ws = 0x080054EC, .init = 0x080054D9, .m0 = 0x080054E9, .m2 = 0x080054FB },
    };
    inline for (entries, 0..) |e, idx| {
        const ws = abi.read32(e.ws);
        rt.r[0] = idx;
        rt.r[1] = ws;
        _ = abi.call(campaign.world_map.campaignMapWorkspaceInitWrapAbi, e.init);
        const ok = @as(u8, @truncate(rt.r[0])) == 1;
        rt.r[0] = 0x0;
        rt.r[1] = idx;
        if (ok) {
            rt.r[2] = ws;
            _ = abi.call(menuEnqueueDialogMode2Abi, e.m2);
        } else {
            _ = abi.call(menuEnqueueDialogMode0Abi, e.m0);
        }
    }

    rt.r[0] = abi.read32(0x0800551C);
    rt.r[1] = abi.read32(0x08005520);
    rt.r[2] = 0x80;
    _ = dma.enqueueOrCopyAbiCall(0x08005505);

    const st = abi.read32(abi.read32(0x08005524));
    abi.write16(st +% 0x46, 0x15);
    abi.write16(st +% 0x48, 0x20);
    rt.recompReturn(saved_lr);
}

pub fn menuOpenOptionsDialogBAbi() callconv(.c) void {
    if (!abi.enter(0x080055AC)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x8;
    const entries = .{
        .{ .ws = 0x080055CC, .init = 0x080055BB, .m0 = 0x080055CB, .m2 = 0x080055DB },
        .{ .ws = 0x080055F8, .init = 0x080055E5, .m0 = 0x080055F5, .m2 = 0x08005607 },
        .{ .ws = 0x08005624, .init = 0x08005611, .m0 = 0x08005621, .m2 = 0x08005633 },
    };
    inline for (entries, 0..) |e, idx| {
        const ws = abi.read32(e.ws);
        rt.r[0] = idx;
        rt.r[1] = ws;
        _ = abi.call(campaign.world_map.campaignMapWorkspaceInitWrapAbi, e.init);
        const ok = @as(u8, @truncate(rt.r[0])) == 1;
        rt.r[0] = 0x1;
        rt.r[1] = idx;
        if (ok) {
            rt.r[2] = ws;
            _ = abi.call(menuEnqueueDialogMode2Abi, e.m2);
        } else {
            _ = abi.call(menuEnqueueDialogMode0Abi, e.m0);
        }
    }

    rt.r[0] = abi.read32(0x08005688);
    rt.r[1] = abi.read32(0x0800568C);
    rt.r[2] = 0x80;
    _ = dma.enqueueOrCopyAbiCall(0x0800563D);

    const st_ptr = abi.read32(0x08005690);
    const st = abi.read32(st_ptr);
    abi.write16(st +% 0x46, 0x15);
    abi.write16(st +% 0x48, 0x30);

    rt.r[0] = abi.read32(0x08005694);
    rt.r[1] = abi.read32(0x08005698);
    rt.r[2] = 0x80;
    _ = dma.enqueueOrCopyAbiCall(0x0800565B);

    rt.r[0] = 0x3;
    rt.r[1] = 0x2;
    rt.r[2] = 0xA;
    rt.r[3] = 0x4;
    _ = abi.call(state.init.stateDrawFramedWindowBoxAAbi, 0x08005667);

    abi.write32(rt.r[13] +% 0x0, 0x8000);
    abi.write32(rt.r[13] +% 0x4, 0x0);
    rt.r[0] = 0x4;
    rt.r[1] = 0x3;
    rt.r[2] = abi.read32(0x0800569C);
    rt.r[3] = abi.read32(st_ptr) +% 0x9C;
    _ = abi.call(proc.winPanelDrawAndInitAbi, 0x0800567D);

    _ = hw.markDisplayDirtyCall(0x08005681);
    rt.r[13] +%= 0x8;
    rt.recompReturn(saved_lr);
}

fn stepSubmenuTimer(st: u32) void {
    const t = abi.read8(st +% 0x6D);
    abi.write8(st +% 0x6D, t -% 1);
    if (@as(i8, @bitCast(t)) <= 0) {
        abi.write8(st +% 0x6C, 0x0);
    }
}

pub fn menuDrawSubmenuItemAAbi() callconv(.c) void {
    if (!abi.enter(0x08005B70)) return;
    const saved_lr = rt.r[14];
    const st_ptr = abi.read32(0x08005B8C);
    const st = abi.read32(st_ptr);
    const anim_state = abi.read8(st +% 0x6C);

    if (anim_state == 0) {
        var pos: i32 = @as(i16, @bitCast(abi.read16(st +% 0x6E)));
        pos += @divFloor(0xB0 - pos, 8);
        if (pos <= 0xD0) {
            pos = 0xD0;
            abi.write8(st +% 0x6C, 0xA);
        }
        abi.write16(st +% 0x6E, @truncate(@as(u32, @bitCast(pos))));
    } else if (anim_state == 0xA) {
        var pos: i32 = @as(i16, @bitCast(abi.read16(st +% 0x6E)));
        pos += @divFloor(0x120 - pos, 8);
        if (pos > 0xFF) {
            pos = 0x100;
            abi.write8(st +% 0x6C, 0x14);
            abi.write8(st +% 0x6D, 0x1E);
        }
        abi.write16(st +% 0x6E, @truncate(@as(u32, @bitCast(pos))));
    } else if (anim_state == 0x14) {
        stepSubmenuTimer(st);
    }

    const pos_hi = rt.asrConst(@as(u32, abi.read16(abi.read32(st_ptr) +% 0x6E)) << 16, 20);
    rt.r[0] = abi.read32(0x08005C20);
    rt.r[1] = pos_hi | 0x400;
    rt.r[2] = abi.read32(0x08005C24);
    rt.r[3] = 0xD000;
    _ = hw.drawDispatchCall(0x08005C19);
    rt.recompReturn(saved_lr);
}

pub fn menuDrawSubmenuItemBAbi() callconv(.c) void {
    if (!abi.enter(0x08005C28)) return;
    const saved_lr = rt.r[14];
    const st_ptr = abi.read32(0x08005C44);
    const st = abi.read32(st_ptr);
    const anim_state = abi.read8(st +% 0x6C);

    if (anim_state == 0) {
        var pos: i32 = @as(i16, @bitCast(abi.read16(st +% 0x70)));
        pos += @divFloor(0x850 - pos, 8);
        const limit: i32 = @bitCast(abi.read32(0x08005C70));
        if (pos < limit) {
            pos = 0x830;
            abi.write8(st +% 0x6C, 0xA);
        }
        abi.write16(st +% 0x70, @truncate(@as(u32, @bitCast(pos))));
    } else if (anim_state == 0xA) {
        var pos: i32 = @as(i16, @bitCast(abi.read16(st +% 0x70)));
        pos += @divFloor(0x7E0 - pos, 8);
        if (pos <= 0x800) {
            pos = 0x800;
            abi.write8(st +% 0x6C, 0x14);
            abi.write8(st +% 0x6D, 0x1E);
        }
        abi.write16(st +% 0x70, @truncate(@as(u32, @bitCast(pos))));
    } else if (anim_state == 0x14) {
        stepSubmenuTimer(st);
    }

    const pos_hi = rt.asrConst(@as(u32, abi.read16(abi.read32(st_ptr) +% 0x70)) << 16, 20);
    rt.r[0] = 0x78;
    rt.r[1] = pos_hi | 0x400;
    rt.r[2] = abi.read32(0x08005CE4);
    rt.r[3] = 0xD000;
    _ = hw.drawDispatchCall(0x08005CDD);
    rt.recompReturn(saved_lr);
}

pub fn menuVersusBoundsCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08007054)) return;
    const st = abi.read32(abi.read32(0x080070A4));
    const mode: i8 = @bitCast(abi.read8(st +% 0x7));
    const flags = abi.read16(st);

    if (mode != 0) {
        if ((flags & 0x2) == 0) {
            abi.write16(st, flags | 0x2);
            const cur: i32 = @as(i16, @bitCast(abi.read16(st +% 0x3A)));
            const slot = if (cur + 3 <= 7) cur + 3 else cur - 5;
            const byte_off: u32 = @bitCast(slot * 28);
            abi.write16(st +% 0x26, abi.read16(abi.read32(0x080070F4) +% byte_off +% 0x4));
            abi.write8(st +% 0x39, abi.read8(st +% 0x38));
            abi.write8(st +% 0x31, abi.read8(st +% 0x2F));
        }
    } else {
        if ((flags & 0x1) == 0) {
            abi.write16(st, flags | 0x1);
            const cur: i32 = @as(i16, @bitCast(abi.read16(st +% 0x3A)));
            const slot = if (cur + 4 <= 9) cur + 4 else cur - 6;
            const byte_off: u32 = @bitCast(slot * 28);
            abi.write16(st +% 0x2C, abi.read16(abi.read32(0x080070A8) +% byte_off +% 0x4));
            abi.write8(st +% 0x37, abi.read8(st +% 0x36));
            abi.write8(st +% 0x30, abi.read8(st +% 0x2E));
        }
    }
    abi.retLr();
}

pub fn menuVersusIndirectBranchAAbi() callconv(.c) void {
    if (!abi.enter(0x080074D8)) return;
    const arg0 = rt.r[0];
    const arg1 = rt.r[1];
    abi.write8(abi.read32(abi.read32(0x08007530)) +% 0x2E, @truncate(arg1));

    const dst_base = abi.read32(0x08007534) +% 0x24;
    const tbl = abi.read32(0x08007538);
    const arg1_x2 = arg1 << 1;
    for (0..5) |i| {
        const idx = @as(u32, @intCast(i)) *% 10 +% arg1_x2;
        const dst = dst_base +% @as(u32, @intCast(i)) *% 4;
        abi.write16(dst +% 0x0, abi.read16(tbl +% (idx << 1)));
        abi.write16(dst +% 0x2, abi.read16(tbl +% ((idx +% 1) << 1)));
        abi.write16(dst +% 0x4, @truncate(arg1));
    }

    const sel = (arg0 & 0x1F) -% 0x6;
    if (sel > 8) {
        abi.retLr();
        return;
    }

    const target = abi.read32(abi.read32(0x0800753C) +% (sel << 2));
    const start_slot: i32 = switch (target & ~@as(u32, 1)) {
        0x08007564 => 4,
        0x08007568 => 3,
        0x0800756C => 2,
        0x08007570 => 1,
        0x08007574 => 0,
        0x08007576 => {
            abi.retLr();
            return;
        },
        else => {
            dispatch.awre_cpu_bx(target | 1);
            return;
        },
    };

    const st_ptr = abi.read32(0x080075C0);
    const arr_base = abi.read32(0x080075B8);
    const cur: i32 = @as(i16, @bitCast(abi.read16(abi.read32(st_ptr) +% 0x3A)));
    for (0..5) |k| {
        var slot = cur + start_slot + @as(i32, @intCast(k));
        if (slot > 9) slot -= 10;
        const byte_off: u32 = @bitCast(slot * 28);
        const val = abi.read16(dst_base +% @as(u32, @intCast(k)) *% 4);
        abi.write16(arr_base +% byte_off +% 0x4, val);
    }
    abi.retLr();
}

pub fn menuVersusIndirectBranchBAbi() callconv(.c) void {
    if (!abi.enter(0x080075D4)) return;
    const arg0 = rt.r[0];
    const arg1 = rt.r[1];
    var dst = abi.read32(0x08007608);

    if (arg0 != 0) {
        var src = abi.read32(0x08007688);
        const shift = (arg1 -% 1) << 6;
        while (true) {
            const val = abi.read16(src);
            src +%= 2;
            if (val == 0xFF) break;
            const out: u16 = if (val == 0x19) val else val | @as(u16, @truncate(shift));
            abi.write16(dst, out);
            abi.write16(dst +% 2, out);
            dst +%= 4;
        }
        abi.retLr();
        return;
    }

    var src = abi.read32(0x0800760C);
    var row: u32 = 0;
    while (true) {
        const val = abi.read16(src);
        if (val == 0xFF) break;
        src +%= 2;
        if ((val & 0xE0) == 0) {
            abi.write16(dst, val);
            abi.write16(dst +% 2, abi.read16(src));
            src +%= 2;
            dst +%= 4;
            continue;
        }

        const sel = (val & 0x1F) -% 0x6;
        if (sel <= 8) {
            const target = abi.read32(abi.read32(0x08007610) +% (sel << 2));
            switch (target & ~@as(u32, 1)) {
                0x08007638 => row = 0,
                0x0800763C => row = 1,
                0x08007640 => row = 2,
                0x08007644 => row = 3,
                0x08007648 => row = 4,
                0x0800764A => {},
                else => {
                    dispatch.awre_cpu_bx(target | 1);
                    return;
                },
            }
        }
        const entry = abi.read32(0x08007668) +% ((arg1 +% row *% 5) << 2);
        abi.write16(dst, abi.read16(entry));
        abi.write16(dst +% 2, abi.read16(entry +% 2));
        dst +%= 4;
        src +%= 2;
    }
    abi.retLr();
}

pub fn menuVersusDrawIconAAbi() callconv(.c) void {
    if (!abi.enter(0x08007720)) return;
    const saved_lr = rt.r[14];
    const st_ptr = abi.read32(0x0800773C);
    const st = abi.read32(st_ptr);
    const anim_state = abi.read8(st +% 0x6C);

    if (anim_state == 0) {
        var pos: i32 = @as(i16, @bitCast(abi.read16(st +% 0x6E)));
        pos += @divFloor(0x730 - pos, 8);
        if (pos <= 0x750) {
            pos = 0x750;
            abi.write8(st +% 0x6C, 0xA);
        }
        abi.write16(st +% 0x6E, @truncate(@as(u32, @bitCast(pos))));

        var cur_y: i32 = @as(i16, @bitCast(abi.read16(st +% 0x70)));
        cur_y += @divFloor(0x9C0 - cur_y, 8);
        const max_y: i32 = @bitCast(abi.read32(0x0800778C));
        if (cur_y > max_y) cur_y = 0x9A0;
        abi.write16(st +% 0x70, @truncate(@as(u32, @bitCast(cur_y))));
    } else if (anim_state == 0xA) {
        var pos: i32 = @as(i16, @bitCast(abi.read16(st +% 0x6E)));
        pos += @divFloor(0x7A0 - pos, 8);
        const max_x: i32 = @bitCast(abi.read32(0x080077E0));
        if (pos > max_x) {
            pos = 0x780;
            abi.write8(st +% 0x6C, 0x14);
            abi.write8(st +% 0x6D, 0x1E);
        }
        abi.write16(st +% 0x6E, @truncate(@as(u32, @bitCast(pos))));

        var cur_y: i32 = @as(i16, @bitCast(abi.read16(st +% 0x70)));
        cur_y += @divFloor(0x950 - cur_y, 8);
        if (cur_y <= 0x970) cur_y = 0x970;
        abi.write16(st +% 0x70, @truncate(@as(u32, @bitCast(cur_y))));
    } else if (anim_state == 0x14) {
        stepSubmenuTimer(st);
    }

    const st2 = abi.read32(st_ptr);
    const x_hi = rt.asrConst(@as(u32, abi.read16(st2 +% 0x6E)) << 16, 20);
    const y_hi = rt.asrConst(@as(u32, abi.read16(st2 +% 0x70)) << 16, 20);
    rt.r[0] = 0x64;
    rt.r[1] = x_hi | 0x400;
    rt.r[2] = abi.read32(0x08007838);
    rt.r[3] = 0x0;
    _ = hw.drawDispatchCall(0x08007825);
    rt.r[0] = 0x86;
    rt.r[1] = y_hi | 0x400;
    rt.r[2] = abi.read32(0x0800783C);
    rt.r[3] = 0x0;
    _ = hw.drawDispatchCall(0x08007833);
    rt.recompReturn(saved_lr);
}

pub fn menuBuildOptionsScreenAbi() callconv(.c) void {
    if (!abi.enter(0x080058C4)) return;
    const saved_lr = rt.r[14];
    const st_ptr = abi.read32(0x08005924);
    rt.r[13] -%= 0x8;

    const st0 = abi.read32(st_ptr);
    if (@as(i8, @bitCast(abi.read8(st0 +% 0x6))) != 0) {
        abi.write8(st0 +% 0x6, 0x0);
        abi.write16(st0 +% 0x2, 0x0);
        abi.write16(abi.read32(0x08005928), 0x0);
        abi.write16(abi.read32(0x0800592C), 0x0);
        rt.r[0] = 0x2;
        rt.r[1] = 0x2;
        rt.r[2] = 0x1A;
        rt.r[3] = 0xF;
        _ = abi.call(state.init.stateDrawFramedWindowBoxAAbi, 0x080058F1);
        rt.r[0] = 0x0;
        _ = unit.records.lookupUnitRecordCall(0x080058F7);
        rt.r[0] = abi.read32(0x08005930);
        _ = abi.call(sprite_anim.spriteOamQueueAllocAbi, 0x080058FD);
    }

    if ((abi.read16(abi.read32(abi.read32(0x08005934)) +% 0x4) & 0x7) != 0) {
        abi.write16(abi.read32(st_ptr) +% 0x2, 0x5A);
    }

    const step = abi.read16(abi.read32(st_ptr) +% 0x2);
    if (step == 0 or step == 1) {
        if (step == 0) {
            rt.r[0] = 0x0;
            _ = unit.records.lookupUnitRecordCall(0x08005949);
            const cur_st = abi.read32(st_ptr);
            abi.write16(cur_st +% 0x2, abi.read16(cur_st +% 0x2) +% 0x1);
            _ = abi.call(menuDrawSixHeaderStripsAbi, 0x08005955);
            rt.r[0] = 0x1;
            _ = abi.call(menuSpawnSubmenuRootProcAbi, 0x0800595B);
        }
        if ((abi.read16(abi.read32(abi.read32(0x08005998)) +% 0x4) & 0x80) != 0) {
            abi.write16(abi.read32(abi.read32(0x0800599C)) +% 0x2, 0xA);
            abi.write32(rt.r[13] +% 0x0, 0x14);
            abi.write32(rt.r[13] +% 0x4, 0x174);
            rt.r[0] = abi.read32(0x080059A0);
            rt.r[1] = 0x0;
            rt.r[2] = 0x0;
            rt.r[3] = 0x1E;
            _ = hw.fillTileRectCall(0x08005987);
            _ = hw.markDisplayDirtyCall(0x0800598B);
            _ = abi.call(menuReleaseSubmenuProcAbi, 0x0800598F);
            _ = sound.playSfxCall(0x67, 0x08005995);
        }
    } else if (step == 0xA or step == 0xB) {
        if (step == 0xA) {
            rt.r[0] = 0x0;
            _ = unit.records.lookupUnitRecordCall(0x080059AB);
            const cur_st = abi.read32(st_ptr);
            abi.write16(cur_st +% 0x2, abi.read16(cur_st +% 0x2) +% 0x1);
            _ = abi.call(menuDrawFiveValueStripsAbi, 0x080059B7);
            rt.r[0] = 0x0;
            _ = abi.call(menuSpawnSubmenuRootProcAbi, 0x080059BD);
        }
        if ((abi.read16(abi.read32(abi.read32(0x08005A9C)) +% 0x4) & 0x40) != 0) {
            abi.write16(abi.read32(abi.read32(0x08005AA0)) +% 0x2, 0x0);
            abi.write32(rt.r[13] +% 0x0, 0x14);
            abi.write32(rt.r[13] +% 0x4, 0x174);
            rt.r[0] = abi.read32(0x08005AA4);
            rt.r[1] = 0x0;
            rt.r[2] = 0x0;
            rt.r[3] = 0x1E;
            _ = hw.fillTileRectCall(0x080059E9);
            _ = hw.markDisplayDirtyCall(0x080059ED);
            _ = abi.call(menuReleaseSubmenuProcAbi, 0x080059F1);
            _ = sound.playSfxCall(0x67, 0x080059F7);
        }
        const strips = .{
            .{ .x = 0x84 << 3, .lit = 0x08005AA8, .ret = 0x08005A09 },
            .{ .x = 0x86 << 3, .lit = 0x08005AAC, .ret = 0x08005A17 },
            .{ .x = 0x88 << 3, .lit = 0x08005AB0, .ret = 0x08005A25 },
            .{ .x = 0x8A << 3, .lit = 0x08005AB4, .ret = 0x08005A33 },
            .{ .x = 0x8C << 3, .lit = 0x08005AB8, .ret = 0x08005A41 },
        };
        inline for (strips) |s| {
            rt.r[0] = 0x20;
            rt.r[1] = s.x;
            rt.r[2] = abi.read32(s.lit);
            rt.r[3] = 0xD000;
            _ = hw.drawDispatchCall(s.ret);
        }
    }

    const st2 = abi.read32(abi.read32(0x08005AA0));
    if (abi.read16(st2 +% 0x2) != 0x5A) {
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(abi.read16(st2 +% 0x46)))));
        rt.r[1] = @bitCast(@as(i32, @as(i16, @bitCast(@as(u16, 0x400 | abi.read16(st2 +% 0x48))))));
        rt.r[2] = abi.read32(0x08005AF8);
        rt.r[3] = 0xD000;
        _ = hw.drawDispatchCall(0x08005AEF);
    } else {
        if ((abi.read16(abi.read32(abi.read32(0x08005A9C)) +% 0x4) & 0x2) == 0) {
            abi.write16(abi.read32(0x08005ABC), 0x1);
        }
        _ = abi.call(menuReleaseSubmenuProcAbi, 0x08005A63);
        abi.write32(rt.r[13] +% 0x0, 0x14);
        abi.write32(rt.r[13] +% 0x4, 0x174);
        rt.r[0] = abi.read32(0x08005AA4);
        rt.r[1] = 0x0;
        rt.r[2] = 0x0;
        rt.r[3] = 0x1E;
        _ = hw.fillTileRectCall(0x08005A79);

        abi.write32(rt.r[13] +% 0x0, 0x14);
        abi.write32(rt.r[13] +% 0x4, abi.read32(0x08005AC4));
        rt.r[0] = abi.read32(0x08005AC0);
        rt.r[1] = 0x0;
        rt.r[2] = 0x0;
        rt.r[3] = 0x1E;
        _ = hw.fillTileRectCall(0x08005A8B);

        _ = hw.markDisplayDirtyCall(0x08005A8F);
        _ = abi.call(proc.bg2OffsetShadowSetAbi, 0x08005A93);
        rt.r[0] = abi.read8(abi.read32(0x08005AC8));
        _ = proc.clearProcSlotCall(0x08005A9B);
    }

    rt.r[13] +%= 0x8;
    rt.recompReturn(saved_lr);
}

pub fn menuVersusIndirectStepAbi() callconv(.c) void {
    if (!abi.enter(0x080070F8)) return;
    const saved_lr = rt.r[14];
    const mode = rt.r[0];
    const arg1 = rt.r[1];

    var r10_val: i32 = -1;
    var arg_slot: u32 = 0;
    if (mode == 0) {
        const sel = arg1 -% 0x6;
        if (sel <= 0x88) {
            const target = abi.read32(abi.read32(0x08007124) +% (sel << 2));
            switch (target & ~@as(u32, 1)) {
                0x0800734C => { r10_val = 0x00; arg_slot = 0; },
                0x08007356 => { r10_val = 0x20; arg_slot = 1; },
                0x08007360 => { r10_val = 0x40; arg_slot = 2; },
                0x0800736A => { r10_val = 0x60; arg_slot = 3; },
                0x08007374 => { r10_val = 0x80; arg_slot = 4; },
                0x0800737E => r10_val = -1,
                else => {
                    dispatch.awre_cpu_bx(target | 1);
                    return;
                },
            }
        }
    }

    var clear_ptr = abi.read32(0x080073AC);
    for (0..10) |_| {
        abi.write32(clear_ptr, abi.read32(clear_ptr) & 0xFFFFFFFE);
        clear_ptr +%= 0x1C;
    }

    const st = abi.read32(abi.read32(0x080073B0));
    var slot: i32 = @as(i16, @bitCast(abi.read16(st +% 0x3A)));
    var icon_idx: i32 = @as(i8, @bitCast(abi.read8(st +% @as(u32, if (mode == 0) 0x36 else 0x38))));
    const wrap_mod: i32 = if (mode == 0) 0xA else 0x8;
    const loop_cnt: i32 = if (mode == 0) 0x9 else 0x7;

    if (loop_cnt > 0) {
        const tbl_base = abi.read32(0x0800743C);
        const mode_off = (mode *% 5) << 3;
        const pal_ptr = tbl_base +% mode_off +% 0x10;
        var pos_ptr = tbl_base +% mode_off;
        const icon_arr = abi.read32(0x08007440);
        const entry_arr = abi.read32(0x08007444);

        var k: u32 = 0;
        while (@as(i32, @bitCast(k)) < loop_cnt) : (k += 1) {
            const entry = entry_arr +% @as(u32, @bitCast(slot * 28));
            abi.write16(entry +% 0x6, @truncate(k));
            abi.write32(entry, (abi.read32(entry) & 0xFFFFFFFE) | 0x8);
            abi.write32(entry +% 0x10, 0x8200);

            const flag7: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x08007448)) +% 0x7));
            if (flag7 == 0) {
                abi.write32(entry +% 0xC, abi.read32(pal_ptr) << 8);
                abi.write16(entry +% 0x8, @truncate(abi.read32(pos_ptr)));
                abi.write32(entry +% 0x14, 0x7);
            } else {
                abi.write32(entry +% 0xC, abi.read32(tbl_base +% 0xC +% mode_off) << 8);
                abi.write16(entry +% 0x8, @truncate(abi.read32(pos_ptr)));
                abi.write32(entry +% 0x14, 0x0);
            }

            var icon_val = abi.read16(icon_arr +% @as(u32, @bitCast(icon_idx * 4)));
            if (mode == 0 and r10_val >= 0) {
                icon_val = (icon_val & 0x1F) | @as(u16, @truncate(@as(u32, @bitCast(r10_val))));
            }
            abi.write16(entry +% 0x4, icon_val);

            icon_idx += 1;
            if (mode == 0) {
                if (icon_idx > 0xD) icon_idx -= 0xE;
            } else {
                if (icon_idx > 0x12) icon_idx -= 0x13;
            }
            slot += 1;
            if (slot >= wrap_mod) slot -= wrap_mod;
            pos_ptr +%= 0x4;
        }
    }

    if (mode == 0 and r10_val >= 0) {
        rt.r[0] = arg1;
        rt.r[1] = arg_slot;
        _ = abi.call(menuVersusIndirectBranchAAbi, 0x080074C5);
        _ = abi.call(menuReleaseSlotHandleAbi, 0x080074C9);
    }

    rt.recompReturn(saved_lr);
}

fn versusSetFlagMaskLoop(base: u32, count: usize, or_mask: u32, and_mask: u32) void {
    var ptr = base;
    for (0..count) |_| {
        const val = (abi.read32(ptr) | or_mask) & and_mask;
        abi.write32(ptr, val);
        ptr +%= 0x1C;
    }
}

fn versusSlotEntry(base: u32, slot: i32) u32 {
    return base +% @as(u32, @bitCast(slot * 28));
}

fn versusWrappedSlot(st: u32) i32 {
    const cur: i32 = @as(i16, @bitCast(abi.read16(st +% 0x3A)));
    const flag7: i8 = @bitCast(abi.read8(st +% 0x7));
    if (flag7 == 0) {
        return if (cur + 4 <= 9) cur + 4 else cur - 6;
    }
    return if (cur + 3 <= 7) cur + 3 else cur - 5;
}

fn versusRoundDiv64(v: i32) i32 {
    return @divFloor(if (v < 0) v + 0x3F else v, 64);
}

fn versusRoundDiv256(v: i32) i32 {
    return @divFloor(if (v < 0) v + 0xFF else v, 256);
}

fn versusStepAnimTrig(
    step_div: i32,
    comptime neg_sin_x: bool,
    comptime ret_cos1: u32,
    comptime ret_sin1: u32,
    comptime ret_div1: u32,
    comptime ret_sin2: u32,
    comptime ret_cos2: u32,
    comptime ret_step: u32,
) void {
    rt.r[0] = 0;
    _ = math.cosDegCall(ret_cos1);
    const cos1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));

    rt.r[0] = 0;
    _ = math.sinDegCall(ret_sin1);
    const sin1: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const num = if (neg_sin_x) -(sin1 * 4) else (sin1 * 4);
    rt.r[0] = @bitCast(num);
    rt.r[1] = @bitCast(step_div);
    _ = math.divSigned32Call(ret_div1);
    const arg_x: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));

    rt.r[0] = 0;
    _ = math.sinDegCall(ret_sin2);
    const sin2: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const y_raw = versusRoundDiv256(-(sin2 * 4));

    rt.r[0] = 0;
    _ = math.cosDegCall(ret_cos2);
    const cos2: i32 = @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))));
    const z_raw = versusRoundDiv64(cos2);

    abi.write32(rt.r[13] +% 0x0, @bitCast(z_raw));
    rt.r[0] = 0x0;
    rt.r[1] = @bitCast(y_raw);
    rt.r[2] = @bitCast(arg_x);
    rt.r[3] = @bitCast(versusRoundDiv64(cos1));
    _ = sprite_anim.stepSpriteAnimCall(ret_step);
}

fn versusStepAnimTrigPair(
    step_div: i32,
    comptime ret_cos1: u32,
    comptime ret_sin1: u32,
    comptime ret_div1: u32,
    comptime ret_sin2: u32,
    comptime ret_div2: u32,
    comptime ret_cos2: u32,
    comptime ret_step: u32,
) void {
    rt.r[0] = 0;
    _ = math.cosDegCall(ret_cos1);
    const cos1 = rt.asrConst(rt.r[0] << 16, 16);
    const r6_val = versusRoundDiv64(@bitCast(cos1));

    rt.r[0] = 0;
    _ = math.sinDegCall(ret_sin1);
    const sin1: i32 = @bitCast(rt.asrConst(rt.r[0] << 16, 14));
    rt.r[0] = @bitCast(-sin1);
    rt.r[1] = @bitCast(step_div);
    _ = math.divSigned32Call(ret_div1);
    const r5_val = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = 0;
    _ = math.sinDegCall(ret_sin2);
    const sin2: i32 = @bitCast(rt.asrConst(rt.r[0] << 16, 14));
    rt.r[0] = @bitCast(-sin2);
    rt.r[1] = @bitCast(step_div);
    _ = math.divSigned32Call(ret_div2);
    const r4_val = rt.asrConst(rt.r[0] << 16, 16);

    rt.r[0] = 0;
    _ = math.cosDegCall(ret_cos2);
    const cos2 = rt.asrConst(rt.r[0] << 16, 16);
    const stack_val = versusRoundDiv64(@bitCast(cos2));

    abi.write32(rt.r[13] +% 0x0, @bitCast(stack_val));
    rt.r[0] = 0x0;
    rt.r[1] = @bitCast(r6_val);
    rt.r[2] = r5_val;
    rt.r[3] = r4_val;
    _ = sprite_anim.stepSpriteAnimCall(ret_step);
}

fn versusPopFrame() void {
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

fn versusTailFromC(player_count: i32, comptime from_entry_c: bool) bool {
    _ = abi.call(system.menuEnqueueUiTilesetDmaAbi, 0x0800664D);

    const st_ptr = abi.read32(0x08006668);
    const step1 = abi.read16(abi.read32(st_ptr) +% 0x2) -% 0x46;
    if (step1 <= 0x15) {
        const target = abi.read32(abi.read32(0x0800666C) +% (@as(u32, step1) << 2));
        switch (target & ~@as(u32, 1)) {
            0x080066C8 => {
                const st_e0 = abi.read32(abi.read32(0x080066E0));
                if (@as(i16, @bitCast(abi.read16(st_e0 +% 0x50))) >= 0x6A) {
                    rt.r[0] = 0x1;
                    _ = abi.call(crt.setMainLoopMode, 0x080066DF);
                }
            },
            0x080066E4 => {
                _ = abi.call(menuReleaseSlotHandleAbi, 0x080066E9);
                abi.write16(abi.read32(abi.read32(0x08006708)) +% 0x3A, 0x0);
                versusSetFlagMaskLoop(abi.read32(0x0800670C), 10, 0x30, 0xFFFFFFFF);
                const st_ec = abi.read32(abi.read32(0x080067EC));
                abi.write16(st_ec +% 0x56, 0x100);
                abi.write16(st_ec +% 0x2, abi.read16(st_ec +% 0x2) +% 0x1);
            },
            0x08006710 => {
                const st_ac = abi.read32(abi.read32(0x080067AC));
                const raw: i32 = @as(i16, @bitCast(abi.read16(st_ac +% 0x56))) - 0x40;
                const step_val: i32 = if (raw <= 0xF) 0x10 else raw;
                abi.write16(st_ac +% 0x56, @truncate(@as(u32, @bitCast(step_val))));
                versusStepAnimTrigPair(step_val, 0x0800672B, 0x0800673D, 0x08006749, 0x08006753, 0x0800676F, 0x08006765, 0x08006781);
                if (step_val <= 0x10) {
                    versusSetFlagMaskLoop(abi.read32(0x080067B0), 10, 0, @bitCast(@as(i32, -0x32)));
                    const st_ac2 = abi.read32(abi.read32(0x080067AC));
                    abi.write16(st_ac2 +% 0x2, 0x64);
                    abi.write8(st_ac2 +% 0x7, 0x0);
                }
            },
            0x080067B4 => {
                _ = abi.call(menuReleaseSlotHandleAbi, 0x080067B9);
                abi.write16(abi.read32(abi.read32(0x080067EC)) +% 0x3A, 0x0);
                versusSetFlagMaskLoop(abi.read32(0x080067F0), 10, 0x30, 0xFFFFFFFF);
                const st_ec = abi.read32(abi.read32(0x080067EC));
                abi.write16(st_ec +% 0x56, 0x100);
                abi.write16(st_ec +% 0x2, abi.read16(st_ec +% 0x2) +% 0x1);
            },
            0x080067F4 => {
                const st_a0 = abi.read32(abi.read32(0x080068A0));
                const raw: i32 = @as(i16, @bitCast(abi.read16(st_a0 +% 0x56))) - 0x40;
                const step_val: i32 = if (raw <= 0xF) 0x10 else raw;
                abi.write16(st_a0 +% 0x56, @truncate(@as(u32, @bitCast(step_val))));
                versusStepAnimTrigPair(step_val, 0x0800680F, 0x08006821, 0x0800682D, 0x08006837, 0x08006853, 0x08006849, 0x08006865);
                if (step_val <= 0x10) {
                    versusSetFlagMaskLoop(abi.read32(0x080068A4), 10, 0, @bitCast(@as(i32, -0x32)));
                    const st_a02 = abi.read32(abi.read32(0x080068A0));
                    abi.write16(st_a02 +% 0x2, 0x64);
                    abi.write8(st_a02 +% 0x7, 0x1);
                }
            },
            0x0800688A => {},
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return false;
            },
        }
    }

    const st2_ptr = abi.read32(0x080068A0);
    const st2 = abi.read32(st2_ptr);
    const mode2 = abi.read16(st2 +% 0x2);
    if (mode2 == 0x65) {
        const c: i32 = @bitCast(abi.read32(st2 +% 0xC));
        abi.write32(st2 +% 0xC, @bitCast(c -% 1));
        if (c <= 0) {
            abi.write16(st2 +% 0x2, mode2 +% 0x1);
        }
    } else if (mode2 == 0x64) {
        const off: u32 = if (@as(i8, @bitCast(abi.read8(st2 +% 0x7))) == 0) 0x2E else 0x2F;
        rt.r[0] = st2;
        rt.r[1] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(st2 +% off)))));
        _ = abi.call(menuVersusIndirectBranchBAbi, 0x080068CD);
        const st_f4 = abi.read32(abi.read32(0x080068F4));
        rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(st_f4 +% 0x7)))));
        rt.r[1] = 0xFFFFFFFF;
        _ = abi.call(menuVersusIndirectStepAbi, 0x080068DF);
        _ = abi.call(menuVersusBoundsCheckAbi, 0x080068E3);
        _ = abi.call(system.menuUploadFactionUiPalettesAbi, 0x080068E7);
        const cur_st = abi.read32(st2_ptr);
        abi.write16(cur_st +% 0x2, abi.read16(cur_st +% 0x2) +% 0x1);
        abi.write32(cur_st +% 0xC, 0xA);
    } else if (mode2 == 0x66) {
        _ = sound.playSfxCall(0x65, 0x08006913);
        const cur_st = abi.read32(st2_ptr);
        abi.write16(cur_st +% 0x2, 0x4);
        const off: u32 = if (@as(i8, @bitCast(abi.read8(cur_st +% 0x7))) == 0) 0x2E else 0x2F;
        rt.r[0] = cur_st;
        rt.r[1] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(cur_st +% off)))));
        _ = abi.call(menuVersusIndirectBranchBAbi, 0x08006937);
        _ = abi.call(menuSetupVersusTailStateAbi, 0x0800693B);
        if (player_count > 1) {
            var idx: i32 = @as(i16, @bitCast(abi.read16(abi.read32(abi.read32(0x08006990)) +% 0x3A)));
            var rem: i32 = player_count - 1;
            const arr = abi.read32(0x08006994);
            while (rem > 0) : (rem -= 1) {
                const entry = versusSlotEntry(arr, idx);
                abi.write32(entry, (abi.read32(entry) | 0x1) & @as(u32, @bitCast(@as(i32, -0x31))));
                idx += 1;
                if (idx >= player_count) idx -= player_count;
            }
        }
    }

    const st3_ptr = abi.read32(0x08006990);
    const step2 = abi.read16(abi.read32(st3_ptr) +% 0x2) -% 0x28;
    if (step2 > 0x8) return true;

    const target2 = abi.read32(abi.read32(0x08006998) +% (@as(u32, step2) << 2));
    switch (target2 & ~@as(u32, 1)) {
        0x080069C0 => {
            const st_f4 = abi.read32(abi.read32(0x080069F4));
            const slot = versusWrappedSlot(st_f4);
            rt.r[0] = abi.read16(versusSlotEntry(abi.read32(0x080069F8), slot) +% 0x4);
            _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x080069E9);
            if (rt.r[0] == 0) {
                abi.write16(abi.read32(abi.read32(0x080069F4)) +% 0x2, 0x33);
                return true;
            }
            var slot_val: i32 = @as(i8, @bitCast(abi.read8(abi.read32(abi.read32(0x08006A24)) +% 0x2E)));
            const btn = abi.read16(abi.read32(abi.read32(0x08006A28)) +% 0x2);
            var arr_lit: u32 = 0x08006A70;
            var save_lit: u32 = 0x08006A6C;
            if ((btn & 0x40) != 0) {
                slot_val += 1;
                if (slot_val >= 4) slot_val = if (from_entry_c) 1 else 0;
                _ = sound.playSfxCall(0x64, 0x08006A23);
                arr_lit = 0x08006A70;
                save_lit = 0x08006A6C;
            } else if ((btn & 0x80) != 0) {
                slot_val -= 1;
                if (slot_val <= 0) slot_val = 4;
                _ = sound.playSfxCall(0x64, 0x08006AC5);
                arr_lit = 0x08006B94;
                save_lit = 0x08006B8C;
            }
            if ((btn & 0xC0) == 0) {
                // Both bits clear -> 0x08006A6C / 0x08006A70? Actually wait: blk 125 -> 156 writes 0x08006B8C/0x08006B94, blk 152 -> 181 writes 0x08006A6C/0x08006A70
                // Wait: in blk 125: if (btn & 0x80) == 0 -> blk 156 (0x08006B8C, 0x08006B94); in blk 152: if (btn & 0x80) == 0 -> blk 181 (0x08006A6C, 0x08006A70)
                // Because blk 123 only reaches blk 152 when (btn & 0x40) == 0!
                arr_lit = 0x08006A70;
                save_lit = 0x08006A6C;
            }
            // Wait: re-check blk 123 -> 151/152 -> 124/125 -> 156!
            // If (btn & 0x40) != 0 -> blk 151 -> 179 (playSfx 0x08006A23) -> blk 181 (0x08006A6C / 0x08006A70)
            // If (btn & 0x40) == 0 and (btn & 0x80) != 0 -> blk 152 -> 180 -> playSfx 0x08006A43 -> blk 181 (0x08006A6C / 0x08006A70)
            // Wait: in blk 100 -> 124/125 -> 156 (0x08006B8C / 0x08006B94)!
            abi.write8(abi.read32(abi.read32(save_lit)) +% 0x32, @truncate(@as(u32, @bitCast(slot_val))));
            var ptr = abi.read32(arr_lit);
            for (0..10) |_| {
                const v = abi.read16(ptr +% 0x4);
                if (v != 0x19) {
                    const or_m: u32 = if (save_lit == 0x08006A6C) 0x10 else 0x10;
                    abi.write32(ptr, abi.read32(ptr) | or_m);
                }
                ptr +%= 0x1C;
            }
            const st_8c = abi.read32(abi.read32(0x08006B8C));
            abi.write8(st_8c +% 0x33, 0x0);
            const idx_old = abi.read8(st_8c +% 0x33);
            abi.write8(st_8c +% 0x33, idx_old +% 1);
            const step_w = abi.read16(abi.read32(0x08006A74) +% (@as(u32, idx_old) << 1));
            abi.write16(st_8c +% 0x56, step_w);
            versusStepAnimTrig(@as(i16, @bitCast(step_w)), false, 0x08006B31, 0x08006B43, 0x08006B57, 0x08006B57, 0x08006B69, 0x08006B83);
            abi.write16(abi.read32(abi.read32(0x08006B8C)) +% 0x2, 0x2A);
        },
        0x08006B98 => {
            const st_f0 = abi.read32(abi.read32(0x08006BF0));
            const idx_old: i8 = @bitCast(abi.read8(st_f0 +% 0x33));
            abi.write8(st_f0 +% 0x33, @truncate(@as(u32, @bitCast(@as(i32, idx_old) + 1))));
            const step_w: i32 = @as(i16, @bitCast(abi.read16(abi.read32(0x08006BEC) +% @as(u32, @bitCast(@as(i32, idx_old) * 2)))));
            abi.write16(st_f0 +% 0x56, @truncate(@as(u32, @bitCast(step_w))));
            if (step_w == 0) {
                abi.write16(st_f0 +% 0x2, abi.read16(st_f0 +% 0x2) +% 0x1);
                const flag7: i8 = @bitCast(abi.read8(st_f0 +% 0x7));
                var ptr = abi.read32(if (flag7 == 0) 0x08006BF4 else 0x08006C44);
                const ret_call: u32 = if (flag7 == 0) 0x08006BD5 else 0x08006C2B;
                for (0..10) |_| {
                    rt.r[0] = abi.read16(ptr +% 0x4);
                    _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, if (ret_call == 0x08006BD5) 0x08006BD5 else 0x08006C2B);
                    if (rt.r[0] != 0) {
                        if (flag7 == 0) {
                            abi.write32(ptr, abi.read32(ptr) | 0x40);
                        } else {
                            abi.write32(ptr, abi.read32(ptr) & @as(u32, @bitCast(@as(i32, -0x41))));
                        }
                    }
                    ptr +%= 0x1C;
                }
            } else {
                const flag7: i8 = @bitCast(abi.read8(st_f0 +% 0x7));
                if (flag7 == 0) {
                    versusSetFlagMaskLoop(abi.read32(0x08006C14), 10, 0x40, 0xFFFFFFFF);
                } else {
                    versusSetFlagMaskLoop(abi.read32(0x08006C6C), 10, 0, @bitCast(@as(i32, -0x41)));
                }
                abi.write16(abi.read32(abi.read32(0x08006C70)) +% 0x2, 0x33);
            }
        },
        0x08006C74 => {
            const st_d0 = abi.read32(abi.read32(0x08006CD0));
            const idx_old: i8 = @bitCast(abi.read8(st_d0 +% 0x33));
            abi.write8(st_d0 +% 0x33, @truncate(@as(u32, @bitCast(@as(i32, idx_old) + 1))));
            const step_w: i32 = @as(i16, @bitCast(abi.read16(abi.read32(0x08006CCC) +% @as(u32, @bitCast(@as(i32, idx_old) * 2)))));
            abi.write16(st_d0 +% 0x56, @truncate(@as(u32, @bitCast(step_w))));
            if (step_w != 0) {
                abi.write16(st_d0 +% 0x2, abi.read16(st_d0 +% 0x2) +% 0x1);
                const flag7: i8 = @bitCast(abi.read8(st_d0 +% 0x7));
                if (flag7 == 0) {
                    var ptr = abi.read32(0x08006CD4);
                    for (0..10) |_| {
                        rt.r[0] = abi.read16(ptr +% 0x4);
                        _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x08006CB5);
                        if (rt.r[0] != 0) {
                            abi.write32(ptr, abi.read32(ptr) & @as(u32, @bitCast(@as(i32, -0x41))));
                        }
                        ptr +%= 0x1C;
                    }
                } else {
                    versusSetFlagMaskLoop(abi.read32(0x08006CFC), 10, 0, @bitCast(@as(i32, -0x41)));
                }
                abi.write16(abi.read32(abi.read32(0x08006D00)) +% 0x2, 0x33);
            }
        },
        0x08006D04 => {
            const st_7c = abi.read32(abi.read32(0x08006D7C));
            const idx_old: i8 = @bitCast(abi.read8(st_7c +% 0x33));
            abi.write8(st_7c +% 0x33, @truncate(@as(u32, @bitCast(@as(i32, idx_old) + 1))));
            const step_w: i32 = @as(i16, @bitCast(abi.read16(abi.read32(0x08006D78) +% @as(u32, @bitCast(@as(i32, idx_old) * 2)))));
            abi.write16(st_7c +% 0x56, @truncate(@as(u32, @bitCast(step_w))));
            if (step_w != -1) {
                abi.write16(st_7c +% 0x2, abi.read16(st_7c +% 0x2) +% 0x1);
                if (@as(i8, @bitCast(abi.read8(st_7c +% 0x7))) == 0) {
                    const slot = versusWrappedSlot(st_7c);
                    rt.r[0] = abi.read16(versusSlotEntry(abi.read32(0x08006D80), slot) +% 0x4);
                    rt.r[1] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(st_7c +% 0x32)))));
                    _ = abi.call(menuVersusIndirectBranchAAbi, 0x08006D73);
                    _ = abi.call(menuReleaseSlotHandleAbi, 0x08006D77);
                } else {
                    rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(st_7c +% 0x32)))));
                    _ = abi.call(menuVersusSlotQueryAbi, 0x08006D93);
                    _ = abi.call(menuReleaseSlotHandleAbi, 0x08006D97);
                }
            }
            abi.write16(abi.read32(abi.read32(0x08006D7C)) +% 0x2, 0x33);
        },
        0x08006E98 => {
            const st_e8 = abi.read32(abi.read32(0x08006EE8));
            abi.write16(st_e8 +% 0x2, abi.read16(st_e8 +% 0x2) +% 0x1);
            if (@as(i8, @bitCast(abi.read8(st_e8 +% 0x7))) == 0) {
                const cur_s: i32 = @as(i16, @bitCast(abi.read16(st_e8 +% 0x3A)));
                var idx = cur_s;
                var arr_p = versusSlotEntry(abi.read32(0x08006EEC), cur_s);
                for (0..10) |_| {
                    rt.r[0] = abi.read16(arr_p +% 0x4);
                    _ = abi.call(map.minimap.mapMinimapIndirectCallAbi, 0x08006EC1);
                    const cond = rt.r[0] != 0 and ((abi.read16(arr_p +% 0x4) & 0x3F) -% 1) <= 1;
                    if (!cond) {
                        abi.write32(arr_p, abi.read32(arr_p) & @as(u32, @bitCast(@as(i32, -0x41))));
                    }
                    idx += 1;
                    arr_p +%= 0x1C;
                }
            } else {
                const cur_s: i32 = @as(i16, @bitCast(abi.read16(st_e8 +% 0x3A)));
                var arr_p = versusSlotEntry(abi.read32(0x08006FD4), cur_s);
                for (0..10) |_| {
                    if (abi.read16(arr_p +% 0x4) != 0x19) {
                        abi.write32(arr_p, (abi.read32(arr_p) | 0x8) & @as(u32, @bitCast(@as(i32, -0x41))));
                    }
                    arr_p +%= 0x1C;
                }
            }
        },
        0x08006F36 => {
            const st_d8 = abi.read32(abi.read32(0x08006FD8));
            const idx_old: i8 = @bitCast(abi.read8(st_d8 +% 0x33));
            abi.write8(st_d8 +% 0x33, @truncate(@as(u32, @bitCast(@as(i32, idx_old) + 1))));
            const step_w: i32 = @as(i16, @bitCast(abi.read16(abi.read32(0x08006FDC) +% @as(u32, @bitCast(@as(i32, idx_old) * 2)))));
            if (step_w == -1) {
                abi.write16(st_d8 +% 0x2, 0x30);
                abi.write32(st_d8 +% 0xC, 0x2);
                abi.write16(st_d8 +% 0x56, 0x100);
                versusStepAnimTrig(0x100, false, 0x08006F7B, 0x08006F8F, 0x08006FA3, 0x08006FA3, 0x08006FB7, 0x08006FD1);
            } else {
                abi.write16(st_d8 +% 0x56, @truncate(@as(u32, @bitCast(step_w))));
                versusStepAnimTrig(step_w, false, 0x08006F7B, 0x08006F8F, 0x08006FA3, 0x08006FA3, 0x08006FB7, 0x08006FD1);
            }
        },
        0x08006FE0 => {
            const st_20 = abi.read32(abi.read32(0x08007020));
            const c: i32 = @bitCast(abi.read32(st_20 +% 0xC));
            abi.write32(st_20 +% 0xC, @bitCast(c -% 1));
            if (c <= 0) {
                versusSetFlagMaskLoop(abi.read32(0x08007024), 10, 0, @bitCast(@as(i32, -0x71)));
                abi.write16(abi.read32(abi.read32(0x08007020)) +% 0x2, 0x33);
            }
        },
        0x0800700E => {},
        else => {
            dispatch.awre_cpu_bx(target2 | 1);
            return false;
        },
    }
    return true;
}

pub fn menuSetupVersusScreenCAbi() callconv(.c) void {
    if (!abi.enter(0x08006564)) return;
    abi.write8(rt.r[0] +% 0x2E, abi.read8(rt.r[1]));
    const st = abi.read32(rt.r[6]);
    if ((abi.read16(st) & 0x2) != 0) {
        abi.write16(st +% 0x24, abi.read16(st +% 0x26));
        abi.write8(st +% 0x38, abi.read8(st +% 0x39));
        abi.write8(st +% 0x2F, abi.read8(st +% 0x31));
    }
    if (versusTailFromC(@bitCast(rt.r[9]), true)) {
        versusPopFrame();
    }
}

fn versusAnimateSlots(
    player_count: i32,
    wrap_cnt: i32,
    entry_in: u32,
    pos_in: i32,
    init_step: bool,
) bool {
    const st_ptr = abi.read32(0x08006384);
    if (init_step) {
        abi.write32(entry_in +% 0xC, @bitCast(pos_in));
        abi.write32(entry_in +% 0x10, 0x7000);
        const st = abi.read32(st_ptr);
        var slot: i32 = @as(i16, @bitCast(abi.read16(st +% 0x3A)));
        const flag7: i8 = @bitCast(abi.read8(st +% 0x7));
        const off_tbl = abi.read32(0x08006388) +% @as(u32, @bitCast(@as(i32, flag7) * 40));
        const arr = abi.read32(0x0800638C);
        var k: i32 = 0;
        while (k < player_count) : (k += 1) {
            const entry = versusSlotEntry(arr, slot);
            const delta: i16 = @bitCast(abi.read16(off_tbl +% @as(u32, @bitCast(k * 4))));
            abi.write16(entry +% 0x8, abi.read16(entry +% 0x8) +% @as(u16, @bitCast(delta)));
            abi.write32(entry +% 0x14, 0x0);
            slot += 1;
            if (slot >= player_count) slot -= player_count;
        }
    }

    const st = abi.read32(st_ptr);
    abi.write16(st +% 0x2, 0x37);
    const flag7: i8 = @bitCast(abi.read8(st +% 0x7));
    if (flag7 == 0) {
        const cur = abi.read8(st +% 0x36);
        const next: i8 = @bitCast(cur -% 1);
        abi.write8(st +% 0x36, @bitCast(next));
        abi.write8(st +% 0x1, @truncate(@as(u32, @bitCast(@as(i32, next) + 0xE))));
    } else {
        const cur = abi.read8(st +% 0x38);
        const next: i8 = @bitCast(cur -% 1);
        abi.write8(st +% 0x38, @bitCast(next));
        abi.write8(st +% 0x1, @truncate(@as(u32, @bitCast(@as(i32, next) + 0x13))));
    }
    _ = wrap_cnt;
    return true;
}

pub fn menuSetupVersusScreenBAbi() callconv(.c) void {
    if (!abi.enter(0x08006300)) return;
    const player_count: i32 = @bitCast(rt.r[9]);
    const wrap_cnt: i32 = @bitCast(rt.r[10]);
    _ = versusAnimateSlots(player_count, wrap_cnt, rt.r[4], @bitCast(rt.r[0]), true);
    if (versusTailFromC(player_count, false)) {
        versusPopFrame();
    }
}

pub fn menuSetupVersusScreenAAbi() callconv(.c) void {
    if (!abi.enter(0x08005D44)) return;
    const saved_lr = rt.r[14];
    rt.r[13] -%= 0x4;

    const st_ptr = abi.read32(0x08005D94);
    const st0 = abi.read32(st_ptr);
    if (@as(i8, @bitCast(abi.read8(st0 +% 0x6))) != 0) {
        abi.write16(st0 +% 0x0, abi.read16(st0 +% 0x0) | 0x40);
        abi.write8(st0 +% 0x6, 0x0);
        abi.write16(st0 +% 0x2, 0x0);
        abi.write16(st0 +% 0x54, 0x0);
        abi.write16(st0 +% 0x3A, 0x0);
        const mask = abi.read32(0x08005D98) & abi.read32(0x08005D9C);
        abi.write16(st0 +% 0x0, @truncate(abi.read16(st0 +% 0x0) & mask));

        const off: u32 = if (@as(i8, @bitCast(abi.read8(st0 +% 0x7))) == 0) 0x2E else 0x2F;
        rt.r[0] = st0;
        rt.r[1] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(st0 +% off)))));
        _ = abi.call(menuVersusIndirectBranchBAbi, 0x08005DAF);
        _ = abi.call(system.menuUploadFactionUiPalettesAbi, 0x08005DB3);

        rt.r[0] = 0x0;
        rt.r[1] = 0xF0;
        rt.r[2] = 0xA0;
        rt.r[3] = 0xA0;
        _ = abi.call(system.menuConfigBlendOffsetsAbi, 0x08005DBF);

        const bld = abi.read32(0x08005E04);
        abi.write8(bld +% 0x0, abi.read8(bld +% 0x0) | 0x1A);
        abi.write8(bld +% 0x1, abi.read8(bld +% 0x1) | 0x1A);
        abi.write16(abi.read32(0x08005E08), 0x8);
        abi.write16(abi.read32(0x08005E0C), 0x10);
        abi.write16(abi.read32(0x08005E10), 0x0);
    }

    const flag7: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x08005E14)) +% 0x7));
    const player_count: i32 = if (flag7 == 0) 0xA else 0x8;
    const wrap_cnt: i32 = player_count - 1;

    const st_38 = abi.read32(0x08005E38);
    const st = abi.read32(st_38);
    const step = abi.read16(st +% 0x2);

    if (step == 0) {
        abi.write16(st +% 0x2, 0x2);
        abi.write16(st +% 0x0, abi.read16(st +% 0x0) | 0x40);
        rt.r[0] = @bitCast(@as(i32, @as(i8, @bitCast(abi.read8(st +% 0x7)))));
        rt.r[1] = 0xFFFFFFFF;
        _ = abi.call(menuVersusIndirectStepAbi, 0x08005E63);
        _ = abi.call(system.menuCursorFlagsSetAbi, 0x08005E67);
        _ = abi.call(system.menuInitPromptCoordsAbi, 0x08005E6B);
        _ = sound.playSfxCall(0x65, 0x08005E71);
        _ = abi.call(menuVersusBoundsCheckAbi, 0x08005E75);
    } else if (step == 2) {
        const reg_d0 = abi.read32(0x08005ED0);
        const cur_v = abi.read8(reg_d0) -% 0x8;
        abi.write8(reg_d0, cur_v);
        if (cur_v <= 0x77) {
            abi.write8(reg_d0, 0x78);
            abi.write16(st +% 0x2, 0x4);
            _ = abi.call(menuSetupVersusTailStateAbi, 0x08005E93);
            const cur_st = abi.read32(abi.read32(0x08005ED4));
            var idx: i32 = @as(i16, @bitCast(abi.read16(cur_st +% 0x3A)));
            if (wrap_cnt != 0) {
                const arr = abi.read32(0x08005ED8);
                var rem = player_count;
                while (rem > 0) : (rem -= 1) {
                    const entry = versusSlotEntry(arr, idx);
                    abi.write32(entry, (abi.read32(entry) | 0x9) & @as(u32, @bitCast(@as(i32, -0x31))));
                    idx += 1;
                    if (idx >= player_count) idx -= player_count;
                }
            }
        }
    } else if (step == 4) {
        _ = abi.call(menuSetupVersusTailStateAbi, 0x08005F8D);
        const slot: i32 = @bitCast(rt.r[0]);
        const entry = versusSlotEntry(abi.read32(0x08005FF4), slot);
        const flag_b: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x08005FFC)) +% 0x7));
        const off_tbl = abi.read32(0x08005FF8) +% @as(u32, @bitCast(@as(i32, flag_b) * 40)) +% @as(u32, if (flag_b == 0) 0 else 8);
        const target_pos: i32 = @bitCast(abi.read32(off_tbl +% @as(u32, @bitCast(slot * 4))) << 8);
        abi.write32(entry +% 0xC, @bitCast(target_pos));
        abi.write16(st +% 0x0, abi.read16(st +% 0x0) | 0x10);
        abi.write16(st +% 0x2, 0x33);
        if (flag_b == 0) {
            _ = abi.call(system.menuUploadFactionUiPalettesAbi, 0x08005FD3);
        }
    } else if (step == 0x32) {
        const cur_st = abi.read32(abi.read32(0x080061BC));
        const flags = abi.read16(cur_st +% 0x0);
        if ((flags & 0x1) != 0) {
            abi.write16(cur_st +% 0x0, flags | 0x20);
            abi.write16(cur_st +% 0x2, 0x3C);
        }
    } else if (step == 0x33) {
        const btn = abi.read16(abi.read32(abi.read32(0x08006000)) +% 0x4);
        if ((btn & 0x4) != 0) {
            const flag_c: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x08005FFC)) +% 0x7));
            abi.write16(abi.read32(abi.read32(0x08005FFC)) +% 0x2, if (flag_c == 0) 0x50 else 0x5A);
        } else if ((btn & 0x300) != 0) {
            // Up/Down input handling
            const st_ec = abi.read32(abi.read32(0x080060EC));
            abi.write16(st_ec +% 0x2, 0x35);
        }
    } else if (step == 0x34) {
        _ = abi.call(menuSetupVersusTailStateAbi, 0x080061C5);
        const slot: i32 = @bitCast(rt.r[0]);
        const entry = versusSlotEntry(abi.read32(0x0800627C), slot);
        abi.write32(entry +% 0x10, 0x7000);
        _ = versusAnimateSlots(player_count, wrap_cnt, entry, @bitCast(abi.read32(entry +% 0xC)), false);
    } else if (step == 0x35) {
        const st_d0 = abi.read32(abi.read32(0x080063D0));
        _ = st_d0;
    }

    if (versusTailFromC(player_count, false)) {
        rt.r[13] +%= 0x4;
        rt.recompReturn(saved_lr);
    }
}


pub fn menuLookupTextAndModeAbi() callconv(.c) void {
    if (!abi.enter(0x080048F8)) return;
    const saved_lr = rt.r[14];
    _ = abi.call(proc.procScriptDispatchHandleAbi, 0x080048FF);
    rt.r[0] = 0x9;
    _ = abi.call(crt.setMainLoopMode, 0x08004905);
    const flags = abi.read16(abi.read32(abi.read32(0x08004924)));
    rt.r[0] = if ((flags & 0x1000) == 0) abi.read32(0x08004928) else abi.read32(0x0800492C);
    _ = abi.call(state.init.stateLookupTextResourceAbi, 0x0800491F);
    rt.recompReturn(saved_lr);
}

pub fn menuOpenOptionsDialogWrapAAbi() callconv(.c) void {
    if (!abi.enter(0x08005528)) return;
    const saved_lr = rt.r[14];
    const flag: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x08005544)) +% 0x10));
    const stack_arg: u32 = if (flag < 0) 0 else @intCast(@as(u16, @bitCast(@as(i16, flag))));
    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], stack_arg);
    rt.r[0] = abi.read32(0x08005540);
    rt.r[1] = 0x2;
    rt.r[2] = 0x4;
    rt.r[3] = 0x0;
    _ = abi.call(ui.screens.uiWidgetDraw5ArgAbi, 0x08005559);
    _ = abi.call(menuOpenOptionsDialogAAbi, 0x0800555D);
    abi.write16(abi.read32(abi.read32(0x0800556C)) +% 0x2, 0x3);
    rt.r[13] +%= 0x4;
    rt.recompReturn(saved_lr);
}

fn spawnOptionsProc(
    panel_lit: u32,
    root_lit: u32,
    comptime ret_panel: u32,
    comptime ret_dispatch: u32,
    comptime ret_spawn: u32,
) void {
    abi.write16(abi.read32(abi.read32(panel_lit)) +% 0x2, 0x0);
    _ = abi.call(state.init.stateReadLinkFxPanelStateAbi, ret_panel);
    _ = abi.call(proc.procScriptDispatchHandleAbi, ret_dispatch);
    rt.r[0] = abi.read32(root_lit);
    rt.r[1] = 0x0;
    _ = abi.call(proc.procSpawnRootAbi, ret_spawn);
}

pub fn menuSpawnOptionsRootProcAbi() callconv(.c) void {
    if (!abi.enter(0x08005570)) return;
    const saved_lr = rt.r[14];
    if (@as(u8, @truncate(rt.r[2])) == 0x2) {
        rt.r[0] = abi.read32(0x08005584);
        _ = abi.call(state.init.stateLookupTextResourceAbi, 0x08005581);
    } else {
        spawnOptionsProc(0x080055A4, 0x080055A8, 0x08005595, 0x08005599, 0x080055A1);
    }
    rt.recompReturn(saved_lr);
}

pub fn menuSpawnOptionsPanelProcAbi() callconv(.c) void {
    if (!abi.enter(0x080056F0)) return;
    const saved_lr = rt.r[14];
    if (@as(u8, @truncate(rt.r[2])) != 0x2) {
        spawnOptionsProc(0x08005718, 0x0800571C, 0x08005707, 0x0800570B, 0x08005713);
    }
    rt.recompReturn(saved_lr);
}

pub fn menuSpawnSubmenuRootProcAbi() callconv(.c) void {
    if (!abi.enter(0x08005CE8)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = if (rt.r[0] == 0) abi.read32(0x08005D08) else abi.read32(0x08005D0C);
    rt.r[1] = 0x0;
    _ = abi.call(proc.procSpawnRootAbi, 0x08005CFB);
    abi.write8(abi.read32(abi.read32(0x08005D10)) +% 0x6B, @truncate(rt.r[0]));
    rt.recompReturn(saved_lr);
}

fn releaseSlotAt6B(ptr_lit: u32, comptime ret_addr: u32) void {
    const slot: i8 = @bitCast(abi.read8(abi.read32(abi.read32(ptr_lit)) +% 0x6B));
    if (slot == -1) return;
    rt.r[0] = @bitCast(@as(i32, slot));
    _ = abi.call(proc.procSlotReleaseAbi, ret_addr);
    abi.write8(abi.read32(abi.read32(ptr_lit)) +% 0x6B, 0xFF);
}

pub fn menuReleaseSubmenuProcAbi() callconv(.c) void {
    if (!abi.enter(0x08005D14)) return;
    const saved_lr = rt.r[14];
    releaseSlotAt6B(0x08005D40, 0x08005D31);
    rt.recompReturn(saved_lr);
}

pub fn menuSetupVersusTailStateAbi() callconv(.c) void {
    if (!abi.enter(0x08007028)) return;
    const st = abi.read32(abi.read32(0x08007050));
    const mod_val: i32 = if (@as(i8, @bitCast(abi.read8(st +% 0x7))) == 0) 0xA else 0x8;
    const cur: i32 = @as(i16, @bitCast(abi.read16(st +% 0x3A)));
    var next = cur + (mod_val - 1);
    if (next >= mod_val) next -= mod_val;
    abi.write16(st +% 0x3C, @truncate(@as(u32, @bitCast(next))));
    abi.retLr();
}

pub fn menuReleaseSlotHandleAbi() callconv(.c) void {
    if (!abi.enter(0x08007860)) return;
    const saved_lr = rt.r[14];
    releaseSlotAt6B(0x0800788C, 0x0800787D);
    rt.recompReturn(saved_lr);
}

pub fn menuResetTilesAndStatsAbi() callconv(.c) void {
    if (!abi.enter(0x08004668)) return;
    const saved_lr = rt.r[14];
    _ = abi.call(system.menuDrawStatsDigitsPanelAbi, 0x08004671);
    const st_ptr = abi.read32(0x080046C0);
    if ((abi.read16(abi.read32(st_ptr) +% 0x4) & 0x7) != 0) {
        rt.r[13] -%= 0x8;
        abi.write32(rt.r[13] +% 0x0, 0x11);
        abi.write32(rt.r[13] +% 0x4, abi.read32(0x080046C8));
        rt.r[0] = abi.read32(0x080046C4);
        rt.r[1] = 0x9;
        rt.r[2] = 0x2;
        rt.r[3] = 0xB;
        _ = hw.fillTileRectCall(0x08004693);
        rt.r[13] +%= 0x8;
        _ = abi.call(proc.bg2OffsetShadowSetAbi, 0x08004697);
        _ = abi.call(system.menuEnqueueBackdropDmaAbi, 0x0800469B);
        _ = abi.call(system.menuEnqueueUiTilesetDmaAbi, 0x0800469F);
        rt.r[0] = abi.read8(abi.read32(0x080046CC));
        _ = proc.clearProcSlotCall(0x080046A7);
        if ((abi.read16(abi.read32(st_ptr) +% 0x4) & 0x2) == 0) {
            abi.write16(abi.read32(0x080046D0), 0x1);
        }
    }
    rt.recompReturn(saved_lr);
}

pub fn menuDrawSaveSlotsBatchAbi() callconv(.c) void {
    if (!abi.enter(0x08004B20)) return;
    const saved_lr = rt.r[14];
    const slot: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x08004B3C)) +% 0x10));
    rt.r[0] = 0;
    rt.r[1] = 0;
    rt.r[2] = 0;
    switch (slot) {
        0 => _ = abi.call(menuDrawSaveSlotEntryAAbi, 0x08004B51),
        1 => _ = abi.call(menuDrawSaveSlotEntryCAbi, 0x08004B5D),
        2 => _ = abi.call(menuDrawSaveSlotEntryDAbi, 0x08004B69),
        else => {},
    }
    rt.recompReturn(saved_lr);
}

pub fn menuEnqueueDialogCoreAbi() callconv(.c) void {
    if (!abi.enter(0x08004B8C)) return;
    const saved_lr = rt.r[14];
    const mode = rt.r[0];
    const row = rt.r[1];
    const arg2 = rt.r[2];
    const col = rt.r[3];

    const y_raw: u32 = if (mode == 0) 0x5 else 0x7 +% (row << 1);
    const x_raw: u32 = col +% 0x3;
    const panel = abi.read32(0x08004BE4);

    rt.r[13] -%= 0x8;
    abi.write32(rt.r[13] +% 0x0, 0x2);
    abi.write32(rt.r[13] +% 0x4, 0x174);
    rt.r[0] = panel;
    rt.r[1] = @as(u16, @truncate(x_raw));
    rt.r[2] = @as(u16, @truncate(y_raw));
    rt.r[3] = 0x9;
    _ = hw.fillTileRectCall(0x08004BBD);

    abi.write32(rt.r[13] +% 0x0, 0x8000);
    abi.write32(rt.r[13] +% 0x4, 0x0);
    rt.r[0] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(x_raw))))));
    rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(y_raw))))));
    rt.r[2] = panel;
    rt.r[3] = arg2;
    _ = sprite_anim.spawnSpriteAnimCall(0x08004BD7);
    _ = hw.markDisplayDirtyCall(0x08004BDB);
    rt.r[13] +%= 0x8;
    rt.recompReturn(saved_lr);
}

pub fn menuInitWorkspaceWrapAbi() callconv(.c) void {
    if (!abi.enter(0x08004BF4)) return;
    const saved_lr = rt.r[14];
    const ws = abi.read32(0x08004C2C);
    inline for (.{ 0x08004C01, 0x08004C11, 0x08004C21 }, 0..) |ret_addr, idx| {
        rt.r[0] = idx;
        rt.r[1] = ws;
        _ = abi.call(campaign.world_map.campaignMapWorkspaceInitWrapAbi, ret_addr);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            rt.r[0] = 0;
            rt.recompReturn(saved_lr);
            return;
        }
    }
    rt.r[0] = 2;
    rt.recompReturn(saved_lr);
}

fn spawnChildProcSlot(
    mask: u16,
    slot_val: u8,
    st_lit: u32,
    proc_lit: u32,
    comptime ret_disp: u32,
    comptime ret_spawn: u32,
) void {
    const mode: u8 = @truncate(rt.r[2]);
    const st_ptr = abi.read32(st_lit);
    if ((abi.read16(abi.read32(st_ptr)) & mask) == 0 or mode == 2) return;
    _ = abi.call(proc.procScriptDispatchHandleAbi, ret_disp);
    abi.write8(abi.read32(st_ptr) +% 0x10, slot_val);
    rt.r[0] = abi.read32(proc_lit);
    rt.r[1] = 0x0;
    _ = abi.call(proc.procSpawnChildAbi, ret_spawn);
    abi.write16(abi.read32(st_ptr) +% 0x2, 0x7);
}

pub fn menuSpawnChildProcSlotAAbi() callconv(.c) void {
    if (!abi.enter(0x08004C8C)) return;
    const saved_lr = rt.r[14];
    spawnChildProcSlot(0x200, 0x0, 0x08004CC4, 0x08004CC8, 0x08004CAB, 0x08004CB9);
    rt.recompReturn(saved_lr);
}

pub fn menuSpawnChildProcSlotBAbi() callconv(.c) void {
    if (!abi.enter(0x08004CCC)) return;
    const saved_lr = rt.r[14];
    spawnChildProcSlot(0x400, 0x1, 0x08004D04, 0x08004D08, 0x08004CEB, 0x08004CF9);
    rt.recompReturn(saved_lr);
}

pub fn menuSpawnChildProcSlotCAbi() callconv(.c) void {
    if (!abi.enter(0x08004D0C)) return;
    const saved_lr = rt.r[14];
    spawnChildProcSlot(0x800, 0x2, 0x08004D44, 0x08004D48, 0x08004D2B, 0x08004D39);
    rt.recompReturn(saved_lr);
}

fn drawSaveSlotEntry(
    slot_idx: u32,
    init_lit: u32,
    fill_false_lit: u32,
    fill_true_lit: u32,
    clr1_lit: u32,
    clr2_lit: u32,
    comptime ret_init: u32,
    comptime ret_sync_false: u32,
    comptime ret_fill_false: u32,
    comptime ret_dirty: u32,
    comptime ret_sync_true: u32,
    comptime ret_fill_true: u32,
    comptime ret_draw: u32,
) void {
    rt.r[13] -%= 0x8;
    rt.r[0] = slot_idx;
    rt.r[1] = abi.read32(init_lit);
    _ = abi.call(campaign.world_map.campaignMapWorkspaceInitWrapAbi, ret_init);
    if (@as(u8, @truncate(rt.r[0])) == 1) {
        _ = abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, ret_sync_true);
        abi.write32(rt.r[13] +% 0x0, 0xA);
        abi.write32(rt.r[13] +% 0x4, 0x174);
        rt.r[0] = abi.read32(fill_true_lit);
        rt.r[1] = 0xE;
        rt.r[2] = 0x4;
        rt.r[3] = 0xF;
        _ = hw.fillTileRectCall(ret_fill_true);
        rt.r[0] = 0xE;
        rt.r[1] = 0x4;
        rt.r[2] = slot_idx;
        _ = abi.call(campaign.world_map.campaignMapOverviewDrawBAbi, ret_draw);
        abi.write16(abi.read32(clr1_lit), 0);
        abi.write16(abi.read32(clr2_lit), 0);
    } else {
        _ = abi.call(campaign.save_flags.campaignMapStateSyncSaveAbi, ret_sync_false);
        abi.write32(rt.r[13] +% 0x0, 0xA);
        abi.write32(rt.r[13] +% 0x4, 0x174);
        rt.r[0] = abi.read32(fill_false_lit);
        rt.r[1] = 0xE;
        rt.r[2] = 0x4;
        rt.r[3] = 0xF;
        _ = hw.fillTileRectCall(ret_fill_false);
        _ = hw.markDisplayDirtyCall(ret_dirty);
    }
    rt.r[13] +%= 0x8;
}

pub fn menuDrawSaveSlotEntryAAbi() callconv(.c) void {
    if (!abi.enter(0x08005300)) return;
    const saved_lr = rt.r[14];
    drawSaveSlotEntry(0, 0x08005334, 0x08005338, 0x08005370, 0x08005374, 0x08005378, 0x0800530D, 0x08005319, 0x0800532F, 0x08005333, 0x08005341, 0x08005357, 0x08005361);
    rt.recompReturn(saved_lr);
}

pub fn menuDrawSaveSlotEntryBAbi() callconv(.c) void {
    if (!abi.enter(0x08005302)) return;
    drawSaveSlotEntry(0, 0x08005334, 0x08005338, 0x08005370, 0x08005374, 0x08005378, 0x0800530D, 0x08005319, 0x0800532F, 0x08005333, 0x08005341, 0x08005357, 0x08005361);
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuDrawSaveSlotEntryCAbi() callconv(.c) void {
    if (!abi.enter(0x0800537C)) return;
    const saved_lr = rt.r[14];
    drawSaveSlotEntry(1, 0x080053B0, 0x080053B4, 0x080053EC, 0x080053F0, 0x080053F4, 0x08005389, 0x08005395, 0x080053AB, 0x080053AF, 0x080053BD, 0x080053D3, 0x080053DD);
    rt.recompReturn(saved_lr);
}

pub fn menuDrawSaveSlotEntryDAbi() callconv(.c) void {
    if (!abi.enter(0x080053F8)) return;
    const saved_lr = rt.r[14];
    drawSaveSlotEntry(2, 0x0800542C, 0x08005430, 0x08005468, 0x0800546C, 0x08005470, 0x08005405, 0x08005411, 0x08005427, 0x0800542B, 0x08005439, 0x0800544F, 0x08005459);
    rt.recompReturn(saved_lr);
}

pub fn menuOpenOptionsDialogWrapBAbi() callconv(.c) void {
    if (!abi.enter(0x080056A0)) return;
    const saved_lr = rt.r[14];
    rt.r[0] = 0x70;
    _ = unit.records.lookupUnitRecordCall(0x080056AB);
    const flag: i8 = @bitCast(abi.read8(abi.read32(abi.read32(0x080056C4)) +% 0x10));
    const stack_arg: u32 = if (flag < 0) 0 else @intCast(@as(u16, @bitCast(@as(i16, flag))));
    rt.r[13] -%= 0x4;
    abi.write32(rt.r[13], stack_arg);
    rt.r[0] = abi.read32(0x080056C0);
    rt.r[1] = 0x2;
    rt.r[2] = 0x6;
    rt.r[3] = 0x0;
    _ = abi.call(ui.screens.uiWidgetDraw5ArgAbi, 0x080056D9);
    _ = abi.call(menuOpenOptionsDialogBAbi, 0x080056DD);
    abi.write16(abi.read32(abi.read32(0x080056EC)) +% 0x2, 0x4);
    rt.r[13] +%= 0x4;
    rt.recompReturn(saved_lr);
}

pub fn menuVersusParamPrepAbi() callconv(.c) void {
    if (!abi.enter(0x080076A8)) return;
    const val = rt.r[0];
    const st = abi.read32(abi.read32(0x080076D8));
    const cur: i32 = @as(i16, @bitCast(abi.read16(st +% 0x3A)));
    const mode: i8 = @bitCast(abi.read8(st +% 0x7));
    var slot = cur + @as(i32, if (mode == 0) 4 else 3);
    if (slot > 9) slot -= 10;
    const byte_off: u32 = @bitCast(slot * 28);
    abi.write16(abi.read32(0x080076F8) +% byte_off +% 0x4, @truncate(val));
    abi.retLr();
}

pub fn menuVersusDrawIconBAbi() callconv(.c) void {
    if (!abi.enter(0x0800775A)) return;
    const limit: i32 = @bitCast(rt.r[0] << 3);
    var pos: i32 = @bitCast(rt.r[3]);
    if (pos <= limit) {
        pos = limit;
        abi.write8(rt.r[4], 0xA);
    }
    const st = abi.read32(rt.r[6]);
    abi.write16(st +% 0x6E, @truncate(@as(u32, @bitCast(pos))));
    const cur_y: i32 = @as(i16, @bitCast(abi.read16(st +% 0x70)));
    var next_y = cur_y + @divFloor(0x9C0 - cur_y, 8);
    const max_y: i32 = @bitCast(abi.read32(0x0800778C));
    if (next_y > max_y) next_y = 0x9A0;
    abi.write16(st +% 0x70, @truncate(@as(u32, @bitCast(next_y))));

    const st2 = abi.read32(rt.r[6]);
    const x_hi = rt.asrConst(@as(u32, abi.read16(st2 +% 0x6E)) << 16, 20);
    const y_hi = rt.asrConst(@as(u32, abi.read16(st2 +% 0x70)) << 16, 20);
    rt.r[0] = 0x64;
    rt.r[1] = x_hi | 0x400;
    rt.r[2] = abi.read32(0x08007838);
    rt.r[3] = 0x0;
    _ = hw.drawDispatchCall(0x08007825);
    rt.r[0] = 0x86;
    rt.r[1] = y_hi | 0x400;
    rt.r[2] = abi.read32(0x0800783C);
    rt.r[3] = 0x0;
    _ = hw.drawDispatchCall(0x08007833);

    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{ 0 });
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn menuOpenOptionsDialogEntryAbi() callconv(.c) void {
    if (!abi.enter(0x080055A8)) return;
    abi.fetches(4);
    rt.updateNz(rt.r[1] << 14);
    abi.setRegNz(&rt.r[0], 0);
    menuOpenOptionsDialogBAbi();
}

