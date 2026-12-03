//! Turn transitions, day/CO phase controllers, and tactical menu flow.

const std = @import("std");
const rt = @import("runtime");
const abi = @import("../abi.zig");
const ai = @import("../ai.zig");
const ai_actions = @import("../ai_actions.zig");
const battle = @import("../battle.zig");
const bios = @import("../bios.zig");
const campaign = @import("../campaign.zig");
const clusters_low = @import("../legacy/clusters_low.zig");
const clusters_low_2 = @import("../legacy/clusters_low_2.zig");
const co = @import("../co.zig");
const dispatch = @import("../dispatch.zig");
const dma = @import("../dma.zig");
const hal = @import("../hal.zig");
const hw = @import("../hw.zig");
const low_peel_1 = @import("../legacy/low_peel_1.zig");
const low_peel_10 = @import("../legacy/low_peel_10.zig");
const low_peel_12 = @import("../legacy/low_peel_12.zig");
const low_peel_13 = @import("../legacy/low_peel_13.zig");
const low_peel_14 = @import("../legacy/low_peel_14.zig");
const low_peel_18 = @import("../legacy/low_peel_18.zig");
const low_peel_19 = @import("../legacy/low_peel_19.zig");
const low_peel_2 = @import("../legacy/low_peel_2.zig");
const low_peel_3 = @import("../legacy/low_peel_3.zig");
const low_peel_4 = @import("../legacy/low_peel_4.zig");
const low_peel_5 = @import("../legacy/low_peel_5.zig");
const low_peel_6 = @import("../legacy/low_peel_6.zig");
const low_peel_8 = @import("../legacy/low_peel_8.zig");
const low_peel_9 = @import("../legacy/low_peel_9.zig");
const map = @import("../map.zig");
const math = @import("../math.zig");
const mem = @import("../mem.zig");
const pathfinding = @import("../pathfinding.zig");
const proc = @import("../proc.zig");
const sound = @import("../sound.zig");
const sprite_anim = @import("../sprite_anim.zig");
const state = @import("../state.zig");
const tail_low = @import("../legacy/tail_low.zig");
const types = @import("../types.zig");
const ui = @import("../ui.zig");
const unit = @import("../unit.zig");

const facade = @import("../turn.zig");

pub fn popReturnValue() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}


pub fn pushRegs(comptime regs: []const u5) void {
    inline for (0..regs.len) |i| {
        const idx = regs[regs.len - 1 - i];
        rt.r[13] -%= 4;
        abi.write32(rt.r[13], rt.r[idx]);
    }
}


pub fn popRegsSeq(comptime regs: []const u5) void {
    inline for (regs, 0..) |r, idx| {
        rt.r[r] = if (idx == 0) rt.bus_read32(rt.r[13]) else rt.bus_read32s(rt.r[13]);
        rt.r[13] +%= 4;
    }
}


pub fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}


pub fn updateTurnPhaseVia32B34(
    comptime phase: u32,
    comptime ptr_ref: u32,
    comptime ret_addr: u32,
    comptime fetches_after: u32,
    comptime copy_src_ref: ?u32,
    comptime copy_dst_ref: ?u32,
) void {
    abi.fetches(10);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = abi.read32(ptr_ref);
    rt.r[0] = abi.read16(abi.read32(rt.r[4]));
    abi.setRegNz(&rt.r[1], phase);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(facade.cycle.switchTurnOverlayStage, ret_addr)) return;

    abi.fetches(fetches_after);
    abi.write16(abi.read32(rt.r[4]), @truncate(rt.r[0]));
    if (copy_src_ref) |src_ref| {
        const dst_ptr = abi.read32(copy_dst_ref.?);
        const src_val = abi.read16(abi.read32(src_ref));
        abi.write16(dst_ptr, src_val);
    }

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn advanceTurnPhaseIfMode3(comptime phase: u32, comptime arg2: u32, comptime ret_addr: u32) bool {
    const mode = mem.readU8(mem.readU32(types.addr.turn_mode_ptr));
    rt.r[0] = mode;
    rt.cpuSub(null, mode, 3, true);
    if (mode == 3) {
        abi.fetches(9);
        rt.r[4] = types.addr.map_overlay_ptr;
        rt.r[0] = mem.readU16(mem.readU32(types.addr.map_overlay_ptr));
        abi.setRegNz(&rt.r[1], phase);
        abi.setRegNz(&rt.r[2], arg2);
        if (!abi.call(facade.cycle.switchTurnOverlayStage, ret_addr)) return false;
        abi.fetches(4);
        const dst = mem.readU32(rt.r[4]);
        rt.r[1] = dst;
        mem.writeU16(dst, @truncate(rt.r[0]));
    }
    return true;
}


pub fn enterTurnDayPhase(
    comptime base_ref: u32,
    comptime mode_ref: u32,
    comptime tail_ref: u32,
    comptime arg0_val_ref: ?u32,
    comptime mode_byte: ?u8,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret3: u32,
) void {
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(facade.legacy_wrap.func_08034C74, ret1)) return;

    abi.fetches(if (mode_byte != null) 33 else 32);
    const base = abi.read32(base_ref);
    const p32 = base +% 0x32;
    abi.write8(p32, 1);
    abi.write8(p32 +% 7, 0);
    abi.write8(p32 +% 8, 0);
    abi.write8(p32 +% 9, 0);
    abi.write8(p32 +% 10, 0);
    abi.write8(base +% 0xD, 1);
    abi.write8(base +% 0x7, 1);
    abi.write8(base +% 0x2C, 0);
    abi.write8(base +% 0x2D, 1);

    const mode_ptr = abi.read32(abi.read32(mode_ref));
    _ = abi.read8(mode_ptr);
    abi.write8(mode_ptr, mode_byte orelse 1);
    abi.write16(abi.read32(abi.read32(tail_ref)) +% 2, 0);

    rt.r[3] = if (mode_byte) |b| b else abi.read8(mode_ptr);
    rt.r[2] = 0;
    rt.r[1] = 1;
    abi.setRegNz(&rt.r[0], if (arg0_val_ref) |r| abi.read32(r) else 0);
    if (!abi.call(sprite_anim.func_08012A30, ret2)) return;

    abi.fetches(4);
    if (!abi.call(ui.menus.initLinkLobbyUiScreen, ret3)) return;

    abi.fetches(4);
    abi.popReturn();
}


pub fn updateTurnHudValue(
    comptime update_fn: fn () callconv(.c) void,
    comptime load_3_args: bool,
    comptime ref0: u32,
    comptime ref1: u32,
    comptime ref2: u32,
    comptime ref3: u32,
    comptime val1: u32,
    comptime r0: u32,
    comptime r1: u32,
    comptime r2: u32,
) void {
    abi.fetches(if (load_3_args) 9 else 7);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[0] = abi.read32(ref0);
    rt.r[1] = abi.read32(ref1);
    if (load_3_args) {
        rt.r[2] = abi.read32(ref2);
        abi.setRegNz(&rt.r[3], 0);
    }
    if (!abi.call(update_fn, r0)) return;

    abi.fetches(9);
    const dst_ptr_slot = abi.read32(if (load_3_args) ref3 else ref2);
    rt.r[4] = dst_ptr_slot;
    rt.r[0] = abi.read16(abi.read32(dst_ptr_slot));
    abi.setRegNz(&rt.r[1], val1);
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(facade.cycle.switchTurnOverlayStage, r1)) return;

    abi.fetches(7);
    abi.write16(abi.read32(dst_ptr_slot), @truncate(rt.r[0]));
    abi.setRegNz(&rt.r[0], 0x6B);
    if (!abi.call(sound.func_0803D880, r2)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}


pub fn setTurnDelayAndClearOverlay(comptime neg_one: bool, comptime target_fn: fn () callconv(.c) void, comptime r0: u32, comptime r1: u32) void {
    abi.fetches(if (neg_one) 9 else 8);
    abi.pushLr();
    abi.write16(rt.r[0] +% 0x1E, 0x20);
    abi.setRegNz(&rt.r[0], if (neg_one) @as(u32, @bitCast(@as(i32, -1))) else 1);
    if (!abi.call(target_fn, r0)) return;
    abi.fetches(4);
    if (!abi.call(hw.flushShadowPalette, r1)) return;
    abi.fetches(4);
    abi.popReturn();
}


pub inline fn resolveSpeedParDays(map_id: u32, mode: u8) struct { par: u32, adv_loaded: bool } {
    const info_par = mem.readU16(types.addr.tile_info_table +% map_id *% types.tile_info_stride +% types.tile_info_par_days_off);
    if (mode == 1) {
        const adv = mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off);
        if (adv != 0) {
            return .{ .par = mem.readU8(types.addr.adv_campaign_par_days_table +% (map_id -% 0x82)), .adv_loaded = true };
        }
    }
    return .{ .par = info_par, .adv_loaded = false };
}


pub const MissionDayOp = enum { le, gt, eq };


pub inline fn checkMissionDayCondNative(comptime op: MissionDayOp, threshold: u16) bool {
    const day = mem.readU16(types.addr.day_counter);
    return switch (op) {
        .le => day <= threshold,
        .gt => day > threshold,
        .eq => day == threshold,
    };
}


pub fn checkMissionDayReturnNative(comptime op: MissionDayOp, threshold: u16) u8 {
    if (!checkMissionDayCondNative(op, threshold)) return 0;
    mem.writeU32(types.addr.battle_cmd_flag, 1);
    return 1;
}


pub fn checkMissionDayReturnAbi(comptime op: MissionDayOp, comptime threshold: u16) void {
    abi.fetches(6);
    const day = mem.readU16(types.addr.day_counter);
    const matched = switch (op) {
        .le => day <= threshold,
        .gt => day > threshold,
        .eq => day == threshold,
    };
    const res: u32 = if (matched) 1 else 0;
    if (matched) {
        abi.fetches(5);
        abi.write32(types.addr.battle_cmd_flag, 1);
        rt.r[1] = types.addr.battle_cmd_flag;
    } else {
        abi.fetches(4);
        rt.r[1] = threshold;
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(3);
    abi.retLr();
}


pub fn triggerMissionDayFlagNative(comptime op: MissionDayOp, threshold: u16) void {
    if (checkMissionDayCondNative(op, threshold)) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
    }
}


pub fn triggerMissionDayFlagAbi(comptime op: MissionDayOp, comptime threshold: u16) void {
    abi.fetches(6);
    const day = mem.readU16(types.addr.day_counter);
    const matched = switch (op) {
        .le => day <= threshold,
        .gt => day > threshold,
        .eq => day == threshold,
    };
    if (matched) {
        abi.fetches(5);
        abi.setRegNz(&rt.r[0], 1);
        abi.write32(types.addr.battle_cmd_flag, 1);
        rt.r[1] = types.addr.battle_cmd_flag;
    } else {
        abi.setRegNz(&rt.r[0], day);
        rt.r[1] = threshold;
    }
    abi.fetches(3);
    abi.retLr();
}


pub fn triggerCampaignDayLimitNative(normal_limit: u16, adv_limit: u16) void {
    const is_adv = mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0;
    const limit = if (is_adv) adv_limit else normal_limit;
    if (mem.readU16(types.addr.day_counter) <= limit) {
        mem.writeU32(types.addr.battle_cmd_flag, 1);
    }
}


pub fn triggerCampaignDayLimitAbi(comptime normal_limit: u16, comptime adv_limit: u16) void {
    abi.fetches(7);
    const is_adv = mem.readU8(types.addr.result_summary_buf +% types.result_summary_adv_campaign_off) != 0;
    abi.fetches(6);
    const day = mem.readU16(types.addr.day_counter);
    const limit = if (is_adv) adv_limit else normal_limit;
    if (day <= limit) {
        abi.fetches(if (is_adv) @as(u32, 6) else 5);
        abi.setRegNz(&rt.r[0], 1);
        abi.write32(types.addr.battle_cmd_flag, 1);
        rt.r[1] = types.addr.battle_cmd_flag;
    } else {
        abi.setRegNz(&rt.r[0], day);
    }
    abi.fetches(3);
    abi.retLr();
}


// ---------------------------------------------------------------------------
// 9I.4 (B2) — Action Command Queue & Link Lobby/Turn Flow (0x08031880..0x08032FC8)
// ---------------------------------------------------------------------------

pub fn syncLinkRingCursorsNative() void {
    mem.writeU16(types.addr.link_send_tail_idx, mem.readU16(types.addr.link_send_head_idx));
    for (0..4) |i| {
        const off: u32 = @as(u32, @intCast(i)) << 1;
        mem.writeU16(types.addr.link_recv_write_idx +% off, mem.readU16(types.addr.link_recv_read_idx +% off));
    }
}


pub fn enqueueLocalActionCommandPacketSizedNative(payload_ptr: u32, comptime payload_len: u16) void {
    const tm = mem.readU32(types.addr.turn_mode_ptr);
    const idx = mem.readU8(tm +% 0x1AAD);
    const entry = tm +% 0x12C +% (@as(u32, idx) *% 136);
    mem.writeU8(entry, 0x3F);
    mem.writeU8(entry +% 1, mem.readU8(tm +% 6));
    const seq = mem.readU16(tm +% 0x20);
    mem.writeU16(entry +% 2, seq);
    mem.writeU16(entry +% 4, payload_len);
    mem.writeU16(tm +% 0x20, seq +% 1);
    for (0..payload_len) |i| {
        mem.writeU8(entry +% 6 +% @as(u32, @intCast(i)), mem.readU8(payload_ptr +% @as(u32, @intCast(i))));
    }
    mem.writeU8(tm +% 0x1AAD, (idx +% 1) & 0x1F);
}


pub fn dequeueRemoteActionCommandPacketSizedNative(out_buf: u32, comptime payload_len: usize) i32 {
    while (true) {
        const tm = mem.readU32(types.addr.turn_mode_ptr);
        const rx_idx = mem.readU8(tm +% 0x1AAE);
        const entry = tm +% 0x122C +% (@as(u32, rx_idx) *% 136);
        if (mem.readU8(entry) != 0x3F) return -1;

        const sender = mem.readU8(entry +% 1);
        const local_slot: i8 = @bitCast(mem.readU8(tm +% 6));
        if (@as(i32, sender) == @as(i32, local_slot)) return -1;

        const expected_seq = mem.readU16(tm +% 0x24 +% (@as(u32, sender) << 1));
        const pkt_seq = mem.readU16(entry +% 2);
        if (pkt_seq != expected_seq) {
            mem.writeU8(types.addr.link_pkt_scratch_buf, 0x3E);
            mem.writeU8(types.addr.link_pkt_scratch_buf +% 1, mem.readU8(tm +% 6));
            mem.writeU16(types.addr.link_pkt_scratch_buf +% 2, expected_seq);
            _ = state.enqueueLinkSendPacketNative(types.addr.link_pkt_scratch_buf, 4);
            mem.writeU8(entry, 0);
            const tm_cur = mem.readU32(types.addr.turn_mode_ptr);
            mem.writeU8(tm_cur +% 0x1AAE, (mem.readU8(tm_cur +% 0x1AAE) +% 1) & 0xF);
            continue;
        }

        for (0..payload_len) |i| {
            mem.writeU8(out_buf +% @as(u32, @intCast(i)), mem.readU8(entry +% 6 +% @as(u32, @intCast(i))));
        }
        mem.writeU8(entry, 0);
        const tm_done = mem.readU32(types.addr.turn_mode_ptr);
        const seq_addr = tm_done +% 0x24 +% (@as(u32, sender) << 1);
        mem.writeU16(seq_addr, mem.readU16(seq_addr) +% 1);
        mem.writeU8(tm_done +% 0x1AAE, (mem.readU8(tm_done +% 0x1AAE) +% 1) & 0xF);
        return @intCast(sender);
    }
}
