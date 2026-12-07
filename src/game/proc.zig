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
const clusters = @import("clusters.zig");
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
    clusters.clusterProcTreeStep(0);
}

pub fn procVramSyncStepAbi() callconv(.c) void {
    if (!abi.enter(0x08010A00)) return;
    clusters.clusterProcVramSync(0);
}

pub fn procSlotAllocClusterAbi() callconv(.c) void {
    if (!abi.enter(0x0801114C)) return;
    clusters.clusterProcSlotAlloc(0);
}

pub fn procCallbackStepPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x080130A0)) return;
    clusters.clusterProcCallbackStep(0);
}

pub fn procCallbackStepSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x080130BE)) return;
    clusters.clusterProcCallbackStep(2);
}

pub fn procFadeStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x080134D4)) return;
    clusters.clusterProcFadeStep(0);
}

pub fn procOverlayStepClusterAbi() callconv(.c) void {
    if (!abi.enter(0x080139D4)) return;
    clusters.clusterProcOverlayStep(0);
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

fn popPcR0() void {
    abi.popRegsSeq(&.{0});
    rt.r[15] = rt.r[0];
    rt.recompReturn(rt.r[0]);
}

pub fn fadeRegPairWriteAbi() callconv(.c) void {
    if (!abi.enter(0x08010406)) return;
    mem.writeU16(rt.r[1], mem.readU16(rt.r[0]));
    mem.writeU16(rt.r[2], @truncate(rt.r[3]));
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn fadeRegSingleWriteAbi() callconv(.c) void {
    if (!abi.enter(0x0801040A)) return;
    mem.writeU16(rt.r[2], @truncate(rt.r[3]));
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn fadeBlendRegsInitAbi() callconv(.c) void {
    if (!abi.enter(0x08010968)) return;
    abi.pushLr();
    if (!abi.call(hw.initFadeBlendRegsAbi, 0x0801096F)) return;
    popPcR0();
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
    abi.pushRegs(&.{ 2, 3 });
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
    const p = rt.r[0];
    const timer = mem.readU16(p +% 0x1E);
    if (timer == 0) {
        mem.writeU32(p +% 8, 0);
    }
    mem.writeU16(p +% 0x1E, timer -% 1);
    abi.retLr();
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
    const base = mem.readU32(0x08013328);
    const idx: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const slot = base +% @as(u32, @bitCast(@as(i32, idx) * 96));
    rt.r[0] = @intFromBool(mem.readU32(slot) != 0);
    abi.retLr();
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
    abi.pushLr();
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const ch = rt.r[2] & 0xFF;
    rt.r[0] = arg0;
    rt.r[1] = arg1;
    switch (ch) {
        0x2E, 0x2C => {
            rt.r[2] = 0x3C;
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010F6F)) return;
        },
        0x2D, 0x3D, 0x5F, 0x3A, 0x2F => {
            rt.r[2] = 0x3D;
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FBB)) return;
        },
        0x28 => {
            rt.r[2] = 0x3A;
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010F8D)) return;
        },
        0x29 => {
            rt.r[2] = 0x3B;
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010F9B)) return;
        },
        0x20 => {
            rt.r[2] = 0x3F;
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FAD)) return;
        },
        0x25 => {
            rt.r[2] = 0x3E;
            if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FC9)) return;
        },
        else => {
            if (ch > 0x60) {
                rt.r[2] = (ch +% mem.readU32(0x08010FD4)) & 0xFFFF;
                if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FEB)) return;
            } else if (ch > 0x40) {
                rt.r[2] = (ch +% mem.readU32(0x08010FEC)) & 0xFFFF;
                if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FEB)) return;
            } else {
                rt.r[2] = (ch +% mem.readU32(0x08011004)) & 0xFFFF;
                if (!abi.call(fadeCallbackFlagWriteAbi, 0x08010FFF)) return;
            }
        },
    }
    popPcR0();
}

pub fn bgShadowStateClearAbi() callconv(.c) void {
    if (!abi.enter(0x080113E8)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    var src = rt.r[0];
    const start: i32 = @intCast(rt.r[1] & 0xFFFF);
    const end: i32 = @bitCast(@as(u32, @intCast(start)) +% (rt.r[2] & 0xFFFF));
    const val_u8: u8 = @truncate(rt.r[3]);
    const bias: u32 = if (@as(i8, @bitCast(val_u8)) < 0) 0x20 else 0;
    if (start < end) {
        const dst_rgb = mem.readU32(0x0801147C);
        const dirty_base = mem.readU32(0x08011480);
        var pal = start;
        while (pal < end) : (pal += 1) {
            const pal_u: u32 = @intCast(pal);
            mem.writeU8(dirty_base +% pal_u, val_u8);
            var col: u32 = 0;
            while (col < 16) : (col += 1) {
                const c = mem.readU16(src);
                src +%= 2;
                const off = ((pal_u << 4) +% col) * 3;
                mem.writeU8(dst_rgb +% off, @truncate((c & 0x1F) +% bias));
                mem.writeU8(dst_rgb +% off +% 1, @truncate(((c >> 5) & 0x1F) +% bias));
                mem.writeU8(dst_rgb +% off +% 2, @truncate(((c >> 10) & 0x1F) +% bias));
            }
        }
    }
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

fn clampShadowPaletteChannel(v: u8) u16 {
    const s: i16 = @as(i16, @as(i8, @bitCast(v))) - 0x20;
    return @intCast(std.math.clamp(s, 0, 0x1F));
}

pub fn shadowPaletteFlushAllAbi() callconv(.c) void {
    if (!abi.enter(0x080116F4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    const dirty_base = mem.readU32(0x080117D4);
    const shadow_pal = mem.readU32(0x080117D8);
    const rgb_base = mem.readU32(0x080117DC);
    var pal: i32 = 0x1F;
    while (pal >= 0) : (pal -= 1) {
        const pal_u: u32 = @intCast(pal);
        const delta: i8 = @bitCast(mem.readU8(dirty_base +% pal_u));
        if (delta == 0) continue;
        var col: i32 = 0xF;
        while (col >= 0) : (col -= 1) {
            const pal_col = (pal_u << 4) +% @as(u32, @intCast(col));
            const rgb_off = pal_col * 3;
            const r = mem.readU8(rgb_base +% rgb_off) +% @as(u8, @bitCast(delta));
            const g = mem.readU8(rgb_base +% rgb_off +% 1) +% @as(u8, @bitCast(delta));
            const b = mem.readU8(rgb_base +% rgb_off +% 2) +% @as(u8, @bitCast(delta));
            mem.writeU8(rgb_base +% rgb_off, r);
            mem.writeU8(rgb_base +% rgb_off +% 1, g);
            mem.writeU8(rgb_base +% rgb_off +% 2, b);
            const rgb555 = clampShadowPaletteChannel(r) |
                (clampShadowPaletteChannel(g) << 5) |
                (clampShadowPaletteChannel(b) << 10);
            mem.writeU16(shadow_pal +% (pal_col << 1), rgb555);
        }
    }
    if (!abi.call(hw.flushShadowPalette, 0x080117C5)) return;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

pub fn bgVramAutoSyncTickAbi() callconv(.c) void {
    if (!abi.enter(0x08011844)) return;
    abi.pushRegs(&.{ 4, 14 });
    const flag_addr = mem.readU32(0x080118E8);
    const flags = mem.readU16(flag_addr);
    const channels = [_]struct {
        mask: u16,
        src_ptr: u32,
        ctrl_ptr: u32,
        ret_addr: u32,
    }{
        .{ .mask = 1, .src_ptr = 0x080118EC, .ctrl_ptr = 0x080118F0, .ret_addr = 0x0801186D },
        .{ .mask = 2, .src_ptr = 0x080118F4, .ctrl_ptr = 0x080118F8, .ret_addr = 0x08011891 },
        .{ .mask = 4, .src_ptr = 0x080118FC, .ctrl_ptr = 0x08011900, .ret_addr = 0x080118B5 },
        .{ .mask = 8, .src_ptr = 0x08011904, .ctrl_ptr = 0x08011908, .ret_addr = 0x080118D9 },
    };
    inline for (channels) |ch| {
        if ((flags & ch.mask) != 0) {
            rt.r[0] = mem.readU32(ch.src_ptr);
            const bank = mem.readU8(mem.readU32(ch.ctrl_ptr) +% 1) & 0x1F;
            rt.r[1] = (@as(u32, bank) << 11) +% (0xC0 << 19);
            rt.r[2] = 0x800;
            if (!dma.copyAutoAbiCall(ch.ret_addr)) return;
        }
    }
    mem.writeU16(flag_addr, 0);
    mem.writeU8(mem.readU32(0x0801190C), 0);
    abi.popRegsSeq(&.{4});
    popPcR0();
}

pub fn winTextBufferResetAbi() callconv(.c) void {
    if (!abi.enter(0x08011C80)) return;
    var p = rt.r[0];
    while (true) {
        const ch = mem.readU8(p);
        if (ch == 0) {
            rt.r[0] = 1;
            break;
        }
        if (ch == 0x14) {
            rt.r[0] = 0;
            break;
        }
        if (ch > 0x14) {
            if (ch > 0x17) {
                if (ch > 0x83 or ch < 0x80) {
                    p +%= 2;
                } else {
                    p +%= 1;
                }
            } else if (ch >= 0x16) {
                if ((ch -% 0x16) <= 1) {
                    p +%= 1;
                }
            } else {
                p +%= 1;
            }
        } else if (ch == 0xA) {
            p +%= 1;
            if (((mem.readU8(p) +% 0x80) & 0xFF) <= 1) {
                p +%= 1;
            }
        } else if (ch > 0xA) {
            if (ch > 0xF or ch < 0xC) {
                p +%= 2;
            } else {
                p +%= 1;
            }
        } else if (ch == 9) {
            p +%= 1;
            if (((mem.readU8(p) +% 0x80) & 0xFF) <= 0x14) {
                p +%= 1;
            }
        } else {
            p +%= 2;
        }
    }
    abi.retLr();
}

pub fn winPanelDrawAndInitAbi() callconv(.c) void {
    if (!abi.enter(0x08012A68)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    const arg0 = rt.r[0] & 0xFFFF;
    const arg1 = rt.r[1] & 0xFFFF;
    const arg2 = rt.r[2];
    const arg3 = rt.r[3];
    const arg4 = mem.readU32(rt.r[13] +% 0x20) & 0xFFFF;
    const arg5 = mem.readU32(rt.r[13] +% 0x24) & 0xFFFF;
    rt.r[0] = 0;
    if (!allocProcSlotCall(0x08012A97)) return;
    const slot_idx: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    const proc_ptr = mem.readU32(0x08012AE4) +% @as(u32, @bitCast(@as(i32, slot_idx) * 96));
    mem.writeU32(proc_ptr +% 0x20, arg3);
    mem.writeU32(proc_ptr +% 0x24, 0);
    mem.writeU32(proc_ptr +% 0x28, arg2);
    mem.writeU16(proc_ptr +% 0x2C, @truncate(arg4));
    mem.writeU16(proc_ptr +% 0x2E, 0);
    mem.writeU8(proc_ptr +% 0x30, @truncate(arg0));
    mem.writeU8(proc_ptr +% 0x32, @truncate(arg0));
    mem.writeU8(proc_ptr +% 0x33, @truncate(arg1));
    while (true) {
        rt.r[0] = proc_ptr;
        if (!abi.call(winGlyphMetricsReadAAbi, 0x08012AC9)) return;
        const w = rt.r[0];
        rt.r[0] = proc_ptr;
        rt.r[1] = w;
        if (!abi.call(winTextRenderScriptAbi, 0x08012AD3)) return;
        const res: i16 = @truncate(@as(i32, @bitCast(rt.r[0])));
        if (res == 1) {
            rt.r[0] = proc_ptr;
            rt.r[1] = w;
            rt.r[2] = arg5;
            if (!abi.call(unit.overlay.unitCursorStepAdvanceAbi, 0x08012AF3)) return;
        } else if (res == 0) {
            break;
        }
    }
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

pub fn winPanelOverlayCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08012BB8)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    const res: u32 = blk: {
        rt.r[0] = mem.readU32(0x08012C4C);
        if (!allocProcSlotCall(0x08012BC1)) return;
        const s0: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
        if (s0 == -1) break :blk 1;

        var prev: i32 = s0;
        const checks1 = [_]struct { addr: u32, ret_addr: u32, is_pool: bool }{
            .{ .addr = 0x08012C50, .ret_addr = 0x08012BD3, .is_pool = false },
            .{ .addr = 0x08012C54, .ret_addr = 0x08012BE1, .is_pool = true },
            .{ .addr = 0x08012C58, .ret_addr = 0x08012BEF, .is_pool = true },
            .{ .addr = 0x08012C5C, .ret_addr = 0x08012BFD, .is_pool = true },
            .{ .addr = 0x08012C60, .ret_addr = 0x08012C0B, .is_pool = false },
            .{ .addr = 0x08012C64, .ret_addr = 0x08012C19, .is_pool = false },
        };
        inline for (checks1) |c| {
            rt.r[0] = mem.readU32(c.addr);
            if (c.is_pool) {
                if (!abi.call(state.init.stateScriptPoolLookupBAbi, c.ret_addr)) return;
                const v: i16 = @truncate(@as(i32, @bitCast(rt.r[0])));
                if (@as(i32, v) != prev) break :blk 0;
                prev = v;
            } else {
                if (!allocProcSlotCall(c.ret_addr)) return;
                const v: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
                if (@as(i32, v) != prev) break :blk 0;
                prev = v;
            }
        }

        if (!abi.call(state.loop.getMainLoopCallback, 0x08012C25)) return;
        if (rt.r[0] == mem.readU32(0x08012C68)) break :blk 1;

        const checks2 = [_]struct { addr: u32, ret_addr: u32 }{
            .{ .addr = 0x08012C6C, .ret_addr = 0x08012C31 },
            .{ .addr = 0x08012C70, .ret_addr = 0x08012C3F },
        };
        inline for (checks2) |c| {
            rt.r[0] = mem.readU32(c.addr);
            if (!allocProcSlotCall(c.ret_addr)) return;
            const v: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
            if (@as(i32, v) != prev) break :blk 1;
            prev = v;
        }
        break :blk 0;
    };
    rt.r[0] = res;
    abi.popRegsSeq(&.{ 4, 5 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn winFrameTileCopyAbi() callconv(.c) void {
    if (!abi.enter(0x08012D14)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const req = (rt.r[1] +% 0xF) & ~@as(u32, 0xF);
    var res: u32 = 0;
    if (req != 0) {
        var cur = rt.r[0];
        var best_node: u32 = 0;
        var best_size: u32 = 0;
        var best_next: u32 = 0;
        while (cur != 0) {
            if (mem.readU32(cur +% 8) == 0) {
                const sz = mem.readU32(cur +% 4);
                if (sz >= req and (best_size == 0 or best_size > sz)) {
                    best_node = cur;
                    best_size = sz;
                    best_next = mem.readU32(cur);
                }
            }
            cur = mem.readU32(cur);
        }
        if (best_size != 0) {
            const split_sz = req +% 0x10;
            if (best_size >= req +% 0x20) {
                const split = best_node +% split_sz;
                mem.writeU32(best_node, split);
                mem.writeU32(best_node +% 4, req);
                mem.writeU32(best_node +% 8, 1);
                mem.writeU32(split, best_next);
                mem.writeU32(split +% 4, best_size -% split_sz);
                mem.writeU32(split +% 8, 0);
            } else {
                mem.writeU32(best_node, best_next);
                mem.writeU32(best_node +% 4, best_size);
                mem.writeU32(best_node +% 8, 1);
            }
            res = best_node +% 0x10;
        }
    }
    rt.r[0] = res;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn winDialogFrameBuildAbi() callconv(.c) void {
    if (!abi.enter(0x08012E34)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const ptr = rt.r[0];
    const req_in = rt.r[1];
    var res: u32 = 0;
    if (ptr == 0) {
        rt.r[0] = req_in;
        if (!abi.call(winFrameTileApplyAbi, 0x08012E45)) return;
        res = rt.r[0];
    } else if (req_in == 0) {
        rt.r[0] = ptr;
        if (!abi.call(winFrameAttrApplyAbi, 0x08012E51)) return;
        res = 0;
    } else {
        const req = (req_in +% 0xF) & ~@as(u32, 0xF);
        const hdr = ptr -% 0x10;
        const head_ptr = mem.readU32(0x08012EAC);
        mem.writeU32(head_ptr, hdr);
        if (mem.readU32(hdr +% 8) != 0) {
            var next = mem.readU32(hdr);
            var cur_size = mem.readU32(hdr +% 4);
            mem.writeU32(head_ptr, next);
            if (next != 0 and mem.readU32(next +% 8) == 0) {
                cur_size +%= mem.readU32(next +% 4) +% 0x10;
                next = mem.readU32(next);
            }
            mem.writeU32(head_ptr, hdr);
            if (req <= cur_size) {
                if (req +% 0x20 < cur_size) {
                    const split = ptr +% req +% 0x10;
                    mem.writeU32(hdr, split);
                    mem.writeU32(hdr +% 4, req);
                    mem.writeU32(head_ptr, split);
                    mem.writeU32(split, next);
                    mem.writeU32(split +% 4, cur_size -% req -% 0x10);
                    mem.writeU32(split +% 8, 0);
                } else {
                    mem.writeU32(hdr, next);
                    mem.writeU32(hdr +% 4, cur_size);
                }
                res = ptr;
            } else {
                rt.r[0] = req;
                if (!abi.call(winFrameTileApplyAbi, 0x08012E93)) return;
                const new_ptr = rt.r[0];
                if (new_ptr != 0) {
                    rt.r[0] = new_ptr;
                    rt.r[1] = ptr;
                    rt.r[2] = req;
                    if (!abi.call(crt.cMemcpy, 0x08012EA3)) return;
                    rt.r[0] = ptr;
                    if (!abi.call(winFrameAttrApplyAbi, 0x08012EA9)) return;
                    res = new_ptr;
                }
            }
        }
    }
    rt.r[0] = res;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

fn finishProcAnimSpawn(
    proc_pool_ptr: u32,
    anim_pool_ptr: u32,
    arg0: u32,
    sub_idx: u32,
    slot_idx: i8,
    anim_idx: i8,
    comptime bind_ret: u32,
) i32 {
    if (anim_idx == -1) return -1;
    const proc_ptr = mem.readU32(proc_pool_ptr) +% @as(u32, @bitCast(@as(i32, slot_idx) * 96));
    mem.writeU16(proc_ptr +% 0x26, @bitCast(@as(i16, anim_idx)));
    rt.r[0] = arg0;
    rt.r[1] = @bitCast(@as(i32, slot_idx));
    rt.r[2] = sub_idx;
    if (!abi.call(procAnimEntryBindAndStepAbi, bind_ret)) return -2;
    mem.writeU16(proc_ptr +% 0x12, mem.readU16(proc_ptr +% 0x12) | 2);
    const anim_base = mem.readU32(anim_pool_ptr);
    const anim_ptr = anim_base +% (@as(u32, @bitCast(@as(i32, anim_idx))) *% 0x4C);
    mem.writeU16(anim_ptr +% 0x38, @bitCast(@as(i16, slot_idx)));
    return slot_idx;
}

pub fn procAnimSlotSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x08013330)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    const arg0 = rt.r[0];
    const sub_idx = rt.r[1] & 0xFF;
    const anim_arg0 = rt.r[2];
    const anim_arg1 = rt.r[3];
    const anim_arg2 = mem.readU32(rt.r[13] +% 0x20) & 0xFF;
    rt.r[0] = 0;
    if (!allocProcSlotCall(0x08013355)) return;
    const slot_idx: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    var ret: i32 = slot_idx;
    if (slot_idx != -1) {
        rt.r[0] = anim_arg0;
        rt.r[1] = anim_arg1;
        rt.r[2] = anim_arg2;
        if (!abi.call(sprite_anim.animSpawnFreeSlotAbi, 0x0801336F)) return;
        const anim_idx: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
        ret = finishProcAnimSpawn(0x080133B8, 0x080133BC, arg0, sub_idx, slot_idx, anim_idx, 0x08013391);
        if (ret == -2) return;
    }
    rt.r[0] = @bitCast(ret);
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn procEntitySlotSpawnAbi() callconv(.c) void {
    if (!abi.enter(0x080133C0)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    const arg0 = rt.r[0];
    const sub_idx = rt.r[1] & 0xFF;
    const anim_arg0 = rt.r[2];
    const anim_arg1: i16 = @bitCast(@as(u16, @truncate(rt.r[3])));
    const anim_arg2 = mem.readU32(rt.r[13] +% 0x20) & 0xFF;
    rt.r[0] = 0;
    if (!allocProcSlotCall(0x080133E7)) return;
    const slot_idx: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    var ret: i32 = slot_idx;
    if (slot_idx != -1) {
        rt.r[0] = anim_arg0;
        rt.r[1] = @bitCast(@as(i32, anim_arg1));
        rt.r[2] = anim_arg2;
        if (!abi.call(state.init.stateSpawnEntitySlotAnimAAbi, 0x08013403)) return;
        const anim_idx: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
        ret = finishProcAnimSpawn(0x0801344C, 0x08013450, arg0, sub_idx, slot_idx, anim_idx, 0x08013425);
        if (ret == -2) return;
    }
    rt.r[0] = @bitCast(ret);
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn procSlotTreeWalkAbi() callconv(.c) void {
    if (!abi.enter(0x08013A40)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    const proc_base = mem.readU32(0x08013B30);
    var slots: [40]u8 = undefined;
    var count: usize = 0;
    for (0..0x28) |idx| {
        const slot = proc_base +% (@as(u32, @intCast(idx)) * 96);
        if (mem.readU32(slot) != 0 and (mem.readU16(slot +% 0x12) & 1) != 0) {
            slots[count] = @intCast(idx);
            count += 1;
        }
    }
    if (count > 1) {
        var i: usize = 0;
        while (i < count - 1) : (i += 1) {
            var j: usize = i + 1;
            while (j < count) : (j += 1) {
                const prio_i = mem.readU8(proc_base +% (@as(u32, slots[i]) * 96) +% 0x14) & 0x7F;
                const prio_j = mem.readU8(proc_base +% (@as(u32, slots[j]) * 96) +% 0x14) & 0x7F;
                if (prio_i > prio_j) {
                    const tmp = slots[i];
                    slots[i] = slots[j];
                    slots[j] = tmp;
                }
            }
        }
    }
    for (slots[0..count]) |idx| {
        const slot = proc_base +% (@as(u32, idx) * 96);
        if (mem.readU32(slot) != 0) {
            rt.r[0] = idx;
            if (!abi.call(procSlotTickIfActiveAbi, 0x08013B17)) return;
        }
    }
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

fn fadePaletteTransferLoop(cursor_addr: u32, base: u32, start_cursor: i16) void {
    var cursor = start_cursor;
    while (cursor >= 0) {
        const slot = base +% @as(u32, @bitCast(@as(i32, cursor) * 12));
        const mode = mem.readU8(slot +% 0xA);
        if (mode <= 5) {
            const target = mem.readU32(mem.readU32(0x08010190) +% (@as(u32, mode) << 2)) & ~@as(u32, 1);
            const src = mem.readU32(slot);
            const dst = mem.readU32(slot +% 4);
            const sz: u32 = mem.readU16(slot +% 8);
            switch (target) {
                0x080101AC => {
                    rt.r[0] = src;
                    rt.r[1] = dst;
                    rt.r[2] = sz;
                    if (!dma.copyAutoAbiCall(0x080101E5)) return;
                },
                0x080101EC => {
                    rt.r[0] = src;
                    rt.r[1] = dst;
                    rt.r[2] = sz >> 1;
                    if (!abi.call(bios.cpuSetAbi, 0x08010227)) return;
                },
                0x0801022C => {
                    rt.r[0] = src;
                    rt.r[1] = dst;
                    if (!dma.copyVramCheckedCall(0x08010255)) return;
                },
                0x0801025C => {
                    mem.writeU16(rt.r[13], 0);
                    rt.r[0] = rt.r[13];
                    rt.r[1] = dst;
                    rt.r[2] = (sz >> 1) | 0x0100_0000;
                    if (!abi.call(bios.cpuSetAbi, 0x08010293)) return;
                },
                0x08010298 => {
                    mem.writeU32(rt.r[13] +% 4, 0);
                    rt.r[0] = rt.r[13] +% 4;
                    rt.r[1] = dst;
                    rt.r[2] = (sz >> 2) | 0x0100_0000;
                    if (!abi.call(bios.cpuFastSetAbi, 0x080102CD)) return;
                },
                else => {
                    dispatch.awre_cpu_bx(target | 1);
                    return;
                },
            }
        }
        cursor -= 1;
        mem.writeU16(cursor_addr, @bitCast(cursor));
    }
    if (!abi.call(hw.dmaTransferWithConfigAbi, 0x080102E5)) return;
    mem.writeU16(0x0500_0000, 0);
    rt.r[13] +%= 8;
    abi.popRegsSeq(&.{4});
    popPcR0();
}

pub fn fadePaletteTransferPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x08010144)) return;
    abi.pushRegs(&.{ 4, 14 });
    rt.r[13] -%= 8;
    const cursor_addr = mem.readU32(0x08010188);
    if (mem.readU16(cursor_addr) == 0) {
        rt.r[13] +%= 8;
        abi.popRegsSeq(&.{4});
        popPcR0();
        return;
    }
    const cursor: i16 = @as(i16, @bitCast(mem.readU16(cursor_addr))) - 1;
    mem.writeU16(cursor_addr, @bitCast(cursor));
    const base = mem.readU32(0x0801018C);
    fadePaletteTransferLoop(cursor_addr, base, cursor);
}

pub fn fadePaletteTransferSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x080101FE)) return;
    const cursor_addr = rt.r[3];
    const base = rt.r[4];
    const cur: i16 = @bitCast(mem.readU16(cursor_addr));
    const slot = base +% @as(u32, @bitCast(@as(i32, cur) * 12));
    rt.r[1] = mem.readU32(slot +% 4);
    rt.r[2] = @as(u32, mem.readU16(slot +% 8)) >> 1;
    if (!abi.call(bios.cpuSetAbi, 0x08010227)) return;
    const next_cursor: i16 = @as(i16, @bitCast(mem.readU16(cursor_addr))) - 1;
    mem.writeU16(cursor_addr, @bitCast(next_cursor));
    fadePaletteTransferLoop(cursor_addr, base, next_cursor);
}

fn fadeBgStartActiveBody(cfg_base: u32, bg0_ctrl: u32) void {
    const bg1_ctrl = mem.readU32(0x08010EB4);
    const bg2_ctrl = mem.readU32(0x08010EB8);
    const bg3_ctrl = mem.readU32(0x08010EBC);
    const bg_specs = [_]struct {
        ctrl: u32,
        off: u32,
        ret14: u32,
        ret11: u32,
        ret6: u32,
    }{
        .{ .ctrl = bg0_ctrl, .off = 0x00, .ret14 = 0x08010D1D, .ret11 = 0x08010D25, .ret6 = 0x08010D2D },
        .{ .ctrl = bg1_ctrl, .off = 0x10, .ret14 = 0x08010D37, .ret11 = 0x08010D3F, .ret6 = 0x08010D47 },
        .{ .ctrl = bg2_ctrl, .off = 0x20, .ret14 = 0x08010D51, .ret11 = 0x08010D59, .ret6 = 0x08010D61 },
        .{ .ctrl = bg3_ctrl, .off = 0x30, .ret14 = 0x08010D6D, .ret11 = 0x08010D75, .ret6 = 0x08010D7D },
    };
    inline for (bg_specs) |s| {
        rt.r[0] = s.ctrl;
        rt.r[1] = mem.readU32(cfg_base +% s.off);
        if (!abi.call(fadeParamShiftRight14Abi, s.ret14)) return;
        rt.r[0] = s.ctrl;
        rt.r[1] = mem.readU32(cfg_base +% s.off +% 4);
        if (!abi.call(fadeParamShiftRight11Abi, s.ret11)) return;
        rt.r[0] = s.ctrl;
        rt.r[1] = mem.readU32(cfg_base +% s.off +% 0xC);
        if (!abi.call(fadeParamShiftLeft6Abi, s.ret6)) return;
    }

    const disp = mem.readU32(0x08010EC0);
    mem.writeU8(disp, (mem.readU8(disp) & ~@as(u8, 8)) | 0x40);
    mem.writeU8(disp +% 1, mem.readU8(disp +% 1) | 0x1F);
    mem.writeU8(bg0_ctrl, mem.readU8(bg0_ctrl) & ~@as(u8, 4));
    mem.writeU8(bg1_ctrl, (mem.readU8(bg1_ctrl) & ~@as(u8, 4)) | 2);
    mem.writeU8(bg2_ctrl, (mem.readU8(bg2_ctrl) & ~@as(u8, 4)) | 1);
    mem.writeU8(bg3_ctrl, mem.readU8(bg3_ctrl) | 3);
    if (!abi.call(fadeCommitAndStepAbi, 0x08010DDD)) return;

    const fill_count = mem.readU32(0x08010EC4);
    const map_bufs = [4]u32{
        mem.readU32(0x08010EC8),
        mem.readU32(0x08010ECC),
        mem.readU32(0x08010ED0),
        mem.readU32(0x08010ED4),
    };
    const fill_vals = [4]u16{
        @truncate(mem.readU32(cfg_base +% 0x08)),
        @truncate(mem.readU32(cfg_base +% 0x18)),
        @truncate(mem.readU32(cfg_base +% 0x28)),
        @truncate(mem.readU32(cfg_base +% 0x38)),
    };
    var idx: u32 = 0;
    while (idx <= fill_count) : (idx += 1) {
        const byte_off = idx << 1;
        for (map_bufs, fill_vals) |buf, val| {
            mem.writeU16(buf +% byte_off, val);
        }
    }

    const pal_src = mem.readU32(0x08010ED8);
    const pal_dsts = [4]u32{
        mem.readU32(cfg_base +% 0x00) +% (@as(u32, fill_vals[0]) << 5),
        mem.readU32(cfg_base +% 0x10) +% (@as(u32, fill_vals[1]) << 5),
        mem.readU32(cfg_base +% 0x20) +% (@as(u32, fill_vals[2]) << 5),
        mem.readU32(cfg_base +% 0x30) +% (@as(u32, fill_vals[3]) << 5),
    };
    for (0..16) |pi| {
        const byte_off: u32 = @intCast(pi << 1);
        const col = mem.readU16(pal_src +% byte_off);
        for (pal_dsts) |dst| {
            mem.writeU16(dst +% byte_off, col);
        }
    }

    const dma_specs = [_]struct { buf_ptr: u32, dst_off: u32, ret_addr: u32 }{
        .{ .buf_ptr = 0x08010EC8, .dst_off = 0x04, .ret_addr = 0x08010E7D },
        .{ .buf_ptr = 0x08010ECC, .dst_off = 0x14, .ret_addr = 0x08010E89 },
        .{ .buf_ptr = 0x08010ED0, .dst_off = 0x24, .ret_addr = 0x08010E95 },
        .{ .buf_ptr = 0x08010ED4, .dst_off = 0x34, .ret_addr = 0x08010EA1 },
    };
    inline for (dma_specs) |d| {
        rt.r[0] = mem.readU32(d.buf_ptr);
        rt.r[1] = mem.readU32(cfg_base +% d.dst_off);
        rt.r[2] = 0x800;
        if (!dma.copyAutoAbiCall(d.ret_addr)) return;
    }

    rt.r[13] +%= 4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

pub fn fadeBgResetAndStartAbi() callconv(.c) void {
    if (!abi.enter(0x08010D00)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 4;
    const cfg_base = rt.r[0];
    if (!abi.call(hw.clearBgScrollShadows, 0x08010D13)) return;
    fadeBgStartActiveBody(cfg_base, mem.readU32(0x08010EB0));
}

pub fn fadeBgStartActiveAbi() callconv(.c) void {
    if (!abi.enter(0x08010D16)) return;
    fadeBgStartActiveBody(rt.r[7], rt.r[8]);
}

fn drawUnitStatusCode(
    x0: u32,
    y0: u32,
    col: u32,
    dst_base: u32,
    unit_off: u32,
    info_ptr_addr: u32,
    unit_ptr_addr: u32,
    tile_base_addr: u32,
    comptime div_ret: u32,
    comptime draw_ret: u32,
) bool {
    const info_arr = mem.readU32(mem.readU32(info_ptr_addr));
    const unit_ptr = mem.readU32(mem.readU32(unit_ptr_addr));
    const unit_idx = mem.readU8(unit_ptr +% unit_off);
    const entry = info_arr +% (@as(u32, unit_idx) * 12);
    const raw = mem.readU8(entry +% 4) & 0x7F;
    var val: u32 = 0;
    if (raw != 0) {
        rt.r[0] = raw -% 1;
        rt.r[1] = 10;
        if (!bios.divSwiCall(div_ret)) return false;
        val = (rt.r[0] +% 1) & 0xFFFF;
    }
    rt.r[0] = ((x0 +% col) << 1) +% dst_base +% (y0 << 6);
    rt.r[1] = mem.readU8(entry);
    rt.r[2] = mem.readU16(mem.readU32(tile_base_addr));
    rt.r[3] = mem.readU8(entry +% 7);
    mem.writeU32(rt.r[13], 0);
    mem.writeU32(rt.r[13] +% 4, val);
    mem.writeU32(rt.r[13] +% 8, 0);
    mem.writeU32(rt.r[13] +% 0xC, 1);
    return abi.call(map.terrain.drawUnitMapMetaTile, draw_ret);
}

pub fn winTextLayoutMeasureAbi() callconv(.c) void {
    if (!abi.enter(0x080119F4)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    rt.r[13] -%= 0x1C;
    const x0 = rt.r[0];
    const y0 = rt.r[1];
    const dst_base = rt.r[2];
    var p = rt.r[3];
    const pal_attr = mem.readU32(rt.r[13] +% 0x3C) & 0xFFFF;
    var col: u32 = 0;
    const row_base = (x0 +% (y0 << 5)) & 0xFFFF;

    while (true) {
        const b0 = mem.readU8(p);
        if (b0 == 0) break;
        if (b0 == 0xA) {
            if (mem.readU8(p +% 1) == 0) break;
            p +%= 1;
            continue;
        }
        const b1 = mem.readU8(p +% 1);
        if (b0 == 0x43 and b1 == 0x31) {
            if (!drawUnitStatusCode(x0, y0, col, dst_base, 7, 0x08011A64, 0x08011A68, 0x08011A98, 0x08011A5B, 0x08011A95)) return;
            col = (col +% 2) & 0xFFFF;
            p +%= 2;
        } else if (b0 == 0x43 and b1 == 0x32) {
            if (!drawUnitStatusCode(x0, y0, col, dst_base, 8, 0x08011AD0, 0x08011AD4, 0x08011B04, 0x08011AC9, 0x08011B01)) return;
            col = (col +% 2) & 0xFFFF;
            p +%= 2;
        } else if (b0 == 0x4D) {
            const cell = (col << 1) +% ((row_base << 1) +% dst_base);
            const t_top = mem.readU32(0x08011B58);
            const t_bot = mem.readU32(0x08011B5C);
            const idx_shift = @as(u32, b1) << 2;
            mem.writeU16(cell, @truncate(idx_shift +% t_top));
            mem.writeU16(cell +% 2, @truncate(idx_shift +% t_top +% 1));
            mem.writeU16(cell +% 0x40, @truncate(idx_shift +% t_bot));
            mem.writeU16(cell +% 0x42, @truncate(idx_shift +% t_bot +% 1));
            col = (col +% 2) & 0xFFFF;
            p +%= 2;
        } else {
            const code = (@as(u32, b0) << 8) | b1;
            const swap = (@as(u32, b1) << 8) | b0;
            p +%= 2;
            const idx0 = ((((code +% mem.readU32(0x08011B94)) & mem.readU32(0x08011B98)) << 1) +% (code & 7)) & 0xFFFF;
            var font_ptr: u32 = 0;
            var font_idx: u32 = idx0;
            var step_y: u32 = 8;
            if (code <= mem.readU32(0x08011B9C)) {
                font_ptr = mem.readU32(mem.readU32(0x08011BA0));
            } else {
                const idx1 = (idx0 +% mem.readU32(0x08011BC0)) & 0xFFFF;
                if (code <= mem.readU32(0x08011BC4)) {
                    font_ptr = mem.readU32(mem.readU32(0x08011BC8) +% 4);
                    font_idx = idx1;
                } else {
                    const idx2 = (idx1 +% mem.readU32(0x08011BC0)) & 0xFFFF;
                    if (code <= mem.readU32(0x08011BEC)) {
                        font_ptr = mem.readU32(mem.readU32(0x08011BF0) +% 8);
                        font_idx = idx2;
                    } else {
                        step_y = 1;
                        var tbl = mem.readU32(0x08011C64);
                        const tbl_end = mem.readU32(0x08011C68);
                        while (mem.readU16(tbl) != swap) {
                            tbl +%= 6;
                            if (tbl >= tbl_end) break;
                        }
                        font_ptr = tbl +% 2;
                        font_idx = 0;
                    }
                }
            }
            const tile_dst = dst_base +% (row_base << 1) +% (col << 1);
            const glyph_ptr = font_ptr +% (font_idx << 1);
            mem.writeU16(tile_dst, @truncate(pal_attr | mem.readU16(glyph_ptr)));
            mem.writeU16(tile_dst +% 0x40, @truncate(pal_attr | mem.readU16(glyph_ptr +% (step_y << 1))));
            col = (col +% 1) & 0xFFFF;
        }
    }

    rt.r[13] +%= 0x1C;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

pub fn winTextDrawLineAbi() callconv(.c) void {
    if (!abi.enter(0x08012078)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    const p = rt.r[0];
    rt.r[0] = mem.readU32(0x080120F0);
    if (!allocProcSlotCall(0x08012083)) return;
    const s0: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (s0 != -1) {
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        popPcR0();
        return;
    }
    rt.r[0] = mem.readU32(0x080120F4);
    if (!allocProcSlotCall(0x08012097)) return;
    const s1: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (s1 != s0) {
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        popPcR0();
        return;
    }
    rt.r[0] = mem.readU32(0x080120F8);
    if (!allocProcSlotCall(0x080120A7)) return;
    const s2: i8 = @truncate(@as(i32, @bitCast(rt.r[0])));
    if (s2 != s1) {
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        popPcR0();
        return;
    }

    if (!abi.call(winPanelOverlayCheckAbi, 0x080120B5)) return;
    const overlay_active = (rt.r[0] & 0xFF) != 0;
    const input_flags = mem.readU16(mem.readU32(mem.readU32(0x080120FC)) +% 0xC);
    const skip_flag_addr = mem.readU32(0x08012100);
    if (overlay_active and (input_flags & 8) != 0 and mem.readU8(skip_flag_addr) == 0) {
        mem.writeU8(skip_flag_addr, 1);
        rt.r[0] = p;
        if (!abi.call(winGlyphMetricsReadBAbi, 0x080120DB)) return;
        if (!abi.call(cutscene.cutsceneScriptBufferLoadAbi, 0x080120DF)) return;
        rt.r[0] = mem.readU32(p +% 0x3C);
        if (!abi.call(math.callViaR0, 0x080120E5)) return;
        rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(mem.readU32(0x08012104))))));
        if (!abi.call(procSlotReleaseAbi, 0x080120EF)) return;
        abi.popRegsSeq(&.{ 4, 5, 6, 7 });
        popPcR0();
        return;
    }

    const hold_flags = mem.readU16(mem.readU32(mem.readU32(0x0801216C)) +% 0xC);
    if ((hold_flags & 1) != 0) {
        rt.r[0] = p;
        if (!abi.call(sprite_anim.spriteEntryClearFlagsAbi, 0x0801211D)) return;
    }
    const tick: i8 = @as(i8, @bitCast(mem.readU8(p +% 0x39))) +% 1;
    mem.writeU8(p +% 0x39, @bitCast(tick));
    if (tick >= 0) {
        const limit: i8 = @bitCast(mem.readU8(p +% 0x3A));
        if (tick < limit) {
            abi.popRegsSeq(&.{ 4, 5, 6, 7 });
            popPcR0();
            return;
        }
        if (tick == 0) {
            mem.writeU8(p +% 0x39, 0);
        }
    }

    while (true) {
        rt.r[0] = mem.readU32(p +% 0x3C);
        if (!abi.call(math.callViaR0, 0x0801214D)) return;
        rt.r[0] = p;
        if (!abi.call(winGlyphMetricsReadAAbi, 0x08012153)) return;
        rt.r[1] = rt.r[0];
        rt.r[0] = p;
        if (!abi.call(winTextRenderScriptAbi, 0x0801215B)) return;
        const res: i16 = @truncate(@as(i32, @bitCast(rt.r[0])));
        if (res == 2) break;
        if (res == 0) {
            rt.r[0] = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(mem.readU32(0x08012188))))));
            if (!abi.call(procSlotReleaseAbi, 0x08012185)) return;
            break;
        }
        if (res != 3) {
            const need_fill = (res != 1) or (mem.readU8(p +% 0x32) != mem.readU8(p +% 0x30)) or (mem.readU8(p +% 0x40) != 0);
            if (need_fill) {
                rt.r[0] = p;
                rt.r[1] = 1;
                if (!abi.call(winTilemapRectFillAbi, 0x080121AF)) return;
            }
            const ch = mem.readU8(mem.readU32(p +% 0x20));
            const ctrl_bits = (mem.readU32(mem.readU32(mem.readU32(0x08012228))) >> 2) & 3;
            const vram_dst = (ctrl_bits << 14) +% (@as(u32, mem.readU16(p +% 0x34)) << 5) +% (0xC0 << 19);
            rt.r[0] = ch;
            rt.r[1] = vram_dst;
            rt.r[2] = mem.readU8(p +% 0x40);
            rt.r[3] = mem.readU16(p +% 0x2E);
            if (!abi.call(battle.scene_hud.sceneInitContextBuffersAbi, 0x080121D1)) return;
            const w = rt.r[0];
            if (mem.readU8(p +% 0x40) <= 1) {
                rt.r[0] = p;
                if (!abi.call(winGlyphMetricsReadAAbi, 0x080121DF)) return;
                rt.r[1] = rt.r[0];
                rt.r[0] = p;
                if (!abi.call(winCursorTileWriteAbi, 0x080121E7)) return;
            }
            rt.r[0] = p;
            rt.r[1] = w;
            if (!abi.call(winTilemapRectFillAbi, 0x080121EF)) return;
            if ((rt.r[0] & 0xFF) != 0) {
                rt.r[0] = p;
                if (!abi.call(winGlyphMetricsReadAAbi, 0x080121FB)) return;
                rt.r[1] = rt.r[0];
                rt.r[0] = p;
                if (!abi.call(winCursorTileWriteAbi, 0x08012203)) return;
            }
            if (mem.readU8(p +% 0x38) != 0) {
                if (!sound.playSfxCall(0x70, 0x08012213)) return;
            }
            mem.writeU32(p +% 0x20, mem.readU32(p +% 0x20) +% 1);
        }
        if (@as(i8, @bitCast(mem.readU8(p +% 0x39))) >= 0) break;
    }

    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    popPcR0();
}

pub fn winDialogMenuLayoutAbi() callconv(.c) void {
    if (!abi.enter(0x08012F28)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    abi.pushRegs(&.{ 5, 6, 7 });
    const align_in = rt.r[0];
    const size_in = rt.r[1];
    const root_ptr = mem.readU32(mem.readU32(0x08012F60));
    var res: u32 = 0;
    if (root_ptr != 0xFFFF_FFFF and size_in != 0) {
        if (@as(i32, @bitCast(align_in)) <= 0x10) {
            rt.r[0] = size_in;
            if (!abi.call(winFrameTileApplyAbi, 0x08012F5F)) return;
            res = rt.r[0];
        } else {
            const size = (size_in +% 0xF) & ~@as(u32, 0xF);
            const neg_align = 0 -% align_in;
            var cur = root_ptr;
            var best_ptr: u32 = 0;
            var best_node: u32 = 0;
            var best_sz: u32 = 0;
            var best_next: u32 = 0;
            while (cur != 0) {
                const next = mem.readU32(cur);
                if (mem.readU32(cur +% 8) == 0) {
                    const aligned = (cur +% align_in +% 0xF) & neg_align;
                    if (aligned >= cur +% 0x10) {
                        const block_sz = mem.readU32(cur +% 4);
                        if (aligned +% size < cur +% block_sz) {
                            if (best_sz == 0 or best_sz > block_sz) {
                                best_ptr = aligned;
                                best_node = cur;
                                best_sz = block_sz;
                                best_next = mem.readU32(cur);
                            }
                        }
                    }
                }
                cur = next;
            }
            if (best_sz != 0) {
                const head_val = mem.readU32(mem.readU32(0x08012FE0));
                const hdr: u32 = best_ptr -% 0x10;
                const diff_s: i32 = @bitCast(best_ptr -% best_node);
                if (best_node == head_val or diff_s > 0x20) {
                    mem.writeU32(best_node, hdr);
                    const aligned_diff: u32 = @bitCast((diff_s >> 2) << 2);
                    mem.writeU32(best_node +% 4, aligned_diff -% 0x20);
                    mem.writeU32(best_node +% 8, 0);
                } else if ((diff_s >> 2) > 0xF) {
                    var scan = head_val;
                    while (scan != 0) {
                        const nxt = mem.readU32(scan);
                        if (nxt == best_node) {
                            mem.writeU32(scan, best_ptr -% 0x40);
                            mem.writeU32(scan +% 4, mem.readU32(scan +% 4) +% 0x10);
                            break;
                        }
                        scan = nxt;
                    }
                }
                if (best_sz >= size +% 0x20) {
                    const split = best_ptr +% size;
                    mem.writeU32(hdr, split);
                    mem.writeU32(hdr +% 4, size);
                    mem.writeU32(hdr +% 8, 1);
                    const aligned_diff: u32 = @bitCast((diff_s >> 2) << 2);
                    mem.writeU32(split, best_next);
                    mem.writeU32(split +% 4, best_sz -% size -% aligned_diff);
                    mem.writeU32(split +% 8, 0);
                } else {
                    mem.writeU32(hdr, best_next);
                    const rem: u32 = @bitCast(@as(i32, @bitCast(best_next -% best_ptr)) >> 2);
                    mem.writeU32(hdr +% 4, rem);
                    mem.writeU32(hdr +% 8, 1);
                }
                res = best_ptr;
            }
        }
    }
    rt.r[0] = res;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

fn drawRenderScriptUnitCode(
    p: u32,
    unit_off: u32,
    info_ptr_addr: u32,
    unit_ptr_addr: u32,
    tile_base_addr: u32,
    comptime div_ret: u32,
    comptime draw_ret: u32,
) bool {
    const info_arr = mem.readU32(mem.readU32(info_ptr_addr));
    const unit_ptr = mem.readU32(mem.readU32(unit_ptr_addr));
    const unit_idx = mem.readU8(unit_ptr +% unit_off);
    const entry = info_arr +% (@as(u32, unit_idx) * 12);
    const raw = mem.readU8(entry +% 4) & 0x7F;
    var val: u32 = 0;
    if (raw != 0) {
        rt.r[0] = raw -% 1;
        rt.r[1] = 10;
        if (!bios.divSwiCall(div_ret)) return false;
        val = (rt.r[0] +% 1) & 0xFFFF;
    }
    const col = mem.readU8(p +% 0x32);
    const row = mem.readU8(p +% 0x33);
    rt.r[0] = mem.readU32(p +% 0x28) +% (@as(u32, col) << 1) +% (@as(u32, row) << 6);
    rt.r[1] = mem.readU8(entry);
    rt.r[2] = mem.readU16(mem.readU32(tile_base_addr));
    rt.r[3] = mem.readU8(entry +% 7);
    mem.writeU32(rt.r[13], 0);
    mem.writeU32(rt.r[13] +% 4, val);
    mem.writeU32(rt.r[13] +% 8, 0);
    mem.writeU32(rt.r[13] +% 0xC, 1);
    if (!abi.call(map.terrain.drawUnitMapMetaTile, draw_ret)) return false;
    mem.writeU8(p +% 0x32, col +% 2);
    return true;
}

pub fn winTextRenderScriptAbi() callconv(.c) void {
    if (!abi.enter(0x08011D00)) return;
    abi.pushRegs(&.{ 4, 5, 6, 7, 14 });
    rt.r[13] -%= 0x10;
    const p = rt.r[0];
    const tile_out = rt.r[1];

    var str = mem.readU32(p +% 0x20);
    while (true) {
        const b = mem.readU8(str);
        if (b >= 0x80 and b <= 0x83) {
            mem.writeU16(p +% 0x2E, @truncate(b -% 0x80));
            str +%= 1;
            mem.writeU32(p +% 0x20, str);
        } else {
            break;
        }
    }

    const op = mem.readU8(str);
    var res: u32 = 1;
    if (op <= 0x17) {
        const target = mem.readU32(mem.readU32(0x08011D34) +% (@as(u32, op) << 2)) & ~@as(u32, 1);
        switch (target) {
            0x08012058 => res = 1,
            0x08011D98 => {
                const saved = mem.readU32(p +% 0x24);
                if (saved == 0) {
                    res = 0;
                } else {
                    mem.writeU32(p +% 0x20, saved);
                    mem.writeU32(p +% 0x24, 0);
                    rt.r[0] = p;
                    rt.r[1] = tile_out;
                    if (!abi.call(winTextRenderScriptAbi, 0x08011DBB)) return;
                    res = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))));
                }
            },
            0x08011DAA => {
                mem.writeU32(p +% 0x24, str +% 1);
                mem.writeU32(p +% 0x20, mem.readU32(0x08011DC0));
                rt.r[0] = p;
                rt.r[1] = tile_out;
                if (!abi.call(winTextRenderScriptAbi, 0x08011DBB)) return;
                res = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, @bitCast(rt.r[0]))))));
            },
            0x08011DC4 => {
                rt.r[0] = mem.readU32(0x08011DEC);
                rt.r[1] = 0;
                if (!spawnProcCall(0x08011DCD)) return;
                const child = rt.r[0];
                mem.writeU32(child +% 0x18, tile_out +% 2);
                rt.r[0] = p;
                if (!abi.call(winGlyphMetricsReadBAbi, 0x08011DD9)) return;
                mem.writeU32(child +% 0x28, rt.r[0]);
                mem.writeU32(child +% 0x2C, mem.readU32(p +% 0x3C));
                mem.writeU16(child +% 0x1E, @intFromBool(mem.readU8(mem.readU32(p +% 0x20)) == 0x17));
                mem.writeU32(p +% 0x20, mem.readU32(p +% 0x20) +% 1);
                mem.writeU8(p +% 0x32, mem.readU8(p +% 0x32) +% 8);
                res = 2;
            },
            0x08011E08 => {
                mem.writeU8(p +% 0x33, mem.readU8(p +% 0x33) +% 2);
                mem.writeU8(p +% 0x32, mem.readU8(p +% 0x30));
                mem.writeU16(p +% 0x34, mem.readU16(p +% 0x34) +% 2);
                mem.writeU8(p +% 0x40, 0);
                mem.writeU32(p +% 0x20, mem.readU32(p +% 0x20) +% 1);
                res = 3;
            },
            0x08011E30 => {
                mem.writeU16(tile_out +% 2, 0x174);
                mem.writeU16(tile_out +% 0x42, @truncate(mem.readU32(0x08011E88)));
                mem.writeU32(p +% 0x20, str +% 1);
                mem.writeU8(p +% 0x32, mem.readU8(p +% 0x30));
                mem.writeU8(p +% 0x33, mem.readU8(p +% 0x31));
                mem.writeU16(p +% 0x34, mem.readU16(p +% 0x36));
                mem.writeU8(p +% 0x40, 0);
                rt.r[0] = mem.readU32(0x08011E8C);
                rt.r[1] = 0;
                if (!spawnProcCall(0x08011E71)) return;
                const child = rt.r[0];
                mem.writeU32(child +% 0x18, tile_out +% 2);
                rt.r[0] = p;
                if (!abi.call(winGlyphMetricsReadBAbi, 0x08011E7D)) return;
                mem.writeU32(child +% 0x28, rt.r[0]);
                mem.writeU32(child +% 0x2C, mem.readU32(p +% 0x3C));
                res = 2;
            },
            0x08011E90 => {
                mem.writeU32(p +% 0x20, str +% 1);
                mem.writeU8(p +% 0x32, mem.readU8(p +% 0x30));
                mem.writeU8(p +% 0x33, mem.readU8(p +% 0x31));
                mem.writeU16(p +% 0x34, mem.readU16(p +% 0x36));
                mem.writeU8(p +% 0x40, 0);
                rt.r[0] = p;
                if (!abi.call(winGlyphMetricsReadBAbi, 0x08011EBD)) return;
                if (!abi.call(cutscene.cutsceneScriptBufferLoadAbi, 0x08011EC1)) return;
                rt.r[0] = mem.readU32(p +% 0x3C);
                if (!abi.call(math.callViaR0, 0x08011EC7)) return;
                res = 2;
            },
            0x08011ECA => {
                mem.writeU32(p +% 0x20, str +% 1);
                rt.r[0] = mem.readU32(0x08011EE0);
                rt.r[1] = 0;
                if (!spawnProcCall(0x08011ED7)) return;
                mem.writeU16(rt.r[0] +% 0x1E, 0xA);
                res = 2;
            },
            0x08011EE4 => {
                mem.writeU32(p +% 0x20, str +% 1);
                const arg = mem.readU8(str +% 1);
                if (arg == 0x80) {
                    rt.r[0] = p;
                    if (!abi.call(sprite_anim.spriteEntryClearFlagsAbi, 0x08011EF5)) return;
                    mem.writeU32(p +% 0x20, mem.readU32(p +% 0x20) +% 1);
                } else if (arg > 0x80 and arg <= 0x89) {
                    mem.writeU8(p +% 0x3A, arg +% 0x80);
                    mem.writeU8(p +% 0x39, 0);
                    mem.writeU32(p +% 0x20, mem.readU32(p +% 0x20) +% 1);
                }
                res = 3;
            },
            0x08011F18 => {
                const arg = mem.readU8(str +% 1);
                if (arg == 0x80) {
                    if (!drawRenderScriptUnitCode(p, 7, 0x08011F50, 0x08011F54, 0x08011F90, 0x08011F47, 0x08011F89)) return;
                } else {
                    if (!drawRenderScriptUnitCode(p, 8, 0x08011FC4, 0x08011FC8, 0x08012004, 0x08011FBD, 0x08011FFD)) return;
                }
                mem.writeU32(p +% 0x20, mem.readU32(p +% 0x20) +% 2);
                res = 3;
            },
            0x08012008 => {
                const idx = @as(u32, mem.readU8(str +% 1)) << 2;
                const top = mem.readU32(0x0801204C);
                const bot_l = mem.readU32(0x08012050);
                const bot_r = mem.readU32(0x08012054);
                mem.writeU16(tile_out, @truncate(idx +% top));
                mem.writeU16(tile_out +% 2, @truncate(idx +% top +% 1));
                mem.writeU16(tile_out +% 0x40, @truncate(idx +% bot_l));
                mem.writeU16(tile_out +% 0x42, @truncate(idx +% bot_r));
                mem.writeU8(p +% 0x32, mem.readU8(p +% 0x32) +% 2);
                mem.writeU32(p +% 0x20, mem.readU32(p +% 0x20) +% 2);
                res = 3;
            },
            else => {
                dispatch.awre_cpu_bx(target | 1);
                return;
            },
        }
    }

    rt.r[0] = res;
    rt.r[13] +%= 0x10;
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

fn finishFadeSlot(cursor_addr: u32, base: u32, flag: u8) void {
    const idx: i16 = @bitCast(mem.readU16(cursor_addr));
    const slot = base +% @as(u32, @bitCast(@as(i32, idx) * 12));
    mem.writeU8(slot +% 0xA, flag);
    mem.writeU16(cursor_addr, @as(u16, @bitCast(idx)) +% 1);
    rt.r[0] = @bitCast(@as(i32, idx));
    abi.popRegsSeq(&.{ 4, 5, 6 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn fadeLerpStepFullAbi() callconv(.c) void {
    if (!abi.enter(0x08010000)) return;
    const slot = ((rt.r[0] +% rt.r[1]) << 2) +% rt.r[2];
    mem.writeU16(slot +% 8, @truncate(rt.r[6]));
    finishFadeSlot(rt.r[4], rt.r[2], 0);
}

pub fn fadeLerpStepPackedAbi() callconv(.c) void {
    if (!abi.enter(0x08010002)) return;
    const slot = (rt.r[0] << 2) +% rt.r[2];
    mem.writeU16(slot +% 8, @truncate(rt.r[6]));
    finishFadeSlot(rt.r[4], rt.r[2], 0);
}

pub fn fadeLerpStepMaskedAbi() callconv(.c) void {
    if (!abi.enter(0x08010006)) return;
    mem.writeU16(rt.r[0] +% 8, @truncate(rt.r[6]));
    finishFadeSlot(rt.r[4], rt.r[2], 0);
}

pub fn fadeLerpStepClampAbi() callconv(.c) void {
    if (!abi.enter(0x0801000A)) return;
    mem.writeU16(rt.r[0] +% 8, @truncate(rt.r[6]));
    finishFadeSlot(rt.r[4], rt.r[2], 0);
}

pub fn fadeLerpStepTailAbi() callconv(.c) void {
    if (!abi.enter(0x0801000C)) return;
    finishFadeSlot(rt.r[4], rt.r[2], 0);
}

pub fn fadePaletteLerpClampAbi() callconv(.c) void {
    if (!abi.enter(0x08010108)) return;
    mem.writeU16(rt.r[0] +% 8, @truncate(rt.r[6]));
    finishFadeSlot(rt.r[3], rt.r[2], 2);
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
    abi.pushRegs(&.{ 4, 14 });
    var dst = rt.r[0];
    var rem: u16 = @truncate(rt.r[1]);
    const delta: u16 = @truncate(rt.r[2]);
    while (rem != 0) : (rem -%= 2) {
        mem.writeU16(dst, mem.readU16(dst) +% delta);
        dst +%= 2;
    }
    abi.popRegsSeq(&.{4});
    popPcR0();
}

pub fn fadeActiveMaskSetAbi() callconv(.c) void {
    if (!abi.enter(0x08010BCC)) return;
    abi.pushRegs(&.{ 4, 5, 14 });
    var src = rt.r[0];
    var dst = rt.r[1];
    var rem: u16 = @truncate(rt.r[2]);
    const delta: u16 = @truncate(rt.r[3]);
    while (rem != 0) : (rem -%= 2) {
        mem.writeU16(dst, mem.readU16(src) +% delta);
        src +%= 2;
        dst +%= 2;
    }
    abi.popRegsSeq(&.{ 4, 5 });
    popPcR0();
}

pub fn fadeTargetModeSetAbi() callconv(.c) void {
    if (!abi.enter(0x08010BF8)) return;
    var dst = rt.r[0];
    var rem: u16 = @truncate(rt.r[1]);
    const val: u16 = @truncate(rt.r[2]);
    while (rem != 0) : (rem -%= 2) {
        mem.writeU16(dst, val);
        dst +%= 2;
    }
    abi.retLr();
}

pub fn fadeProgressQueryAbi() callconv(.c) void {
    if (!abi.enter(0x08010EDC)) return;
    const v = mem.readU32(mem.readU32(0x08010EF0)) & 0x1F;
    if (v <= 0xB) {
        rt.r[0] = 0;
    } else if (v <= 0xF or v > 0x1B) {
        rt.r[0] = 1;
    } else {
        rt.r[0] = 2;
    }
    abi.retLr();
}

fn fadeSequenceLoop() void {
    while (true) {
        const ch = mem.readU8(rt.r[4]);
        if (ch == 0) break;
        rt.r[4] +%= 1;
        rt.r[0] = rt.r[5];
        rt.r[1] = rt.r[6];
        rt.r[2] = ch;
        if (!abi.call(fadeSequenceRunAbi, 0x08011023)) return;
        rt.r[5] = (rt.r[5] +% 1) & 0xFFFF;
    }
    abi.popRegsSeq(&.{ 4, 5, 6 });
    popPcR0();
}

pub fn fadeSequenceEntryAAbi() callconv(.c) void {
    if (!abi.enter(0x08011008)) return;
    abi.pushRegs(&.{ 4, 5, 6, 14 });
    rt.r[4] = rt.r[2];
    rt.r[5] = rt.r[0] & 0xFFFF;
    rt.r[6] = rt.r[1] & 0xFFFF;
    fadeSequenceLoop();
}

pub fn fadeSequenceEntryBAbi() callconv(.c) void {
    if (!abi.enter(0x08011010)) return;
    rt.r[6] = rt.r[1] & 0xFFFF;
    fadeSequenceLoop();
}

pub fn fadeSequenceEntryCAbi() callconv(.c) void {
    if (!abi.enter(0x08011014)) return;
    fadeSequenceLoop();
}

pub fn fadeIoProcArg20LoadAbi() callconv(.c) void {
    if (!abi.enter(0x08011090)) return;
    abi.pushLr();
    rt.r[0] = mem.readU32(rt.r[0] +% 0x20);
    if (!abi.call(math.callViaR0, 0x08011099)) return;
    if ((rt.r[0] & 0xFF) == 0) {
        rt.r[0] = mem.readU8(mem.readU32(0x080110AC));
        if (!clearProcSlotCall(0x080110A7)) return;
    }
    popPcR0();
}

pub fn fadeIoProcArg24StoreAbi() callconv(.c) void {
    if (!abi.enter(0x080110B0)) return;
    abi.pushLr();
    const p = rt.r[0];
    const flag_addr = mem.readU32(0x080110CC);
    if (mem.readU16(flag_addr) != 0) {
        mem.writeU16(flag_addr, 0);
        rt.r[0] = mem.readU32(p +% 0x24);
        if (!abi.call(math.callViaR0, 0x080110C7)) return;
    }
    popPcR0();
}

pub fn fadeSlotStatusCheckAbi() callconv(.c) void {
    if (!abi.enter(0x080110DC)) return;
    const str = rt.r[0];
    var len: u8 = 0;
    if (mem.readU8(str) != 0) {
        while (true) {
            len +%= 2;
            if (mem.readU8(str +% len) == 0) break;
        }
    }
    while (len != 0) {
        len -%= 2;
        if (mem.readU8(str +% len) != 0x81 or mem.readU8(str +% len +% 1) != 0x40) break;
    }
    mem.writeU8(str +% len +% 2, 0);
    abi.retLr();
}

pub fn fadeSlotClearAllAbi() callconv(.c) void {
    if (!abi.enter(0x08011114)) return;
    abi.pushRegs(&.{ 4, 14 });
    const x: i32 = @bitCast(rt.r[0]);
    const y: i32 = @bitCast(rt.r[1]);
    const half: i32 = @as(i32, @bitCast(rt.r[2])) >> 1;
    const ok = (x >= -half and x <= half + 0xF0 and y >= -half and y <= half + 0xA0);
    rt.r[0] = @intFromBool(ok);
    abi.popRegsSeq(&.{4});
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn bgShadowTileFillAbi() callconv(.c) void {
    if (!abi.enter(0x08011484)) return;
    const start = (rt.r[0] << 16) >> 16;
    const len = (rt.r[1] << 16) >> 16;
    const val: u8 = @truncate(rt.r[2]);
    const end = start +% len;
    if (@as(i32, @bitCast(start)) < @as(i32, @bitCast(end))) {
        const base = mem.readU32(0x080114AC);
        var i = start;
        while (@as(i32, @bitCast(i)) < @as(i32, @bitCast(end))) : (i +%= 1) {
            mem.writeU8(base +% i, val);
        }
    }
    abi.retLr();
}

pub fn bgLayerBlendCommitAbi() callconv(.c) void {
    if (!abi.enter(0x0801163C)) return;
    const lr = rt.r[14];
    const mode = rt.asrConst(rt.r[0] << 24, 24);
    var i: i32 = 0x1F;
    while (i >= 0) : (i -= 1) {
        rt.r[0] = @bitCast(i);
        rt.r[1] = mode;
        if (!abi.call(bgLayerBlendSetupAbi, 0x0801164D)) return;
    }
    rt.recompReturn(lr);
}

pub fn bgLayerPaletteCommitAbi() callconv(.c) void {
    if (!abi.enter(0x080116D8)) return;
    const lr = rt.r[14];
    const mode = rt.asrConst(rt.r[0] << 24, 24);
    var i: i32 = 0x1F;
    while (i >= 0) : (i -= 1) {
        rt.r[0] = @bitCast(i);
        rt.r[1] = mode;
        if (!abi.call(bgLayerPaletteSetupAbi, 0x080116E9)) return;
    }
    rt.recompReturn(lr);
}

fn fillBoxStyleTable(dst_pool: u32, val: u16, limit_pool: u32) void {
    const dst = mem.readU32(dst_pool);
    const limit = mem.readU32(limit_pool);
    var i: u32 = 0;
    while (true) {
        mem.writeU16(dst +% (i << 1), val);
        i = ((i +% 1) << 16) >> 16;
        if (i > limit) break;
    }
    abi.retLr();
}

pub fn winBoxStyleInitAAbi() callconv(.c) void {
    if (!abi.enter(0x08011910)) return;
    fillBoxStyleTable(0x08011934, 0xBA << 1, 0x08011938);
}

pub fn winBoxStyleInitBAbi() callconv(.c) void {
    if (!abi.enter(0x0801193C)) return;
    fillBoxStyleTable(0x08011960, 0xBA << 1, 0x08011964);
}

pub fn winBoxStyleInitCAbi() callconv(.c) void {
    if (!abi.enter(0x08011968)) return;
    fillBoxStyleTable(0x0801198C, @truncate(mem.readU32(0x08011990)), 0x08011994);
}

pub fn winTextFlushStateAbi() callconv(.c) void {
    if (!abi.enter(0x0801222C)) return;
    const lr = rt.r[14];
    const state_ptr = mem.readU32(0x0801224C);
    if (mem.readU8(state_ptr) == 2) {
        mem.writeU8(state_ptr, 0);
    }
    rt.r[0] = mem.readU32(0x08012250);
    if (!killProcByCallbackCall(0x08012241)) return;
    rt.r[0] = mem.readU32(0x08012254);
    if (!killProcByCallbackCall(0x08012247)) return;
    rt.recompReturn(lr);
}

pub fn winTilemapRowClearAbi() callconv(.c) void {
    if (!abi.enter(0x08012C60)) return;
    mem.writeU16(rt.r[3] +% 0x24, @truncate(rt.r[5]));
    mem.writeU8(0x1B, @truncate(rt.r[4]));
    rt.r[0] = 1;
    abi.retLr();
}

pub fn winTilemapBorderDrawAbi() callconv(.c) void {
    if (!abi.enter(0x08012CC4)) return;
    const base = rt.r[0];
    const size = rt.r[1];
    if (size <= 0x1F) {
        rt.r[0] = 0xFFFF_FFFF;
        abi.retLr();
        return;
    }
    const aligned = (base +% 0xF) & ~@as(u32, 0xF);
    const rem = size -% (aligned -% base);
    mem.writeU32(aligned +% 0x0, 0);
    mem.writeU32(aligned +% 0x4, rem -% 0x10);
    mem.writeU32(aligned +% 0x8, 0);
    mem.writeU32(aligned +% 0xC, rem);
    rt.r[0] = aligned;
    abi.retLr();
}

pub fn winTilemapBorderSyncAbi() callconv(.c) void {
    if (!abi.enter(0x08012CF0)) return;
    const lr = rt.r[14];
    const dst = mem.readU32(0x08012D08);
    if (!abi.call(winTilemapBorderDrawAbi, 0x08012CF9)) return;
    const res = rt.r[0];
    mem.writeU32(dst, res);
    rt.r[0] = if (res == 0xFFFF_FFFF) 0xFFFF_FFFF else 0;
    rt.recompReturn(lr);
}

pub fn winFrameTileApplyAbi() callconv(.c) void {
    if (!abi.enter(0x08012D8C)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0];
    const head = mem.readU32(mem.readU32(0x08012DA4));
    if (head == 0xFFFF_FFFF) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = head;
    rt.r[1] = arg0;
    if (!abi.call(winFrameTileCopyAbi, 0x08012DA3)) return;
    rt.recompReturn(lr);
}

pub fn winFrameAttrApplyAbi() callconv(.c) void {
    if (!abi.enter(0x08012E14)) return;
    const lr = rt.r[14];
    const arg0 = rt.r[0];
    const head = mem.readU32(mem.readU32(0x08012E30));
    if (head != 0xFFFF_FFFF) {
        rt.r[0] = head;
        rt.r[1] = arg0;
        if (!abi.call(winFrameAttrCopyAbi, 0x08012E2B)) return;
    }
    rt.recompReturn(lr);
}

pub fn procSpawnRootAbi() callconv(.c) void {
    if (!abi.enter(0x080131E0)) return;
    const lr = rt.r[14];
    const script = rt.r[0];
    const arg = (rt.r[1] << 24) >> 24;
    rt.r[0] = 0;
    if (!allocProcSlotCall(0x080131EF)) return;
    const slot = rt.asrConst(rt.r[0] << 24, 24);
    if (@as(i32, @bitCast(slot)) == -1) {
        rt.r[0] = slot;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = script;
    rt.r[1] = slot;
    rt.r[2] = arg;
    if (!abi.call(procAnimEntryBindAndStepAbi, 0x08013205)) return;
    rt.recompReturn(lr);
}

pub fn procSpriteListUpdateAbi() callconv(.c) void {
    if (!abi.enter(0x08013508)) return;
    const lr = rt.r[14];
    const a0 = @as(i32, @bitCast(rt.asrConst(rt.r[0] << 16, 16)));
    const a3 = (rt.r[3] << 24) >> 24;
    if (a0 == 0xFF) {
        rt.r[0] = rt.r[1];
        rt.r[1] = rt.r[2];
        rt.r[2] = a3;
        if (!abi.call(ui.screens.uiOamQueueInitZeroR3Abi, 0x08013527)) return;
    } else {
        if (!abi.call(ui.screens.uiOamQueueAllocWrapAbi, 0x0801351B)) return;
    }
    rt.r[0] = rt.asrConst(rt.r[0] << 24, 24);
    rt.recompReturn(lr);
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
    const lr = rt.r[14];
    const slot = (rt.r[0] << 24) >> 24;
    rt.r[0] = slot << 24;
    if (!abi.call(state.init.stateScriptPoolLookupAAbi, 0x08013E53)) return;
    if ((rt.r[0] << 24) != 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    const ptr_addr = mem.readU32(0x08013E70) +% 4 +% ((slot *% 3) << 5);
    mem.writeU32(ptr_addr, mem.readU32(ptr_addr) +% 8);
    rt.r[0] = 1;
    rt.recompReturn(lr);
}

pub fn procCmdCallNativeBAbi() callconv(.c) void {
    if (!abi.enter(0x08013F44)) return;
    const lr = rt.r[14];
    const slot = (rt.r[0] << 24) >> 24;
    const base = mem.readU32(0x08013F6C);
    const proc_addr = base +% ((slot *% 3) << 5);
    const pc_ptr_addr = proc_addr +% 4;
    rt.r[0] = proc_addr;
    rt.r[1] = mem.readU32(mem.readU32(pc_ptr_addr));
    if (!abi.call(math.callViaR1, 0x08013F63)) return;
    if ((rt.r[0] << 24) == 0) {
        mem.writeU32(pc_ptr_addr, mem.readU32(pc_ptr_addr) +% 8);
        rt.r[0] = 1;
    } else {
        rt.r[0] = 0;
    }
    rt.recompReturn(lr);
}

fn fadePaletteLerpAlloc(count_pool: u32, table_pool: u32, mode: u8) void {
    const src = rt.r[0];
    const dst = rt.r[1];
    const len: u16 = @truncate(rt.r[2]);
    const count_ptr = mem.readU32(count_pool);
    const count = mem.readU16(count_ptr);
    if (count == 0x30) {
        rt.r[0] = 0xFFFF_FFFF;
        abi.retLr();
        return;
    }
    const table = mem.readU32(table_pool);
    const idx: i16 = @bitCast(count);
    const entry = table +% @as(u32, @bitCast(@as(i32, idx) * 12));
    mem.writeU32(entry +% 0x0, src);
    mem.writeU32(entry +% 0x4, dst);
    mem.writeU16(entry +% 0x8, len);
    mem.writeU8(entry +% 0xA, mode);
    mem.writeU16(count_ptr, count +% 1);
    rt.r[0] = @bitCast(@as(i32, idx));
    abi.retLr();
}

pub fn fadePaletteLerpWhiteAbi() callconv(.c) void {
    if (!abi.enter(0x08010044)) return;
    fadePaletteLerpAlloc(0x080100B0, 0x080100B4, 1);
}

pub fn fadePaletteLerpBlackAbi() callconv(.c) void {
    if (!abi.enter(0x080100C4)) return;
    fadePaletteLerpAlloc(0x08010130, 0x08010134, 2);
}

pub fn fadeBrightnessScaleAbi() callconv(.c) void {
    if (!abi.enter(0x080102F8)) return;
    const lr = rt.r[14];
    rt.r[0] = 0x8;
    rt.r[1] = 0x0;
    rt.r[2] = @bitCast(@as(i32, @as(i16, @bitCast(mem.readU16(mem.readU32(0x08010364))))));
    if (!abi.call(hw.scalePaletteBrightnessAbi, 0x0801030F)) return;

    const base = mem.readU32(0x08010368);
    var i: u32 = 0;
    while (i <= 3) : (i += 1) {
        const entry = base +% i * 0xC;
        const pal_slot = (i + 1) * 8;
        rt.r[0] = 0x40;
        rt.r[1] = pal_slot;
        rt.r[2] = mem.readU32(entry +% 0x0);
        if (!abi.call(hw.scalePaletteBrightnessAbi, 0x08010327)) return;

        rt.r[0] = 0x84;
        rt.r[1] = pal_slot;
        rt.r[2] = mem.readU32(entry +% 0x4);
        if (!abi.call(hw.scalePaletteBrightnessAbi, 0x08010331)) return;

        rt.r[0] = 0x98;
        rt.r[1] = pal_slot;
        rt.r[2] = (mem.readU16(entry +% 0x8) *% (mem.readU8(entry +% 0xA) +% 1)) << 1;
        if (!abi.call(hw.scalePaletteBrightnessAbi, 0x08010345)) return;
    }
    rt.recompReturn(lr);
}

pub fn fadeBlendMaskApplyAbi() callconv(.c) void {
    if (!abi.enter(0x080103C0)) return;
    const prev = mem.readU16(mem.readU32(0x0801040C));
    const changed = mem.readU32(0x08010410) ^ prev;
    const p_changed = mem.readU32(0x08010414);
    mem.writeU16(p_changed, @truncate(changed));

    const p_pressed = mem.readU32(0x08010418);
    const p_last = mem.readU32(0x0801041C);
    const last = mem.readU16(p_last);
    const pressed = changed & ~last;
    mem.writeU16(p_pressed, @truncate(pressed));

    const p_repeat = mem.readU32(0x08010420);
    mem.writeU32(p_repeat, mem.readU32(p_pressed));

    if (changed == 0 or pressed != last) {
        mem.writeU16(mem.readU32(0x0801043C), mem.readU16(mem.readU32(0x08010440)));
    } else {
        const p_timer = mem.readU32(0x08010424);
        const t = (mem.readU16(p_timer) -% 1) & 0xFFFF;
        mem.writeU16(p_timer, @truncate(t));
        if (t == 0) {
            mem.writeU32(p_repeat, mem.readU32(p_changed));
            mem.writeU16(p_timer, mem.readU16(mem.readU32(0x08010428)));
        }
    }
    mem.writeU16(p_last, @truncate(changed));
    abi.retLr();
}

pub fn fadeTargetMaskSetAbi() callconv(.c) void {
    if (!abi.enter(0x08010574)) return;
    const io_base: u32 = 0x0400_0000;
    const io_regs = [_]struct { off: u32, pool: u32 }{
        .{ .off = 0x00, .pool = 0x08010644 },
        .{ .off = 0x04, .pool = 0x08010648 },
        .{ .off = 0x10, .pool = 0x0801064C },
        .{ .off = 0x12, .pool = 0x08010650 },
        .{ .off = 0x14, .pool = 0x08010654 },
        .{ .off = 0x16, .pool = 0x08010658 },
        .{ .off = 0x18, .pool = 0x0801065C },
        .{ .off = 0x1A, .pool = 0x08010660 },
        .{ .off = 0x1C, .pool = 0x08010664 },
        .{ .off = 0x1E, .pool = 0x08010668 },
        .{ .off = 0x4C, .pool = 0x0801066C },
        .{ .off = 0x08, .pool = 0x08010670 },
        .{ .off = 0x0A, .pool = 0x08010674 },
        .{ .off = 0x0C, .pool = 0x08010678 },
        .{ .off = 0x0E, .pool = 0x0801067C },
        .{ .off = 0x50, .pool = 0x08010680 },
    };
    inline for (io_regs) |entry| {
        mem.writeU16(io_base +% entry.off, mem.readU16(mem.readU32(entry.pool)));
    }

    const blend_sum = mem.readU16(mem.readU32(0x08010688)) +% (mem.readU16(mem.readU32(0x0801068C)) << 8);
    mem.writeU16(mem.readU32(0x08010684), @truncate(blend_sum));
    mem.writeU16(mem.readU32(0x08010690), mem.readU16(mem.readU32(0x08010694)));

    const dst = mem.readU32(0x08010698);
    const src1 = mem.readU32(0x0801069C);
    const src2 = mem.readU32(0x080106A0);
    for (0..4) |i| {
        const off: u32 = @intCast(i * 4);
        mem.writeU32(dst +% off, mem.readU32(src1 +% off));
        mem.writeU32(dst +% 0x10 +% off, mem.readU32(src2 +% off));
    }
    abi.retLr();
}

pub fn fadeCommitAndStepAbi() callconv(.c) void {
    if (!abi.enter(0x08010974)) return;
    const lr = rt.r[14];
    if (!abi.call(fadeTargetMaskSetAbi, 0x0801097B)) return;
    if (!abi.call(fadePaletteStepUpdateAbi, 0x0801097F)) return;

    const dst = mem.readU32(0x080109D4);
    const byte_copies = [_]struct { off: u32, pool: u32 }{
        .{ .off = 0, .pool = 0x080109D8 },
        .{ .off = 1, .pool = 0x080109DC },
        .{ .off = 4, .pool = 0x080109E0 },
        .{ .off = 5, .pool = 0x080109E4 },
        .{ .off = 2, .pool = 0x080109E8 },
        .{ .off = 3, .pool = 0x080109EC },
        .{ .off = 6, .pool = 0x080109F0 },
        .{ .off = 7, .pool = 0x080109F4 },
    };
    inline for (byte_copies) |entry| {
        mem.writeU8(dst +% entry.off, mem.readU8(mem.readU32(entry.pool)));
    }
    mem.writeU16(dst +% 8, mem.readU16(mem.readU32(0x080109F8)));
    mem.writeU16(dst +% 10, mem.readU16(mem.readU32(0x080109FC)));
    rt.recompReturn(lr);
}

pub fn fadeWindowRangeConfigAbi() callconv(.c) void {
    if (!abi.enter(0x08010C18)) return;
    const dst_base = rt.r[0];
    var src = rt.r[1];
    const x_off = ((rt.r[2] << 16) >> 15);
    const y_off = ((rt.r[3] << 16) >> 10);
    const add_tile = (mem.readU32(rt.r[13]) << 16) >> 16;

    const w = mem.readU8(src);
    const h = mem.readU16(src) >> 8;
    src +%= 2;
    const base = dst_base +% x_off +% y_off;

    var row: u32 = 0;
    while (row < h) : (row += 1) {
        var row_dst = base +% (row << 6);
        var col: u32 = 0;
        while (col < w) : (col += 1) {
            mem.writeU16(row_dst, @truncate(mem.readU16(src) +% add_tile));
            src +%= 2;
            row_dst +%= 2;
        }
    }
    abi.retLr();
}

pub fn fadeOamRangeConfigAbi() callconv(.c) void {
    if (!abi.enter(0x080111A8)) return;
    const ptr = rt.r[0];
    var val16 = rt.asrConst(rt.r[1] << 16, 16);
    var masked = (rt.r[1] << 16) >> 16;
    if ((val16 & 0x30) == 0x30) {
        val16 ^= 0x30;
        masked = (val16 << 16) >> 16;
    }
    if ((rt.asrConst(masked << 16, 16) & 0xC0) == 0xC0) {
        masked = ((masked ^ 0xC0) << 16) >> 16;
    }

    const prev = mem.readU16(ptr +% 0x8);
    mem.writeU16(ptr +% 0xE, prev);
    mem.writeU16(ptr +% 0x8, @truncate(masked));
    const newly = masked & ~prev;
    mem.writeU16(ptr +% 0xA, @truncate(newly));
    mem.writeU16(ptr +% 0xC, @truncate(newly));

    if (masked == 0 or masked != prev) {
        mem.writeU16(ptr +% 0x10, @truncate(mem.readU32(mem.readU32(0x08011228))));
    } else {
        const t = (mem.readU16(ptr +% 0x10) -% 1) & 0xFFFF;
        mem.writeU16(ptr +% 0x10, @truncate(t));
        if (t == 0) {
            mem.writeU16(ptr +% 0xA, @truncate(masked));
            mem.writeU16(ptr +% 0x10, @truncate(mem.readU32(mem.readU32(0x08011208))));
        }
    }

    mem.writeU16(ptr +% 0x0, mem.readU16(ptr +% 0x8));
    mem.writeU16(ptr +% 0x4, mem.readU16(ptr +% 0xC));
    mem.writeU16(ptr +% 0x2, mem.readU16(ptr +% 0xA));
    mem.writeU16(ptr +% 0x6, mem.readU16(ptr +% 0xE));
    abi.retLr();
}

fn bgShadowRectFill(pool_a: u32, pool_b: u32, pool_c: u32, bias: u8) void {
    const val: u8 = @truncate(rt.r[0]);
    const base_a = mem.readU32(pool_a);
    const base_b = mem.readU32(pool_b);
    const base_c = mem.readU32(pool_c);
    var pal: i32 = 0x1F;
    while (pal >= 0) : (pal -= 1) {
        const pal_u: u32 = @bitCast(pal);
        mem.writeU8(base_a +% pal_u, val);
        const row_off = pal_u << 4;
        var col: u32 = 0;
        while (col <= 0xF) : (col += 1) {
            const idx = row_off +% col;
            const rgb = mem.readU16(base_b +% (idx << 1));
            const dst = base_c +% idx * 3;
            mem.writeU8(dst +% 0, @truncate((rgb & 0x1F) +% bias));
            mem.writeU8(dst +% 1, @truncate(((rgb >> 5) & 0x1F) +% bias));
            mem.writeU8(dst +% 2, @truncate(((rgb >> 10) & 0x1F) +% bias));
        }
    }
    abi.retLr();
}

pub fn bgShadowRectClearAbi() callconv(.c) void {
    if (!abi.enter(0x080114B0)) return;
    bgShadowRectFill(0x08011530, 0x08011534, 0x08011538, 0x20);
}

pub fn bgShadowRectCopyAbi() callconv(.c) void {
    if (!abi.enter(0x0801153C)) return;
    bgShadowRectFill(0x080115B8, 0x080115BC, 0x080115C0, 0x00);
}

fn bgLayerSetup(pool_a: u32, pool_b: u32, pool_c: u32, bias: u8) void {
    const pal = (rt.r[0] << 24) >> 24;
    const val: u8 = @truncate(rt.r[1]);
    mem.writeU8(mem.readU32(pool_a) +% pal, val);
    const base_b = mem.readU32(pool_b);
    const base_c = mem.readU32(pool_c);
    const row_off = pal << 4;
    var col: i32 = 0;
    while (col <= 0xF) : (col += 1) {
        const idx: u32 = @bitCast(@as(i32, @bitCast(row_off)) + col);
        const rgb = mem.readU16(base_b +% (idx << 1));
        const dst = base_c +% idx * 3;
        mem.writeU8(dst +% 0, @truncate((rgb & 0x1F) +% bias));
        mem.writeU8(dst +% 1, @truncate(((rgb >> 5) & 0x1F) +% bias));
        mem.writeU8(dst +% 2, @truncate(((rgb >> 10) & 0x1F) +% bias));
    }
    abi.retLr();
}

pub fn bgLayerBlendSetupAbi() callconv(.c) void {
    if (!abi.enter(0x080115C4)) return;
    bgLayerSetup(0x08011630, 0x08011634, 0x08011638, 0x20);
}

pub fn bgLayerPaletteSetupAbi() callconv(.c) void {
    if (!abi.enter(0x08011660)) return;
    bgLayerSetup(0x080116CC, 0x080116D0, 0x080116D4, 0x40);
}

pub fn winTextWindowCloseAbi() callconv(.c) void {
    if (!abi.enter(0x08012480)) return;
    const lr = rt.r[14];
    var count: i32 = 0;
    const specs = [_]struct { pool: u32, ret: u32 }{
        .{ .pool = 0x080124C8, .ret = 0x08012489 },
        .{ .pool = 0x080124CC, .ret = 0x0801249F },
        .{ .pool = 0x080124D0, .ret = 0x080124AF },
    };
    inline for (specs) |spec| {
        rt.r[0] = mem.readU32(spec.pool);
        if (!allocProcSlotCall(spec.ret)) return;
        const slot = @as(i32, @bitCast(rt.asrConst(rt.r[0] << 24, 24)));
        if (slot != -1) count += 1;
    }
    rt.r[0] = if (count > 0) 1 else 0;
    rt.recompReturn(lr);
}

pub fn winDialogUpdateTickAbi() callconv(.c) void {
    if (!abi.enter(0x0801272C)) return;
    const lr = rt.r[14];
    const arg = (rt.r[0] << 16) >> 16;
    rt.r[0] = mem.readU32(0x08012784);
    rt.r[1] = arg;
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!abi.call(sprite_anim.winPrimarySlotRegisterAbi, 0x0801273F)) return;

    rt.r[1] = rt.r[0];
    rt.r[0] = mem.readU32(0x08012788);
    rt.r[2] = 0;
    rt.r[3] = 0;
    if (!abi.call(sprite_anim.winPrimarySlotRegisterAbi, 0x0801274D)) return;
    const slot = rt.r[0];

    var i: u32 = 0;
    while (i <= 0xB) : (i += 1) {
        rt.r[0] = 0xA4 +% (i << 1);
        if (!abi.call(campaign.world_map.campaignTileCategoryQueryAbi, 0x0801275B)) return;
        if ((rt.r[0] << 24) != 0) {
            rt.r[0] = (i << 5) +% mem.readU32(0x0801278C);
            if (!abi.call(sprite_anim.spriteOamQueueAllocAbi, 0x0801276B)) return;
        }
    }

    rt.r[0] = mem.readU32(0x08012790);
    if (!abi.call(sprite_anim.spriteOamQueueAllocAbi, 0x0801277D)) return;
    rt.r[0] = slot;
    rt.recompReturn(lr);
}

pub fn winPanelBoundsSetAbi() callconv(.c) void {
    if (!abi.enter(0x08012B04)) return;
    const arg4 = (mem.readU32(rt.r[13]) << 16) >> 16;
    const arg5 = (mem.readU32(rt.r[13] +% 4) << 16) >> 16;
    var dst = rt.r[2] +% rt.asrConst(rt.r[0] << 16, 15) +% rt.asrConst(rt.r[1] << 16, 10);
    var val = rt.r[3];
    const tile_base = (arg5 *% 5) << 2;

    while (true) {
        const rem = val % 10;
        val /= 10;
        const tile = tile_base +% (rem << 1);
        mem.writeU16(dst, @truncate(arg4 | tile));
        mem.writeU16(dst +% 0x40, @truncate(arg4 | (tile +% 1)));
        dst -%= 2;
        if (val == 0) break;
    }
    abi.retLr();
}

pub fn winPanelClearTilesAbi() callconv(.c) void {
    if (!abi.enter(0x08012B58)) return;
    const arg4 = (mem.readU32(rt.r[13]) << 16) >> 16;
    var dst = rt.r[2] +% rt.asrConst(rt.r[0] << 16, 15) +% rt.asrConst(rt.r[1] << 16, 10);
    var val: i32 = @bitCast(rt.r[3]);
    const top_base = mem.readU32(0x08012BA4);
    const bot_base = mem.readU32(0x08012BA8);

    while (true) {
        const rem: u32 = @bitCast(@rem(val, 10));
        val = @divTrunc(val, 10);
        mem.writeU16(dst, @truncate((rem +% top_base) | arg4));
        mem.writeU16(dst +% 0x40, @truncate((rem +% bot_base) | arg4));
        dst -%= 2;
        if (val == 0) break;
    }
    abi.retLr();
}

pub fn winTilemapRectFillAbi() callconv(.c) void {
    if (!abi.enter(0x08012C7C)) return;
    const ptr = rt.r[0];
    const p_bits = ptr +% 0x40;
    const bits = (mem.readU8(p_bits) +% rt.r[1]) & 0xFF;
    mem.writeU8(p_bits, @truncate(bits));
    while (mem.readU8(p_bits) > 7) {
        mem.writeU8(p_bits, mem.readU8(p_bits) -% 8);
        mem.writeU16(ptr +% 0x34, mem.readU16(ptr +% 0x34) +% 2);
        mem.writeU8(ptr +% 0x32, mem.readU8(ptr +% 0x32) +% 1);
    }
    rt.r[0] = if (mem.readU8(p_bits) != 0) 1 else 0;
    abi.retLr();
}

pub fn winFrameAttrCopyAbi() callconv(.c) void {
    if (!abi.enter(0x08012DB0)) return;
    const head = rt.r[0];
    const ptr = rt.r[1];
    if (ptr == 0) {
        rt.r[0] = 1;
        abi.retLr();
        return;
    }
    var node = ptr -% 0x10;
    if (mem.readU32(node +% 8) == 0) {
        rt.r[0] = 1;
        abi.retLr();
        return;
    }

    var next = mem.readU32(node +% 0);
    var size = mem.readU32(node +% 4);
    if (next != 0 and mem.readU32(next +% 8) == 0) {
        size +%= 0x10 +% mem.readU32(next +% 4);
        next = mem.readU32(next +% 0);
    }

    var cur = head;
    while (true) {
        const cur_next = mem.readU32(cur +% 0);
        if (cur_next == node) {
            if (mem.readU32(cur +% 8) == 0) {
                node = cur;
                size +%= 0x10 +% mem.readU32(node +% 4);
            }
            break;
        }
        if (cur > node or cur_next == 0) break;
        cur = cur_next;
    }

    mem.writeU32(node +% 0, next);
    mem.writeU32(node +% 4, size);
    mem.writeU32(node +% 8, 0);
    rt.r[0] = 0;
    abi.retLr();
}

pub fn winDialogFrameRefreshAbi() callconv(.c) void {
    if (!abi.enter(0x08012EE0)) return;
    const lr = rt.r[14];
    const a0 = rt.r[0];
    const a1 = rt.r[1];
    if (mem.readU32(mem.readU32(0x08012F04)) == 0xFFFF_FFFF) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    const total = a0 *% a1;
    rt.r[0] = total;
    if (!abi.call(winFrameTileApplyAbi, 0x08012EFB)) return;
    const buf = rt.r[0];
    if (buf == 0) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    for (0..total) |i| {
        mem.writeU8(buf +% @as(u32, @intCast(i)), 0);
    }
    rt.r[0] = buf;
    rt.recompReturn(lr);
}

pub fn procPoolResetAllAbi() callconv(.c) void {
    if (!abi.enter(0x08013000)) return;
    const r7 = rt.r[7];
    const r2 = rt.r[2];
    const r1 = rt.r[1];
    const r6 = rt.r[6];
    const r8 = rt.r[8];
    const r9 = rt.r[9];
    const r10 = rt.r[10];

    const r0 = r7 -% 0x10;
    mem.writeU32(r2 +% 0x0, r0);
    mem.writeU32(r2 +% 0x4, r1 -% 0x20);
    mem.writeU32(r2 +% 0x8, 0);
    const r3 = r0;
    const r4 = r6 +% 0x20;
    if (r9 >= r4) {
        const next_node = r7 +% r6;
        mem.writeU32(r3 +% 0x0, next_node);
        mem.writeU32(r3 +% 0x4, r6);
        mem.writeU32(r3 +% 0x8, 1);
        mem.writeU32(next_node +% 0x0, r10);
        const align_diff = @as(u32, @bitCast(rt.asrConst(r7 -% r8, 2))) << 2;
        mem.writeU32(next_node +% 0x4, (r9 -% r6) -% align_diff);
        mem.writeU32(next_node +% 0x8, 0);
    } else {
        mem.writeU32(r3 +% 0x0, r10);
        mem.writeU32(r3 +% 0x4, rt.asrConst(r10 -% r7, 2));
        mem.writeU32(r3 +% 0x8, 1);
    }
    rt.r[0] = r7;
    rt.r[13] +%= 0x4;
    abi.popRegsSeq(&.{ 3, 4, 5 });
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[10] = rt.r[5];
    abi.popRegsSeq(&.{ 4, 5, 6, 7 });
    abi.popRegsSeq(&.{1});
    rt.r[15] = rt.r[1];
    rt.recompReturn(rt.r[1]);
}

pub fn procSpawnChildAbi() callconv(.c) void {
    if (!abi.enter(0x0801320C)) return;
    const lr = rt.r[14];
    const script = rt.r[0];
    const arg = (rt.r[1] << 24) >> 24;
    rt.r[0] = 0;
    if (!allocProcSlotCall(0x0801321B)) return;
    const slot_u = (rt.r[0] << 24) >> 24;
    const slot_s = rt.asrConst(rt.r[0] << 24, 24);
    if (@as(i32, @bitCast(slot_s)) == -1) {
        rt.r[0] = 0;
        rt.recompReturn(lr);
        return;
    }
    rt.r[0] = script;
    rt.r[1] = slot_u;
    rt.r[2] = arg;
    if (!abi.call(procTreeStepClusterAbi, 0x08013235)) return;
    rt.r[0] = mem.readU32(0x08013244) +% ((slot_s *% 3) << 5);
    rt.recompReturn(lr);
}

pub fn procSlotReleaseAbi() callconv(.c) void {
    if (!abi.enter(0x08013248)) return;
    const lr = rt.r[14];
    const slot_u = (rt.r[0] << 16) >> 16;
    const slot_s = rt.asrConst(rt.r[0] << 16, 16);
    const active_ptr = mem.readU32(0x08013294);
    const saved_active = mem.readU16(active_ptr);
    const table = mem.readU32(0x08013298);
    const proc_addr = table +% ((slot_s *% 3) << 5);
    mem.writeU32(proc_addr, 0);

    const dtor = mem.readU32(proc_addr +% 0xC);
    if (dtor != 0) {
        mem.writeU16(active_ptr, @truncate(slot_u));
        rt.r[0] = proc_addr;
        rt.r[1] = dtor;
        if (!abi.call(math.callViaR1, 0x08013275)) return;
    }
    if ((mem.readU16(proc_addr +% 0x12) & 2) != 0) {
        rt.r[0] = slot_s;
        if (!abi.call(procAnimStepAndClearOamAbi, 0x08013285)) return;
        rt.r[0] = rt.sext16(mem.readU16(proc_addr +% 0x26));
        if (!abi.call(sprite_anim.animReleaseSignedHandleAbi, 0x0801328D)) return;
    }
    mem.writeU16(active_ptr, saved_active);
    rt.recompReturn(lr);
}

fn procFindAndRelease(pool_addr: u32, comptime deref: bool, comptime ret_addr: u32) void {
    const lr = rt.r[14];
    const target = rt.r[0];
    const table = mem.readU32(pool_addr);
    var i: u32 = 0;
    while (i <= 0x27) : (i += 1) {
        const entry = table +% ((i *% 3) << 5);
        const val = if (deref) mem.readU32(entry) else entry;
        if (val == target) {
            rt.r[0] = i;
            if (!abi.call(procSlotReleaseAbi, ret_addr)) return;
            rt.r[0] = rt.asrConst(i << 24, 24);
            rt.recompReturn(lr);
            return;
        }
    }
    rt.r[0] = 0xFFFF_FFFF;
    rt.recompReturn(lr);
}

pub fn procKillByScriptDefAbi() callconv(.c) void {
    if (!abi.enter(0x0801329C)) return;
    procFindAndRelease(0x080132C0, true, 0x080132B9);
}

pub fn procWakeByScriptDefAbi() callconv(.c) void {
    if (!abi.enter(0x080132D8)) return;
    procFindAndRelease(0x080132F8, false, 0x080132F3);
}

fn procTreeTickFiltered(
    pool_addr: u32,
    comptime check_pause: bool,
    comptime walk_ret: u32,
    comptime active_ret: u32,
) void {
    const lr = rt.r[14];
    const base = mem.readU32(pool_addr);
    var i: u32 = 0;
    while (i <= 0x27) : (i += 1) {
        const entry = base +% ((i *% 3) << 5);
        if (mem.readU32(entry) == 0) continue;
        if (check_pause and (mem.readU8(entry +% 0x14) & 0x80) != 0) continue;
        mem.writeU16(entry +% 0x12, mem.readU16(entry +% 0x12) | 1);
    }
    while (true) {
        if (!abi.call(procSlotTreeWalkAbi, walk_ret)) return;
        if (!abi.call(procAnySlotActiveAbi, active_ret)) return;
        if ((rt.r[0] << 24) == 0) break;
    }
    rt.recompReturn(lr);
}

pub fn procTreeTickPrimaryAbi() callconv(.c) void {
    if (!abi.enter(0x080138F8)) return;
    procTreeTickFiltered(0x08013934, false, 0x08013923, 0x08013927);
}

pub fn procTreeTickSecondaryAbi() callconv(.c) void {
    if (!abi.enter(0x08013938)) return;
    procTreeTickFiltered(0x08013980, true, 0x0801396F, 0x08013973);
}

pub fn procCmdYieldOrLoopAbi() callconv(.c) void {
    if (!abi.enter(0x08013CC4)) return;
    const lr = rt.r[14];
    const slot = (rt.r[0] << 24) >> 24;
    const base = mem.readU32(0x08013CF0);
    const pc_ptr_addr = base +% ((slot *% 3) << 5) +% 4;
    const target = mem.readU32(mem.readU32(pc_ptr_addr));
    var i: u32 = 0;
    while (i <= 0x27) : (i += 1) {
        if (mem.readU32(base +% ((i *% 3) << 5)) == target) {
            rt.r[0] = 0;
            rt.recompReturn(lr);
            return;
        }
    }
    mem.writeU32(pc_ptr_addr, mem.readU32(pc_ptr_addr) +% 8);
    rt.r[0] = 1;
    rt.recompReturn(lr);
}

pub fn procCmdRepeatCheckAbi() callconv(.c) void {
    if (!abi.enter(0x08013D64)) return;
    const lr = rt.r[14];
    const slot = (rt.r[0] << 24) >> 24;
    const base = mem.readU32(0x08013D94);
    const proc_addr = base +% ((slot *% 3) << 5);
    const pc_ptr_addr = proc_addr +% 4;
    rt.r[0] = proc_addr;
    rt.r[1] = mem.readU32(mem.readU32(pc_ptr_addr));
    if (!abi.call(math.callViaR1, 0x08013D83)) return;
    mem.writeU32(pc_ptr_addr, mem.readU32(pc_ptr_addr) +% 8);
    rt.r[0] = if (mem.readU32(proc_addr) != 0) 1 else 0;
    rt.recompReturn(lr);
}

pub fn procCmdCallNativeAAbi() callconv(.c) void {
    if (!abi.enter(0x08013F04)) return;
    const lr = rt.r[14];
    const slot = (rt.r[0] << 24) >> 24;
    const base = mem.readU32(0x08013F30);
    const proc_addr = base +% ((slot *% 3) << 5);
    const pc_ptr_addr = proc_addr +% 4;
    rt.r[0] = proc_addr;
    rt.r[1] = mem.readU32(mem.readU32(pc_ptr_addr));
    if (!abi.call(math.callViaR1, 0x08013F23)) return;
    if ((rt.r[0] & 0xFF) == 1) {
        mem.writeU32(pc_ptr_addr, mem.readU32(pc_ptr_addr) +% 8);
        rt.r[0] = 1;
    } else {
        rt.r[0] = 0;
    }
    rt.recompReturn(lr);
}

pub fn fadeCallbackTailBranchAbi() callconv(.c) void {
    abi.bxRegLegacy(0x08010970, 0);
}

pub fn bgLayerBlendShiftAbi() callconv(.c) void {
    if (!abi.enter(0x08011636)) return;
    abi.fetches(5);
    abi.setRegNz(&rt.r[0], rt.r[0] << 12);
    abi.setRegNz(&rt.r[4], rt.r[2] << 19);
    abi.setRegNz(&rt.r[1], rt.r[0] << 8);
    bgLayerBlendCommitAbi();
}
