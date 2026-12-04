//! Lifted Advance Wars proc (`0x0300_0E10`) and cutscene script (`0x0300_1D50`)
//! opcode handlers.

const std = @import("std");
const co = @import("co.zig");
const rt = @import("runtime");
const ui = @import("ui.zig");
const map = @import("map.zig");
const math = @import("math.zig");
const hw = @import("hw.zig");
const cutscene = @import("cutscene.zig");
const dispatch = @import("dispatch.zig");
const bios = @import("bios.zig");
const campaign = @import("campaign.zig");
const legacy_clusters = @import("legacy_clusters.zig");
const crt = @import("crt.zig");
const abi = @import("abi.zig");
const battle = @import("battle.zig");
const dma = @import("dma.zig");
const mem = @import("mem.zig");
const menu = @import("menu.zig");
const sound = @import("sound.zig");
const sprite_anim = @import("sprite_anim.zig");
const state = @import("state.zig");
const types = @import("types.zig");
const unit = @import("unit.zig");
const pathfinding = @import("pathfinding.zig");

/// Typed cross-module bridge clearing a proc slot (`procSlotFlagsClearBit1Abi`) with exact ABI state.
pub inline fn clearProcSlotCall(comptime ret_addr: u32) bool {
    return abi.call(procSlotFlagsClearBit1Abi, ret_addr);
}

/// Typed cross-module bridge allocating/initing a proc slot (`procFindSlotByScriptDefAbi`) with exact ABI state.
pub inline fn allocProcSlotCall(comptime ret_addr: u32) bool {
    return abi.call(procFindSlotByScriptDefAbi, ret_addr);
}

/// Typed cross-module bridge spawning a proc (`procSpawnChildAbi`) with exact ABI state.
pub inline fn spawnProcCall(comptime ret_addr: u32) bool {
    return abi.call(procSpawnChildAbi, ret_addr);
}

/// Typed cross-module bridge killing procs by callback (`procKillByScriptDefAbi`) with exact ABI state.
pub inline fn killProcByCallbackCall(comptime ret_addr: u32) bool {
    return abi.call(procKillByScriptDefAbi, ret_addr);
}

/// Tick proc slot `u8(r0)` if its active bit (`flags & 1`) is set (`0x08013984`).
pub fn procSlotTickIfActiveAbi() callconv(.c) void {
    if (!abi.enter(0x08013984)) return;
    abi.fetches(16);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);

    const slot_idx: u8 = @truncate(rt.r[0]);
    const slot_addr = procSlotAddr(slot_idx);
    const flags = mem.readU16(slot_addr +% 0x12);

    rt.r[1] = slot_idx;
    rt.r[6] = slot_idx;
    rt.r[5] = types.addr.proc_table;
    rt.r[4] = slot_addr -% types.addr.proc_table;
    rt.r[2] = slot_addr;
    rt.r[3] = flags;

    const active: u32 = @as(u32, flags) & 1;
    rt.r[0] = active;
    rt.cpuSub(null, active, 0, true);

    if (active != 0) {
        abi.fetches(13);
        mem.writeU16(types.addr.active_proc_idx, slot_idx);
        mem.writeU16(slot_addr +% 0x12, flags & 0xFFFE);
        const on_idle = mem.readU32(slot_addr +% 0x08);
        rt.r[0] = slot_addr +% 0x08;
        rt.r[1] = on_idle;
        rt.cpuSub(null, on_idle, 0, true);

        if (on_idle != 0) {
            abi.fetches(5);
            rt.r[0] = slot_addr;
            if (!abi.call(math.callViaR1, 0x080139BD)) return;
        }
        abi.fetches(5);
        rt.r[0] = slot_idx;
        if (!abi.call(procOverlayStepClusterAbi, 0x080139C3)) return;
    }

    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturn();
}

/// Pop the head task node from the singly-linked queue at `task_queue_anchor` (`0x0801A6D8`).
pub fn procTaskQueuePopHeadAbi() callconv(.c) void {
    if (!abi.enter(0x0801A6D8)) return;
    abi.fetches(6);
    rt.r[2] = types.addr.task_queue_anchor;
    const head = mem.readU32(types.addr.task_queue_anchor +% 4);
    rt.r[1] = head;
    rt.cpuSub(null, head, 0, true);
    if (head == 0) {
        abi.fetches(3);
        abi.setRegNz(&rt.r[0], 0);
    } else {
        abi.fetches(6);
        const next = mem.readU32(head +% 4);
        mem.writeU32(types.addr.task_queue_anchor +% 4, next);
        rt.r[0] = mem.readU32(head);
    }
    abi.fetches(3);
    abi.retLr();
}

/// Compute EWRAM/IWRAM address of proc slot `idx` (`u8`, stride `0x60`).
pub inline fn procSlotAddr(slot_idx: u8) u32 {
    return mem.procSlotAddr(slot_idx);
}

/// Compute address of `+0x04` cursor word in secondary script slot `idx` (`i16`, stride `0x18`).
pub inline fn scriptCursorFieldAddr(slot_idx: i16) u32 {
    if (slot_idx >= 0) {
        return mem.scriptSlotAddr(@intCast(slot_idx)) +% @offsetOf(types.ScriptSlot, "script_cursor");
    }
    const signed: i32 = slot_idx;
    const off: u32 = @bitCast(signed *% @as(i32, types.script_slot_stride));
    return off +% (types.addr.script_pool +% @offsetOf(types.ScriptSlot, "script_cursor"));
}

/// Proc command: copy `*cursor` into `proc + 0x08`, advance cursor by 8, return `0` (`0x08013D14`).
pub fn procCmdCopyField08Abi() callconv(.c) void {
    if (!abi.enter(0x08013D14)) return;
    abi.fetches(20);
    const idx: u8 = @truncate(rt.r[0]);
    const base = abi.read32(0x08013D38);
    const slot_off = @as(u32, idx) *% @as(u32, types.proc_slot_stride);
    const dst = slot_off +% (base +% 8);
    const cur_ptr_addr = slot_off +% (base +% 4);
    const cur = abi.read32(cur_ptr_addr);
    const val = abi.read32(cur);
    abi.write32(dst, val);
    abi.write32(cur_ptr_addr, cur +% 8);
    rt.r[1] = cur_ptr_addr;
    rt.r[2] = val;
    rt.r[3] = dst;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Proc command: set sleep timer `[proc + 0x10] = read16(cursor + 4)`, advance cursor by 8, return `0` (`0x08013D3C`).
pub fn procCmdSetSleepTimerAbi() callconv(.c) void {
    if (!abi.enter(0x08013D3C)) return;
    abi.fetches(19);
    const idx: u8 = @truncate(rt.r[0]);
    const base = abi.read32(0x08013D60);
    const slot_off = @as(u32, idx) *% @as(u32, types.proc_slot_stride);
    const proc = slot_off +% base;
    const cur_ptr_addr = slot_off +% (base +% 4);
    const cur = abi.read32(cur_ptr_addr);
    abi.write16(proc +% 0x10, abi.read16(cur +% 4));
    abi.write32(cur_ptr_addr, cur +% 8);
    rt.r[1] = cur_ptr_addr;
    rt.r[2] = base +% 4;
    rt.r[3] = proc;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Proc command: jump `cursor = *cursor`, zero `sleep_timer` & `state38`, return `1` (`0x08013DA0`).
pub fn procCmdJumpAbi() callconv(.c) void {
    if (!abi.enter(0x08013DA0)) return;
    abi.fetches(19);
    const idx: u8 = @truncate(rt.r[0]);
    const base = abi.read32(0x08013DC4);
    const slot_off = @as(u32, idx) *% @as(u32, types.proc_slot_stride);
    const cur_ptr_addr = slot_off +% (base +% 4);
    const jump_target = abi.read32(abi.read32(cur_ptr_addr));
    abi.write32(cur_ptr_addr, jump_target);
    const proc = slot_off +% base;
    abi.write16(proc +% 0x10, 0);
    abi.write16(proc +% 0x38, 0);
    rt.r[1] = proc;
    rt.r[2] = jump_target;
    rt.r[3] = base;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Proc command no-op returning `0` (`0x08013DF0`).
pub fn procCmdNoopAbi() callconv(.c) void {
    if (!abi.enter(0x08013DF0)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Proc command: set callback `[proc + 0x0C] = *cursor`, advance cursor by 8, return `1` (`0x08013DF4`).
pub fn procCmdSetCallbackAbi() callconv(.c) void {
    if (!abi.enter(0x08013DF4)) return;
    abi.fetches(20);
    const idx: u8 = @truncate(rt.r[0]);
    const base = abi.read32(0x08013E18);
    const slot_off = @as(u32, idx) *% @as(u32, types.proc_slot_stride);
    const dst = slot_off +% (base +% 0xC);
    const cur_ptr_addr = slot_off +% (base +% 4);
    const cur = abi.read32(cur_ptr_addr);
    const val = abi.read32(cur);
    abi.write32(dst, val);
    abi.write32(cur_ptr_addr, cur +% 8);
    rt.r[1] = cur_ptr_addr;
    rt.r[2] = val;
    rt.r[3] = dst;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Proc command: set flag halfword `[0x08014098] = 1`, advance cursor by 8, return `1` (`0x08014078`).
pub fn procCmdSetFlagHalfwordAbi() callconv(.c) void {
    if (!abi.enter(0x08014078)) return;
    abi.fetches(18);
    const idx: u8 = @truncate(rt.r[0]);
    abi.write16(abi.read32(0x08014098), 1);
    const base = abi.read32(0x0801409C);
    const slot_off = @as(u32, idx) *% @as(u32, types.proc_slot_stride);
    const cur_ptr_addr = slot_off +% (base +% 4);
    const cur = abi.read32(cur_ptr_addr);
    abi.write32(cur_ptr_addr, cur +% 8);
    rt.r[1] = cur_ptr_addr;
    rt.r[2] = base +% 4;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Clear `state38 = 0` on active proc `[0x0300_1D18]` (`0x0802ABF0`).
pub fn procActiveClearState38Abi() callconv(.c) void {
    if (!abi.enter(0x0802ABF0)) return;
    abi.fetches(13);
    const proc_base = abi.read32(0x0802AC08);
    const idx_ptr = abi.read32(0x0802AC0C);
    const proc_idx: i16 = @bitCast(abi.read16(idx_ptr));
    const proc_off: u32 = @bitCast(@as(i32, proc_idx) *% @as(i32, types.proc_slot_stride));
    const slot = proc_off +% proc_base;
    abi.write16(slot +% 0x38, 0);
    rt.r[3] = 0;
    rt.r[2] = proc_base;
    rt.r[0] = slot;
    abi.setRegNz(&rt.r[1], 0);
    abi.retLr();
}

/// Cutscene command no-op preserving registers (`0x08018094`).
pub fn procCmdCutsceneNoopAbi() callconv(.c) void {
    if (!abi.enter(0x08018094)) return;
    abi.fetches(3);
    abi.retLr();
}

fn scriptUpdateCursorTile(comptime relative: bool, comptime cursor_ref: u32, comptime pool_ref: u32) void {
    abi.fetches(if (relative) 26 else 22);
    const cursor_addr = abi.read32(cursor_ref);
    const base = abi.read32(pool_ref);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const off: u32 = @bitCast(@as(i32, idx) *% @as(i32, types.script_slot_stride));
    const cur_ptr_addr = off +% (base +% 4);
    const cmd = abi.read32(cur_ptr_addr);
    const raw_x = abi.read16(cmd +% 8);
    const raw_y = abi.read16(cmd +% 0xA);
    if (relative) {
        const cur_x = abi.read16(cursor_addr);
        abi.write16(cursor_addr, cur_x +% raw_x);
        const cur_y = abi.read16(cursor_addr +% 2);
        abi.write16(cursor_addr +% 2, cur_y +% raw_y);
        rt.r[2] = cur_y;
    } else {
        abi.write16(cursor_addr, raw_x);
        abi.write16(cursor_addr +% 2, raw_y);
        rt.r[2] = base +% 4;
    }
    abi.write32(cur_ptr_addr, cmd +% 0x10);
    rt.r[1] = cur_ptr_addr;
    rt.r[3] = cursor_addr;
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Secondary script command: set cursor tile `(x, y)` at `0x0300_36A4` (`0x080180EC`).
pub fn procCmdSetCursorTileAbi() callconv(.c) void {
    if (!abi.enter(0x080180EC)) return;
    scriptUpdateCursorTile(false, 0x08018114, 0x08018118);
}

/// Secondary script command: add `(dx, dy)` to cursor tile at `0x0300_36A4` (`0x0801811C`).
pub fn procCmdAddCursorTileAbi() callconv(.c) void {
    if (!abi.enter(0x0801811C)) return;
    scriptUpdateCursorTile(true, 0x0801814C, 0x08018150);
}

/// Secondary script command: advance `cmd += 0x10` and return `1` (`0x08018240`).
pub fn procCmdStepAdvanceReturn1Abi() callconv(.c) void {
    if (!abi.enter(0x08018240)) return;
    abi.fetches(15);
    const base = abi.read32(0x0801825C);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const off: u32 = @bitCast(@as(i32, idx) *% @as(i32, types.script_slot_stride));
    const cur_ptr_addr = off +% (base +% 4);
    const cmd = abi.read32(cur_ptr_addr);
    abi.write32(cur_ptr_addr, cmd +% 0x10);
    rt.r[1] = cur_ptr_addr;
    rt.r[2] = base +% 4;
    abi.setRegNz(&rt.r[0], 1);
    abi.retLr();
}

/// Test whether proc template `0x0828_1D10` is currently running (`0x08018C40` -> `0x0801836C(tbl) != -1`).
pub fn procTemplateIsRunningAbi() callconv(.c) void {
    if (!abi.enter(0x08018C40)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08018C5C);
    if (!abi.call(state.init.stateScriptPoolLookupBAbi, 0x08018C49)) return;
    abi.fetches(11);
    const val_i16 = abi.signExtend16(@truncate(rt.r[0]));
    const active: u32 = if (val_i16 != -1) 1 else 0;
    rt.r[1] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.setRegNz(&rt.r[0], active);
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

/// Forwarder calling `0x08018F94` (`0x08019120`).
pub fn procScriptHelperForwarderAbi() callconv(.c) void {
    if (!abi.enter(0x08019120)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.init.stateInvokeR4HelperAbi, 0x08019127)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Dispatch `[0x0828_1D60]` script helper via `0x0801329C` and return handle in `r0` (`0x08019608`).
pub fn procScriptDispatchHandleAbi() callconv(.c) void {
    if (!abi.enter(0x08019608)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08019614);
    if (!killProcByCallbackCall(0x08019611)) return;
    abi.fetches(4);
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Wrapper invoking `procScriptDispatchHandleAbi` (discarding return address into `r0`) (`0x08019254`).
pub fn procScriptDispatchWrapperAAbi() callconv(.c) void {
    if (!abi.enter(0x08019254)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(procScriptDispatchHandleAbi, 0x0801925B)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Wrapper invoking `procScriptDispatchHandleAbi` (discarding return address into `r0`) (`0x08019260`).
pub fn procScriptDispatchWrapperBAbi() callconv(.c) void {
    if (!abi.enter(0x08019260)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(procScriptDispatchHandleAbi, 0x08019267)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Convert `0x08019288()` byte/halfword count `u16(n) -> (n + 3) >> 3` (`0x080192DC`).
pub fn procScriptCountToWordSizeAbi() callconv(.c) void {
    if (!abi.enter(0x080192DC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(state.init.stateCursorBracketCountQueryAbi, 0x080192E3)) return;
    abi.fetches(8);
    const raw: u32 = @as(u16, @truncate(rt.r[0]));
    const sum = raw +% 3;
    const chunks = sum >> 3;
    rt.r[1] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.setRegNz(&rt.r[0], chunks);
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

/// Dispatch proc field `proc->+0x18` via `0x0807B44C` (`0x08010F04`).
pub fn procField18DispatchAbi() callconv(.c) void {
    if (!abi.enter(0x08010F04)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(rt.r[0] +% 0x18);
    if (!abi.call(math.callViaR0, 0x08010F0D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x08010F24` proc storing caller pointer `r0` at `proc->+0x18` (`0x08010F10`).
pub fn fadeProcSpawnWithArgAbi() callconv(.c) void {
    if (!abi.enter(0x08010F10)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x08010F24);
    abi.setRegNz(&rt.r[1], 0);
    if (!spawnProcCall(0x08010F1D)) return;

    abi.fetches(6);
    abi.write32(rt.r[0] +% 0x18, rt.r[4]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

pub fn popReturnValue() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

const ProcScriptArgKind = enum {
    proc_31E0,
    word0_r0,
    sext16_4_r0,
    u16_4_r0,
    word0_r1,
    u16_4_r1,
};

fn runProcScriptStep(
    comptime pool_ref: u32,
    comptime kind: ProcScriptArgKind,
    comptime target: fn () callconv(.c) void,
    comptime ret_val: u32,
    comptime ret_addr: u32,
) void {
    const fetches_before: u32 = switch (kind) {
        .proc_31E0, .sext16_4_r0 => 16,
        .word0_r0, .u16_4_r0, .word0_r1, .u16_4_r1 => 15,
    };
    abi.fetches(fetches_before);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const idx = rt.r[0] & 0xFF;
    const base = abi.read32(pool_ref);
    const entry_ptr = base +% 4 +% (((idx << 1) +% idx) << 5);
    rt.r[4] = entry_ptr;
    const script = abi.read32(entry_ptr);
    switch (kind) {
        .proc_31E0 => {
            rt.r[0] = abi.read32(script);
            rt.r[1] = abi.read8(script +% 4);
        },
        .word0_r0 => rt.r[0] = abi.read32(script),
        .sext16_4_r0 => rt.r[0] = @bitCast(abi.signExtend16(abi.read16(script +% 4))),
        .u16_4_r0 => rt.r[0] = abi.read16(script +% 4),
        .word0_r1 => {
            rt.r[0] = idx;
            rt.r[1] = abi.read32(script);
        },
        .u16_4_r1 => {
            rt.r[0] = idx;
            rt.r[1] = abi.read16(script +% 4);
        },
    }
    if (!abi.call(target, ret_addr)) return;

    abi.fetches(9);
    abi.write32(entry_ptr, abi.read32(entry_ptr) +% 8);
    abi.setRegNz(&rt.r[0], ret_val);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnValue();
}

pub const CutsceneStepPrep = enum {
    pass_slot_u16,
    set_flag5_zero_call,
    set_flag5_one_call,
    set_byte8_read_u16,
    read_u16,
    zero_r0,
    one_r0,
    read_ptr_r0,
};

pub fn runCutsceneStep10(
    comptime prep: CutsceneStepPrep,
    comptime extra_a: u32,
    comptime extra_b: u32,
    comptime target: fn () callconv(.c) void,
    comptime script_pool_ref: u32,
    comptime ret_val: u32,
    comptime ret_addr: u32,
) void {
    const fetches_before: u32 = switch (prep) {
        .pass_slot_u16 => 8,
        .set_flag5_zero_call, .set_flag5_one_call => 11,
        .set_byte8_read_u16 => 13,
        .read_u16 => 10,
        .zero_r0, .one_r0, .read_ptr_r0 => 9,
    };
    abi.fetches(fetches_before);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0] & 0xFFFF;
    switch (prep) {
        .pass_slot_u16 => rt.r[0] = rt.r[4],
        .set_flag5_zero_call => abi.write8(abi.read32(extra_a) +% 5, 0),
        .set_flag5_one_call => abi.write8(abi.read32(extra_a) +% 5, 1),
        .set_byte8_read_u16 => {
            abi.write8(abi.read32(extra_a), 8);
            rt.r[0] = abi.read16(abi.read32(extra_b));
        },
        .read_u16 => rt.r[0] = abi.read16(abi.read32(extra_a)),
        .zero_r0 => abi.setRegNz(&rt.r[0], 0),
        .one_r0 => abi.setRegNz(&rt.r[0], 1),
        .read_ptr_r0 => rt.r[0] = abi.read32(extra_a),
    }
    if (!abi.call(target, ret_addr)) return;

    abi.fetches(17);
    const slot: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[4])));
    const entry_ptr = abi.read32(script_pool_ref) +% 4 +% (slot * 24);
    abi.write32(entry_ptr, abi.read32(entry_ptr) +% 0x10);
    abi.setRegNz(&rt.r[0], ret_val);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnValue();
}

fn callCutscene18B28(comptime mode: u32, comptime pool_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(17);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const slot: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const entry_ptr = abi.read32(pool_ref) +% 4 +% (slot * 24);
    rt.r[4] = entry_ptr;
    const script = abi.read32(entry_ptr);
    rt.r[1] = abi.read32(script +% 4);
    abi.setRegNz(&rt.r[0], mode);
    abi.setRegNz(&rt.r[2], 0);
    if (!abi.call(menu.setup.menuGuardBatchRegisterAbi, ret_addr)) return;

    abi.fetches(9);
    abi.write32(entry_ptr, abi.read32(entry_ptr) +% 0x10);
    abi.setRegNz(&rt.r[0], 1);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnValue();
}

pub fn attachCutsceneWaitCb(
    comptime base_ref: u32,
    comptime cb_ref: u32,
    comptime has_half_a: bool,
    comptime ret_addr: u32,
) void {
    abi.fetches(if (has_half_a) 24 else 21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const base = abi.read32(base_ref);
    const slot: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const slot_ptr = base +% (slot * 24);
    const entry_ptr = slot_ptr +% 4;
    rt.r[4] = entry_ptr;
    const script = abi.read32(entry_ptr);
    abi.write8(slot_ptr +% 0x11, @truncate(abi.read16(script +% 8)));
    if (has_half_a) {
        abi.write16(slot_ptr +% 0x12, abi.read16(script +% 0xA));
    }
    const cb_ptr = slot_ptr +% 8;
    const cb_fn = abi.read32(cb_ref);
    abi.write32(cb_ptr, cb_fn);
    rt.r[0] = slot_ptr;
    rt.r[1] = cb_ptr;
    rt.r[2] = cb_fn;
    if (!abi.call(math.callViaR2, ret_addr)) return;

    abi.fetches(9);
    abi.write32(entry_ptr, abi.read32(entry_ptr) +% 0x10);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnValue();
}

/// Release proc slot `u8(r0)` via `0x08013248` and return `0` (`0x08013C84`).
pub fn procCmdReleaseSlotAbi() callconv(.c) void {
    if (!abi.enter(0x08013C84)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] &= 0xFF;
    if (!abi.call(procSlotReleaseAbi, 0x08013C8F)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 0);
    popReturnValue();
}

/// Proc script opcode: spawn child proc `(word0, byte4)` via `0x080131E0` (`0x08013C94`).
pub fn procCmdSpawnChildAbi() callconv(.c) void {
    if (!abi.enter(0x08013C94)) return;
    runProcScriptStep(0x08013CC0, .proc_31E0, procSpawnRootAbi, 1, 0x08013CB1);
}

/// Proc script opcode: load resource string/ID `word0` via `0x08018400` (`0x08013E1C`).
pub fn procCmdLoadResourceIdAbi() callconv(.c) void {
    if (!abi.enter(0x08013E1C)) return;
    runProcScriptStep(0x08013E44, .word0_r0, state.init.stateLookupTextResourceAbi, 1, 0x08013E37);
}

/// Proc script opcode: release proc `i16(half4)` via `0x08013248` (`0x08013E7C`).
pub fn procCmdReleaseHalfwordAbi() callconv(.c) void {
    if (!abi.enter(0x08013E7C)) return;
    runProcScriptStep(0x08013EA8, .sext16_4_r0, procSlotReleaseAbi, 1, 0x08013E99);
}

/// Proc script opcode: unpause/wake proc def `word0` via `0x080132D8` (`0x08013EAC`).
pub fn procCmdWakeScriptDefAbi() callconv(.c) void {
    if (!abi.enter(0x08013EAC)) return;
    runProcScriptStep(0x08013ED4, .word0_r0, procWakeByScriptDefAbi, 1, 0x08013EC7);
}

/// Proc script opcode: end proc def `word0` via `0x0801329C` (`0x08013ED8`).
pub fn procCmdEndScriptDefAbi() callconv(.c) void {
    if (!abi.enter(0x08013ED8)) return;
    runProcScriptStep(0x08013F00, .word0_r0, procKillByScriptDefAbi, 1, 0x08013EF3);
}

/// Proc script opcode: spawn menu proc `0x0800F63C(half4)` (`0x08013F80`).
pub fn procCmdSpawnMenuAAbi() callconv(.c) void {
    if (!abi.enter(0x08013F80)) return;
    runProcScriptStep(0x08013FA8, .u16_4_r0, menu.setup.menuSpawnIndexedProcAAbi, 0, 0x08013F9B);
}

/// Proc script opcode: spawn menu proc `0x0800F66C(half4)` (`0x08013FAC`).
pub fn procCmdSpawnMenuBAbi() callconv(.c) void {
    if (!abi.enter(0x08013FAC)) return;
    runProcScriptStep(0x08013FD4, .u16_4_r0, menu.setup.menuSpawnIndexedProcBAbi, 0, 0x08013FC7);
}

/// Proc script opcode: spawn menu proc `0x0800F69C(half4)` (`0x08013FD8`).
pub fn procCmdSpawnMenuCAbi() callconv(.c) void {
    if (!abi.enter(0x08013FD8)) return;
    runProcScriptStep(0x08014000, .u16_4_r0, menu.setup.menuSpawnIndexedProcBit80AAbi, 0, 0x08013FF3);
}

/// Proc script opcode: spawn menu proc `0x0800F6DC(half4)` (`0x08014004`).
pub fn procCmdSpawnMenuDAbi() callconv(.c) void {
    if (!abi.enter(0x08014004)) return;
    runProcScriptStep(0x0801402C, .u16_4_r0, menu.setup.menuSpawnIndexedProcBit80BAbi, 0, 0x0801401F);
}

/// Proc script opcode: play music track `i16(half4)` via `0x0803D8C8` (`0x080140A0`).
pub fn procCmdPlayMusicAbi() callconv(.c) void {
    if (!abi.enter(0x080140A0)) return;
    runProcScriptStep(0x080140CC, .sext16_4_r0, sound.switchBgmAndSyncVolume, 0, 0x080140BD);
}

/// Proc script opcode: play sound effect `i16(half4)` via `0x0803D880` (`0x080140D0`).
pub fn procCmdPlaySfxAbi() callconv(.c) void {
    if (!abi.enter(0x080140D0)) return;
    runProcScriptStep(0x080140FC, .sext16_4_r0, sound.playSignedSfxAbi, 0, 0x080140ED);
}

/// Proc script opcode: spawn menu proc `0x0800F71C(half4)` (`0x08014100`).
pub fn procCmdSpawnMenuEAbi() callconv(.c) void {
    if (!abi.enter(0x08014100)) return;
    runProcScriptStep(0x08014128, .u16_4_r0, menu.setup.menuSpawnParamProcAAbi, 0, 0x0801411B);
}

/// Proc script opcode: spawn menu proc `0x0800F738(half4)` (`0x0801412C`).
pub fn procCmdSpawnMenuFAbi() callconv(.c) void {
    if (!abi.enter(0x0801412C)) return;
    runProcScriptStep(0x08014154, .u16_4_r0, menu.setup.menuSpawnParamProcBAbi, 0, 0x08014147);
}

/// Proc script opcode: bind animator callback `word0` via `0x08013678` (`0x08014760`).
pub fn procCmdBindAnimatorAbi() callconv(.c) void {
    if (!abi.enter(0x08014760)) return;
    runProcScriptStep(0x08014788, .word0_r1, sprite_anim.animResetTimerAndScriptAbi, 1, 0x0801477B);
}

/// Proc script opcode: set animator frame `half4` via `0x080136A4` (`0x0801478C`).
pub fn procCmdSetAnimatorFrameAbi() callconv(.c) void {
    if (!abi.enter(0x0801478C)) return;
    runProcScriptStep(0x080147B4, .u16_4_r1, procAnimFrameSetAbi, 1, 0x080147A7);
}

/// Cutscene script opcode: enable state via `0x08018AAC(1)` and advance `+0x10` (`0x08018000`).
pub fn procCmdEnableScriptStateAbi() callconv(.c) void {
    if (!abi.enter(0x08018000)) return;
    runCutsceneStep10(.one_r0, 0, 0, state.init.stateSetScriptModeAndMaskAbi, 0x0801802C, 1, 0x0801800F);
}

/// Cutscene script opcode: hide script dialogue (`0`) via `0x08018B28` and advance `+0x10` (`0x08018030`).
pub fn procCmdHideDialogueAbi() callconv(.c) void {
    if (!abi.enter(0x08018030)) return;
    callCutscene18B28(0, 0x0801805C, 0x0801804F);
}

/// Cutscene script opcode: show script dialogue (`1`) via `0x08018B28` and advance `+0x10` (`0x08018060`).
pub fn procCmdShowDialogueAbi() callconv(.c) void {
    if (!abi.enter(0x08018060)) return;
    callCutscene18B28(1, 0x0801808C, 0x0801807F);
}

/// Center cutscene/cursor sprite `arg->+0x14` relative to camera via `0x08020868` (`0x08018154`).
pub fn procCursorSpriteCenterAbi() callconv(.c) void {
    if (!abi.enter(0x08018154)) return;
    abi.fetches(20);
    abi.pushLr();
    const s = abi.read32(rt.r[0] +% 0x14);
    const cam = abi.read32(abi.read32(0x08018180));
    const dx: u16 = @truncate(abi.read16(s +% 8) -% abi.read16(cam +% 4));
    const dy: u16 = @truncate(abi.read16(s +% 0xA) -% abi.read16(cam +% 6));
    rt.r[0] = @bitCast(abi.signExtend16(dx));
    rt.r[1] = @bitCast(abi.signExtend16(dy));
    rt.r[2] = @bitCast(abi.signExtend16(abi.read16(s +% 0xC)));
    if (!abi.call(map.cursor_fog.drawContextMapCursor, 0x08018179)) return;
    abi.fetches(5);
    abi.popReturn();
}

/// Cutscene script opcode: load resource string `0x08018204` via `0x080183C0`, advance `+0x10` (`0x080181D8`).
pub fn procCmdLoadScriptStringAbi() callconv(.c) void {
    if (!abi.enter(0x080181D8)) return;
    runCutsceneStep10(.read_ptr_r0, 0x08018204, 0, state.init.stateResolveAssetStringAbi, 0x08018208, 1, 0x080181E7);
}

/// Cutscene script opcode: refresh tactical markers via `0x08026750`, advance `+0x10`, return `0` (`0x08018260`).
pub fn procCmdRefreshTacticalMarkersAbi() callconv(.c) void {
    if (!abi.enter(0x08018260)) return;
    runCutsceneStep10(.pass_slot_u16, 0, 0, unit.actions.advanceTurnWeatherAndResetUnits, 0x0801828C, 0, 0x0801826D);
}

/// Spawn `0x0801108C` proc, init I/O state via `0x0807B460`, and store `(r1, r2)` into `+0x20/+0x24` (`0x08011060`).
pub fn fadeIoProcSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x08011060)) return;
    abi.fetches(12);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[6] = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);

    rt.r[5] = rt.r[0];
    rt.r[6] = rt.r[1];
    rt.r[8] = rt.r[2];
    rt.r[0] = abi.read32(0x0801108C);
    abi.setRegNz(&rt.r[1], 0);
    if (!spawnProcCall(0x08011075)) return;

    abi.fetches(5);
    rt.r[4] = rt.r[0];
    if (!abi.call(math.callViaR5, 0x0801107B)) return;

    abi.fetches(10);
    abi.write32(rt.r[4] +% 0x20, rt.r[6]);
    rt.r[0] = rt.r[8];
    abi.write32(rt.r[4] +% 0x24, rt.r[0]);
    const saved_r8 = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = saved_r8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Initialize script/animator entry `u8(r1)` at `[0x08013140]` with handler `r0` and kind `u8(r2)` (`0x080130D0`).
pub fn procAnimEntryInitAbi() callconv(.c) void {
    if (!abi.enter(0x080130D0)) return;
    abi.fetches(57);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const handler = rt.r[0];
    const slot_idx = rt.r[1] & 0xFF;
    const base = abi.read32(0x08013140);
    const slot_off = (slot_idx *% 3) << 5;
    const ent = base +% slot_off;
    abi.write32(ent, handler);
    abi.write32(base +% 4 +% slot_off, handler);
    abi.write16(ent +% 0x10, 0);
    abi.write32(base +% 0xC +% slot_off, 0);
    abi.write16(ent +% 0x38, 0);
    abi.write8(ent +% 0x14, @truncate(rt.r[2]));
    abi.write32(base +% 0x18 +% slot_off, 0);
    abi.write32(base +% 8 +% slot_off, 0);
    const neg_one: u32 = @bitCast(@as(i32, -1));
    abi.write32(base +% 0x34 +% slot_off, neg_one);
    abi.write32(base +% 0x30 +% slot_off, neg_one);
    abi.write32(base +% 0x2C +% slot_off, neg_one);
    abi.write32(base +% 0x28 +% slot_off, neg_one);
    abi.write16(ent +% 0x24, 0);
    abi.write16(ent +% 0x22, 0);
    abi.write16(ent +% 0x20, 0);
    abi.write16(ent +% 0x1E, 0);

    rt.r[12] = base;
    rt.cpuSub(&rt.r[0], 0, 1, true);
    rt.r[1] = base +% 0x30 +% slot_off;
    rt.r[2] = base +% 0x2C +% slot_off;
    rt.r[3] = base +% 0x34 +% slot_off;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Temporarily bind `[0x08013194]` to `u16(r1)`, run `procAnimEntryInitAbi` + `0x080139D4`, and return `i8(r1)` (`0x08013144`).
pub fn procAnimEntryBindAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x08013144)) return;
    abi.fetches(20);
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

    const slot_id_u16 = rt.r[1] & 0xFFFF;
    const slot_id_u8 = slot_id_u16 & 0xFF;
    const active_ptr = abi.read32(0x08013194);
    const prev_id = abi.read16(active_ptr);
    rt.r[9] = prev_id;
    abi.write16(active_ptr, @truncate(slot_id_u16));
    rt.r[8] = slot_id_u8;
    rt.r[1] = slot_id_u8;
    rt.r[2] &= 0xFF;
    rt.updateNz(rt.r[2]);
    if (!abi.call(procAnimEntryInitAbi, 0x08013169)) return;

    abi.fetches(14);
    const slot_i32 = abi.signExtend16(@truncate(slot_id_u16));
    const slot_addr = (@as(u32, @bitCast((slot_i32 *% 3) << 5))) +% abi.read32(0x08013198);
    abi.write16(slot_addr +% 0x12, 0);
    rt.r[0] = slot_id_u8;
    if (!abi.call(procOverlayStepClusterAbi, 0x08013181)) return;

    abi.fetches(12);
    abi.write16(active_ptr, prev_id);
    const ret_val: u32 = @bitCast(abi.signExtend8(@truncate(slot_id_u8)));
    abi.setRegNz(&rt.r[0], ret_val);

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
    popReturnValue();
}

/// Fetch OAM attributes `0x080135FC(i16(r0))`, update tile bits/palette nibble, and write back `0x08013598` (`0x0801381C`).
pub fn procOamAttrTilePalUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x0801381C)) return;
    abi.fetches(19);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0xC;

    const slot_id: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const tile_bits = rt.r[1] & 0xFFFF;
    const pal_bank = rt.r[2] & 0xFFFF;
    const stack_oam = rt.r[13];
    rt.r[4] = tile_bits;
    rt.r[5] = pal_bank;
    rt.r[6] = stack_oam;
    rt.r[0] = slot_id;
    rt.r[1] = stack_oam;
    abi.write32(rt.r[13] +% 8, slot_id);
    if (!abi.call(sprite_anim.animReadVecPairAbi, 0x0801383F)) return;

    abi.fetches(22);
    const tile_masked = tile_bits & abi.read32(0x08013870);
    const oam_attr2 = (abi.read16(stack_oam +% 4) & abi.read32(0x08013874)) | tile_masked;
    abi.write16(stack_oam +% 4, @truncate(oam_attr2));
    const attr2_hi = ((pal_bank << 4) | (abi.read8(stack_oam +% 5) & 0xF)) & 0xFF;
    abi.write8(stack_oam +% 5, @truncate(attr2_hi));
    rt.r[0] = slot_id;
    rt.r[1] = abi.read32(rt.r[13]);
    rt.r[2] = abi.read32(rt.r[13] +% 4);
    rt.r[3] = slot_id;
    if (!abi.call(sprite_anim.animSetVecPairAbi, 0x08013867)) return;

    abi.fetches(6);
    rt.r[13] +%= 0xC;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Advance slot `i16(r0)` animator `0x0801A250` and clear OAM priority/size bits via `0x080135FC`/`0x08013598` (`0x08014850`).
pub fn procAnimStepAndClearOamAbi() callconv(.c) void {
    if (!abi.enter(0x08014850)) return;
    abi.fetches(25);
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
    rt.r[13] -%= 8;

    const slot_id: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const anim_base = abi.read32(0x080148D0);
    const slot_ent = (@as(u32, @bitCast((@as(i32, @bitCast(slot_id)) *% 3) << 5))) +% abi.read32(0x080148D4);
    rt.r[8] = anim_base;
    rt.r[5] = slot_id;
    rt.r[4] = slot_ent;
    rt.r[6] = 0x4C;
    const anim_idx = abi.read16(slot_ent +% 0x26);
    rt.r[0] = @bitCast(abi.signExtend16(abi.read16(anim_base +% (anim_idx *% 0x4C) +% 0x3A)));
    if (!abi.call(state.init.stateStepAnimatorAndOamAbi, 0x0801487F)) return;

    abi.fetches(13);
    const anim_idx2 = abi.read16(slot_ent +% 0x26);
    abi.write16(anim_base +% (anim_idx2 *% 0x4C) +% 0x3A, @truncate(abi.read32(0x080148D8)));
    rt.r[4] = rt.r[13];
    rt.r[0] = slot_id;
    rt.r[1] = rt.r[13];
    if (!abi.call(sprite_anim.animReadVecPairAbi, 0x08014895)) return;

    abi.fetches(25);
    const oam = rt.r[13];
    const b1_masked = abi.read8(oam +% 1) & @as(u8, @truncate(0xFFFF_FFFC)) & @as(u8, @truncate(0xFFFF_FFFD));
    _ = b1_masked;
    abi.write8(oam +% 1, abi.read8(oam +% 1) & 0xFC);
    const b3_clear: u8 = @truncate(0 -% @as(u32, 0x21)); // ~0x20: clears bit5+bits0..3 -> ((b3 & ~0xF) & ~0x11 & ~0x21)
    _ = b3_clear;
    const orig_b3 = abi.read8(oam +% 3);
    const step1 = orig_b3 & (@as(u8, @truncate(0 -% @as(u32, 0xF))));
    const step2 = step1 & (@as(u8, @truncate(0 -% @as(u32, 0x11))));
    const step3 = step2 & (@as(u8, @truncate((0 -% @as(u32, 0x11)) -% 0x10)));
    abi.write8(oam +% 3, step3);
    rt.r[0] = slot_id;
    rt.r[1] = abi.read32(rt.r[13]);
    rt.r[2] = abi.read32(rt.r[13] +% 4);
    if (!abi.call(sprite_anim.animSetVecPairAbi, 0x080148C3)) return;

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
    abi.popReturn();
}

/// Bind sprite slot `u16(r0)` to object palette/priority attributes via `0x0801A218`/`0x080135FC` (`0x080147B8`).
pub fn procOamPalettePriorityBindAbi() callconv(.c) void {
    if (!abi.enter(0x080147B8)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const slot_u16 = rt.r[0] & 0xFFFF;
    const slot_s16: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    rt.r[5] = slot_s16;
    rt.r[0] = slot_u16;
    if (!abi.call(state.init.stateBindAnimatorPaletteAttrAbi, 0x080147C7)) return;

    abi.fetches(23);
    const val_u8 = rt.r[0] & 0xFF;
    const val_s8: u32 = @bitCast(abi.signExtend8(@truncate(val_u8)));
    rt.r[4] = val_u8;
    const slot_entry = (slot_s16 *% 3 << 5) +% abi.read32(0x0801484C);
    const anim_idx = abi.read16(slot_entry +% 0x26);
    const anim_slot = (@as(u32, anim_idx) *% 0x4C) +% abi.read32(0x08014848);
    abi.write16(anim_slot +% 0x3A, @truncate(rt.r[0]));

    rt.r[6] = rt.r[13];
    rt.r[0] = slot_s16;
    rt.r[1] = rt.r[13];
    if (!abi.call(sprite_anim.animReadVecPairAbi, 0x080147F1)) return;

    abi.fetches(41);
    abi.write8(rt.r[6] +% 1, @truncate(@as(u32, abi.read8(rt.r[6] +% 1)) | 1));
    const old_b3: u32 = abi.read8(rt.r[6] +% 3);
    const new_b3 = (old_b3 & ~@as(u32, 0x3E)) |
        ((val_s8 & 7) << 1) |
        (((val_s8 >> 3) & 1) << 4) |
        (((val_s8 >> 4) & 1) << 5);
    abi.write8(rt.r[6] +% 3, @truncate(new_b3));

    rt.r[0] = rt.r[5];
    rt.r[1] = abi.read32(rt.r[13] +% 0x0);
    rt.r[2] = abi.read32(rt.r[13] +% 0x4);
    if (!abi.call(sprite_anim.animSetVecPairAbi, 0x0801483F)) return;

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

/// Scan the 40-slot proc table for a slot whose `script_start` equals `script_start`.
fn scanProcSlotByScript(script_start: u32) ?u8 {
    rt.r[2] = script_start;
    rt.r[3] = types.addr.proc_table;
    var idx: u8 = 0;
    while (idx < types.proc_slot_count) : (idx += 1) {
        abi.fetches(9);
        const slot_addr = mem.procSlotAddr(idx);
        const cur_script = abi.read32(slot_addr +% @offsetOf(types.ProcSlot, "script_start"));
        rt.cpuSub(null, cur_script, script_start, true);
        if (rt.CPU_Z) {
            rt.r[1] = idx;
            return idx;
        }
        abi.fetches(7);
    }
    rt.r[1] = types.proc_slot_count;
    rt.cpuSub(null, @as(u32, types.proc_slot_count), @as(u32, types.proc_slot_count - 1), true);
    return null;
}

/// Return `1` if any active proc slot has `flags & 1` set, else `0` (`0x08013B34`).
pub fn procAnySlotActiveAbi() callconv(.c) void {
    if (!abi.enter(0x08013B34)) return;
    abi.fetches(6);
    rt.r[3] = types.addr.proc_table;
    var idx: u8 = 0;
    while (idx < types.proc_slot_count) : (idx += 1) {
        abi.fetches(9);
        const slot_addr = mem.procSlotAddr(idx);
        const script_start = abi.read32(slot_addr +% @offsetOf(types.ProcSlot, "script_start"));
        rt.cpuSub(null, script_start, 0, true);
        if (script_start != 0) {
            abi.fetches(7);
            const flags = abi.read16(slot_addr +% @offsetOf(types.ProcSlot, "flags"));
            rt.cpuSub(null, flags & 1, 0, true);
            if ((flags & 1) != 0) {
                abi.fetches(9);
                rt.r[1] = rt.r[14];
                rt.r[2] = idx;
                abi.setRegNz(&rt.r[0], 1);
                abi.retLr();
                return;
            }
        }
        abi.fetches(7);
    }
    abi.fetches(8);
    rt.r[1] = rt.r[14];
    rt.r[2] = types.proc_slot_count;
    rt.cpuSub(null, @as(u32, types.proc_slot_count - 1), @as(u32, types.proc_slot_count - 1), true);
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

/// Return sign-extended `i8` slot index of proc with `script_start == r0`, or `-1` (`0x08013B70`).
pub fn procFindSlotByScriptDefAbi() callconv(.c) void {
    if (!abi.enter(0x08013B70)) return;
    abi.fetches(5);
    if (scanProcSlotByScript(rt.r[0])) |idx| {
        abi.fetches(8);
        const s: i8 = @bitCast(idx);
        abi.setRegNz(&rt.r[0], @bitCast(@as(i32, s)));
        abi.retLr();
        return;
    }
    abi.fetches(7);
    abi.setRegNz(&rt.r[0], 1);
    rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
    abi.retLr();
}

/// Return `1` if any proc has `script_start == r0`, else `0` (`0x08013BA0`).
pub fn procHasScriptDefActiveAbi() callconv(.c) void {
    if (!abi.enter(0x08013BA0)) return;
    abi.fetches(5);
    if (scanProcSlotByScript(rt.r[0]) != null) {
        abi.fetches(7);
        abi.setRegNz(&rt.r[0], 1);
        abi.retLr();
        return;
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], 0);
    abi.retLr();
}

test "proc and script slot address helpers match GBA strides" {
    try std.testing.expectEqual(@as(u32, 0x0300_0E10), procSlotAddr(0));
    try std.testing.expectEqual(@as(u32, 0x0300_0E70), procSlotAddr(1));
    try std.testing.expectEqual(@as(u32, 0x0300_1D50), mem.scriptSlotAddr(0));
    try std.testing.expectEqual(@as(u32, 0x0300_1D68), mem.scriptSlotAddr(1));
    try std.testing.expectEqual(@as(u32, 0x0300_1D54), scriptCursorFieldAddr(0));
    try std.testing.expectEqual(@as(u32, 0x0300_1D6C), scriptCursorFieldAddr(1));
}

test "proc typed call bridges have expected inline signatures" {
    inline for (.{ clearProcSlotCall, allocProcSlotCall, spawnProcCall, killProcByCallbackCall }) |bridge| {
        const info = @typeInfo(@TypeOf(bridge)).@"fn";
        try std.testing.expectEqual(@as(usize, 1), info.param_types.len);
        try std.testing.expect(info.param_types[0].? == u32);
        try std.testing.expect(info.return_type.? == bool);
    }
}

pub fn procTreeStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x0801319C)) return;
    legacy_clusters.clusterProcTreeStep(0);
}

pub fn procVramSyncStepAbi() callconv(.c) void {
    if (!abi.enter(0x08010A00)) return;
    legacy_clusters.clusterProcVramSync(0);
}

pub fn procSlotAllocClusterAbi() callconv(.c) void {
    if (!abi.enter(0x0801114C)) return;
    legacy_clusters.clusterProcSlotAlloc(0);
}

pub fn procCallbackStepPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x080130A0)) return;
    legacy_clusters.clusterProcCallbackStep(0);
}

pub fn procCallbackStepSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x080130BE)) return;
    legacy_clusters.clusterProcCallbackStep(2);
}

pub fn procFadeStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x080134D4)) return;
    legacy_clusters.clusterProcFadeStep(0);
}

pub fn procOverlayStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x080139D4)) return;
    legacy_clusters.clusterProcOverlayStep(0);
}

pub fn fadeStatePtrWriteAbi() callconv(.c) void {
    if (!abi.enter(0x080103AC)) return;
    abi.fetches(7);
    rt.r[2] = abi.read32(0x080103B8);
    abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
    rt.r[0] = abi.read32(0x080103BC);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadeRegPairWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08010406)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeRegSingleWriteAbi() callconv(.c) void {
    if (!abi.enter(0x0801040A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeBlendRegsInitAbi() callconv(.c) void {
    if (!abi.enter(0x08010968)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(hw.initFadeBlendRegsAbi, 0x0801096F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            legacy_clusters.popRegsSeq(&.{0});
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeStatusFlagWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08010A78)) return;
    abi.fetches(5);
    rt.r[1] = abi.read32(0x08010A80);
    abi.write32(rt.r[1] +% 0x0, rt.r[0]);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadeParamShiftRight11Abi() callconv(.c) void {
    if (!abi.enter(0x08010CC4)) return;
    abi.fetches(12);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 11);
    abi.setRegNz(&rt.r[2], 0x1F);
    abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
    abi.setRegNz(&rt.r[2], 0x20);
    rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
    rt.r[3] = abi.read8(rt.r[0] +% 0x1);
    abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
    abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[1]);
    abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[2]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadeParamShiftRight14Abi() callconv(.c) void {
    if (!abi.enter(0x08010CD8)) return;
    abi.fetches(13);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 14);
    abi.setRegNz(&rt.r[2], 0x3);
    abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
    abi.setRegNz(&rt.r[1], rt.r[1] << 2);
    abi.setRegNz(&rt.r[2], 0xD);
    rt.cpuSub(&rt.r[2], 0, rt.r[2], true);
    rt.r[3] = abi.read8(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
    abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[1]);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadeParamShiftLeft6Abi() callconv(.c) void {
    if (!abi.enter(0x08010CF0)) return;
    abi.fetches(9);
    abi.setRegNz(&rt.r[1], rt.r[1] << 6);
    abi.setRegNz(&rt.r[2], 0x3F);
    rt.r[3] = abi.read8(rt.r[0] +% 0x1);
    abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
    abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[1]);
    abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[2]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadeCallbackFlagWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08010F28)) return;
    abi.fetches(18);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
    abi.setRegNz(&rt.r[1], rt.r[1] << 16);
    abi.setRegNz(&rt.r[2], rt.r[2] << 16);
    abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
    rt.r[3] = abi.read32(0x08010F48);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 11);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.setRegNz(&rt.r[0], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    abi.setRegNz(&rt.r[3], 0xC0);
    abi.setRegNz(&rt.r[3], rt.r[3] << 8);
    rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
    abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[1]);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[2]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadeStubNoopAbi() callconv(.c) void {
    if (!abi.enter(0x08011140)) return;
    abi.fetches(5);
    legacy_clusters.pushRegs(&.{ 2, 3 });
    rt.r[13] +%= 0x8;
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn bgMosaicShadowSetAbi() callconv(.c) void {
    if (!abi.enter(0x080117E0)) return;
    abi.fetches(6);
    rt.r[1] = abi.read32(0x080117E8);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn bgControlShadowSetAbi() callconv(.c) void {
    if (!abi.enter(0x080117EC)) return;
    abi.fetches(11);
    abi.setRegNz(&rt.r[0], rt.r[0] << 24);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
    rt.r[2] = abi.read32(0x08011800);
    abi.setRegNz(&rt.r[1], 0x1);
    abi.setRegNz(&rt.r[1], rt.armLsl(rt.r[1], rt.r[0] & 0xFF));
    rt.r[0] = abi.read16(rt.r[2] +% 0x0);
    abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
    abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn bg0OffsetShadowSetAbi() callconv(.c) void {
    if (!abi.enter(0x08011804)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08011810);
    rt.r[1] = abi.read16(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[2], 0x1);
    abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn bg1OffsetShadowSetAbi() callconv(.c) void {
    if (!abi.enter(0x08011814)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08011820);
    rt.r[1] = abi.read16(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[2], 0x2);
    abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn bg2OffsetShadowSetAbi() callconv(.c) void {
    if (!abi.enter(0x08011824)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08011830);
    rt.r[1] = abi.read16(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[2], 0x4);
    abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn bg3OffsetShadowSetAbi() callconv(.c) void {
    if (!abi.enter(0x08011834)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08011840);
    rt.r[1] = abi.read16(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[2], 0x8);
    abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[2]);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn winGlyphMetricsReadAAbi() callconv(.c) void {
    if (!abi.enter(0x080119C4)) return;
    abi.fetches(13);
    rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x32, true);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[2], rt.r[0] << 1);
    rt.r[0] = abi.read32(rt.r[1] +% 0x28);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
    rt.r[1] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[1], rt.r[1] << 6);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn winGlyphMetricsReadBAbi() callconv(.c) void {
    if (!abi.enter(0x080119DC)) return;
    abi.fetches(13);
    rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.setRegNz(&rt.r[2], rt.r[0] << 1);
    rt.r[0] = abi.read32(rt.r[1] +% 0x28);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x31, true);
    rt.r[1] = abi.read8(rt.r[1] +% 0x0);
    abi.setRegNz(&rt.r[1], rt.r[1] << 6);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn winTextCursorAdvanceAbi() callconv(.c) void {
    if (!abi.enter(0x08011C6C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x1E);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x1E, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]);
            return;
        },
        2 => {
            abi.fetches(3);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn winCursorTileWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08012064)) return;
    abi.fetches(12);
    rt.r[2] = abi.read16(rt.r[0] +% 0x34);
    rt.r[3] = abi.read16(rt.r[0] +% 0x2C);
    rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
    abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
    abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[2]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn winTextSlotQueryZeroAbi() callconv(.c) void {
    if (!abi.enter(0x080124F8)) return;
    abi.fetches(4);
    abi.setRegNz(&rt.r[0], 0x0);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn winDialogNoopReturnAbi() callconv(.c) void {
    if (!abi.enter(0x08012830)) return;
    abi.fetches(3);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn procSlotActiveSetAbi() callconv(.c) void {
    if (!abi.enter(0x08013310)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x08013328);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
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
            abi.fetches(3);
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

pub fn procAnimPosXSetAbi() callconv(.c) void {
    if (!abi.enter(0x08013770)) return;
    abi.fetches(16);
    rt.r[3] = abi.read32(0x0801378C);
    rt.r[2] = abi.read32(0x08013790);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
    abi.setRegNz(&rt.r[1], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[1], rt.r[1] << 5);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    abi.setRegNz(&rt.r[0], 0x4C);
    rt.r[1] = abi.read16(rt.r[1] +% 0x26);
    abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    rt.r[0] = abi.read16(rt.r[0] +% 0x3C);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn procAnimPosYSetAbi() callconv(.c) void {
    if (!abi.enter(0x080137C0)) return;
    abi.fetches(16);
    rt.r[3] = abi.read32(0x080137DC);
    rt.r[2] = abi.read32(0x080137E0);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
    abi.setRegNz(&rt.r[1], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[1], rt.r[1] << 5);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    abi.setRegNz(&rt.r[0], 0x4C);
    rt.r[1] = abi.read16(rt.r[1] +% 0x26);
    abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    rt.r[0] = abi.read16(rt.r[0] +% 0x3E);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn procAnimOffsetAddAbi() callconv(.c) void {
    if (!abi.enter(0x080138A4)) return;
    abi.fetches(18);
    rt.r[3] = abi.read32(0x080138C4);
    rt.r[2] = abi.read32(0x080138C8);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
    abi.setRegNz(&rt.r[1], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[1], rt.r[1] << 5);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    abi.setRegNz(&rt.r[0], 0x4C);
    rt.r[1] = abi.read16(rt.r[1] +% 0x26);
    abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
    rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
    abi.setRegNz(&rt.r[1], 0x0);
    rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn procSlotFlagsClearBit1Abi() callconv(.c) void {
    if (!abi.enter(0x08013BD0)) return;
    abi.fetches(13);
    abi.setRegNz(&rt.r[0], rt.r[0] << 24);
    abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
    rt.r[2] = abi.read32(0x08013BE8);
    abi.setRegNz(&rt.r[1], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    abi.setRegNz(&rt.r[1], rt.r[1] << 5);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x8, true);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.write32(rt.r[1] +% 0x0, rt.r[0]);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadePaletteStepUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x080106A4)) return;
    abi.fetches(179);
    rt.r[1] = abi.read32(0x08010808);
    rt.r[0] = abi.read32(0x0801080C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010810);
    rt.r[0] = abi.read32(0x08010814);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010818);
    rt.r[0] = abi.read32(0x0801081C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010820);
    rt.r[0] = abi.read32(0x08010824);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010828);
    rt.r[0] = abi.read32(0x0801082C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010830);
    rt.r[0] = abi.read32(0x08010834);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010838);
    rt.r[0] = abi.read32(0x0801083C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010840);
    rt.r[0] = abi.read32(0x08010844);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010848);
    rt.r[0] = abi.read32(0x0801084C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010850);
    rt.r[0] = abi.read32(0x08010854);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010858);
    rt.r[0] = abi.read32(0x0801085C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010860);
    rt.r[0] = abi.read32(0x08010864);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010868);
    rt.r[0] = abi.read32(0x0801086C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010870);
    rt.r[0] = abi.read32(0x08010874);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010878);
    rt.r[0] = abi.read32(0x0801087C);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010880);
    rt.r[0] = abi.read32(0x08010884);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010888);
    rt.r[0] = abi.read32(0x0801088C);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010890);
    rt.r[0] = abi.read32(0x08010894);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010898);
    rt.r[0] = abi.read32(0x0801089C);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108A0);
    rt.r[0] = abi.read32(0x080108A4);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108A8);
    rt.r[0] = abi.read32(0x080108AC);
    rt.r[0] = abi.read8(rt.r[0] +% 0x0);
    abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108B0);
    rt.r[0] = abi.read32(0x080108B4);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108B8);
    rt.r[0] = abi.read32(0x080108BC);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108C0);
    rt.r[0] = abi.read32(0x080108C4);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108C8);
    rt.r[0] = abi.read32(0x080108CC);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108D0);
    rt.r[0] = abi.read32(0x080108D4);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108D8);
    rt.r[0] = abi.read32(0x080108DC);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108E0);
    rt.r[0] = abi.read32(0x080108E4);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108E8);
    rt.r[0] = abi.read32(0x080108EC);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108F0);
    rt.r[0] = abi.read32(0x080108F4);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x080108F8);
    rt.r[0] = abi.read32(0x080108FC);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010900);
    rt.r[0] = abi.read32(0x08010904);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010908);
    rt.r[0] = abi.read32(0x0801090C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010910);
    rt.r[0] = abi.read32(0x08010914);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010918);
    rt.r[0] = abi.read32(0x0801091C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010920);
    rt.r[0] = abi.read32(0x08010924);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010928);
    rt.r[0] = abi.read32(0x0801092C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010930);
    rt.r[0] = abi.read32(0x08010934);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010938);
    rt.r[0] = abi.read32(0x0801093C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010940);
    rt.r[0] = abi.read32(0x08010944);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010948);
    rt.r[0] = abi.read32(0x0801094C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010950);
    rt.r[0] = abi.read32(0x08010954);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010958);
    rt.r[0] = abi.read32(0x0801095C);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010960);
    rt.r[0] = abi.read32(0x08010964);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadeSequenceRunAbi() callconv(.c) void {
    if (!abi.enter(0x08010F4C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            rt.r[0] = abi.read32(0x08010F70);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], 0x2E, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3C);
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010F6F)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2C, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2D, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x3D, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3D);
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FBB)) return;
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x5F, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            continue :blk 5;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x28, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3A);
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010F8D)) return;
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x29, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(3);
            continue :blk 5;
        },
        14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3B);
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010F9B)) return;
            continue :blk 16;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x3A, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(3);
            continue :blk 5;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x20, true);
            if (!rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3F);
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FAD)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x2F, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 7;
        },
        20 => {
            abi.fetches(3);
            continue :blk 5;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x25, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x3E);
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FC9)) return;
            continue :blk 24;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x60, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        24 => {
            abi.fetches(3);
            continue :blk 5;
        },
        25 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08010FD4);
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x40, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FEB)) return;
            continue :blk 30;
        },
        28 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08010FEC);
            continue :blk 27;
        },
        29 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08011004);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FFF)) return;
            continue :blk 5;
        },
        30 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}

pub fn bgShadowStateClearAbi() callconv(.c) void {
    if (!abi.enter(0x080113E8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 24);
            rt.r[10] = rt.r[4];
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[3], 31));
            abi.setRegNz(&rt.r[3], 0x20);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[3]);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            rt.r[9] = rt.r[0];
            rt.r[6] = abi.read32(0x0801147C);
            continue :blk 3;
        },
        3 => {
            abi.fetches(11);
            rt.r[7] = abi.read32(0x08011480);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x0);
            abi.setRegNz(&rt.r[7], rt.r[1] << 4);
            rt.r[12] = rt.r[7];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[8] = rt.r[1];
            continue :blk 4;
        },
        4 => {
            abi.fetches(33);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[7] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 5);
            abi.setRegNz(&rt.r[7], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[9], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn shadowPaletteFlushAllAbi() callconv(.c) void {
    if (!abi.enter(0x080116F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[1], 0x1F);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080117D4);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(&rt.r[3], rt.r[1], 0x1, true);
            rt.r[9] = rt.r[3];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[7], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            rt.r[8] = rt.r[1];
            rt.r[4] = abi.read32(0x080117D8);
            rt.r[10] = rt.r[4];
            rt.r[5] = abi.read32(0x080117DC);
            rt.r[12] = rt.r[5];
            rt.cpuAdd(&rt.r[6], rt.r[2], 0x0, true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = rt.r[9];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(33);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.r[4] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.r[5] = abi.read8(rt.r[2] +% 0x0);
            rt.r[3] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            rt.r[4] = abi.read8(rt.r[3] +% 0x0);
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[1] +%= rt.r[12];
            rt.r[4] = abi.read8(rt.r[1] +% 0x0);
            rt.r[5] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[5], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[2] +% rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(hw.flushShadowPalette, 0x080117C5)) return;
            continue :blk 8;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1F);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 10;
        },
        10 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[3] +% rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x1F);
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[1] +% rt.r[0]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x20, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x1F);
            continue :blk 16;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 18;
        },
        18 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            rt.r[2] +%= rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 6));
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 11));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[7], rt.r[7], 0x1, true);
            rt.cpuSub(null, rt.r[7], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn bgVramAutoSyncTickAbi() callconv(.c) void {
    if (!abi.enter(0x08011844)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x080118E8);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x080118EC);
            rt.r[2] = abi.read32(0x080118F0);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x0801186D)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x080118F4);
            rt.r[2] = abi.read32(0x080118F8);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08011891)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x080118FC);
            rt.r[2] = abi.read32(0x08011900);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x080118B5)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x08011904);
            rt.r[2] = abi.read32(0x08011908);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 11);
            abi.setRegNz(&rt.r[2], 0xC0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 19);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x080118D9)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x0801190C);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winTextBufferResetAbi() callconv(.c) void {
    if (!abi.enter(0x08011C80)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 6;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x17, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            continue :blk 15;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x16, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x83, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 22;
        },
        15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 23;
        },
        16 => {
            abi.fetches(3);
            continue :blk 23;
        },
        17 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x16, true);
            continue :blk 15;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 24;
        },
        19 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            continue :blk 1;
        },
        20 => {
            abi.fetches(3);
            continue :blk 19;
        },
        21 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x14, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 25;
        },
        22 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 26;
        },
        23 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            continue :blk 1;
        },
        24 => {
            abi.fetches(3);
            continue :blk 23;
        },
        25 => {
            abi.fetches(3);
            continue :blk 23;
        },
        26 => {
            abi.fetches(3);
            continue :blk 23;
        },
        else => unreachable,
    }
}

pub fn winPanelDrawAndInitAbi() callconv(.c) void {
    if (!abi.enter(0x08012A68)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            rt.r[9] = rt.r[2];
            rt.r[8] = rt.r[3];
            rt.r[4] = abi.read32(rt.r[13] +% 0x20);
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            if (!allocProcSlotCall(0x08012A97)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[0] = abi.read32(0x08012AE4);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            rt.r[0] = rt.r[8];
            abi.write32(rt.r[7] +% 0x20, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[7] +% 0x24, rt.r[0]);
            rt.r[1] = rt.r[9];
            abi.write32(rt.r[7] +% 0x28, rt.r[1]);
            abi.write16(rt.r[7] +% 0x2C, @truncate(rt.r[4]));
            abi.write16(rt.r[7] +% 0x2E, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            if (!abi.call(winGlyphMetricsReadAAbi, 0x08012AC9)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(winTextRenderScriptAbi, 0x08012AD3)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[2] = rt.r[10];
            if (!abi.call(unit.overlay.unitCursorStepAdvanceAbi, 0x08012AF3)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(3);
            continue :blk 2;
        },
        9 => {
            abi.fetches(9);
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        10 => {
            abi.fetches(3);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn winPanelOverlayCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08012BB8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08012C4C);
            if (!allocProcSlotCall(0x08012BC1)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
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
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012C50);
            if (!allocProcSlotCall(0x08012BD3)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012C54);
            if (!abi.call(state.init.stateScriptPoolLookupBAbi, 0x08012BE1)) return;
            continue :blk 8;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012C58);
            if (!abi.call(state.init.stateScriptPoolLookupBAbi, 0x08012BEF)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012C5C);
            if (!abi.call(state.init.stateScriptPoolLookupBAbi, 0x08012BFD)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012C60);
            if (!allocProcSlotCall(0x08012C0B)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012C64);
            if (!allocProcSlotCall(0x08012C19)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(4);
            if (!abi.call(state.loop.getMainLoopCallback, 0x08012C25)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(0x08012C68);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012C6C);
            if (!allocProcSlotCall(0x08012C31)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[4], rt.r[5], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012C70);
            if (!allocProcSlotCall(0x08012C3F)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn winFrameTileCopyAbi() callconv(.c) void {
    if (!abi.enter(0x08012D14)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xF, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0x10, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        4 => {
            abi.fetches(5);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            continue :blk 1;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[6] = abi.read32(rt.r[5] +% 0x0);
            continue :blk 4;
        },
        12 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(13);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            abi.write32(rt.r[5] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write32(rt.r[5] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[6]);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[7], true);
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            abi.write32(rt.r[2] +% 0x8, rt.r[3]);
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            abi.write32(rt.r[5] +% 0x0, rt.r[6]);
            abi.write32(rt.r[5] +% 0x4, rt.r[4]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[5] +% 0x8, rt.r[0]);
            continue :blk 15;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            continue :blk 9;
        },
        else => unreachable,
    }
}

pub fn winDialogFrameBuildAbi() callconv(.c) void {
    if (!abi.enter(0x08012E34)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(winFrameTileApplyAbi, 0x08012E45)) return;
            continue :blk 5;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(winFrameAttrApplyAbi, 0x08012E51)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xF, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x10, true);
            rt.r[0] = abi.read32(0x08012EAC);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            continue :blk 8;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        7 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read32(rt.r[4] +% 0x4);
            abi.write32(rt.r[7] +% 0x0, rt.r[2]);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        9 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.write32(rt.r[7] +% 0x0, rt.r[4]);
            rt.cpuSub(null, rt.r[5], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 10;
        },
        12 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(winFrameTileApplyAbi, 0x08012E93)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(15);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            abi.write32(rt.r[4] +% 0x4, rt.r[5]);
            abi.write32(rt.r[7] +% 0x0, rt.r[1]);
            abi.write32(rt.r[0] +% 0x10, rt.r[2]);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[1] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[1] +% 0x8, rt.r[0]);
            continue :blk 18;
        },
        16 => {
            abi.fetches(4);
            abi.write32(rt.r[4] +% 0x0, rt.r[2]);
            abi.write32(rt.r[4] +% 0x4, rt.r[3]);
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(crt.cMemcpy, 0x08012EA3)) return;
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            continue :blk 8;
        },
        19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(winFrameAttrApplyAbi, 0x08012EA9)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn procAnimSlotSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x08013330)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[10] = rt.r[0];
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[3];
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!allocProcSlotCall(0x08013355)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            rt.cpuSub(null, rt.r[6], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.animSpawnFreeSlotAbi, 0x0801336F)) return;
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
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 4;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080133B8);
            abi.setRegNz(&rt.r[4], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[5]));
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!abi.call(procAnimEntryBindAndStepAbi, 0x08013391)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[4] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[4] +% 0x12, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x080133BC);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[6]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn procEntitySlotSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x080133C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(21);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[8] = rt.r[2];
            rt.r[0] = abi.read32(rt.r[13] +% 0x24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!allocProcSlotCall(0x080133E7)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[7], 0x1);
            rt.cpuSub(&rt.r[7], 0, rt.r[7], true);
            rt.cpuSub(null, rt.r[6], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(state.init.stateSpawnEntitySlotAnimAAbi, 0x08013403)) return;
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
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[5], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            continue :blk 4;
        },
        7 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0801344C);
            abi.setRegNz(&rt.r[4], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[6], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[4] +% 0x26, @truncate(rt.r[5]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.r[2] = rt.r[9];
            if (!abi.call(procAnimEntryBindAndStepAbi, 0x08013425)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[4] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[4] +% 0x12, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08013450);
            abi.setRegNz(&rt.r[0], 0x4C);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x38, @truncate(rt.r[6]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn procSlotTreeWalkAbi() callconv(.c) void {
    if (!abi.enter(0x08013A40)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x2C;
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[9] = rt.r[5];
            rt.r[2] = abi.read32(0x08013B30);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = rt.r[13];
            rt.r[0] +%= rt.r[9];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            continue :blk 3;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(10);
            rt.r[13] +%= 0x2C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[13] +% 0x28, rt.r[0]);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 7;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[10] = rt.r[1];
            rt.cpuSub(null, rt.r[4], rt.r[9], true);
            if (rt.CPU_C) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(3);
            rt.r[4] = abi.read32(0x08013B30);
            continue :blk 14;
        },
        12 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08013B30);
            rt.r[12] = rt.r[1];
            rt.r[0] = rt.r[13];
            rt.cpuAdd(&rt.r[7], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[1], 0x7F);
            rt.r[8] = rt.r[1];
            continue :blk 15;
        },
        13 => {
            abi.fetches(8);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.r[0] = abi.read32(rt.r[13] +% 0x28);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        14 => {
            abi.fetches(12);
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[5], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(22);
            rt.r[6] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = rt.r[13];
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[4], true);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.r[1] +%= rt.r[12];
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x14);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[0]);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read8(rt.r[1] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            if (!abi.call(procSlotTickIfActiveAbi, 0x08013B17)) return;
            continue :blk 17;
        },
        17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 14;
            }
            continue :blk 7;
        },
        18 => {
            abi.fetches(4);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[3]));
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[6]));
            continue :blk 19;
        },
        19 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], rt.r[9], true);
            if (!rt.CPU_C) {
                continue :blk 15;
            }
            continue :blk 13;
        },
        else => unreachable,
    }
}

pub fn fadePaletteTransferPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x08010144)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[13] -%= 0x8;
            rt.r[0] = abi.read32(0x08010188);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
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
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0801018C);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(hw.dmaTransferWithConfigAbi, 0x080102E5)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            continue :blk 10;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08010190);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080101AC => continue :blk 11,
                0x080101EC => continue :blk 12,
                0x0801022C => continue :blk 13,
                0x0801025C => continue :blk 14,
                0x08010298 => continue :blk 15,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 5;
        },
        10 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x080102F4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 16;
        },
        11 => {
            abi.fetches(30);
            rt.r[3] = abi.read32(0x080101E8);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            if (!dma.copyAutoAbiCall(0x080101E5)) return;
            continue :blk 17;
        },
        12 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(0x08010228);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 18;
        },
        13 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x08010258);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!dma.copyVramCheckedCall(0x08010255)) return;
            continue :blk 19;
        },
        14 => {
            abi.fetches(29);
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08010294);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.r[0] = rt.r[13];
            if (!abi.call(bios.cpuSetAbi, 0x08010293)) return;
            continue :blk 20;
        },
        15 => {
            abi.fetches(28);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read32(0x080102F4);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 2);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 17);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            if (!abi.call(bios.cpuFastSetAbi, 0x080102CD)) return;
            continue :blk 10;
        },
        16 => {
            abi.fetches(3);
            continue :blk 4;
        },
        17 => {
            abi.fetches(3);
            continue :blk 10;
        },
        18 => {
            abi.fetches(22);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            if (!abi.call(bios.cpuSetAbi, 0x08010227)) return;
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            continue :blk 10;
        },
        20 => {
            abi.fetches(3);
            continue :blk 10;
        },
        21 => {
            abi.fetches(3);
            continue :blk 10;
        },
        else => unreachable,
    }
}

pub fn fadePaletteTransferSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x080101FE)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            if (!abi.call(bios.cpuSetAbi, 0x08010227)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x080102F4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(hw.dmaTransferWithConfigAbi, 0x080102E5)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x0801018C);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xA);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0xA0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 9;
        },
        7 => {
            abi.fetches(3);
            continue :blk 2;
        },
        8 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08010190);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080101AC => continue :blk 10,
                0x080101EC => continue :blk 11,
                0x0801022C => continue :blk 12,
                0x0801025C => continue :blk 13,
                0x08010298 => continue :blk 14,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        9 => {
            abi.fetches(6);
            rt.r[13] +%= 0x8;
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        10 => {
            abi.fetches(30);
            rt.r[3] = abi.read32(0x080101E8);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            if (!dma.copyAutoAbiCall(0x080101E5)) return;
            continue :blk 15;
        },
        11 => {
            abi.fetches(11);
            rt.r[3] = abi.read32(0x08010228);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 0;
        },
        12 => {
            abi.fetches(22);
            rt.r[2] = abi.read32(0x08010258);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!dma.copyVramCheckedCall(0x08010255)) return;
            continue :blk 16;
        },
        13 => {
            abi.fetches(29);
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08010294);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 1);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 17);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[0]);
            rt.r[0] = rt.r[13];
            if (!abi.call(bios.cpuSetAbi, 0x08010293)) return;
            continue :blk 17;
        },
        14 => {
            abi.fetches(28);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = rt.r[13] +% 0x4;
            rt.r[3] = abi.read32(0x080102F4);
            rt.r[2] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 2);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 17);
            abi.setRegNz(&rt.r[2], rt.r[2] | rt.r[3]);
            if (!abi.call(bios.cpuFastSetAbi, 0x080102CD)) return;
            continue :blk 2;
        },
        15 => {
            abi.fetches(3);
            continue :blk 2;
        },
        16 => {
            abi.fetches(3);
            continue :blk 2;
        },
        17 => {
            abi.fetches(3);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn fadeBgResetAndStartAbi() callconv(.c) void {
    if (!abi.enter(0x08010D00)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            if (!abi.call(hw.clearBgScrollShadows, 0x08010D13)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08010EB0);
            rt.r[8] = rt.r[0];
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            if (!abi.call(fadeParamShiftRight14Abi, 0x08010D1D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[0] = rt.r[8];
            if (!abi.call(fadeParamShiftRight11Abi, 0x08010D25)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0xC);
            rt.r[0] = rt.r[8];
            if (!abi.call(fadeParamShiftLeft6Abi, 0x08010D2D)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x08010EB4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(fadeParamShiftRight14Abi, 0x08010D37)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(fadeParamShiftRight11Abi, 0x08010D3F)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(fadeParamShiftLeft6Abi, 0x08010D47)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x08010EB8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(fadeParamShiftRight14Abi, 0x08010D51)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(fadeParamShiftRight11Abi, 0x08010D59)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(fadeParamShiftLeft6Abi, 0x08010D61)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08010EBC);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(rt.r[7] +% 0x30);
            rt.r[0] = rt.r[10];
            if (!abi.call(fadeParamShiftRight14Abi, 0x08010D6D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x34);
            rt.r[0] = rt.r[10];
            if (!abi.call(fadeParamShiftRight11Abi, 0x08010D75)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x3C);
            rt.r[0] = rt.r[10];
            if (!abi.call(fadeParamShiftLeft6Abi, 0x08010D7D)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(50);
            rt.r[2] = abi.read32(0x08010EC0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[4] = rt.r[8];
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[10];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(fadeCommitAndStepAbi, 0x08010DDD)) return;
            continue :blk 15;
        },
        15 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x08010EC4);
            rt.r[9] = rt.r[4];
            rt.r[4] = abi.read32(rt.r[7] +% 0x8);
            rt.r[6] = abi.read32(rt.r[7] +% 0x18);
            rt.r[0] = abi.read32(rt.r[7] +% 0x28);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[7] +% 0x38);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read32(0x08010EC8);
            rt.r[8] = rt.r[2];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            continue :blk 16;
        },
        16 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x08010ECC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x18);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08010ED0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x28);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08010ED4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x38);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[6] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = rt.r[0];
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[0] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x30);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[10] = rt.r[1];
            rt.r[2] = abi.read32(0x08010ED8);
            rt.r[12] = rt.r[2];
            continue :blk 18;
        },
        18 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010EC8);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E7D)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ECC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x14);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E89)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ED0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E95)) return;
            continue :blk 22;
        },
        22 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ED4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x34);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010EA1)) return;
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeBgStartActiveAbi() callconv(.c) void {
    if (!abi.enter(0x08010D16)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            if (!abi.call(fadeParamShiftRight14Abi, 0x08010D1D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[0] = rt.r[8];
            if (!abi.call(fadeParamShiftRight11Abi, 0x08010D25)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0xC);
            rt.r[0] = rt.r[8];
            if (!abi.call(fadeParamShiftLeft6Abi, 0x08010D2D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[6] = abi.read32(0x08010EB4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(fadeParamShiftRight14Abi, 0x08010D37)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x14);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(fadeParamShiftRight11Abi, 0x08010D3F)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(fadeParamShiftLeft6Abi, 0x08010D47)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            rt.r[5] = abi.read32(0x08010EB8);
            rt.r[1] = abi.read32(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(fadeParamShiftRight14Abi, 0x08010D51)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(fadeParamShiftRight11Abi, 0x08010D59)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x2C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(fadeParamShiftLeft6Abi, 0x08010D61)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08010EBC);
            rt.r[10] = rt.r[1];
            rt.r[1] = abi.read32(rt.r[7] +% 0x30);
            rt.r[0] = rt.r[10];
            if (!abi.call(fadeParamShiftRight14Abi, 0x08010D6D)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x34);
            rt.r[0] = rt.r[10];
            if (!abi.call(fadeParamShiftRight11Abi, 0x08010D75)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[7] +% 0x3C);
            rt.r[0] = rt.r[10];
            if (!abi.call(fadeParamShiftLeft6Abi, 0x08010D7D)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(50);
            rt.r[2] = abi.read32(0x08010EC0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.r[4] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[3], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[4] = rt.r[8];
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[2] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[4] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[4]);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[1] = rt.r[10];
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(fadeCommitAndStepAbi, 0x08010DDD)) return;
            continue :blk 13;
        },
        13 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = abi.read32(0x08010EC4);
            rt.r[9] = rt.r[4];
            rt.r[4] = abi.read32(rt.r[7] +% 0x8);
            rt.r[6] = abi.read32(rt.r[7] +% 0x18);
            rt.r[0] = abi.read32(rt.r[7] +% 0x28);
            rt.r[10] = rt.r[0];
            rt.r[1] = abi.read32(rt.r[7] +% 0x38);
            rt.r[12] = rt.r[1];
            rt.r[2] = abi.read32(0x08010EC8);
            rt.r[8] = rt.r[2];
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x08010ECC);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x18);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08010ED0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[7] +% 0x28);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08010ED4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[7] +% 0x38);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], rt.r[9], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(23);
            abi.setRegNz(&rt.r[1], rt.r[4] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[6] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[8] = rt.r[0];
            rt.r[2] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[2] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x20);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[0] << 5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x30);
            rt.cpuAdd(&rt.r[6], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x4);
            rt.r[10] = rt.r[1];
            rt.r[2] = abi.read32(0x08010ED8);
            rt.r[12] = rt.r[2];
            continue :blk 16;
        },
        16 => {
            abi.fetches(22);
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.r[1] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 17;
        },
        17 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010EC8);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E7D)) return;
            continue :blk 18;
        },
        18 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ECC);
            rt.r[1] = abi.read32(rt.r[7] +% 0x14);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E89)) return;
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ED0);
            rt.r[1] = abi.read32(rt.r[7] +% 0x24);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010E95)) return;
            continue :blk 20;
        },
        20 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08010ED4);
            rt.r[1] = abi.read32(rt.r[7] +% 0x34);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x08010EA1)) return;
            continue :blk 21;
        },
        21 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winTextLayoutMeasureAbi() callconv(.c) void {
    if (!abi.enter(0x080119F4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(25);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x1C;
            abi.write32(rt.r[13] +% 0x10, rt.r[0]);
            abi.write32(rt.r[13] +% 0x14, rt.r[1]);
            rt.r[10] = rt.r[2];
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x3C);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x18, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[0], rt.r[1] << 5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(10);
            rt.r[13] +%= 0x1C;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x43, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            continue :blk 10;
        },
        8 => {
            abi.fetches(5);
            rt.r[1] = abi.read8(rt.r[6] +% 0x1);
            rt.cpuSub(null, rt.r[1], 0x31, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x4D, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            continue :blk 1;
        },
        11 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08011A64);
            rt.r[0] = abi.read32(0x08011A68);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x32, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 17;
        },
        13 => {
            abi.fetches(31);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.r[0] +%= rt.r[10];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x08011B58);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            rt.r[3] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[3] = abi.read32(0x08011B5C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[2] = abi.read8(rt.r[6] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 18;
        },
        14 => {
            abi.fetches(24);
            rt.r[0] = abi.read8(rt.r[6] +% 0x1);
            rt.r[1] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[1] << 8);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[7], rt.r[0] << 8);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[1]);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2, true);
            rt.r[0] = abi.read32(0x08011B94);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x08011B98);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], 0x7);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read32(0x08011B9C);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        15 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08011A5B)) return;
            continue :blk 21;
        },
        16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 22;
        },
        17 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08011AD0);
            rt.r[0] = abi.read32(0x08011AD4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        18 => {
            abi.fetches(9);
            rt.r[0] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x2, true);
            continue :blk 1;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08011BA0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 25;
        },
        20 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08011BC0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08011BC4);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 22;
        },
        22 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[2] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x08011A98);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[3] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            if (!abi.call(map.terrain.drawUnitMapMetaTile, 0x08011A95)) return;
            continue :blk 28;
        },
        23 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08011AC9)) return;
            continue :blk 29;
        },
        24 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 30;
        },
        25 => {
            abi.fetches(4);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[3] << 1);
            continue :blk 31;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08011BC8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x4);
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[2] << 1);
            continue :blk 31;
        },
        27 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08011BEC);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        28 => {
            abi.fetches(3);
            continue :blk 18;
        },
        29 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 30;
        },
        30 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[10];
            rt.r[2] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[1], rt.r[2] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x08011B04);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[3] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            if (!abi.call(map.terrain.drawUnitMapMetaTile, 0x08011B01)) return;
            continue :blk 34;
        },
        31 => {
            abi.fetches(7);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[2] << 1);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            continue :blk 35;
        },
        32 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08011BF0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x8);
            continue :blk 25;
        },
        33 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.r[12] = rt.r[3];
            rt.r[0] = abi.read32(0x08011C64);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[1] << 1);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[2] << 1);
            rt.r[5] = rt.r[8];
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[2] = abi.read32(0x08011C68);
            continue :blk 36;
        },
        34 => {
            abi.fetches(3);
            continue :blk 18;
        },
        35 => {
            abi.fetches(21);
            rt.r[3] +%= rt.r[10];
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x40, true);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            continue :blk 1;
        },
        36 => {
            abi.fetches(5);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 37;
        },
        37 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (!rt.CPU_C) {
                continue :blk 36;
            }
            continue :blk 38;
        },
        38 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 35;
        },
        else => unreachable,
    }
}

pub fn winTextDrawLineAbi() callconv(.c) void {
    if (!abi.enter(0x08012078)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x080120F0);
            if (!allocProcSlotCall(0x08012083)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080120F4);
            if (!allocProcSlotCall(0x08012097)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[5], rt.r[6], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(3);
            continue :blk 5;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080120F8);
            if (!allocProcSlotCall(0x080120A7)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(3);
            continue :blk 5;
        },
        10 => {
            abi.fetches(4);
            if (!abi.call(winPanelOverlayCheckAbi, 0x080120B5)) return;
            continue :blk 11;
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
            abi.fetches(9);
            rt.r[0] = abi.read32(0x080120FC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x0801216C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[1] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(0x08012100);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 17;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(sprite_anim.spriteEntryClearFlagsAbi, 0x0801211D)) return;
            continue :blk 16;
        },
        16 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x39, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(winGlyphMetricsReadBAbi, 0x080120DB)) return;
            continue :blk 20;
        },
        18 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3A, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x3C);
            if (!abi.call(math.callViaR0, 0x0801214D)) return;
            continue :blk 22;
        },
        20 => {
            abi.fetches(4);
            if (!abi.call(cutscene.cutsceneScriptBufferLoadAbi, 0x080120DF)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 24;
        },
        22 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(winGlyphMetricsReadAAbi, 0x08012153)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x3C);
            if (!abi.call(math.callViaR0, 0x080120E5)) return;
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            continue :blk 19;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(winTextRenderScriptAbi, 0x0801215B)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08012104);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            if (!abi.call(procSlotReleaseAbi, 0x080120EF)) return;
            continue :blk 28;
        },
        27 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        28 => {
            abi.fetches(3);
            continue :blk 5;
        },
        29 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        30 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x40, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        32 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 37;
        },
        33 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 38;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(winTilemapRectFillAbi, 0x080121AF)) return;
            continue :blk 38;
        },
        35 => {
            abi.fetches(3);
            continue :blk 30;
        },
        36 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08012188);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            if (!abi.call(procSlotReleaseAbi, 0x08012185)) return;
            continue :blk 39;
        },
        37 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        38 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x08012228);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 28);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 30);
            abi.setRegNz(&rt.r[1], rt.r[1] << 14);
            rt.r[3] = abi.read16(rt.r[4] +% 0x34);
            abi.setRegNz(&rt.r[2], rt.r[3] << 5);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 19);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            rt.r[3] = abi.read16(rt.r[4] +% 0x2E);
            if (!abi.call(battle.scene.sceneInitContextBuffersAbi, 0x080121D1)) return;
            continue :blk 42;
        },
        39 => {
            abi.fetches(3);
            continue :blk 5;
        },
        40 => {
            abi.fetches(3);
            continue :blk 30;
        },
        41 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[0] = rt.sext8(abi.read8(rt.r[7] +% rt.r[0]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 5;
        },
        42 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.r[5] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 44;
            }
            continue :blk 43;
        },
        43 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(winGlyphMetricsReadAAbi, 0x080121DF)) return;
            continue :blk 45;
        },
        44 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(winTilemapRectFillAbi, 0x080121EF)) return;
            continue :blk 46;
        },
        45 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(winCursorTileWriteAbi, 0x080121E7)) return;
            continue :blk 44;
        },
        46 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 48;
            }
            continue :blk 47;
        },
        47 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(winGlyphMetricsReadAAbi, 0x080121FB)) return;
            continue :blk 49;
        },
        48 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x38, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 51;
            }
            continue :blk 50;
        },
        49 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(winCursorTileWriteAbi, 0x08012203)) return;
            continue :blk 48;
        },
        50 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x70, 0x08012213)) return;
            continue :blk 51;
        },
        51 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[4] +% 0x20, rt.r[0]);
            continue :blk 41;
        },
        else => unreachable,
    }
}

pub fn winDialogMenuLayoutAbi() callconv(.c) void {
    if (!abi.enter(0x08012F28)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[12] = rt.r[0];
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[7], 0x0);
            rt.r[0] = abi.read32(0x08012F60);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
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
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 8;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(winFrameTileApplyAbi, 0x08012F5F)) return;
            continue :blk 9;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xF, true);
            abi.setRegNz(&rt.r[0], 0x10);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[9] = rt.r[3];
            rt.r[10] = rt.r[3];
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            continue :blk 10;
        },
        8 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        9 => {
            abi.fetches(3);
            continue :blk 8;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.r[5] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(11);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[6], true);
            rt.r[4] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 12;
            }
            continue :blk 16;
        },
        14 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            continue :blk 10;
        },
        15 => {
            abi.fetches(5);
            rt.r[3] = rt.r[9];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[9], rt.r[4], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08012FE0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[8], rt.r[2], true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        18 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 19;
        },
        19 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            rt.r[8] = rt.r[2];
            rt.r[9] = rt.r[4];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[10] = rt.r[1];
            rt.r[5] = rt.r[10];
            continue :blk 12;
        },
        20 => {
            abi.fetches(6);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[3], true);
            rt.cpuSub(null, rt.r[1], 0x20, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 23;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(9);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 2));
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            continue :blk 24;
        },
        22 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 2));
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[3], rt.r[3], 0x10, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        23 => {
            abi.fetches(3);
            rt.r[2] = rt.r[8];
            continue :blk 27;
        },
        24 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            continue :blk 26;
        },
        25 => {
            abi.fetches(3);
            continue :blk 28;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[9], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        27 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 24;
        },
        28 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 31;
        },
        29 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[6], true);
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            abi.write32(rt.r[3] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[0] = rt.r[10];
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[3] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[6], true);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 32;
        },
        30 => {
            abi.fetches(9);
            rt.r[0] = rt.r[10];
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            continue :blk 32;
        },
        31 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], rt.r[8], true);
            if (!rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 34;
        },
        32 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            continue :blk 8;
        },
        33 => {
            abi.fetches(3);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 28;
        },
        34 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x40, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[2] +% 0x4, rt.r[0]);
            continue :blk 26;
        },
        else => unreachable,
    }
}

pub fn winTextRenderScriptAbi() callconv(.c) void {
    if (!abi.enter(0x08011D00)) return;
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x10;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[1], 0x0, true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x83, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x80, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x17, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x80, true);
            abi.write16(rt.r[5] +% 0x2E, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            continue :blk 1;
        },
        5 => {
            abi.fetches(3);
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08011D34);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08011D98 => continue :blk 8,
                0x08012058 => {
                    continue :blk 7;
                },
                0x08012008 => continue :blk 17,
                0x08011F18 => continue :blk 16,
                0x08011EE4 => continue :blk 15,
                0x08011E90 => continue :blk 13,
                0x08011E08 => continue :blk 11,
                0x08011ECA => continue :blk 14,
                0x08011E30 => continue :blk 12,
                0x08011DC4 => continue :blk 10,
                0x08011DAA => continue :blk 9,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 18;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        9 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            rt.r[0] = abi.read32(0x08011DC0);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            continue :blk 21;
        },
        10 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08011DEC);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!spawnProcCall(0x08011DCD)) return;
            continue :blk 22;
        },
        11 => {
            abi.fetches(22);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x34);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[5] +% 0x34, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 23;
        },
        12 => {
            abi.fetches(34);
            abi.setRegNz(&rt.r[1], 0xBA);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.write16(rt.r[6] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[3] = abi.read32(0x08011E88);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x36);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[5] +% 0x34, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[0] = abi.read32(0x08011E8C);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!spawnProcCall(0x08011E71)) return;
            continue :blk 24;
        },
        13 => {
            abi.fetches(24);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x30, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x31, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x36);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write16(rt.r[5] +% 0x34, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(winGlyphMetricsReadBAbi, 0x08011EBD)) return;
            continue :blk 25;
        },
        14 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read32(0x08011EE0);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!spawnProcCall(0x08011ED7)) return;
            continue :blk 26;
        },
        15 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        16 => {
            abi.fetches(5);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            rt.cpuSub(null, rt.r[2], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 30;
            }
            continue :blk 29;
        },
        17 => {
            abi.fetches(30);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.r[3] = abi.read32(0x0801204C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[6] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[3] = abi.read32(0x08012050);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[2] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.r[2] = abi.read32(0x08012054);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 31;
        },
        18 => {
            abi.fetches(6);
            rt.r[13] +%= 0x10;
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        19 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 18;
        },
        20 => {
            abi.fetches(6);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[5] +% 0x24, rt.r[0]);
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(winTextRenderScriptAbi, 0x08011DBB)) return;
            continue :blk 32;
        },
        22 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.write32(rt.r[4] +% 0x18, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(winGlyphMetricsReadBAbi, 0x08011DD9)) return;
            continue :blk 33;
        },
        23 => {
            abi.fetches(3);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            continue :blk 34;
        },
        24 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            abi.write32(rt.r[4] +% 0x18, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(winGlyphMetricsReadBAbi, 0x08011E7D)) return;
            continue :blk 35;
        },
        25 => {
            abi.fetches(4);
            if (!abi.call(cutscene.cutsceneScriptBufferLoadAbi, 0x08011EC1)) return;
            continue :blk 36;
        },
        26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 18;
        },
        27 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(sprite_anim.spriteEntryClearFlagsAbi, 0x08011EF5)) return;
            continue :blk 37;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        29 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08011F50);
            rt.r[0] = abi.read32(0x08011F54);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x7);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        30 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08011FC4);
            rt.r[0] = abi.read32(0x08011FC8);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read8(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 43;
            }
            continue :blk 42;
        },
        31 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            continue :blk 23;
        },
        32 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 18;
        },
        33 => {
            abi.fetches(9);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x3C);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x17, true);
            if (!rt.CPU_Z) {
                continue :blk 45;
            }
            continue :blk 44;
        },
        34 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x3);
            continue :blk 18;
        },
        35 => {
            abi.fetches(7);
            abi.write32(rt.r[4] +% 0x28, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[5] +% 0x3C);
            abi.write32(rt.r[4] +% 0x2C, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 18;
        },
        36 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x3C);
            if (!abi.call(math.callViaR0, 0x08011EC7)) return;
            continue :blk 46;
        },
        37 => {
            abi.fetches(3);
            continue :blk 47;
        },
        38 => {
            abi.fetches(3);
            continue :blk 34;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x89, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 49;
            }
            continue :blk 48;
        },
        40 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08011F47)) return;
            continue :blk 50;
        },
        41 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 51;
        },
        42 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!bios.divSwiCall(0x08011FBD)) return;
            continue :blk 52;
        },
        43 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 53;
        },
        44 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 54;
        },
        45 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 54;
        },
        46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 18;
        },
        47 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 23;
        },
        48 => {
            abi.fetches(3);
            continue :blk 34;
        },
        49 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x80, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x3A, true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x39, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 47;
        },
        50 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 51;
        },
        51 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x32, true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[0] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x08011F90);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[3] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            if (!abi.call(map.terrain.drawUnitMapMetaTile, 0x08011F89)) return;
            continue :blk 55;
        },
        52 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            continue :blk 53;
        },
        53 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x32, true);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.r[0] = abi.read32(rt.r[5] +% 0x28);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x33, true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 6);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x08012004);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.r[3] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            abi.write32(rt.r[13] +% 0x4, rt.r[7]);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            if (!abi.call(map.terrain.drawUnitMapMetaTile, 0x08011FFD)) return;
            continue :blk 56;
        },
        54 => {
            abi.fetches(13);
            abi.write16(rt.r[4] +% 0x1E, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[5] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write32(rt.r[5] +% 0x20, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 18;
        },
        55 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 31;
        },
        56 => {
            abi.fetches(6);
            rt.r[0] = abi.read8(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write8(rt.r[6] +% 0x0, @truncate(rt.r[0]));
            continue :blk 31;
        },
        else => unreachable,
    }
}

pub fn fadeLerpStepFullAbi() callconv(.c) void {
    if (!abi.enter(0x08010000)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[6]));
            continue :blk 4;
        },
        4 => {
            abi.fetches(19);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[3]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeLerpStepPackedAbi() callconv(.c) void {
    if (!abi.enter(0x08010002)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[6]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(19);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[3]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeLerpStepMaskedAbi() callconv(.c) void {
    if (!abi.enter(0x08010006)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[6]));
            continue :blk 2;
        },
        2 => {
            abi.fetches(19);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[3]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeLerpStepClampAbi() callconv(.c) void {
    if (!abi.enter(0x0801000A)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[6]));
            continue :blk 1;
        },
        1 => {
            abi.fetches(19);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[3]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeLerpStepTailAbi() callconv(.c) void {
    if (!abi.enter(0x0801000C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            rt.r[1] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[3]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadePaletteLerpClampAbi() callconv(.c) void {
    if (!abi.enter(0x08010108)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[6]));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeChannelInitAbi() callconv(.c) void {
    if (!abi.enter(0x080104D4)) return;
    abi.fetches(36);
    rt.r[2] = abi.read32(0x08010518);
    abi.setRegNz(&rt.r[0], 0x21);
    rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
    rt.r[1] = abi.read8(rt.r[2] +% 0x1);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x41);
    rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.setRegNz(&rt.r[1], 0x7F);
    abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
    abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
    rt.r[0] = abi.read32(0x0801051C);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x08010520);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x08010524);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x08010528);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x0801052C);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x08010530);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x08010534);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x08010538);
    abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x0801053C);
    abi.setRegNz(&rt.r[1], 0x0);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.r[0] = abi.read32(0x08010540);
    abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadeChannelResetAbi() callconv(.c) void {
    if (!abi.enter(0x08010602)) return;
    abi.fetches(35);
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
    rt.r[1] = abi.read32(0x08010690);
    rt.r[0] = abi.read32(0x08010694);
    rt.r[0] = abi.read16(rt.r[0] +% 0x0);
    abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
    rt.r[2] = abi.read32(0x08010698);
    rt.r[1] = abi.read32(0x0801069C);
    rt.r[0] = abi.read32(rt.r[1] +% 0x0);
    abi.write32(rt.r[2] +% 0x0, rt.r[0]);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
    rt.r[0] = abi.read32(rt.r[1] +% 0x4);
    abi.write32(rt.r[2] +% 0x0, rt.r[0]);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
    rt.r[0] = abi.read32(rt.r[1] +% 0x8);
    abi.write32(rt.r[2] +% 0x0, rt.r[0]);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
    rt.r[0] = abi.read32(rt.r[1] +% 0xC);
    abi.write32(rt.r[2] +% 0x0, rt.r[0]);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
    rt.r[1] = abi.read32(0x080106A0);
    rt.r[0] = abi.read32(rt.r[1] +% 0x0);
    abi.write32(rt.r[2] +% 0x0, rt.r[0]);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
    rt.r[0] = abi.read32(rt.r[1] +% 0x4);
    abi.write32(rt.r[2] +% 0x0, rt.r[0]);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
    rt.r[0] = abi.read32(rt.r[1] +% 0x8);
    abi.write32(rt.r[2] +% 0x0, rt.r[0]);
    rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
    rt.r[0] = abi.read32(rt.r[1] +% 0xC);
    abi.write32(rt.r[2] +% 0x0, rt.r[0]);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn fadeTimerTickAbi() callconv(.c) void {
    if (!abi.enter(0x08010BA4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(11);
            rt.r[4] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[2], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn fadeActiveMaskSetAbi() callconv(.c) void {
    if (!abi.enter(0x08010BCC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(12);
            rt.r[5] = abi.read16(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn fadeTargetModeSetAbi() callconv(.c) void {
    if (!abi.enter(0x08010BF8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x2, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeProgressQueryAbi() callconv(.c) void {
    if (!abi.enter(0x08010EDC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08010EF0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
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
            rt.cpuSub(null, rt.r[1], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1B, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn fadeSequenceEntryAAbi() callconv(.c) void {
    if (!abi.enter(0x08011008)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            continue :blk 2;
        },
        2 => {
            abi.fetches(3);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(fadeSequenceRunAbi, 0x08011023)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn fadeSequenceEntryBAbi() callconv(.c) void {
    if (!abi.enter(0x08011010)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(fadeSequenceRunAbi, 0x08011023)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn fadeSequenceEntryCAbi() callconv(.c) void {
    if (!abi.enter(0x08011014)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(3);
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(fadeSequenceRunAbi, 0x08011023)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn fadeIoProcArg20LoadAbi() callconv(.c) void {
    if (!abi.enter(0x08011090)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            abi.pushLr();
            rt.r[0] = abi.read32(rt.r[0] +% 0x20);
            if (!abi.call(math.callViaR0, 0x08011099)) return;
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
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080110AC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            if (!clearProcSlotCall(0x080110A7)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn fadeIoProcArg24StoreAbi() callconv(.c) void {
    if (!abi.enter(0x080110B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x080110CC);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x24);
            if (!abi.call(math.callViaR0, 0x080110C7)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn fadeSlotStatusCheckAbi() callconv(.c) void {
    if (!abi.enter(0x080110DC)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], 0x81, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            rt.recompReturn(rt.r[14]);
            return;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            rt.cpuSub(null, rt.r[0], 0x40, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn fadeSlotClearAllAbi() callconv(.c) void {
    if (!abi.enter(0x08011114)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 1));
            rt.cpuSub(&rt.r[3], 0, rt.r[2], true);
            rt.cpuSub(null, rt.r[4], rt.r[3], true);
            if ((rt.CPU_N != rt.CPU_V)) {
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
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF0, true);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], rt.r[3], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x50, true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn bgShadowTileFillAbi() callconv(.c) void {
    if (!abi.enter(0x08011484)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(4);
            rt.r[4] = abi.read32(0x080114AC);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn bgLayerBlendCommitAbi() callconv(.c) void {
    if (!abi.enter(0x0801163C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[1], 0x1F);
            abi.setRegNz(&rt.r[5], rt.r[0] << 24);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 24));
            if (!abi.call(bgLayerBlendSetupAbi, 0x0801164D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0xFF);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[4] >> 24);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn bgLayerPaletteCommitAbi() callconv(.c) void {
    if (!abi.enter(0x080116D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[4], 0x1F);
            abi.setRegNz(&rt.r[5], rt.r[0] << 24);
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 24));
            if (!abi.call(bgLayerPaletteSetupAbi, 0x080116E9)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winBoxStyleInitAAbi() callconv(.c) void {
    if (!abi.enter(0x08011910)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(0x08011934);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x08011938);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winBoxStyleInitBAbi() callconv(.c) void {
    if (!abi.enter(0x0801193C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(0x08011960);
            abi.setRegNz(&rt.r[0], 0xBA);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x08011964);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winBoxStyleInitCAbi() callconv(.c) void {
    if (!abi.enter(0x08011968)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[4] = abi.read32(0x0801198C);
            rt.r[0] = abi.read32(0x08011990);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x08011994);
            continue :blk 1;
        },
        1 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winTextFlushStateAbi() callconv(.c) void {
    if (!abi.enter(0x0801222C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.pushLr();
            rt.r[1] = abi.read32(0x0801224C);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012250);
            if (!killProcByCallbackCall(0x08012241)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012254);
            if (!killProcByCallbackCall(0x08012247)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winTilemapRowClearAbi() callconv(.c) void {
    if (!abi.enter(0x08012C60)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            legacy_clusters.pushRegs(&.{ 4, 6, 14 });
            abi.setRegNz(&rt.r[6], 0);
            abi.setRegNz(&rt.r[0], rt.armLsr(rt.r[0], rt.r[1] & 0xFF));
            abi.setRegNz(&rt.r[6], 0);
            abi.write16(rt.r[3] +% 0x24, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[3], 0);
            abi.write8(rt.r[3] +% 0x1B, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[1], 9));
            abi.setRegNz(&rt.r[7], 0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn winTilemapBorderDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08012CC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x1F, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            abi.setRegNz(&rt.r[1], 0x10);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[0] +% 0x0, rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x10, true);
            abi.write32(rt.r[0] +% 0x4, rt.r[1]);
            abi.write32(rt.r[0] +% 0x8, rt.r[2]);
            abi.write32(rt.r[0] +% 0xC, rt.r[3]);
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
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

pub fn winTilemapBorderSyncAbi() callconv(.c) void {
    if (!abi.enter(0x08012CF0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.r[4] = abi.read32(0x08012D08);
            if (!abi.call(winTilemapBorderDrawAbi, 0x08012CF9)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn winFrameTileApplyAbi() callconv(.c) void {
    if (!abi.enter(0x08012D8C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08012DA4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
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
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(winFrameTileCopyAbi, 0x08012DA3)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn winFrameAttrApplyAbi() callconv(.c) void {
    if (!abi.enter(0x08012E14)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            abi.pushLr();
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08012E30);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(winFrameAttrCopyAbi, 0x08012E2B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn procSpawnRootAbi() callconv(.c) void {
    if (!abi.enter(0x080131E0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!allocProcSlotCall(0x080131EF)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(procAnimEntryBindAndStepAbi, 0x08013205)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

pub fn procSpriteListUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x08013508)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            abi.pushLr();
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            if (!abi.call(ui.screens.uiOamQueueInitZeroR3Abi, 0x08013527)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            if (!abi.call(ui.screens.uiOamQueueAllocWrapAbi, 0x0801351B)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn procAnimFrameSetAbi() callconv(.c) void {
    if (!abi.enter(0x080136A4)) return;
    abi.fetches(24);
    abi.setRegNz(&rt.r[1], rt.r[1] << 16);
    rt.r[3] = abi.read32(0x080136D0);
    abi.setRegNz(&rt.r[0], rt.r[0] << 16);
    abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
    abi.setRegNz(&rt.r[2], rt.r[0] << 1);
    rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
    abi.setRegNz(&rt.r[2], rt.r[2] << 5);
    rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
    abi.setRegNz(&rt.r[0], 0x4C);
    rt.r[2] = abi.read16(rt.r[2] +% 0x26);
    abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
    rt.r[0] = abi.read32(0x080136D4);
    rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
    abi.setRegNz(&rt.r[0], 0x0);
    abi.write16(rt.r[2] +% 0x1C, @truncate(rt.r[0]));
    rt.r[0] = abi.read32(rt.r[2] +% 0x48);
    abi.setRegNz(&rt.r[1], rt.r[1] >> 14);
    rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
    rt.r[0] = abi.read32(rt.r[1] +% 0x4);
    abi.write32(rt.r[2] +% 0x4, rt.r[0]);
    abi.write32(rt.r[2] +% 0x8, rt.r[0]);
    rt.recompReturn(rt.r[14]);
    return;
}

pub fn procCmdLoadPaletteDefAbi() callconv(.c) void {
    if (!abi.enter(0x08013E48)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            if (!abi.call(state.init.stateScriptPoolLookupAAbi, 0x08013E53)) return;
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
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08013E70);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[1] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn procCmdCallNativeBAbi() callconv(.c) void {
    if (!abi.enter(0x08013F44)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[2] = abi.read32(0x08013F6C);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            if (!abi.call(math.callViaR1, 0x08013F63)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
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
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadePaletteLerpWhiteAbi() callconv(.c) void {
    if (!abi.enter(0x08010044)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            rt.r[3] = abi.read32(0x080100B0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x30, true);
            if (rt.CPU_Z) {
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
            abi.fetches(47);
            rt.r[2] = abi.read32(0x080100B4);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[6]));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadePaletteLerpBlackAbi() callconv(.c) void {
    if (!abi.enter(0x080100C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            rt.r[3] = abi.read32(0x08010130);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x30, true);
            if (rt.CPU_Z) {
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
            abi.fetches(27);
            rt.r[2] = abi.read32(0x08010134);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[4]);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write32(rt.r[0] +% 0x0, rt.r[5]);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(22);
            rt.r[1] = abi.read16(rt.r[0] +% 0x8);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[6]));
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0xA);
            abi.setRegNz(&rt.r[1], 0x2);
            abi.write8(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn fadeBrightnessScaleAbi() callconv(.c) void {
    if (!abi.enter(0x080102F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{7});
            rt.r[0] = abi.read32(0x08010364);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[1], 0x0);
            if (!abi.call(hw.scalePaletteBrightnessAbi, 0x0801030F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[8] = rt.r[0];
            rt.r[5] = abi.read32(0x08010368);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 12);
            continue :blk 2;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[4], rt.r[7] >> 16);
            rt.r[2] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x40);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(hw.scalePaletteBrightnessAbi, 0x08010327)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x84);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(hw.scalePaletteBrightnessAbi, 0x08010331)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[1] = abi.read16(rt.r[6] +% 0x8);
            rt.r[0] = abi.read8(rt.r[6] +% 0xA);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            abi.setRegNz(&rt.r[0], 0x98);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(hw.scalePaletteBrightnessAbi, 0x08010345)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0xC, true);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0xC, true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            rt.cpuAdd(&rt.r[7], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[8] +%= rt.r[0];
            rt.r[0] = rt.r[8];
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeBlendMaskApplyAbi() callconv(.c) void {
    if (!abi.enter(0x080103C0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(23);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x0801040C);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(0x08010410);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[3] ^ rt.r[1]);
            rt.r[6] = abi.read32(0x08010414);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(0x08010418);
            rt.r[2] = abi.read32(0x0801041C);
            rt.r[4] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & ~rt.r[4]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[5] = abi.read32(0x08010420);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x0801043C);
            rt.r[1] = abi.read32(0x08010440);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(6);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x08010424);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            abi.write32(rt.r[5] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(0x08010428);
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

pub fn fadeTargetMaskSetAbi() callconv(.c) void {
    if (!abi.enter(0x08010574)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(73);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 19);
            rt.r[0] = abi.read32(0x08010644);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.r[0] = abi.read32(0x08010648);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xC, true);
            rt.r[0] = abi.read32(0x0801064C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x08010650);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x08010654);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x08010658);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x0801065C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x08010660);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x08010664);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x08010668);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2E, true);
            rt.r[0] = abi.read32(0x0801066C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x44, true);
            rt.r[0] = abi.read32(0x08010670);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x08010674);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x08010678);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x0801067C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.r[0] = abi.read32(0x08010680);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[3] = abi.read32(0x08010684);
            rt.r[2] = abi.read32(0x08010688);
            rt.r[0] = abi.read32(0x0801068C);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(35);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08010690);
            rt.r[0] = abi.read32(0x08010694);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08010698);
            rt.r[1] = abi.read32(0x0801069C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0xC);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.r[1] = abi.read32(0x080106A0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x4);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x8);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x4, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0xC);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeCommitAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x08010974)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(fadeTargetMaskSetAbi, 0x0801097B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(4);
            if (!abi.call(fadePaletteStepUpdateAbi, 0x0801097F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(44);
            rt.r[1] = abi.read32(0x080109D4);
            rt.r[0] = abi.read32(0x080109D8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[0] = abi.read32(0x080109DC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            rt.r[0] = abi.read32(0x080109E0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[0] = abi.read32(0x080109E4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[1], rt.r[1], 0x3, true);
            rt.r[0] = abi.read32(0x080109E8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[0] = abi.read32(0x080109EC);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x3, true);
            rt.r[0] = abi.read32(0x080109F0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[0] = abi.read32(0x080109F4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[0] = abi.read32(0x080109F8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.r[0] = abi.read32(0x080109FC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeWindowRangeConfigAbi() callconv(.c) void {
    if (!abi.enter(0x08010C18)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(22);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[12] = rt.r[0];
            rt.r[6] = abi.read8(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 8);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 15);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 10);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 6);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(12);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.r[0] +%= rt.r[12];
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[3], rt.r[6], true);
            if (!rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[1], rt.r[7], true);
            if (!rt.CPU_C) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn fadeOamRangeConfigAbi() callconv(.c) void {
    if (!abi.enter(0x080111A8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x30, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0xC0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x30);
            abi.setRegNz(&rt.r[1], rt.r[1] ^ rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 1;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xC0);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 4;
        },
        4 => {
            abi.fetches(12);
            rt.r[1] = abi.read16(rt.r[2] +% 0x8);
            abi.write16(rt.r[2] +% 0xE, @truncate(rt.r[1]));
            abi.write16(rt.r[2] +% 0x8, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & ~rt.r[1]);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[0]));
            abi.write16(rt.r[2] +% 0xC, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[3], 0x0, true);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08011228);
            continue :blk 8;
        },
        7 => {
            abi.fetches(8);
            rt.r[0] = abi.read16(rt.r[2] +% 0x10);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 9;
        },
        9 => {
            abi.fetches(13);
            rt.r[0] = abi.read16(rt.r[2] +% 0x8);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0xC);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0xA);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[2] +% 0xE);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        10 => {
            abi.fetches(5);
            abi.write16(rt.r[2] +% 0xA, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(0x08011208);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn bgShadowRectClearAbi() callconv(.c) void {
    if (!abi.enter(0x080114B0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[0] = abi.read32(0x08011530);
            rt.r[10] = rt.r[0];
            rt.r[2] = abi.read32(0x08011534);
            rt.r[8] = rt.r[2];
            rt.r[5] = abi.read32(0x08011538);
            abi.setRegNz(&rt.r[6], 0x1F);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[7] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], rt.r[1] << 4);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[12] = rt.r[1];
            continue :blk 2;
        },
        2 => {
            abi.fetches(30);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[5], true);
            rt.r[3] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[7] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn bgShadowRectCopyAbi() callconv(.c) void {
    if (!abi.enter(0x0801153C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(18);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            legacy_clusters.pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[0] = abi.read32(0x080115B8);
            rt.r[10] = rt.r[0];
            rt.r[2] = abi.read32(0x080115BC);
            rt.r[8] = rt.r[2];
            rt.r[5] = abi.read32(0x080115C0);
            abi.setRegNz(&rt.r[6], 0x1F);
            continue :blk 1;
        },
        1 => {
            abi.fetches(11);
            rt.r[7] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.r[2] = rt.r[9];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[7], rt.r[1] << 4);
            abi.write32(rt.r[13] +% 0x0, rt.r[7]);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            rt.r[12] = rt.r[1];
            continue :blk 2;
        },
        2 => {
            abi.fetches(27);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[5], true);
            rt.r[3] +%= rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.r[7] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[5], true);
            rt.r[7] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] >> 10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.r[1] = rt.r[12];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn bgLayerBlendSetupAbi() callconv(.c) void {
    if (!abi.enter(0x080115C4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{7});
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x08011630);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x08011634);
            rt.r[12] = rt.r[2];
            rt.r[6] = abi.read32(0x08011638);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[5], 0x1F);
            continue :blk 1;
        },
        1 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[3], rt.r[1] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            rt.r[4] +%= rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[7] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[7] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x20, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn bgLayerPaletteSetupAbi() callconv(.c) void {
    if (!abi.enter(0x08011660)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            legacy_clusters.pushRegs(&.{7});
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x080116CC);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[2], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[2] = abi.read32(0x080116D0);
            rt.r[12] = rt.r[2];
            rt.r[6] = abi.read32(0x080116D4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[5], 0x1F);
            continue :blk 1;
        },
        1 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[3], rt.r[1] << 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.r[7] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[4], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[6], true);
            rt.r[4] +%= rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.r[7] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[7] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[6], true);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[1], rt.r[3] >> 24);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 24));
            rt.cpuSub(null, rt.r[3], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            legacy_clusters.popRegsSeq(&.{3});
            rt.r[8] = rt.r[3];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winTextWindowCloseAbi() callconv(.c) void {
    if (!abi.enter(0x08012480)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x080124C8);
            if (!allocProcSlotCall(0x08012489)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.r[0] = ~rt.r[0];
            rt.updateNz(rt.r[0]);
            rt.cpuSub(&rt.r[1], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 31);
            rt.r[0] = abi.read32(0x080124CC);
            if (!allocProcSlotCall(0x0801249F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x080124D0);
            if (!allocProcSlotCall(0x080124AF)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 3;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        9 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn winDialogUpdateTickAbi() callconv(.c) void {
    if (!abi.enter(0x0801272C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(11);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08012784);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(sprite_anim.winPrimarySlotRegisterAbi, 0x0801273F)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08012788);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(sprite_anim.winPrimarySlotRegisterAbi, 0x0801274D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[6], 0xA4);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[6] >> 16);
            if (!abi.call(campaign.scoring.campaignTileCategoryQueryAbi, 0x0801275B)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 5);
            rt.r[1] = abi.read32(0x0801278C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(sprite_anim.spriteOamQueueAllocAbi, 0x0801276B)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[4], 0xB, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08012790);
            if (!abi.call(sprite_anim.spriteOamQueueAllocAbi, 0x0801277D)) return;
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn winPanelBoundsSetAbi() callconv(.c) void {
    if (!abi.enter(0x08012B04)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[3], 0x0, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x14);
            rt.r[4] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[7], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 10));
            rt.cpuAdd(&rt.r[5], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[4], rt.r[0] << 2);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modUnsigned32Call(0x08012B2F)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[7]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[5], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divUnsigned32Call(0x08012B4D)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winPanelClearTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08012B58)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(13);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[3], 0x0, true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[6], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 10));
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[1], true);
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.modSigned32Call(0x08012B77)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[1] = abi.read32(0x08012BA4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.r[3] = abi.read32(0x08012BA8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuSub(&rt.r[4], rt.r[4], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x08012B97)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn winTilemapRectFillAbi() callconv(.c) void {
    if (!abi.enter(0x08012C7C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x40, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.cpuSub(null, rt.r[1], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x32, true);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 4;
        },
        4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(14);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[3] +% 0x34);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[3] +% 0x34, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

pub fn winFrameAttrCopyAbi() callconv(.c) void {
    if (!abi.enter(0x08012DB0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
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
            abi.fetches(8);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x10, true);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(7);
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            rt.r[1] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[2] +% 0x0);
            continue :blk 6;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], rt.r[3], true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[2] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 13;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[4]);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 3;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[3], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x10, true);
            rt.r[0] = abi.read32(rt.r[3] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 12;
        },
        14 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            continue :blk 8;
        },
        else => unreachable,
    }
}

pub fn winDialogFrameRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08012EE0)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(10);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(0x08012F04);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(&rt.r[5], 0, rt.r[5], true);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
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
            abi.fetches(7);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(winFrameTileApplyAbi, 0x08012EFB)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },
        5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            continue :blk 3;
        },
        8 => {
            abi.fetches(7);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        else => unreachable,
    }
}

pub fn procPoolResetAllAbi() callconv(.c) void {
    if (!abi.enter(0x08013000)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x20, true);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x20, true);
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[9], rt.r[4], true);
            if (!rt.CPU_C) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(21);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[6], true);
            abi.write32(rt.r[3] +% 0x0, rt.r[1]);
            abi.write32(rt.r[3] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            rt.cpuAdd(&rt.r[2], rt.r[1], 0x0, true);
            rt.r[0] = rt.r[10];
            abi.write32(rt.r[2] +% 0x0, rt.r[0]);
            rt.r[3] = rt.r[9];
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[6], true);
            rt.r[3] = rt.r[8];
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[2] +% 0x4, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write32(rt.r[2] +% 0x8, rt.r[0]);
            continue :blk 5;
        },
        4 => {
            abi.fetches(9);
            rt.r[0] = rt.r[10];
            abi.write32(rt.r[3] +% 0x0, rt.r[0]);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.write32(rt.r[3] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[3] +% 0x8, rt.r[0]);
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            legacy_clusters.popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn procSpawnChildAbi() callconv(.c) void {
    if (!abi.enter(0x0801320C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!allocProcSlotCall(0x0801321B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 24));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            if (!abi.call(procTreeStepClusterAbi, 0x08013235)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.r[1] = abi.read32(0x08013244);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn procSlotReleaseAbi() callconv(.c) void {
    if (!abi.enter(0x08013248)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[6] = abi.read32(0x08013294);
            rt.r[7] = abi.read16(rt.r[6] +% 0x0);
            rt.r[2] = abi.read32(0x08013298);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[0], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[4] +% 0x0, rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xC, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read16(rt.r[4] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(6);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR1, 0x08013275)) return;
            continue :blk 1;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(procAnimStepAndClearOamAbi, 0x08013285)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[7]));
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6, 7 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            if (!abi.call(sprite_anim.animReleaseSignedHandleAbi, 0x0801328D)) return;
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn procKillByScriptDefAbi() callconv(.c) void {
    if (!abi.enter(0x0801329C)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x080132C0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(procSlotReleaseAbi, 0x080132B9)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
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
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn procWakeByScriptDefAbi() callconv(.c) void {
    if (!abi.enter(0x080132D8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[2] = abi.read32(0x080132F8);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(procSlotReleaseAbi, 0x080132F3)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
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
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn procTreeTickPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x080138F8)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x08013934);
            abi.setRegNz(&rt.r[3], 0x1);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write16(rt.r[1] +% 0x12, @truncate(rt.r[0]));
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            if (!abi.call(procSlotTreeWalkAbi, 0x08013923)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(procAnySlotActiveAbi, 0x08013927)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn procTreeTickSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x08013938)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(6);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[3] = abi.read32(0x08013980);
            abi.setRegNz(&rt.r[4], 0x80);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x14);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[2], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[5] = abi.read16(rt.r[1] +% 0x12);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[5]);
            abi.write16(rt.r[1] +% 0x12, @truncate(rt.r[0]));
            continue :blk 3;
        },
        5 => {
            abi.fetches(4);
            if (!abi.call(procSlotTreeWalkAbi, 0x0801396F)) return;
            continue :blk 6;
        },
        6 => {
            abi.fetches(4);
            if (!abi.call(procAnySlotActiveAbi, 0x08013973)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5 });
            legacy_clusters.popRegsSeq(&.{0});
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

pub fn procCmdYieldOrLoopAbi() callconv(.c) void {
    if (!abi.enter(0x08013CC4)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(15);
            legacy_clusters.pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[5] = abi.read32(0x08013CF0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x27, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },
        4 => {
            abi.fetches(5);
            legacy_clusters.popRegsSeq(&.{ 4, 5, 6 });
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x8, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 4;
        },
        else => unreachable,
    }
}

pub fn procCmdRepeatCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08013D64)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[2] = abi.read32(0x08013D94);
            abi.setRegNz(&rt.r[4], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[5], rt.r[4], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(math.callViaR1, 0x08013D83)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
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
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn procCmdCallNativeAAbi() callconv(.c) void {
    if (!abi.enter(0x08013F04)) return;
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(17);
            legacy_clusters.pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[2] = abi.read32(0x08013F30);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x4, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            if (!abi.call(math.callViaR1, 0x08013F23)) return;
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
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x8, true);
            abi.write32(rt.r[4] +% 0x0, rt.r[0]);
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
            legacy_clusters.popRegsSeq(&.{4});
            legacy_clusters.popRegsSeq(&.{1});
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

pub fn fadeCallbackTailBranchAbi() callconv(.c) void {
    legacy_clusters.bxRegLegacy(0x08010970, 0);
}

pub fn bgLayerBlendShiftAbi() callconv(.c) void {
    if (!abi.enter(0x08011636)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    abi.setRegNz(&rt.r[4], rt.r[2] << 19);
    abi.setRegNz(&rt.r[1], rt.r[0] << 8);
    bgLayerBlendCommitAbi();
}
